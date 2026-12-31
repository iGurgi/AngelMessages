// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(messagePicker)
final messagePickerProvider = MessagePickerProvider._();

final class MessagePickerProvider
    extends $FunctionalProvider<MessagePicker, MessagePicker, MessagePicker>
    with $Provider<MessagePicker> {
  MessagePickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'messagePickerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$messagePickerHash();

  @$internal
  @override
  $ProviderElement<MessagePicker> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MessagePicker create(Ref ref) {
    return messagePicker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MessagePicker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MessagePicker>(value),
    );
  }
}

String _$messagePickerHash() => r'7af7432e463a940aab58ac3213ff2bb48a4ba16f';

@ProviderFor(messageRepository)
final messageRepositoryProvider = MessageRepositoryProvider._();

final class MessageRepositoryProvider
    extends
        $FunctionalProvider<
          MessageRepository,
          MessageRepository,
          MessageRepository
        >
    with $Provider<MessageRepository> {
  MessageRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'messageRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$messageRepositoryHash();

  @$internal
  @override
  $ProviderElement<MessageRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MessageRepository create(Ref ref) {
    return messageRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MessageRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MessageRepository>(value),
    );
  }
}

String _$messageRepositoryHash() => r'8687158b28763c3606b552de17385ae3a25e1aa7';

/// The API client, or null when the build has no usable address.

@ProviderFor(messageApi)
final messageApiProvider = MessageApiProvider._();

/// The API client, or null when the build has no usable address.

final class MessageApiProvider
    extends $FunctionalProvider<MessageApi?, MessageApi?, MessageApi?>
    with $Provider<MessageApi?> {
  /// The API client, or null when the build has no usable address.
  MessageApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'messageApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$messageApiHash();

  @$internal
  @override
  $ProviderElement<MessageApi?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MessageApi? create(Ref ref) {
    return messageApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MessageApi? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MessageApi?>(value),
    );
  }
}

String _$messageApiHash() => r'a8f345a1af84e25ee8daa72680cdf7f2e08441b1';

@ProviderFor(messageSyncService)
final messageSyncServiceProvider = MessageSyncServiceProvider._();

final class MessageSyncServiceProvider
    extends
        $FunctionalProvider<
          MessageSyncService,
          MessageSyncService,
          MessageSyncService
        >
    with $Provider<MessageSyncService> {
  MessageSyncServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'messageSyncServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$messageSyncServiceHash();

  @$internal
  @override
  $ProviderElement<MessageSyncService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MessageSyncService create(Ref ref) {
    return messageSyncService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MessageSyncService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MessageSyncService>(value),
    );
  }
}

String _$messageSyncServiceHash() =>
    r'b18c10f27010ad709ac923804fee931d09567774';

@ProviderFor(messageSharer)
final messageSharerProvider = MessageSharerProvider._();

final class MessageSharerProvider
    extends $FunctionalProvider<MessageSharer, MessageSharer, MessageSharer>
    with $Provider<MessageSharer> {
  MessageSharerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'messageSharerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$messageSharerHash();

  @$internal
  @override
  $ProviderElement<MessageSharer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MessageSharer create(Ref ref) {
    return messageSharer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MessageSharer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MessageSharer>(value),
    );
  }
}

String _$messageSharerHash() => r'8509e169b988fdddae43251d83797105df03a00f';

/// The message on the Today screen.

@ProviderFor(currentMessage)
final currentMessageProvider = CurrentMessageProvider._();

/// The message on the Today screen.

final class CurrentMessageProvider
    extends
        $FunctionalProvider<AsyncValue<Message?>, Message?, FutureOr<Message?>>
    with $FutureModifier<Message?>, $FutureProvider<Message?> {
  /// The message on the Today screen.
  CurrentMessageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentMessageProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentMessageHash();

  @$internal
  @override
  $FutureProviderElement<Message?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Message?> create(Ref ref) {
    return currentMessage(ref);
  }
}

String _$currentMessageHash() => r'551ec8693bceaa84e8d77238cfd9f92a4c218864';

/// Opens a message, which marks it as shown. That can make it the current one,
/// so Today and the widgets are updated too.

@ProviderFor(openedMessage)
final openedMessageProvider = OpenedMessageFamily._();

/// Opens a message, which marks it as shown. That can make it the current one,
/// so Today and the widgets are updated too.

final class OpenedMessageProvider
    extends
        $FunctionalProvider<AsyncValue<Message?>, Message?, FutureOr<Message?>>
    with $FutureModifier<Message?>, $FutureProvider<Message?> {
  /// Opens a message, which marks it as shown. That can make it the current one,
  /// so Today and the widgets are updated too.
  OpenedMessageProvider._({
    required OpenedMessageFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'openedMessageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$openedMessageHash();

  @override
  String toString() {
    return r'openedMessageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Message?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Message?> create(Ref ref) {
    final argument = this.argument as String;
    return openedMessage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is OpenedMessageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$openedMessageHash() => r'208a5d0fa63776799fdfc848be6eb44e92f61d7d';

/// Opens a message, which marks it as shown. That can make it the current one,
/// so Today and the widgets are updated too.

final class OpenedMessageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Message?>, String> {
  OpenedMessageFamily._()
    : super(
        retry: null,
        name: r'openedMessageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Opens a message, which marks it as shown. That can make it the current one,
  /// so Today and the widgets are updated too.

  OpenedMessageProvider call(String id) =>
      OpenedMessageProvider._(argument: id, from: this);

  @override
  String toString() => r'openedMessageProvider';
}

/// Reads a favorite to show it in full, without marking it as shown.

@ProviderFor(favoriteMessage)
final favoriteMessageProvider = FavoriteMessageFamily._();

/// Reads a favorite to show it in full, without marking it as shown.

final class FavoriteMessageProvider
    extends
        $FunctionalProvider<AsyncValue<Message?>, Message?, FutureOr<Message?>>
    with $FutureModifier<Message?>, $FutureProvider<Message?> {
  /// Reads a favorite to show it in full, without marking it as shown.
  FavoriteMessageProvider._({
    required FavoriteMessageFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'favoriteMessageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$favoriteMessageHash();

  @override
  String toString() {
    return r'favoriteMessageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Message?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Message?> create(Ref ref) {
    final argument = this.argument as String;
    return favoriteMessage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FavoriteMessageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$favoriteMessageHash() => r'18b4de0addb8b5d147ec538391e4462de5a39832';

/// Reads a favorite to show it in full, without marking it as shown.

final class FavoriteMessageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Message?>, String> {
  FavoriteMessageFamily._()
    : super(
        retry: null,
        name: r'favoriteMessageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reads a favorite to show it in full, without marking it as shown.

  FavoriteMessageProvider call(String id) =>
      FavoriteMessageProvider._(argument: id, from: this);

  @override
  String toString() => r'favoriteMessageProvider';
}
