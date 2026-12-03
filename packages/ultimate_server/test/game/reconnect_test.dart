import 'package:test/test.dart';
import 'package:ultimate_server/domain/game/mock_game_service.dart';
import 'package:ultimate_server/domain/lobby/mock_lobby_service.dart';
import 'package:ultimate_server/domain/player/mock_player_service.dart';
import 'package:ultimate_server/domain/socket/mock_socket_service.dart';
import 'package:ultimate_server/domain/subscriptions/subscription_manager.dart';
import 'package:ultimate_server/handlers/handlers.dart';
import 'package:ultimate_server/utils/game_timings.dart';
import 'package:ultimate_shared/models/actions/action_model.dart';
import 'package:ultimate_shared/models/actions/game_action.dart';
import 'package:ultimate_shared/models/actions/server_action.dart';
import 'package:ultimate_shared/models/game_model.dart';

import '../support/fake_web_socket.dart';

const _aliceId = 'alice-0000';
const _bobId = 'bob-0000';
const _carolId = 'carol-0000';

void main() {
  late ServerHandler handler;
  late FakeWebSocketChannel alice;
  late FakeWebSocketChannel bob;
  late FakeWebSocketChannel carol;
  late Map<String, FakeWebSocketChannel> socketsById;

  Future<void> send(FakeWebSocketChannel socket, ActionModel action) {
    return handler.handleAction(action, socket: socket);
  }

  Future<void> sendServer(FakeWebSocketChannel socket, ServerAction action) =>
      send(socket, ActionModel.server(action));

  Future<void> sendGame(FakeWebSocketChannel socket, GameAction action) =>
      send(socket, ActionModel.game(action));

  Future<GameModel> waitForGame(
    String gameId,
    bool Function(GameModel game) predicate, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      final game = await handler.gameService.getGameById(gameId);
      if (game != null && predicate(game)) return game;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    fail('Timed out waiting for the game to reach the expected state');
  }

  Future<String> gameId() async =>
      (await handler.lobbyService.getAllLobbies()).single.id;

  setUp(() async {
    handler = ServerHandler(
      gameService: MockGameService(),
      lobbyService: MockLobbyService(),
      playerService: MockPlayerService(),
      socketService: MockSocketService(),
      subscriptionManager: SubscriptionManager(),
      timings: const GameTimings(
        lobbyCountdown: Duration(milliseconds: 10),
        discussion: Duration(seconds: 5),
        voting: Duration(seconds: 5),
        disconnectGrace: Duration(milliseconds: 100),
        offlineTurnSkip: Duration(milliseconds: 50),
      ),
    );

    alice = FakeWebSocketChannel();
    bob = FakeWebSocketChannel();
    carol = FakeWebSocketChannel();
    socketsById = {_aliceId: alice, _bobId: bob, _carolId: carol};

    for (final entry in socketsById.entries) {
      await handler.socketService.addSocket(entry.value);
      await sendServer(entry.value, ServerAction.identify(entry.key));
    }

    await sendServer(alice, const ServerAction.createLobby('alice'));
    final lobby = (await handler.lobbyService.getAllLobbies()).single;

    await sendServer(bob, ServerAction.joinLobby('bob', lobby.id));
    await sendServer(carol, ServerAction.joinLobby('carol', lobby.id));

    for (final socket in socketsById.values) {
      await sendServer(socket, const ServerAction.setReady(true));
    }

    await waitForGame(lobby.id, (_) => true);
    for (final socket in socketsById.values) {
      await sendGame(socket, const GameAction.initialize());
    }
  });

  test('a reconnecting player gets their seat and game back', () async {
    final id = await gameId();
    final game = await waitForGame(id, (g) => g.state == GameState.playing);
    final card = game.startCards[_aliceId];

    await handler.handleDisconnect(alice);

    final offline = await handler.playerService.getPlayerById(_aliceId);
    expect(offline, isNotNull);
    expect(offline!.isOnline, isFalse);

    final aliceAgain = FakeWebSocketChannel();
    await handler.socketService.addSocket(aliceAgain);
    await sendServer(aliceAgain, const ServerAction.identify(_aliceId));

    final restored = await handler.playerService.getPlayerById(_aliceId);
    expect(restored!.socketId, aliceAgain.id);
    expect(restored.isOnline, isTrue);

    final view = aliceAgain.latestGame;
    expect(view, isNotNull);
    expect(view!.playerCards[_aliceId], card);
    expect(view.state, GameState.playing);

    final sameId = (await handler.playerService.getAllPlayers()).where(
      (player) => player.id == _aliceId,
    );
    expect(
      sameId,
      hasLength(1),
      reason: 'reconnect must not duplicate players',
    );
  });

  test('the seat survives the grace period once the player is back', () async {
    await waitForGame(await gameId(), (g) => g.state == GameState.playing);

    await handler.handleDisconnect(alice);

    final aliceAgain = FakeWebSocketChannel();
    await handler.socketService.addSocket(aliceAgain);
    await sendServer(aliceAgain, const ServerAction.identify(_aliceId));

    await Future<void>.delayed(const Duration(milliseconds: 150));

    expect(await handler.playerService.getPlayerById(_aliceId), isNotNull);
    final lobby = await handler.lobbyService.getLobbyById(await gameId());
    expect(lobby!.players.any((player) => player.id == _aliceId), isTrue);
  });

  test(
    'a player who never returns is removed after the grace period',
    () async {
      final id = await gameId();
      await waitForGame(id, (g) => g.state == GameState.playing);

      await handler.handleDisconnect(alice);
      await Future<void>.delayed(const Duration(milliseconds: 150));

      expect(await handler.playerService.getPlayerById(_aliceId), isNull);
      final lobby = await handler.lobbyService.getLobbyById(id);
      expect(lobby!.players.any((player) => player.id == _aliceId), isFalse);
    },
  );

  test('a turn nobody is connected for is skipped', () async {
    final id = await gameId();
    var game = await waitForGame(id, (g) => g.state == GameState.playing);
    expect(game.currentTurnIndex, 0);

    for (final playerId in game.turns.first) {
      final socket = socketsById[playerId]!;
      await handler.handleDisconnect(socket);
    }

    game = await waitForGame(id, (g) => g.currentTurnIndex > 0);
    expect(game.currentTurnIndex, greaterThan(0));
  });

  test('reconnecting before the skip fires keeps the turn', () async {
    final id = await gameId();
    final game = await waitForGame(id, (g) => g.state == GameState.playing);

    final turnPlayerIds = game.turns.first;
    for (final playerId in turnPlayerIds) {
      await handler.handleDisconnect(socketsById[playerId]!);
    }

    // Come back before the offline turn skip (50ms) expires.
    for (final playerId in turnPlayerIds) {
      final socket = FakeWebSocketChannel();
      await handler.socketService.addSocket(socket);
      await sendServer(socket, ServerAction.identify(playerId));
    }

    await Future<void>.delayed(const Duration(milliseconds: 120));

    final after = await handler.gameService.getGameById(id);
    expect(after!.currentTurnIndex, 0);
    expect(after.state, GameState.playing);
  });
}
