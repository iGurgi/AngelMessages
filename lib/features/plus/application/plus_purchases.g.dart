// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plus_purchases.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(storeGateway)
final storeGatewayProvider = StoreGatewayProvider._();

final class StoreGatewayProvider
    extends $FunctionalProvider<StoreGateway, StoreGateway, StoreGateway>
    with $Provider<StoreGateway> {
  StoreGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storeGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storeGatewayHash();

  @$internal
  @override
  $ProviderElement<StoreGateway> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StoreGateway create(Ref ref) {
    return storeGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StoreGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StoreGateway>(value),
    );
  }
}

String _$storeGatewayHash() => r'543ec4b7550ecd18d9bddc12f52592c5177b591f';

/// The store's own localized price of Plus.

@ProviderFor(plusPrice)
final plusPriceProvider = PlusPriceProvider._();

/// The store's own localized price of Plus.

final class PlusPriceProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// The store's own localized price of Plus.
  PlusPriceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'plusPriceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$plusPriceHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return plusPrice(ref);
  }
}

String _$plusPriceHash() => r'1af42d4b44e9b813529275f34ea6c64237f91b98';

/// Buys and restores Plus, and stores whether it is owned. Reading this starts
/// listening to the store.
///
/// Only a purchase the store reports as completed unlocks Plus, and only one it
/// reports as refunded removes it. An empty or failed answer changes nothing.

@ProviderFor(PlusPurchases)
final plusPurchasesProvider = PlusPurchasesProvider._();

/// Buys and restores Plus, and stores whether it is owned. Reading this starts
/// listening to the store.
///
/// Only a purchase the store reports as completed unlocks Plus, and only one it
/// reports as refunded removes it. An empty or failed answer changes nothing.
final class PlusPurchasesProvider
    extends $NotifierProvider<PlusPurchases, PlusStatus> {
  /// Buys and restores Plus, and stores whether it is owned. Reading this starts
  /// listening to the store.
  ///
  /// Only a purchase the store reports as completed unlocks Plus, and only one it
  /// reports as refunded removes it. An empty or failed answer changes nothing.
  PlusPurchasesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'plusPurchasesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$plusPurchasesHash();

  @$internal
  @override
  PlusPurchases create() => PlusPurchases();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlusStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlusStatus>(value),
    );
  }
}

String _$plusPurchasesHash() => r'e463f9898ef0ba4aed7419dc7861589302aecefe';

/// Buys and restores Plus, and stores whether it is owned. Reading this starts
/// listening to the store.
///
/// Only a purchase the store reports as completed unlocks Plus, and only one it
/// reports as refunded removes it. An empty or failed answer changes nothing.

abstract class _$PlusPurchases extends $Notifier<PlusStatus> {
  PlusStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PlusStatus, PlusStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PlusStatus, PlusStatus>,
              PlusStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
