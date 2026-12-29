// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_location.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(locationResolver)
final locationResolverProvider = LocationResolverProvider._();

final class LocationResolverProvider
    extends
        $FunctionalProvider<
          LocationResolver,
          LocationResolver,
          LocationResolver
        >
    with $Provider<LocationResolver> {
  LocationResolverProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationResolverProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationResolverHash();

  @$internal
  @override
  $ProviderElement<LocationResolver> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocationResolver create(Ref ref) {
    return locationResolver(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocationResolver value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocationResolver>(value),
    );
  }
}

String _$locationResolverHash() => r'31d2c15876cd0d63fd3ea258009cff7bade6d569';
