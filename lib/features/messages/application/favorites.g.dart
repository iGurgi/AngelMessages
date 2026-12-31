// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The user's favorites, newest first. Every heart and the Favorites screen
/// read this list, so they always agree.
///
/// Changes appear here at once and are then stored. If that fails, the change
/// is taken back and the method throws.

@ProviderFor(Favorites)
final favoritesProvider = FavoritesProvider._();

/// The user's favorites, newest first. Every heart and the Favorites screen
/// read this list, so they always agree.
///
/// Changes appear here at once and are then stored. If that fails, the change
/// is taken back and the method throws.
final class FavoritesProvider
    extends $StreamNotifierProvider<Favorites, List<Favorite>> {
  /// The user's favorites, newest first. Every heart and the Favorites screen
  /// read this list, so they always agree.
  ///
  /// Changes appear here at once and are then stored. If that fails, the change
  /// is taken back and the method throws.
  FavoritesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoritesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoritesHash();

  @$internal
  @override
  Favorites create() => Favorites();
}

String _$favoritesHash() => r'6ed57f04854966162392fb13ef12e30adb434e34';

/// The user's favorites, newest first. Every heart and the Favorites screen
/// read this list, so they always agree.
///
/// Changes appear here at once and are then stored. If that fails, the change
/// is taken back and the method throws.

abstract class _$Favorites extends $StreamNotifier<List<Favorite>> {
  Stream<List<Favorite>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Favorite>>, List<Favorite>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Favorite>>, List<Favorite>>,
              AsyncValue<List<Favorite>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
