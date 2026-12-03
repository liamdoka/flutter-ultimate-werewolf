part of 'handlers.dart';

extension ServerActionHandlers on ServerHandler {
  Future<void> _handleServerAction(
    ServerAction action, {
    required WebSocketChannel socket,
  }) async {
    logger.log(Level.INFO, "Handling $action");

    switch (action) {
      case ServerIdentify(:final playerId):
        await _handleIdentify(socket, playerId);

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

      case ServerKickPlayer(:final playerId):
        await _handleKick(socket, playerId);

      case ServerCancelGame():
        await _handleCancelGame(socket);

      case ServerPlayAgain():
        await _handlePlayAgain(socket);

      case ServerUpdateLobby(:final lobby):
        await lobbyService.updateLobby(lobby);

      case ServerSyncLobby():
        final player = await _playerFor(socket);
        if (player == null) {
          logger.severe("No player for socket '${socket.id}'");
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
        final player = await _playerFor(socket);
        if (player == null) {
          logger.severe("No player for socket '${socket.id}'");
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
        final player = await _playerFor(socket);
        await handleDisconnect(socket);
        if (player != null) {
          _playerRemovalTimers.remove(player.id)?.cancel();
          await _removePlayer(player.copyWith(socketId: null));
        }
        socket.send(.server(.leaveLobby(player?.roomCode ?? '')));

      case ServerSetReady(:final isReady):
        final player = await _playerFor(socket);
        if (player == null) {
          logger.severe("No player for socket '${socket.id}'");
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

        if (lobby.players.length >= 2 && allPlayersAreReady) {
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

  /// Binds a connection to a stable player id.
  ///
  /// The client sends this immediately after connecting. If the id already
  /// belongs to a player who is inside their disconnect grace period, the
  /// player is reattached to the new socket and gets their state back.
  Future<void> _handleIdentify(WebSocketChannel socket, String playerId) async {
    if (playerId.isEmpty) {
      _replyError(socket, 'Could not identify this device');
      return;
    }

    _socketPlayerIds[socket.id] = playerId;

    final player = await playerService.getPlayerById(playerId);
    if (player == null) {
      // First connection: the id is remembered for createLobby/joinLobby.
      return;
    }

    _playerRemovalTimers.remove(playerId)?.cancel();

    final lobby = await lobbyService.getLobbyById(player.roomCode);
    if (lobby == null) {
      // Their lobby is gone; let them start over with the same identity.
      await playerService.removePlayerById(playerId);
      return;
    }

    final reconnected = player.copyWith(socketId: socket.id);
    await playerService.addPlayer(reconnected);
    await lobbyService.updatePlayer(lobby.id, reconnected);
    _subscribeToLobby(socket: socket, lobbyId: lobby.id);

    socket.send(
      .server(
        .updateLobby(
          lobby.copyWith(
            players: lobby.players
                .map((p) => p.id == reconnected.id ? reconnected : p)
                .toList(),
          ),
        ),
      ),
    );

    final game = await gameService.getGameById(lobby.id);
    if (game != null && game.startCards.containsKey(playerId)) {
      socket.send(
        .game(
          .updateGame(
            GameHelpers.getPlayerGameModel(game: game, player: reconnected),
          ),
        ),
      );
    }

    logger.info("Player $playerId reconnected on socket ${socket.id}");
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

  /// The player making the request, if they are the lobby's host.
  Future<({PlayerModel player, LobbyModel lobby})?> _requireHost(
    WebSocketChannel socket,
  ) async {
    final player = await _playerFor(socket);
    if (player == null) {
      logger.severe("No player for socket '${socket.id}'");
      return null;
    }

    final lobby = await lobbyService.getLobbyById(player.roomCode);
    if (lobby == null) {
      _replyError(socket, 'That lobby no longer exists');
      return null;
    }

    if (lobby.admin != player.id) {
      _replyError(socket, 'Only the host can do that');
      return null;
    }

    return (player: player, lobby: lobby);
  }

  Future<void> _handleKick(WebSocketChannel socket, String playerId) async {
    final host = await _requireHost(socket);
    if (host == null) return;

    if (playerId == host.player.id) {
      _replyError(socket, "You can't remove yourself");
      return;
    }

    final target = await playerService.getPlayerById(playerId);
    if (target == null || target.roomCode != host.lobby.id) {
      _replyError(socket, 'That player is not in this lobby');
      return;
    }

    final socketId = target.socketId;
    if (socketId != null) {
      final targetSocket = await socketService.getSocketById(socketId);
      targetSocket?.send(
        .server(.error('The host removed you from the lobby')),
      );
      targetSocket?.send(.server(.leaveLobby(host.lobby.id)));
      await subscriptionManager.clear(socketId);
      await socketService.removeSocketById(socketId);
    }

    _playerRemovalTimers.remove(playerId)?.cancel();
    await lobbyService.removePlayerFromLobby(host.lobby.id, playerId);
    await playerService.removePlayerById(playerId);
    logger.info("Host ${host.player.id} removed $playerId");

    // A kick during the countdown must not leave the lobby starting forever.
    final lobby = await lobbyService.getLobbyById(host.lobby.id);
    if (lobby != null && lobby.state == LobbyState.starting) {
      _lobbyStartTimers.remove(lobby.id)?.cancel();
      await lobbyService.updateLobby(lobby.copyWith(state: LobbyState.waiting));
    }
  }

  Future<void> _handleCancelGame(WebSocketChannel socket) async {
    final host = await _requireHost(socket);
    if (host == null) return;

    final lobby = host.lobby;
    _lobbyStartTimers.remove(lobby.id)?.cancel();
    _cancelPhaseTimer(lobby.id);
    _currentTurnCompletions.remove(lobby.id);
    _dealingCompletions.remove(lobby.id);

    await gameService.removeGameById(lobby.id);

    final reset = lobby.copyWith(
      state: LobbyState.waiting,
      players: lobby.players.map((p) => p.copyWith(isReady: false)).toList(),
    );
    for (final player in reset.players) {
      await playerService.addPlayer(player);
    }
    await lobbyService.updateLobby(reset);
    logger.info("Host ${host.player.id} cancelled the game in ${lobby.id}");
  }

  Future<void> _handlePlayAgain(WebSocketChannel socket) async {
    final host = await _requireHost(socket);
    if (host == null) return;

    final lobby = host.lobby;
    final game = await gameService.getGameById(lobby.id);
    if (game == null || game.state != GameState.ended) {
      _replyError(socket, 'That game is still running');
      return;
    }

    final GameModel next;
    try {
      next = GameHelpers.createGameFromLobby(lobby);
    } on ArgumentError catch (error) {
      final message = error.message;
      _replyError(
        socket,
        message is String ? message : 'Cannot start another game',
      );
      return;
    }

    _cancelPhaseTimer(lobby.id);
    _currentTurnCompletions.remove(lobby.id);
    _dealingCompletions.remove(lobby.id);

    await gameService.updateGame(next);
    await lobbyService.updateLobby(lobby.copyWith(state: LobbyState.running));
    await _broadcastGameUpdate(next);
    logger.info("Host ${host.player.id} started another game in ${lobby.id}");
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
      // The stable id comes from identify(); the socket is only a transport.
      id: _socketPlayerIds[socket.id] ?? socket.id,
      roomCode: lobby.id,
      nickname: nickname,
      socketId: socket.id,
    );

    await playerService.addPlayer(player);
    await lobbyService.addPlayerToLobby(lobby.id, player);

    if (lobby.admin == null) {
      // Re-read: `lobby` predates adding this player, so writing it back would
      // drop them from the lobby.
      final current = await lobbyService.getLobbyById(lobby.id);
      if (current != null) {
        await lobbyService.updateLobby(current.copyWith(admin: player.id));
      }
    }

    _subscribeToLobby(socket: socket, lobbyId: lobby.id);

    socket.send(.server(.joinLobby(player.nickname, lobby.id)));
  }

  void _subscribeToLobby({
    required WebSocketChannel socket,
    required String lobbyId,
  }) {
    final subscription = lobbyService
        .streamLobbyById(lobbyId)
        .distinct()
        .listen((update) {
          logger.info("Syncing lobby ${update?.id} to ${socket.id}");
          if (update == null) return;
          socket.send(.server(.updateLobby(update)));
        });

    subscriptionManager.add(socket.id, subscription);
  }

  /// The player leaves the connection but keeps their seat for a grace period,
  /// so a locked phone or a flaky network doesn't end their game.
  Future<void> handleDisconnect(WebSocketChannel socket) async {
    final player = await _playerFor(socket);
    if (player == null) {
      logger.info("Socket ${socket.id} disconnected with no player attached");
      return;
    }

    _lobbyStartTimers[player.roomCode]?.cancel();
    _lobbyStartTimers.remove(player.roomCode);

    await subscriptionManager.clear(socket.id);
    await socketService.removeSocketById(socket.id);
    _socketPlayerIds.remove(socket.id);

    final offline = player.copyWith(socketId: null);
    await playerService.addPlayer(offline);

    final lobby = await lobbyService.getLobbyById(player.roomCode);
    if (lobby == null) {
      await playerService.removePlayerById(player.id);
      return;
    }

    await lobbyService.updatePlayer(lobby.id, offline);

    if (lobby.state == LobbyState.starting) {
      await lobbyService.updateLobby(lobby.copyWith(state: LobbyState.waiting));
    }

    logger.info(
      "Player ${player.id} disconnected; seat held for "
      "${timings.disconnectGrace.inSeconds}s",
    );

    _schedulePlayerRemoval(offline);
    await _skipOfflineTurns(player.roomCode);
  }

  void _schedulePlayerRemoval(PlayerModel player) {
    _playerRemovalTimers.remove(player.id)?.cancel();
    _playerRemovalTimers[player.id] = Timer(timings.disconnectGrace, () {
      _playerRemovalTimers.remove(player.id);
      unawaited(_removePlayer(player));
    });
  }

  /// Removes a player for good. Does nothing if they reconnected in the
  /// meantime.
  Future<void> _removePlayer(PlayerModel player) async {
    final current = await playerService.getPlayerById(player.id);
    if (current == null || current.isOnline) return;

    await lobbyService.removePlayerFromLobby(player.roomCode, player.id);
    await playerService.removePlayerById(player.id);
    await playerService.removePlayerGameById(player.id);
    logger.info("Removed disconnected player ${player.id}");

    final lobby = await lobbyService.getLobbyById(player.roomCode);
    if (lobby == null) return;

    if (lobby.players.isEmpty) {
      await lobbyService.removeLobbyById(lobby.id);
      return;
    }

    // Never leave a lobby without a host.
    if (lobby.admin == player.id) {
      await lobbyService.updateLobby(
        lobby.copyWith(admin: lobby.players.first.id),
      );
    }
  }
}
