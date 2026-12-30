import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';

import '../domain/plus_product.dart';
import '../domain/store_purchase.dart';

/// The parts of the App Store and Google Play the app uses, for Plus only.
abstract interface class StoreGateway {
  /// Purchases as they happen, including ones approved or refunded while the
  /// app was closed if the store reports them. Listen as soon as the app starts.
  Stream<StorePurchase> get updates;

  /// The price of Plus as the store writes it, such as "€4.99". Throws if the
  /// store can't be reached.
  Future<String> loadPrice();

  /// Shows the store's purchase sheet. The result arrives through [updates],
  /// possibly after this completes. Throws if the sheet can't be shown.
  Future<void> buy();

  /// What the store knows about Plus, without ever asking the user to sign in.
  /// Throws if the store can't be asked.
  Future<List<StorePurchase>> purchases();

  /// Whether [purchases] includes pending ones, so that a missing one was
  /// declined or has expired. The App Store never lists them.
  bool get listsPending;

  /// Like [purchases], but may ask the user to sign in to the store. Only for
  /// when the user asks to restore a purchase.
  Future<List<StorePurchase>> restore();
}

class InAppPurchaseGateway implements StoreGateway {
  InAppPurchaseGateway([
    this._injected,
    this._appleEntitlements = SK2Transaction.currentEntitlements,
  ]);

  final InAppPurchase? _injected;

  /// The App Store transactions that StoreKit verified and that still count.
  final Future<List<SK2Transaction>> Function() _appleEntitlements;

  /// Connects to the store when first used.
  late final InAppPurchase _store = _injected ?? InAppPurchase.instance;

  ProductDetails? _product;

  @override
  Stream<StorePurchase> get updates => _store.purchaseStream
      .expand((purchases) => purchases)
      .asyncMap(_fromUpdate)
      .where((purchase) => purchase != null)
      .cast();

  @override
  Future<String> loadPrice() async => (await _loadProduct()).price;

  Future<ProductDetails> _loadProduct() async {
    final response = await _store.queryProductDetails({plusProductId});
    final product = response.productDetails
        .where((product) => product.id == plusProductId)
        .firstOrNull;
    // Google Play also reports a missing connection as a missing product.
    if (product == null) throw StoreUnavailableException(response.error);
    return _product = product;
  }

  @override
  Future<void> buy() async {
    final product = _product ?? await _loadProduct();
    final shown = await _store.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: product),
    );
    if (!shown) throw const StoreUnavailableException('No purchase sheet');
  }

  @override
  bool get listsPending => defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<List<StorePurchase>> purchases() =>
      defaultTargetPlatform == TargetPlatform.android
      ? _androidPurchases()
      : _applePurchases();

  @override
  Future<List<StorePurchase>> restore() async {
    final known = await purchases();
    if (defaultTargetPlatform == TargetPlatform.android ||
        known.any((purchase) => purchase.state == .owned)) {
      return known;
    }
    // This is what may ask the user to sign in.
    await AppStore().sync();
    return purchases();
  }

  /// Not `restorePurchases`, which also reports pending purchases as restored.
  Future<List<StorePurchase>> _androidPurchases() async {
    final response = await _store
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases()
        .timeout(const Duration(seconds: 15));
    if (response.error case final error?) {
      throw StoreUnavailableException(error);
    }
    return [
      for (final details in response.pastPurchases) ?_fromDetails(details),
    ];
  }

  Future<List<StorePurchase>> _applePurchases() async {
    final (entitled, all, unfinished) = await (
      _appleEntitlements(),
      // Also has refunded purchases.
      SK2Transaction.transactions(),
      SK2Transaction.unfinishedTransactions(),
    ).wait;
    return fromTransactions(
      [...entitled, ...all],
      unfinishedIds: {for (final transaction in unfinished) transaction.id},
      finish: SK2Transaction.finish,
    );
  }

  @visibleForTesting
  static List<StorePurchase> fromTransactions(
    List<SK2Transaction> transactions, {
    required Set<String> unfinishedIds,
    required Future<void> Function(int id) finish,
  }) => [
    for (final transaction in {
      for (final transaction in transactions) transaction.id: transaction,
    }.values)
      if (transaction.productId == plusProductId)
        StorePurchase(
          _isRevoked(transaction.jsonRepresentation) ? .refunded : .owned,
          confirm: unfinishedIds.contains(transaction.id)
              ? () => finish(int.parse(transaction.id))
              : null,
        ),
  ];

  /// The plugin also reports App Store purchases that StoreKit could not verify
  /// as completed. Those count as failed, which makes the app look at the
  /// verified purchases before it says so.
  Future<StorePurchase?> _fromUpdate(PurchaseDetails details) async {
    final purchase = _fromDetails(details);
    if (purchase?.state != .owned || details is! SK2PurchaseDetails) {
      return purchase;
    }
    try {
      final verified = await _appleEntitlements();
      if (verified.any((t) => t.id == details.purchaseID)) return purchase;
    } on Exception catch (error, stackTrace) {
      developer.log(
        'Could not verify a purchase',
        name: 'plus',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
    return const StorePurchase(.failed);
  }

  /// Null for other products.
  StorePurchase? _fromDetails(PurchaseDetails details) {
    // Google Play reports cancelled and failed purchases without a product.
    final isPlus = details.productID == plusProductId;
    if (!isPlus && details.productID.isNotEmpty) return null;
    if (details.status == PurchaseStatus.canceled) {
      return const StorePurchase(.cancelled);
    }
    // Google Play can add an error to a purchase that looks completed.
    if (details.status == PurchaseStatus.error || details.error != null) {
      return const StorePurchase(.failed);
    }
    if (!isPlus) return null;
    if (details.status == PurchaseStatus.pending) {
      return const StorePurchase(.pending);
    }
    // The App Store reports a refund as a completed purchase with a revocation
    // date.
    final refunded =
        details is SK2PurchaseDetails &&
        _isRevoked(details.sk2Transaction?.jsonRepresentation);
    return StorePurchase(
      refunded ? .refunded : .owned,
      confirm: details.pendingCompletePurchase
          ? () => _complete(details)
          : null,
    );
  }

  Future<void> _complete(PurchaseDetails details) async {
    // On Android the result is a response code rather than an exception, which
    // the plugin's shared interface leaves out.
    final Object? result =
        await (_store.completePurchase(details) as Future<Object?>);
    if (result is BillingResultWrapper &&
        result.responseCode != BillingResponse.ok) {
      throw StoreUnavailableException(result.responseCode);
    }
  }

  static bool _isRevoked(String? transactionJson) {
    if (transactionJson == null) return false;
    try {
      final json = jsonDecode(transactionJson);
      return json is Map && json['revocationDate'] != null;
    } on FormatException {
      return false;
    }
  }
}
