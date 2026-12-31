// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'widget_updater.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(widgetGateway)
final widgetGatewayProvider = WidgetGatewayProvider._();

final class WidgetGatewayProvider
    extends $FunctionalProvider<WidgetGateway, WidgetGateway, WidgetGateway>
    with $Provider<WidgetGateway> {
  WidgetGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'widgetGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$widgetGatewayHash();

  @$internal
  @override
  $ProviderElement<WidgetGateway> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WidgetGateway create(Ref ref) {
    return widgetGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WidgetGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WidgetGateway>(value),
    );
  }
}

String _$widgetGatewayHash() => r'd4f6511452bba580cf94f0173738eced430068b8';

@ProviderFor(widgetUpdater)
final widgetUpdaterProvider = WidgetUpdaterProvider._();

final class WidgetUpdaterProvider
    extends $FunctionalProvider<WidgetUpdater, WidgetUpdater, WidgetUpdater>
    with $Provider<WidgetUpdater> {
  WidgetUpdaterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'widgetUpdaterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$widgetUpdaterHash();

  @$internal
  @override
  $ProviderElement<WidgetUpdater> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WidgetUpdater create(Ref ref) {
    return widgetUpdater(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WidgetUpdater value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WidgetUpdater>(value),
    );
  }
}

String _$widgetUpdaterHash() => r'19051b92cfea0509ad2b92a991f6307158910620';
