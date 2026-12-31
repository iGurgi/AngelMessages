// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_refresher.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps messages, notifications, widgets and the screens up to date while the
/// app is open.

@ProviderFor(AppRefresher)
final appRefresherProvider = AppRefresherProvider._();

/// Keeps messages, notifications, widgets and the screens up to date while the
/// app is open.
final class AppRefresherProvider extends $NotifierProvider<AppRefresher, void> {
  /// Keeps messages, notifications, widgets and the screens up to date while the
  /// app is open.
  AppRefresherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRefresherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRefresherHash();

  @$internal
  @override
  AppRefresher create() => AppRefresher();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$appRefresherHash() => r'b3f50354aa34544c8204596b8ae357eedcd3bacd';

/// Keeps messages, notifications, widgets and the screens up to date while the
/// app is open.

abstract class _$AppRefresher extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
