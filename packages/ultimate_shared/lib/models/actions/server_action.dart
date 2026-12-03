import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ultimate_shared/models/lobby_model.dart';

part 'server_action.freezed.dart';
part 'server_action.g.dart';

@freezed
sealed class ServerAction with _$ServerAction {
  const factory ServerAction.createLobby(String nickname) = ServerCreateLobby;

  const factory ServerAction.joinLobby(String nickname, String roomCode) =
      ServerJoinLobby;

  const factory ServerAction.updateNickname(String nickname) =
      ServerUpdateNickname;

  const factory ServerAction.setReady(bool isReady) = ServerSetReady;

  const factory ServerAction.leaveLobby(String roomCode) = ServerLeaveLobby;

  const factory ServerAction.updateLobby(LobbyModel lobby) = ServerUpdateLobby;

  const factory ServerAction.syncLobby() = ServerSyncLobby;

  /// Binds this connection to a stable player id. Sent first thing after
  /// connecting, and again after a reconnect.
  const factory ServerAction.identify(String playerId) = ServerIdentify;

  /// Host only: remove a player from the lobby before the game starts.
  const factory ServerAction.kickPlayer(String playerId) = ServerKickPlayer;

  /// Host only: abandon the current game and go back to the lobby.
  const factory ServerAction.cancelGame() = ServerCancelGame;

  /// Host only: deal a new game to the same lobby.
  const factory ServerAction.playAgain() = ServerPlayAgain;

  /// Something the player did could not be done. The client shows this to the
  /// player; it is never a raw internal error.
  const factory ServerAction.error(String message) = ServerError;

  const factory ServerAction.unknown() = ServerUnknown;

  factory ServerAction.fromJson(Map<String, dynamic> json) =>
      _$ServerActionFromJson(json);
}
