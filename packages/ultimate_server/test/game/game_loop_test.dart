import 'dart:async';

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
import 'package:ultimate_shared/models/game_card.dart';
import 'package:ultimate_shared/models/game_model.dart';
import 'package:ultimate_shared/models/lobby_model.dart';

import '../support/fake_web_socket.dart';

void main() {
  late ServerHandler handler;
  late FakeWebSocketChannel alice;
  late FakeWebSocketChannel bob;
  late FakeWebSocketChannel carol;
  late List<FakeWebSocketChannel> sockets;

  setUp(() async {
    handler = ServerHandler(
      gameService: MockGameService(),
      lobbyService: MockLobbyService(),
      playerService: MockPlayerService(),
      socketService: MockSocketService(),
      subscriptionManager: SubscriptionManager(),
      timings: const GameTimings(
        lobbyCountdown: Duration(milliseconds: 10),
        discussion: Duration(milliseconds: 60),
        voting: Duration(seconds: 5),
      ),
    );

    alice = FakeWebSocketChannel();
    bob = FakeWebSocketChannel();
    carol = FakeWebSocketChannel();
    sockets = [alice, bob, carol];

    for (final socket in sockets) {
      await handler.socketService.addSocket(socket);
    }
  });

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

  /// Creates a lobby with three players, starts it and deals the cards.
  Future<GameModel> startGame() async {
    await sendServer(alice, const ServerAction.createLobby('alice'));
    final lobby = (await handler.lobbyService.getAllLobbies()).single;

    await sendServer(bob, ServerAction.joinLobby('bob', lobby.id));
    await sendServer(carol, ServerAction.joinLobby('carol', lobby.id));

    for (final socket in sockets) {
      await sendServer(socket, const ServerAction.setReady(true));
    }

    final game = await waitForGame(lobby.id, (_) => true);

    for (final socket in sockets) {
      await sendGame(socket, const GameAction.initialize());
    }

    return waitForGame(game.id, (g) => g.state == GameState.playing);
  }

  test('a full game reaches a winner', () async {
    var game = await startGame();

    expect(game.startCards, hasLength(3));
    expect(game.riverCards, hasLength(3));

    // Players only see their own card while the game is running.
    final aliceView = alice.latestGame!;
    expect(aliceView.state, GameState.playing);
    final ownCard = game.startCards[alice.id]!;
    expect(aliceView.playerCards[alice.id], ownCard);
    for (final other in [bob.id, carol.id]) {
      expect(aliceView.playerCards[other], GameCard.unknown);
    }
    expect(aliceView.riverCards, everyElement(GameCard.unknown));

    // Every player ends their turn when it is their turn; nobody else can.
    for (final turn in game.turns) {
      for (final playerId in turn) {
        final socket = sockets.firstWhere((socket) => socket.id == playerId);
        await sendGame(socket, const GameAction.endTurn());
      }
    }

    game = await waitForGame(game.id, (g) => g.state == GameState.discussing);
    final discussingView = alice.latestGame!;
    expect(discussingView.state, GameState.discussing);
    expect(game.discussionEndsAt, isNotNull);
    expect(game.discussionEndsAt!.isAfter(DateTime.now()), isTrue);

    // The discussion timer hands over to voting on its own.
    game = await waitForGame(game.id, (g) => g.state == GameState.voting);
    expect(alice.latestGame!.state, GameState.voting);

    // The two players who are not the Blu Spy vote for the Blu Spy.
    final spyId = game.startCards.entries
        .firstWhere((entry) => entry.value == GameCard.bluSpy)
        .key;
    final others = sockets.where((socket) => socket.id != spyId).toList();

    for (final socket in others) {
      await sendGame(socket, GameAction.vote(spyId));
    }
    await sendGame(
      sockets.firstWhere((s) => s.id == spyId),
      GameAction.vote(others.first.id),
    );

    game = await waitForGame(game.id, (g) => g.state == GameState.ended);

    expect(game.winner, Winner.team);

    // Every player receives the same final message: the result plus all cards.
    for (final socket in sockets) {
      final view = socket.latestGame!;
      expect(view.state, GameState.ended);
      expect(view.winner, Winner.team);
      expect(view.playerCards.values, isNot(contains(GameCard.unknown)));
      expect(view.riverCards, isNot(contains(GameCard.unknown)));
    }
  });

  test('votes are rejected outside the voting phase', () async {
    final game = await startGame();

    await sendGame(alice, GameAction.vote(bob.id));

    final unchanged = await handler.gameService.getGameById(game.id);
    expect(unchanged!.votes, isEmpty);
  });

  test('a player cannot vote for themselves', () async {
    var game = await startGame();

    for (final turn in game.turns) {
      for (final playerId in turn) {
        final socket = sockets.firstWhere((socket) => socket.id == playerId);
        await sendGame(socket, const GameAction.endTurn());
      }
    }

    game = await waitForGame(game.id, (g) => g.state == GameState.voting);

    await sendGame(alice, GameAction.vote(alice.id));

    final unchanged = await handler.gameService.getGameById(game.id);
    expect(unchanged!.votes, isEmpty);
  });

  test('card actions are rejected when it is not the player\'s turn', () async {
    final game = await startGame();
    final firstTurn = game.turns.first;
    final waiting = sockets.firstWhere(
      (socket) => !firstTurn.contains(socket.id),
    );

    await sendGame(waiting, GameAction.swapWithRiver(0));

    final unchanged = await handler.gameService.getGameById(game.id);
    expect(unchanged!.startCards, game.startCards);
  });

  test('a card action cannot target the acting player', () async {
    final game = await startGame();
    final firstTurn = game.turns.first;
    final actor = sockets.firstWhere((socket) => firstTurn.contains(socket.id));

    await sendGame(actor, GameAction.swapWithPlayer(actor.id));

    final unchanged = await handler.gameService.getGameById(game.id);
    expect(unchanged!.startCards, game.startCards);
  });

  test('a lobby that cannot start is not left running', () async {
    await sendServer(alice, const ServerAction.createLobby('alice'));

    final lobby = (await handler.lobbyService.getAllLobbies()).single;
    await sendServer(alice, const ServerAction.setReady(true));

    await Future<void>.delayed(const Duration(milliseconds: 50));

    final after = await handler.lobbyService.getLobbyById(lobby.id);
    expect(after!.state, LobbyState.waiting);
    expect(await handler.gameService.getGameById(lobby.id), isNull);
  });
}
