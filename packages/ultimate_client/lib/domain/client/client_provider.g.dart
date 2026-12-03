// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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

String _$clientHash() => r'304d17ae5c5ed48d06c062e3d84ba1a8c9d41f0c';

abstract class _$Client extends $Notifier<ClientModel> {
  ClientModel build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<ClientModel, ClientModel>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ClientModel, ClientModel>,
              ClientModel,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
