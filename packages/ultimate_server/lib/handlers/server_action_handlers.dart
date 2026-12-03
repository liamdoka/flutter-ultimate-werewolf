part of 'handlers.dart';

extension ServerActionHandlers on ServerHandler {
  Future<void> _handleServerAction(
    ServerAction action, {
    required WebSocketChannel socket,
  }) async {
    logger.log(Level.INFO, "Handling $action");

    switch (action) {
      case ServerCreateLobby(:final nickname):
        final validatedNickname = _validateNickname(nickname);
        if (validatedNickname == null) {
          _replyError(socket, _nicknameError);
          return;
        }
        final lobby = await lobbyService.createLobby();
        await _addPlayerToLobby(
          socket: socket,
          lobby: lobby,
          nickname: validatedNickname,
        );

      case ServerJoinLobby(:final nickname, :final roomCode):
        final validatedNickname = _validateNickname(nickname);
        if (validatedNickname == null) {
          _replyError(socket, _nicknameError);
          return;
        }
        final validatedRoomCode = _validateRoomCode(roomCode);
        if (validatedRoomCode == null) {
          _replyError(socket, 'Room codes are six digits');
          return;
        }
        final lobby = await lobbyService.getLobbyById(validatedRoomCode);
        if (lobby == null) {
          _replyError(socket, "No game with code $validatedRoomCode");
          return;
        }
        if (lobby.state != LobbyState.waiting &&
            lobby.state != LobbyState.starting) {
          _replyError(socket, 'That game has already started');
          return;
        }
        await _addPlayerToLobby(
          socket: socket,
          lobby: lobby,
          nickname: validatedNickname,
        );

      case ServerUpdateLobby(:final lobby):
        await lobbyService.updateLobby(lobby);

      case ServerSyncLobby():
        final player = await playerService.getPlayerById(socket.id);
        if (player == null) {
          logger.severe("Player with ID '${socket.id}' not found");
          return;
        }

        final lobby = await lobbyService.getLobbyById(player.roomCode);
        if (lobby == null) {
          logger.severe("Lobby with ID '${player.roomCode}' not found");
          return;
        }

        socket.send(.server(.updateLobby(lobby)));

      case ServerUnknown():
        logger.warning("Unknown server action");

      case ServerError():
        logger.warning("Ignoring server-only error action from '${socket.id}'");

      case ServerUpdateNickname(:final nickname):
        final player = await playerService.getPlayerById(socket.id);
        if (player == null) {
          logger.severe("Player with ID '${socket.id}' not found");
          return;
        }

        final lobby = await lobbyService.getLobbyById(player.roomCode);
        if (lobby == null) {
          logger.severe("Lobby with ID '${player.roomCode}' not found");
          return;
        }

        if (lobby.players.any((p) => p.nickname == nickname)) {
          _replyError(socket, 'That nickname is already taken');
          return;
        }

        final newPlayer = player.copyWith(nickname: nickname);
        await playerService.addPlayer(newPlayer);
        await lobbyService.updatePlayer(newPlayer.roomCode, newPlayer);

        socket.send(ActionModel.client(ClientAction.changeNickname(nickname)));

      case ServerLeaveLobby():
        await handleDisconnect(socket);

      case ServerSetReady(:final isReady):
        final player = await playerService.getPlayerById(socket.id);
        if (player == null) {
          logger.severe("Player with ID '${socket.id}' not found");
          return;
        }
        final newPlayer = player.copyWith(isReady: isReady);

        await lobbyService.updatePlayer(player.roomCode, newPlayer);
        await playerService.addPlayer(newPlayer);

        final lobby = await lobbyService.getLobbyById(player.roomCode);
        if (lobby == null) {
          logger.severe("Lobby with ID '${player.roomCode}' not found");
          return;
        }

        final allPlayersAreReady = !lobby.players.any(
          (player) => !player.isReady,
        );

        _lobbyStartTimers[lobby.id]?.cancel();
        _lobbyStartTimers.remove(lobby.id);

        if (lobby.players.isNotEmpty && allPlayersAreReady) {
          await lobbyService.updateLobby(
            lobby.copyWith(state: LobbyState.starting),
          );
          _lobbyStartTimers[lobby.id] = Timer(timings.lobbyCountdown, () {
            logger.info("Starting game for lobby ${lobby.id}");
            _lobbyStartTimers.remove(lobby.id);
            unawaited(_startGame(lobby.id));
          });
        } else if (lobby.state != LobbyState.waiting) {
          await lobbyService.updateLobby(
            lobby.copyWith(state: LobbyState.waiting),
          );
        }
    }
  }

