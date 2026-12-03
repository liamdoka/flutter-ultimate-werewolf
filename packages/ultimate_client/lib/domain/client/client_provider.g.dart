// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// This device's player id.
///
/// Stable for the app session so a dropped connection can be resumed. It is
/// not persisted yet: reloading the app starts a new identity. Persisting it
/// (shared_preferences) is the follow-up once reconnect is proven in play.

@ProviderFor(playerIdentity)
final playerIdentityProvider = PlayerIdentityProvider._();

/// This device's player id.
///
/// Stable for the app session so a dropped connection can be resumed. It is
/// not persisted yet: reloading the app starts a new identity. Persisting it
/// (shared_preferences) is the follow-up once reconnect is proven in play.

final class PlayerIdentityProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// This device's player id.
  ///
  /// Stable for the app session so a dropped connection can be resumed. It is
  /// not persisted yet: reloading the app starts a new identity. Persisting it
  /// (shared_preferences) is the follow-up once reconnect is proven in play.
  PlayerIdentityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerIdentityProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerIdentityHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return playerIdentity(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$playerIdentityHash() => r'04d72a59ab221391026370d7364384078893c279';

@ProviderFor(Client)
final clientProvider = ClientProvider._();

final class ClientProvider extends $NotifierProvider<Client, ClientModel> {
  ClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clientHash();

  @$internal
  @override
  Client create() => Client();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClientModel value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClientModel>(value),
    );
  }
}

String _$clientHash() => r'7faf27ce340e5bf07fed9b3123609066f4dab85b';

abstract class _$Client extends $Notifier<ClientModel> {
  ClientModel build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ClientModel, ClientModel>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ClientModel, ClientModel>,
              ClientModel,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
