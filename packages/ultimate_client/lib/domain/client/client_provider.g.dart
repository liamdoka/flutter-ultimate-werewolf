// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// This device's player id.
///
/// [main] overrides this with the id persisted in shared_preferences so a
/// reload, not just a dropped socket, resumes the same seat. The default is a
/// fresh id for tests and previews.

@ProviderFor(playerIdentity)
final playerIdentityProvider = PlayerIdentityProvider._();

/// This device's player id.
///
/// [main] overrides this with the id persisted in shared_preferences so a
/// reload, not just a dropped socket, resumes the same seat. The default is a
/// fresh id for tests and previews.

final class PlayerIdentityProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// This device's player id.
  ///
  /// [main] overrides this with the id persisted in shared_preferences so a
  /// reload, not just a dropped socket, resumes the same seat. The default is a
  /// fresh id for tests and previews.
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

String _$clientHash() => r'90fa33d2da9fe483fccd4e8cbf4b1afab7e0660d';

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