  static const _nicknameError =
      'Nicknames are 1-20 letters, numbers or underscores';

  String? _validateNickname(String nickname) {
    if (nickname.isEmpty || nickname.length > 20) return null;
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(nickname)) return null;
    return nickname;
  }

  String? _validateRoomCode(String roomCode) {
    if (roomCode.length != 6) return null;
    if (!RegExp(r'^[0-9]+$').hasMatch(roomCode)) return null;
    return roomCode;
  }

  Future<void> _startGame(String lobbyId) async {
    final lobby = await lobbyService.getLobbyById(lobbyId);
    if (lobby == null) {
      logger.severe("Lobby with ID '$lobbyId' not found");
      return;
    }

    if (lobby.state == LobbyState.running) return;

    if (lobby.players.length < 2) {
      logger.warning("Lobby '$lobbyId' needs at least 2 players to start");
      await lobbyService.updateLobby(lobby.copyWith(state: LobbyState.waiting));
      return;
    }

    final GameModel game;
    try {
      game = GameHelpers.createGameFromLobby(lobby);
    } on ArgumentError catch (error) {
      // Never leave a lobby marked as running without a game behind it.
      logger.severe("Cannot start game for lobby '$lobbyId': ${error.message}");
      await lobbyService.updateLobby(lobby.copyWith(state: LobbyState.waiting));
      return;
    }

    await gameService.updateGame(game);
    await lobbyService.updateLobby(lobby.copyWith(state: LobbyState.running));
  }

  Future<void> _addPlayerToLobby({
    required WebSocketChannel socket,
    required LobbyModel lobby,
    required String nickname,
  }) async {
    if (lobby.players.any((p) => p.nickname == nickname)) {
      _replyError(socket, 'That nickname is already taken');
      return;
    }

    final player = PlayerModel(
      id: socket.id,
      roomCode: lobby.id,
      nickname: nickname,
    );

    await playerService.addPlayer(player);
    await lobbyService.addPlayerToLobby(lobby.id, player);

    final subscription = lobbyService
        .streamLobbyById(lobby.id)
        .distinct()
        .listen((update) {
          logger.info("Syncing lobby ${update?.id} to ${socket.id}");
          if (update == null) return;
          socket.send(.server(.updateLobby(update)));
        });

    subscriptionManager.add(socket.id, subscription);

    socket.send(.server(.joinLobby(player.nickname, lobby.id)));
  }

  Future<void> handleDisconnect(WebSocketChannel socket) async {
    final player = await playerService.getPlayerById(socket.id);
    if (player == null) {
      logger.severe("Player with ID '${socket.id}' not found");
      return;
    }

    _lobbyStartTimers[player.roomCode]?.cancel();
    _lobbyStartTimers.remove(player.roomCode);
    _cancelPhaseTimer(player.roomCode);

    await subscriptionManager.clear(socket.id);
    await socketService.removeSocketById(socket.id);
    await lobbyService.removePlayerFromLobby(player.roomCode, player.id);
    await playerService.removePlayerById(socket.id);
    await playerService.removePlayerGameById(socket.id);
    logger.info("Player ${socket.id} disconnected");

    final lobby = await lobbyService.getLobbyById(player.roomCode);
    if (lobby == null) {
      logger.severe("Lobby with ID '${player.roomCode}' not found");
      return;
    }

    if (lobby.state == LobbyState.starting) {
      await lobbyService.updateLobby(lobby.copyWith(state: LobbyState.waiting));
    }

    if (lobby.players.isEmpty) {
      await lobbyService.removeLobbyById(lobby.id);
    }
  }
}
