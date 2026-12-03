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

import 'support/fake_web_socket.dart';

void main() {
  late ServerHandler handler;
  late FakeWebSocketChannel socket;

  setUp(() async {
    handler = ServerHandler(
      gameService: MockGameService(),
      lobbyService: MockLobbyService(),
      playerService: MockPlayerService(),
      socketService: MockSocketService(),
      subscriptionManager: SubscriptionManager(),
      timings: const GameTimings(),
    );

    socket = FakeWebSocketChannel();
    await handler.socketService.addSocket(socket);
  });

  Future<void> send(ServerAction action) =>
      handler.handleAction(ActionModel.server(action), socket: socket);

  test('an invalid nickname is reported to the player', () async {
    await send(const ServerAction.createLobby(''));

    expect(socket.errors, isNotEmpty);
    expect(socket.errors.single, contains('Nickname'));
  });

  test('a nickname with spaces is reported to the player', () async {
    await send(const ServerAction.createLobby('not allowed'));

    expect(socket.errors.single, contains('Nickname'));
    expect(await handler.lobbyService.getAllLobbies(), isEmpty);
  });

  test('joining a lobby that does not exist is reported', () async {
    await send(const ServerAction.joinLobby('alice', '000000'));

    expect(socket.errors.single, contains('No game with code 000000'));
  });

  test('a malformed room code is reported', () async {
    await send(const ServerAction.joinLobby('alice', '12'));

    expect(socket.errors.single, contains('six digits'));
  });

  test('a duplicate nickname is reported', () async {
    final creator = FakeWebSocketChannel();
    await handler.socketService.addSocket(creator);
    await handler.handleAction(
      ActionModel.server(const ServerAction.createLobby('alice')),
      socket: creator,
    );

    final lobby = (await handler.lobbyService.getAllLobbies()).single;
    await send(ServerAction.joinLobby('alice', lobby.id));

    expect(socket.errors.single, contains('already taken'));
  });

  test('renaming to a taken nickname is reported', () async {
    await send(const ServerAction.createLobby('alice'));
    final lobby = (await handler.lobbyService.getAllLobbies()).single;

    final other = FakeWebSocketChannel();
    await handler.socketService.addSocket(other);
    await handler.handleAction(
      ActionModel.server(ServerAction.joinLobby('bob', lobby.id)),
      socket: other,
    );

    await send(const ServerAction.updateNickname('bob'));

    expect(socket.errors.single, contains('already taken'));
  });

  test('a request with no game behind it is reported', () async {
    // A lobby exists, but no game has been created for it yet.
    await send(const ServerAction.createLobby('alice'));

    await handler.handleAction(
      ActionModel.game(const GameAction.initialize()),
      socket: socket,
    );

    expect(socket.errors, contains('That game no longer exists'));
  });
}
