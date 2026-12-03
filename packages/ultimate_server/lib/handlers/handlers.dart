import 'dart:async';

import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:ultimate_server/domain/game/game_service.dart' hide gameService;
import 'package:ultimate_server/domain/lobby/lobby_service.dart'
    hide lobbyService;
import 'package:ultimate_server/domain/player/player_service.dart'
    hide playerService;
import 'package:ultimate_server/domain/socket/socket_service.dart'
    hide socketService;
import 'package:ultimate_server/domain/subscriptions/subscription_manager.dart'
    hide subscriptionManager;
import 'package:ultimate_server/utils/game_helpers.dart';
import 'package:ultimate_server/utils/game_timings.dart';
import 'package:ultimate_shared/models/actions/action_model.dart';
import 'package:ultimate_shared/models/actions/client_action.dart';
import 'package:ultimate_shared/models/actions/game_action.dart';
import 'package:ultimate_shared/models/actions/server_action.dart';
import 'package:ultimate_shared/models/game_card.dart';
import 'package:ultimate_shared/models/game_model.dart';
import 'package:ultimate_shared/models/lobby_model.dart';
import 'package:ultimate_shared/models/player_model.dart';
import 'package:ultimate_shared/utils/id.dart';
import 'package:ultimate_shared/utils/socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

part 'game_action_handlers.dart';
part 'handlers.g.dart';
part 'server_action_handlers.dart';
part 'test_handlers.dart';

@riverpod
ServerHandler serverHandler(Ref ref) => ServerHandler(
  gameService: ref.watch(gameServiceProvider),
  lobbyService: ref.watch(lobbyServiceProvider),
  playerService: ref.watch(playerServiceProvider),
  socketService: ref.watch(socketServiceProvider),
  subscriptionManager: ref.watch(subscriptionManagerProvider),
);

class ServerHandler {
  final logger = Logger("ServerHandler");
  final IGameService gameService;
  final ILobbyService lobbyService;
  final IPlayerService playerService;
  final ISocketService socketService;
  final SubscriptionManager subscriptionManager;
  final GameTimings timings;

  final Map<String, Timer> _lobbyStartTimers = {};

  /// Pending discussion/voting deadline, keyed by game id.
  final Map<String, Timer> _phaseTimers = {};

  /// Players that have finished the current turn, keyed by game id.
  final Map<String, Set<String>> _currentTurnCompletions = {};

  /// Players that have seen their dealt card, keyed by game id.
  final Map<String, Set<String>> _dealingCompletions = {};

  /// The stable player id each connected socket identified as.
  final Map<String, String> _socketPlayerIds = {};

  /// Pending permanent removal of a disconnected player, keyed by player id.
  final Map<String, Timer> _playerRemovalTimers = {};

  ServerHandler({
    required this.gameService,
    required this.lobbyService,
    required this.playerService,
    required this.socketService,
    required this.subscriptionManager,
    this.timings = const GameTimings(),
  });

  Future<void> handleAction(
    ActionModel action, {
    required WebSocketChannel socket,
  }) async {
    switch (action.type) {
      case ActionType.server:
        final serverAction = ServerAction.fromJson(action.payload);
        await _handleServerAction(serverAction, socket: socket);
      case ActionType.game:
        final gameAction = GameAction.fromJson(action.payload);
        await _handleGameAction(gameAction, socket: socket);
      case ActionType.client:
        logger.warning(
          "Ignoring client action from socket '${socket.id}': $action",
        );
    }
  }

  void _startPhaseTimer(
    String gameId,
    Duration duration,
    Future<void> Function() onExpire,
  ) {
    _cancelPhaseTimer(gameId);
    _phaseTimers[gameId] = Timer(duration, () {
      _phaseTimers.remove(gameId);
      unawaited(onExpire());
    });
  }

  void _cancelPhaseTimer(String gameId) {
    _phaseTimers.remove(gameId)?.cancel();
  }

  /// The player attached to [socket]'s current connection, if any.
  Future<PlayerModel?> _playerFor(WebSocketChannel socket) {
    return playerService.getPlayerBySocketId(socket.id);
  }

  /// Tells the player that what they asked for could not be done.
  ///
  /// Only used for things a player can act on; protocol violations are logged
  /// and ignored so a misbehaving client cannot make the server chatty.
  void _replyError(WebSocketChannel socket, String message) {
    logger.warning("Rejecting request from '${socket.id}': $message");
    socket.send(.server(.error(message)));
  }
}
