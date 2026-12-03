// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(Game)
final gameProvider = GameProvider._();

final class GameProvider extends $NotifierProvider<Game, PlayerGameModel> {
  GameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gameProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gameHash();

  @$internal
  @override
  Game create() => Game();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlayerGameModel value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlayerGameModel>(value),
    );
  }
}

String _$gameHash() => r'c6acbc4b62881204b15d58270c6b9f211be15aea';

abstract class _$Game extends $Notifier<PlayerGameModel> {
  PlayerGameModel build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PlayerGameModel, PlayerGameModel>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PlayerGameModel, PlayerGameModel>,
              PlayerGameModel,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
