// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(settingsRepository)
final settingsRepositoryProvider = SettingsRepositoryProvider._();

final class SettingsRepositoryProvider
    extends
        $FunctionalProvider<
          SettingsRepository,
          SettingsRepository,
          SettingsRepository
        >
    with $Provider<SettingsRepository> {
  SettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SettingsRepository create(Ref ref) {
    return settingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsRepository>(value),
    );
  }
}

String _$settingsRepositoryHash() =>
    r'2de17899c89cd144d3e134172002d79d8b2f2dfd';

@ProviderFor(notificationGateway)
final notificationGatewayProvider = NotificationGatewayProvider._();

final class NotificationGatewayProvider
    extends
        $FunctionalProvider<
          NotificationGateway,
          NotificationGateway,
          NotificationGateway
        >
    with $Provider<NotificationGateway> {
  NotificationGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationGatewayHash();

  @$internal
  @override
  $ProviderElement<NotificationGateway> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NotificationGateway create(Ref ref) {
    return notificationGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationGateway>(value),
    );
  }
}

String _$notificationGatewayHash() =>
    r'718fab634b3febce6e723b540e1e168c263cea20';

@ProviderFor(notificationPlanner)
final notificationPlannerProvider = NotificationPlannerProvider._();

final class NotificationPlannerProvider
    extends
        $FunctionalProvider<
          NotificationPlanner,
          NotificationPlanner,
          NotificationPlanner
        >
    with $Provider<NotificationPlanner> {
  NotificationPlannerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPlannerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPlannerHash();

  @$internal
  @override
  $ProviderElement<NotificationPlanner> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NotificationPlanner create(Ref ref) {
    return notificationPlanner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationPlanner value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationPlanner>(value),
    );
  }
}

String _$notificationPlannerHash() =>
    r'207e379fade4a6cdbf490bbd37a554667abae361';

@ProviderFor(settings)
final settingsProvider = SettingsProvider._();

final class SettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<UserSettings>,
          UserSettings,
          FutureOr<UserSettings>
        >
    with $FutureModifier<UserSettings>, $FutureProvider<UserSettings> {
  SettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsHash();

  @$internal
  @override
  $FutureProviderElement<UserSettings> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<UserSettings> create(Ref ref) {
    return settings(ref);
  }
}

String _$settingsHash() => r'bb4c3f3fdc3d2672b579fc7fb9444bc345ef600a';

@ProviderFor(notificationStatus)
final notificationStatusProvider = NotificationStatusProvider._();

final class NotificationStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<NotificationStatus>,
          NotificationStatus,
          FutureOr<NotificationStatus>
        >
    with
        $FutureModifier<NotificationStatus>,
        $FutureProvider<NotificationStatus> {
  NotificationStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationStatusHash();

  @$internal
  @override
  $FutureProviderElement<NotificationStatus> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NotificationStatus> create(Ref ref) {
    return notificationStatus(ref);
  }
}

String _$notificationStatusHash() =>
    r'd2f1f24250ad2ea765f1cd34451db403bd9a12d0';
