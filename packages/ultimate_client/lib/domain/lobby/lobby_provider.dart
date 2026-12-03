import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:ultimate_client/utils/ref_extensions.dart';
import 'package:ultimate_shared/models/lobby_model.dart';
import 'package:ultimate_shared/utils/id.dart';

part 'lobby_provider.g.dart';

// Session-scoped: `clientProvider` (keepAlive) reads this notifier, so it must
// share the same lifetime.
@Riverpod(keepAlive: true)
class Lobby extends _$Lobby {
  @override
  LobbyModel build() {
    // kick off a websocket request for the current lobby state
    ref.client.sendServerAction(const .syncLobby());
    return LobbyModel(id: Id.nextSixDigit);
  }

  void setLobby(LobbyModel lobby) {
    state = lobby;
  }
}
