import 'dart:async';
import 'dart:convert';

import 'package:angel_messages/features/plus/data/store_gateway.dart';
import 'package:angel_messages/features/plus/domain/plus_product.dart';
import 'package:angel_messages/features/plus/domain/store_purchase.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';

final _verification = PurchaseVerificationData(
  localVerificationData: '',
  serverVerificationData: 'token',
  source: 'test',
);

PurchaseDetails _details(
  PurchaseStatus status, {
  String product = plusProductId,
  IAPError? error,
}) => PurchaseDetails(
  productID: product,
  verificationData: _verification,
  transactionDate: null,
  status: status,
)..error = error;

GooglePlayPurchaseDetails _google(
  PurchaseStateWrapper state, {
  bool acknowledged = false,
}) => GooglePlayPurchaseDetails.fromPurchase(
  PurchaseWrapper(
    orderId: 'order',
    packageName: 'app',
    purchaseTime: 0,
    purchaseToken: 'token',
    signature: '',
    products: const [plusProductId],
    isAutoRenewing: false,
    originalJson: '',
    isAcknowledged: acknowledged,
    purchaseState: state,
  ),
).single;

SK2Transaction _transaction(
  String id, {
  String product = plusProductId,
  bool revoked = false,
}) => SK2Transaction(
  id: id,
  originalId: id,
  productId: product,
  purchaseDate: '0',
  appAccountToken: null,
  jsonRepresentation: jsonEncode({
    'productId': product,
    if (revoked) 'revocationDate': 1700000000000,
  }),
);

PurchaseDetails _apple(SK2Transaction transaction) => SK2PurchaseDetails(
  productID: transaction.productId,
  purchaseID: transaction.id,
  verificationData: _verification,
  transactionDate: null,
  // How the plugin reports refunds too.
  status: PurchaseStatus.purchased,
  sk2Transaction: transaction,
);

class _FakeAndroidAddition extends Fake
    implements InAppPurchaseAndroidPlatformAddition {
  _FakeAndroidAddition(this.response);

  final QueryPurchaseDetailsResponse response;

  @override
  Future<QueryPurchaseDetailsResponse> queryPastPurchases({
    String? applicationUserName,
  }) async => response;
}

class _FakePlugin extends Fake implements InAppPurchase {
  final controller = StreamController<List<PurchaseDetails>>.broadcast();
  List<ProductDetails> products = [
    ProductDetails(
      id: plusProductId,
      title: 'Plus',
      description: '',
      price: '4,99 €',
      rawPrice: 4.99,
      currencyCode: 'EUR',
    ),
  ];
  BillingResponse confirmation = .ok;
  bool showsSheet = true;
  late QueryPurchaseDetailsResponse past;
  final completed = <PurchaseDetails>[];
  final bought = <String>[];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => controller.stream;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async =>
      ProductDetailsResponse(
        productDetails: products,
        notFoundIDs: [if (products.isEmpty) ...ids],
      );

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    bought.add(purchaseParam.productDetails.id);
    return showsSheet;
  }

  @override
  Future<BillingResultWrapper> completePurchase(PurchaseDetails details) async {
    completed.add(details);
    return BillingResultWrapper(responseCode: confirmation);
  }

  /// The type in the signature of `getPlatformAddition` isn't exported.
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #getPlatformAddition
      ? _FakeAndroidAddition(past)
      : super.noSuchMethod(invocation);
}

