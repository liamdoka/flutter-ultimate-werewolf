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
import 'package:ultimate_shared/models/lobby_model.dart';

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

  Future<String> lobbyId() async =>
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
        disconnectGrace: Duration(seconds: 5),
        offlineTurnSkip: Duration(seconds: 5),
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
    final id = await lobbyId();

    await sendServer(bob, ServerAction.joinLobby('bob', id));
    await sendServer(carol, ServerAction.joinLobby('carol', id));

    for (final socket in socketsById.values) {
      await sendServer(socket, const ServerAction.setReady(true));
    }

    await waitForGame(id, (_) => true);
    for (final socket in socketsById.values) {
      await sendGame(socket, const GameAction.initialize());
    }
    await waitForGame(id, (g) => g.state == GameState.playing);
  });

  test('the player who created the lobby is the host', () async {
    final lobby = await handler.lobbyService.getLobbyById(await lobbyId());
    expect(lobby!.admin, _aliceId);
  });

  test('the host can remove a player', () async {
    final id = await lobbyId();

    await sendServer(alice, const ServerAction.kickPlayer(_bobId));

    final lobby = await handler.lobbyService.getLobbyById(id);
    expect(lobby!.players.any((player) => player.id == _bobId), isFalse);
    expect(await handler.playerService.getPlayerById(_bobId), isNull);

    expect(bob.errors, contains('The host removed you from the lobby'));
    expect(
      bob.sent.any(
        (action) =>
            action.type == ActionType.server &&
            action.payload['runtimeType'] == 'leaveLobby',
      ),
      isTrue,
    );
  });

  test('only the host can remove a player', () async {
    await sendServer(bob, const ServerAction.kickPlayer(_carolId));

    final lobby = await handler.lobbyService.getLobbyById(await lobbyId());
    expect(lobby!.players.any((player) => player.id == _carolId), isTrue);
    expect(bob.errors, contains('Only the host can do that'));
  });

  test('the host cannot remove themselves', () async {
    await sendServer(alice, const ServerAction.kickPlayer(_aliceId));

    expect(alice.errors, contains("You can't remove yourself"));
    expect(await handler.playerService.getPlayerById(_aliceId), isNotNull);
  });

  test('only the host can end a game', () async {
    await sendServer(bob, const ServerAction.cancelGame());

    final game = await handler.gameService.getGameById(await lobbyId());
    expect(bob.errors, contains('Only the host can do that'));
    expect(game, isNotNull);
  });

  test(
    'ending a game returns the lobby to waiting and unreadies everyone',
    () async {
      final id = await lobbyId();

      await sendServer(alice, const ServerAction.cancelGame());

      expect(await handler.gameService.getGameById(id), isNull);

      final lobby = await handler.lobbyService.getLobbyById(id);
      expect(lobby!.state, LobbyState.waiting);
      expect(lobby.players.every((player) => !player.isReady), isTrue);

      for (final player in lobby.players) {
        expect(
          (await handler.playerService.getPlayerById(player.id))!.isReady,
          isFalse,
        );
      }
    },
  );

  test('the host can deal another game once the last one ended', () async {
    final id = await lobbyId();
    final first = await waitForGame(id, (g) => g.state == GameState.playing);

    await handler.gameService.updateGame(
      first.copyWith(state: GameState.ended, winner: Winner.team),
    );

    await sendServer(alice, const ServerAction.playAgain());

    final next = await waitForGame(id, (g) => g.state == GameState.dealing);
    expect(next.startCards, hasLength(3));
    expect(next.riverCards, hasLength(3));
    expect(next.votes, isEmpty);
    expect(next.winner, isNull);

    for (final socket in socketsById.values) {
      expect(socket.latestGame!.state, GameState.dealing);
    }
  });

  test('a game that is still running cannot be dealt again', () async {
    await sendServer(alice, const ServerAction.playAgain());

    expect(alice.errors, contains('That game is still running'));
    final game = await handler.gameService.getGameById(await lobbyId());
    expect(game!.state, GameState.playing);
  });

  test('the host role passes on when the host leaves', () async {
    final id = await lobbyId();

    await sendServer(alice, ServerAction.leaveLobby(id));

    final lobby = await handler.lobbyService.getLobbyById(id);
    expect(lobby!.admin, isNot(_aliceId));
    expect(lobby.admin, isNotNull);
    expect(
      lobby.players.any((player) => player.id == lobby.admin),
      isTrue,
      reason: 'the new host must still be in the lobby',
    );
  });
}
