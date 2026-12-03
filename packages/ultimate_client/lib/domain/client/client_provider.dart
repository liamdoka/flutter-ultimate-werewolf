import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:ultimate_client/domain/game_provider.dart';
import 'package:ultimate_client/domain/lobby/lobby_provider.dart';
import 'package:ultimate_client/domain/models/client_model.dart';
import 'package:ultimate_client/router/router.dart';
import 'package:ultimate_client/router/router.gr.dart';
import 'package:ultimate_shared/models/actions/action_model.dart';
import 'package:ultimate_shared/models/actions/client_action.dart';
import 'package:ultimate_shared/models/actions/game_action.dart';
import 'package:ultimate_shared/models/actions/server_action.dart';
import 'package:ultimate_shared/models/lobby_model.dart';
import 'package:ultimate_shared/utils/socket.dart';
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

part 'client_provider.g.dart';

/// This device's player id.
///
/// [main] overrides this with the id persisted in shared_preferences so a
/// reload, not just a dropped socket, resumes the same seat. The default is a
/// fresh id for tests and previews.
@Riverpod(keepAlive: true)
String playerIdentity(Ref ref) => const Uuid().v4();

@Riverpod(keepAlive: true)
class Client extends _$Client {
  /// Where the persistent player id lives in shared_preferences.
  static const playerIdKey = 'ultimate.player_id';

  static const _defaultUrl = 'ws://localhost:8080';
  static const _maxRetries = 5;
  static const _retryDelay = Duration(seconds: 2);

  static final _log = Logger('Client');

  int _retryCount = 0;
  late final String _playerId;
  StreamSubscription<ActionModel>? _subscription;

  @override
  ClientModel build() {
    _playerId = ref.watch(playerIdentityProvider);

    return ClientModel(
      socket: _connect(),
      connectionState: ConnectionState.connected,
    );
  }

  /// Opens a socket and declares this device's player id on it, so the server
  /// can reattach an interrupted session instead of starting a new player.
  WebSocketChannel _connect() {
    final socket = WebSocketChannel.connect(Uri.parse(_defaultUrl));

    unawaited(_subscription?.cancel());
    _subscription = socket.stream
        .map<ActionModel>(ActionModel.fromDynamic)
        .listen(
          _handleAction,
          onError: _handleError,
          onDone: _handleDisconnect,
        );

    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      unawaited(socket.sink.close());
    });

    socket.send(.server(.identify(_playerId)));
    return socket;
  }

  void _handleError(Object error) {
    _log.warning('WebSocket error: $error');
    state = state.copyWith(connectionState: ConnectionState.disconnected);
    _attemptReconnect();
  }

  void _handleDisconnect() {
    _log.info('WebSocket disconnected');
    state = state.copyWith(connectionState: ConnectionState.disconnected);
    _attemptReconnect();
  }

  Future<void> _attemptReconnect() async {
    if (_retryCount >= _maxRetries) {
      _log.severe('Max reconnection attempts reached');
      return;
    }

    _retryCount++;
    state = state.copyWith(connectionState: ConnectionState.reconnecting);
    _log.info('Attempting to reconnect ($_retryCount/$_maxRetries)...');

    final delay = _retryDelay * _retryCount;
    await Future<void>.delayed(delay);

    // Reconnect in place rather than rebuilding the provider: the session
    // (nickname, room code, lobby and game state) lives in this state and in
    // the other keepAlive providers, and must survive the drop.
    state = state.copyWith(
      socket: _connect(),
      connectionState: ConnectionState.connected,
    );
  }

  void send(ClientAction action) => _handleClientAction(action);

  void sendServerAction(ServerAction action) {
    state.socket.send(.server(action));
  }

  void sendGameAction(GameAction action) {
    state.socket.send(.game(action));
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void _handleAction(ActionModel action) {
    _retryCount = 0;
    switch (action.type) {
      case ActionType.server:
        final serverAction = ServerAction.fromJson(action.payload);
        _handleServerAction(serverAction);
      case ActionType.game:
        final gameAction = GameAction.fromJson(action.payload);
        _handleGameAction(gameAction);
      case ActionType.client:
        final clientAction = ClientAction.fromJson(action.payload);
        _handleClientAction(clientAction);
    }
  }

  /// Navigates unless that page is already showing, so a state update that
  /// arrives after a reconnect does not stack a second copy of the screen.
  void _goTo(PageRouteInfo<dynamic> route) {
    final router = ref.read(appRouterProvider);
    if (router.current.name == route.routeName) return;
    router.navigate(route);
  }

  /// The host can end a game; everyone goes back to the lobby.
  void _leaveGameIfShowing() {
    final router = ref.read(appRouterProvider);
    if (router.current.name != const GameRoute().routeName) return;
    router.replaceAll([const LobbyRoute()]);
  }

  void _handleServerAction(ServerAction action) {
    _log.fine('Received: $action');

    switch (action) {
      case ServerUpdateLobby(:final lobby):
        ref.read(lobbyProvider.notifier).setLobby(lobby);
        if (lobby.state == LobbyState.running) {
          _goTo(const GameRoute());
        } else {
          _leaveGameIfShowing();
        }

      case ServerJoinLobby(:final nickname, :final roomCode):
        state = state.copyWith(nickname: nickname, roomCode: roomCode);
        _goTo(const LobbyRoute());

      case ServerLeaveLobby():
        ref.read(appRouterProvider).replaceAll([const LoginRoute()]);
        ref.invalidateSelf();

      case ServerError(:final message):
        state = state.copyWith(error: message);

      case ServerIdentify():
      case ServerKickPlayer():
      case ServerCancelGame():
      case ServerPlayAgain():
      case ServerCreateLobby():
      case ServerSyncLobby():
      case ServerUnknown():
      case ServerUpdateNickname():
      case ServerSetReady():
      // Do nothing
    }
  }

  void _handleGameAction(GameAction action) {
    _log.fine('Received: $action');
    final gameNotifier = ref.read(gameProvider.notifier);

    switch (action) {
      case GameSetCard():
      case GameCheckCard():
      case GameCheckRiver():
      case GameSwapWithPlayer():
      case GameSwapWithRiver():
      case GameSwapOtherPlayers():
      case GameAssumeForm():
      case GameStartGame():
        throw UnimplementedError();

      case GameUpdateGame(:final game):
        gameNotifier.setGame(game);

      // `state` is a name that's taken so we're renaming it `gameState`
      case GameUpdateState(state: final gameState):
        gameNotifier.setState(gameState);

      case GameWakeUp():
      case GameSleep():
      case GameVote():
      case GameInitialize():
      case GameEndTurn():
      case GameNone():
      // Do nothing
    }
  }

  void _handleClientAction(ClientAction action) {
    _log.fine('Received: $action');

    switch (action) {
      case ClientChangeNickname(:final nickname):
        state = state.copyWith(nickname: nickname);
      case ClientChangeRoomCode(:final roomCode):
        state = state.copyWith(roomCode: roomCode);
      case ClientJoinRoom(:final nickname, :final roomCode):
        state = state.copyWith(nickname: nickname, roomCode: roomCode);
    }
  }
}