void main() {
  late _FakePlugin plugin;
  late InAppPurchaseGateway gateway;
  late Future<List<SK2Transaction>> Function() entitlements;

  setUp(() {
    plugin = _FakePlugin();
    entitlements = () async => [_transaction('1')];
    gateway = InAppPurchaseGateway(plugin, () => entitlements());
  });

  Future<List<StorePurchase>> updatesFor(List<PurchaseDetails> details) async {
    final result = <StorePurchase>[];
    final subscription = gateway.updates.listen(result.add);
    plugin.controller.add(details);
    await pumpEventQueue();
    await subscription.cancel();
    return result;
  }

  Future<StorePurchaseState?> stateOf(PurchaseDetails details) async =>
      (await updatesFor([details])).firstOrNull?.state;

  test('translates every purchase result', () async {
    expect(await stateOf(_details(.purchased)), StorePurchaseState.owned);
    expect(await stateOf(_details(.restored)), StorePurchaseState.owned);
    expect(await stateOf(_details(.pending)), StorePurchaseState.pending);
    expect(await stateOf(_details(.canceled)), StorePurchaseState.cancelled);
    expect(await stateOf(_details(.error)), StorePurchaseState.failed);
  });

  test('understands Google Play results without a product', () async {
    expect(
      await stateOf(_details(.canceled, product: '')),
      StorePurchaseState.cancelled,
    );
    expect(
      await stateOf(_details(.error, product: '')),
      StorePurchaseState.failed,
    );
    expect(await stateOf(_details(.purchased, product: '')), isNull);
    final error = IAPError(source: 'google_play', code: 'x', message: '');
    expect(
      await stateOf(_details(.purchased, error: error)),
      StorePurchaseState.failed,
    );
  });

  test('ignores other products', () async {
    expect(await stateOf(_details(.purchased, product: 'other')), isNull);
  });

  test('recognizes an App Store refund', () async {
    expect(await stateOf(_apple(_transaction('1'))), StorePurchaseState.owned);
    final refund = await updatesFor([_apple(_transaction('1', revoked: true))]);
    expect(refund.single.state, StorePurchaseState.refunded);
    // Unfinished transactions would block buying Plus again.
    await refund.single.confirm!();
    expect(plugin.completed, hasLength(1));
  });

  test('does not accept a purchase StoreKit could not verify', () async {
    for (final answer in <Future<List<SK2Transaction>> Function()>[
      () async => [],
      () async => [_transaction('2')],
      () async => throw Exception('StoreKit'),
    ]) {
      entitlements = answer;
      final update = await updatesFor([_apple(_transaction('1'))]);
      expect(update.single.state, StorePurchaseState.failed);
      expect(update.single.confirm, isNull);
    }
  });

  test('confirms Google purchases and notices when that fails', () async {
    final purchase = (await updatesFor([_google(.purchased)])).single;
    await purchase.confirm!();
    expect(plugin.completed, hasLength(1));
    plugin.confirmation = .networkError;
    await expectLater(
      purchase.confirm!(),
      throwsA(isA<StoreUnavailableException>()),
    );
    final known = await updatesFor([_google(.purchased, acknowledged: true)]);
    expect(known.single.confirm, isNull);
    // Google rejects confirming a purchase that isn't paid yet.
    final pending = await updatesFor([_google(.pending)]);
    expect(pending.single.confirm, isNull);
  });

  test('uses the price the store wrote', () async {
    expect(await gateway.loadPrice(), '4,99 €');
    plugin.products = [];
    await expectLater(
      gateway.loadPrice(),
      throwsA(isA<StoreUnavailableException>()),
    );
  });

  test('buys Plus, or throws if no sheet appears', () async {
    await gateway.buy();
    expect(plugin.bought, [plusProductId]);
    plugin.showsSheet = false;
    await expectLater(gateway.buy(), throwsA(isA<StoreUnavailableException>()));
  });

  test('lists Google purchases, keeping pending ones pending', () async {
    debugDefaultTargetPlatformOverride = .android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(gateway.listsPending, isTrue);
    plugin.past = QueryPurchaseDetailsResponse(
      pastPurchases: [_google(.pending), _google(.purchased)],
    );
    for (final list in [await gateway.purchases(), await gateway.restore()]) {
      expect(list.map((p) => p.state), [
        StorePurchaseState.pending,
        StorePurchaseState.owned,
      ]);
    }
    plugin.past = QueryPurchaseDetailsResponse(
      pastPurchases: [],
      error: IAPError(source: 'google_play', code: 'x', message: ''),
    );
    await expectLater(
      gateway.purchases(),
      throwsA(isA<StoreUnavailableException>()),
    );
  });

  test('does not expect the App Store to list pending purchases', () {
    debugDefaultTargetPlatformOverride = .iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(gateway.listsPending, isFalse);
  });

  test('lists each App Store transaction once', () async {
    final finished = <int>[];
    final list = InAppPurchaseGateway.fromTransactions(
      [
        _transaction('2'),
        _transaction('1', revoked: true),
        _transaction('2'),
        _transaction('3', product: 'other'),
      ],
      unfinishedIds: {'2', '3'},
      finish: (id) async => finished.add(id),
    );
    expect(list.map((p) => p.state), [
      StorePurchaseState.owned,
      StorePurchaseState.refunded,
    ]);
    expect(list.last.confirm, isNull);
    await list.first.confirm!();
    expect(finished, [2]);
  });
}
