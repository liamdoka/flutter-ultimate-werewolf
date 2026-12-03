// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lobby_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(Lobby)
final lobbyProvider = LobbyProvider._();

final class LobbyProvider extends $NotifierProvider<Lobby, LobbyModel> {
  LobbyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lobbyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lobbyHash();

  @$internal
  @override
  Lobby create() => Lobby();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LobbyModel value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LobbyModel>(value),
    );
  }
}

String _$lobbyHash() => r'e05faa00cc9990e07b91f6a2b90fb287401b2eb2';

abstract class _$Lobby extends $Notifier<LobbyModel> {
  LobbyModel build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LobbyModel, LobbyModel>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LobbyModel, LobbyModel>,
              LobbyModel,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
