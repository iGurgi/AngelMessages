import 'dart:async';

import 'package:angel_messages/features/notifications/application/notification_providers.dart';
import 'package:angel_messages/features/plus/application/plus_purchases.dart';
import 'package:angel_messages/features/plus/domain/plus_status.dart';
import 'package:angel_messages/features/plus/domain/store_purchase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  late TestApp app;
  late FakeStoreGateway store;
  late PlusPurchases purchases;

  /// Whether Plus was saved each time a purchase was confirmed.
  late List<bool> savedWhenConfirmed;

  setUp(() {
    app = TestApp();
    addTearDown(app.close);
    store = app.store;
    purchases = app.container.read(plusPurchasesProvider.notifier);
    savedWhenConfirmed = [];
  });

  Future<bool> owned() async =>
      (await app.container.read(settingsRepositoryProvider).load()).plusOwned;
  PlusStatus status() => app.container.read(plusPurchasesProvider);

  StorePurchase unconfirmed(StorePurchaseState state) => StorePurchase(
    state,
    confirm: () async => savedWhenConfirmed.add(await owned()),
  );

  Future<void> report(StorePurchase purchase) async {
    store.report(purchase);
    await pumpEventQueue();
  }

  Future<void> own() =>
      app.container.read(settingsRepositoryProvider).setPlusOwned(true);

  Future<void> breakSaving() => app.db.customStatement(
    'CREATE TRIGGER fail BEFORE UPDATE OF plus_owned ON app_settings '
    "BEGIN SELECT RAISE(ABORT, 'broken'); END",
  );

  group('buying', () {
    test('unlocks Plus at once, then confirms the purchase', () async {
      final settings = app.container.listen(settingsProvider, (_, _) {});
      expect(
        (await app.container.read(settingsProvider.future)).plusOwned,
        isFalse,
      );
      await purchases.buy();
      expect(await owned(), isFalse);
      await report(unconfirmed(.owned));
      expect(settings.read().value!.plusOwned, isTrue);
      expect(savedWhenConfirmed, [true]);
      expect(status().notice, isNull);
      expect(status().running, isNull);
    });

    test('cancelling unlocks nothing and says nothing', () async {
      await purchases.buy();
      await report(const StorePurchase(.cancelled));
      expect(await owned(), isFalse);
      expect(status().notice, isNull);
    });

    test('a failure unlocks nothing', () async {
      await purchases.buy();
      await report(const StorePurchase(.failed));
      expect(await owned(), isFalse);
      expect(status().notice, PlusNotice.purchaseFailed);
    });

    test('a sheet that cannot be shown is a failure', () async {
      store.offline = true;
      await purchases.buy();
      expect(await owned(), isFalse);
      expect(status().notice, PlusNotice.purchaseFailed);
      expect(status().running, isNull);
    });

    test('unlocks when the store fails because Plus is owned', () async {
      store.known = [unconfirmed(.owned)];
      await purchases.buy();
      await report(const StorePurchase(.failed));
      expect(await owned(), isTrue);
      expect(savedWhenConfirmed, [true]);
      expect(status().notice, isNull);
    });

    test('a pending purchase unlocks once it is approved', () async {
      await purchases.buy();
      await report(const StorePurchase(.pending));
      expect(await owned(), isFalse);
      expect(status().notice, PlusNotice.pending);
      purchases.clearResult();
      expect(status().notice, PlusNotice.pending);

      await report(unconfirmed(.owned));
      expect(await owned(), isTrue);
      expect(savedWhenConfirmed, [true]);
      expect(status().notice, isNull);
    });

    test('a second tap does not buy twice', () async {
      final sheet = Completer<void>();
      var calls = 0;
      store.onBuy = () {
        calls++;
        return sheet.future;
      };
      final first = purchases.buy();
      expect(status().running, PlusAction.buying);
      await purchases.buy();
      await purchases.restore();
      sheet.complete();
      await first;
      expect(calls, 1);
      expect(store.restores, 0);
    });

    test('a purchase that cannot be saved is not confirmed', () async {
      await breakSaving();
      await report(unconfirmed(.owned));
      expect(await owned(), isFalse);
      expect(savedWhenConfirmed, isEmpty);
      expect(status().notice, PlusNotice.notSaved);

      await app.db.customStatement('DROP TRIGGER fail');
      store.known = [unconfirmed(.owned)];
      await purchases.check();
      expect(await owned(), isTrue);
      expect(savedWhenConfirmed, [true]);
      expect(status().notice, isNull);
    });
  });

  group('checking when the app opens', () {
    test('shows a purchase that is still pending', () async {
      store.known = [const StorePurchase(.pending)];
      await purchases.check();
      expect(await owned(), isFalse);
      expect(status().notice, PlusNotice.pending);
    });

    test('a declined purchase is no longer shown as pending', () async {
      store.known = [const StorePurchase(.pending)];
      await purchases.check();
      store.offline = true;
      await purchases.check();
      expect(status().notice, PlusNotice.pending);

      store
        ..offline = false
        ..known = [];
      await purchases.check();
      expect(status().notice, isNull);
      expect(await owned(), isFalse);
    });

    test(
      'a store that never lists pending purchases keeps the notice',
      () async {
        store.listsPending = false;
        await report(const StorePurchase(.pending));
        await purchases.check();
        expect(status().notice, PlusNotice.pending);
      },
    );

    test('a purchase that becomes pending during a check stays', () async {
      await report(const StorePurchase(.pending));
      final answer = Completer<List<StorePurchase>>();
      store.onPurchases = () => answer.future;
      final check = purchases.check();
      await report(const StorePurchase(.pending));
      answer.complete([]);
      await check;
      expect(status().notice, PlusNotice.pending);
    });

    test('tries again to confirm a purchase', () async {
      var attempts = 0;
      store.known = [
        StorePurchase(
          .owned,
          confirm: () async {
            if (++attempts == 1) throw Exception('offline');
          },
        ),
      ];
      await purchases.check();
      expect(await owned(), isTrue);
      await purchases.check();
      expect(attempts, 2);
    });

    test('an empty or failed answer keeps Plus', () async {
      await own();
      await purchases.check();
      expect(await owned(), isTrue);
      store.offline = true;
      await purchases.check();
      expect(await owned(), isTrue);
      expect(status().notice, isNull);
    });
  });

  group('a refund', () {
    test('removes Plus', () async {
      await own();
      store.known = [const StorePurchase(.refunded)];
      await purchases.check();
      expect(await owned(), isFalse);
    });

    test('reported while the app is open removes Plus', () async {
      await own();
      store.known = [const StorePurchase(.refunded)];
      await report(unconfirmed(.refunded));
      expect(await owned(), isFalse);
      expect(savedWhenConfirmed, [false]);
    });

    test('of an earlier purchase keeps a newer one', () async {
      await own();
      store.known = [
        const StorePurchase(.refunded),
        const StorePurchase(.owned),
      ];
      await report(const StorePurchase(.refunded));
      expect(await owned(), isTrue);
    });

    test('found by a check that began before a new purchase is old', () async {
      final answer = Completer<List<StorePurchase>>();
      store.onPurchases = () => answer.future;
      final check = purchases.check();
      await report(const StorePurchase(.owned));
      answer.complete([const StorePurchase(.refunded)]);
      await check;
      expect(await owned(), isTrue);
    });
  });

  group('restoring', () {
    test('unlocks Plus that is already owned', () async {
      store.known = [unconfirmed(.owned)];
      await purchases.restore();
      expect(await owned(), isTrue);
      expect(savedWhenConfirmed, [true]);
      expect(status().notice, isNull);
      expect(status().running, isNull);
    });

    test('says so if nothing is found', () async {
      await purchases.restore();
      expect(await owned(), isFalse);
      expect(status().notice, PlusNotice.nothingToRestore);
      purchases.clearResult();
      expect(status().notice, isNull);
    });

    test('does not unlock a pending or refunded purchase', () async {
      store.known = [const StorePurchase(.pending)];
      await purchases.restore();
      expect(status().notice, PlusNotice.pending);
      store.known = [const StorePurchase(.refunded)];
      await purchases.restore();
      expect(status().notice, PlusNotice.nothingToRestore);
      expect(await owned(), isFalse);
    });

    test('says so if the store cannot be reached', () async {
      store.offline = true;
      await purchases.restore();
      expect(status().notice, PlusNotice.restoreFailed);
      expect(status().running, isNull);
    });

    test('only happens when asked for', () async {
      await purchases.check();
      await purchases.buy();
      await report(const StorePurchase(.failed));
      expect(store.restores, 0);
    });
  });
}
