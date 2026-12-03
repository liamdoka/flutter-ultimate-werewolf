part of 'handlers.dart';

extension GameActionHandlers on ServerHandler {
  Future<void> _handleGameAction(
    GameAction action, {
    required WebSocketChannel socket,
  }) async {
    switch (action) {
      case GameSetCard(:final card):
        await _handleSetCard(socket, card);
      case GameCheckCard():
        await _handleCheckCard(socket);
      case GameCheckRiver(:final indices):
        await _handleCheckRiver(socket, indices);
      case GameSwapWithPlayer(:final target):
        await _handleSwapWithPlayer(socket, target);
      case GameSwapWithRiver(:final index):
        await _handleSwapWithRiver(socket, index);
      case GameSwapOtherPlayers(:final players):
        await _handleSwapOtherPlayers(socket, players);
      case GameAssumeForm(:final target):
        await _handleAssumeForm(socket, target);
      case GameEndTurn():
        await _handleEndTurn(socket);
      case GameVote(:final target):
        await _handleVote(socket, target);
      case GameStartGame():
        await _handleStartGame(socket);
      case GameInitialize():
        await _handleInitialize(socket);

      // Server -> client messages. Receiving one from a client is a bug or a
      // spoofing attempt, so they are ignored rather than acted on.
      case GameUpdateGame():
      case GameUpdateState():
      case GameWakeUp():
      case GameSleep():
        logger.warning(
          "Ignoring server-only action from '${socket.id}': $action",
        );
      case GameNone():
        return;
    }
  }

  /// Resolves the player and game that [socket] belongs to.
  Future<({PlayerModel player, GameModel game})?> _resolve(
    WebSocketChannel socket,
  ) async {
    final player = await _playerFor(socket);
    if (player == null) {
      logger.severe("No player for socket '${socket.id}'");
      return null;
    }

    final game = await gameService.getGameById(player.roomCode);
    if (game == null) {
      _replyError(socket, 'That game no longer exists');
      return null;
    }

    return (player: player, game: game);
  }

  /// True when [player] may use a card action: the game is in the playing
  /// phase and it is this player's turn.
  bool _requireTurn(
    WebSocketChannel socket,
    GameModel game,
    PlayerModel player,
    GameAction action,
  ) {
    if (GameHelpers.canAct(game, player.id)) return true;

    _replyError(
      socket,
      game.state == GameState.playing
          ? "It's not your turn yet"
          : "You can't do that right now",
    );
    return false;
  }

  bool _isParticipant(GameModel game, String playerId) =>
      game.startCards.containsKey(playerId);

  Future<void> _handleInitialize(WebSocketChannel socket) async {
    final context = await _resolve(socket);
    if (context == null) return;
    final (:player, :game) = context;

    if (game.state == GameState.dealing) {
      final completions = _dealingCompletions.putIfAbsent(game.id, () => {});
      completions.add(player.id);

      final players = await playerService.getAllPlayers();
      final gamePlayerIds = players
          .where((p) => p.roomCode == game.id)
          .map((p) => p.id)
          .toSet();

      if (completions.containsAll(gamePlayerIds)) {
        _dealingCompletions.remove(game.id);
        await _transitionToPlaying(game);
        return;
      }
    }

    socket.send(
      .game(
        .updateGame(GameHelpers.getPlayerGameModel(game: game, player: player)),
      ),
    );
  }

  Future<void> _handleStartGame(WebSocketChannel socket) async {
    final player = await _playerFor(socket);
    if (player == null) {
      logger.severe("No player for socket '${socket.id}'");
      return;
    }
    await _startGame(player.roomCode);
  }

  /// Sets the player's own card. Only useful while the deck is being set up
  /// (dealing); a player can never change anyone else's card.
  Future<void> _handleSetCard(WebSocketChannel socket, GameCard card) async {
    final context = await _resolve(socket);
    if (context == null) return;
    final (:player, :game) = context;

    if (game.state != GameState.dealing) {
      logger.warning(
        "Ignoring setCard from '${player.id}': game already dealt",
      );
      return;
    }

    final startCards = Map<String, GameCard>.from(game.startCards);
    startCards[player.id] = card;
    await gameService.updateGame(game.copyWith(startCards: startCards));
  }

  /// Medic: shows the player their own card as the server knows it. The card
  /// sent by the client is deliberately ignored.
  Future<void> _handleCheckCard(WebSocketChannel socket) async {
    final context = await _resolve(socket);
    if (context == null) return;
    final (:player, :game) = context;

    if (!_requireTurn(
      socket,
      game,
      player,
      const GameAction.checkCard(GameCard.unknown),
    )) {
      return;
    }

    socket.send(
      .game(
        .updateGame(GameHelpers.getPlayerGameModel(game: game, player: player)),
      ),
    );
  }

  /// Scout / Blu Spy: reveals the chosen river cards to this player only.
  Future<void> _handleCheckRiver(
    WebSocketChannel socket,
    Set<int> indices,
  ) async {
    final context = await _resolve(socket);
    if (context == null) return;
    final (:player, :game) = context;

    if (!_requireTurn(socket, game, player, GameAction.checkRiver(indices)))
      return;

    final valid = indices
        .where((index) => index >= 0 && index < game.riverCards.length)
        .toSet();
    if (valid.isEmpty) {
      _replyError(socket, 'Pick a card from the middle');
      return;
    }

    final playerGame = GameHelpers.getPlayerGameModel(
      game: game,
      player: player,
    );
    final riverCards = game.riverCards.asMap().entries.map((entry) {
      return valid.contains(entry.key) ? entry.value : GameCard.unknown;
    }).toList();

    socket.send(
      .game(.updateGame(playerGame.copyWith(riverCards: riverCards))),
    );
  }

  /// Spy: reveals another player's card to this player only.
  Future<void> _handleAssumeForm(WebSocketChannel socket, String target) async {
    final context = await _resolve(socket);
    if (context == null) return;
    final (:player, :game) = context;

    if (!_requireTurn(socket, game, player, GameAction.assumeForm(target)))
      return;

    if (target == player.id || !_isParticipant(game, target)) {
      _replyError(socket, 'Pick another player');
      return;
    }

    final playerGame = GameHelpers.getPlayerGameModel(
      game: game,
      player: player,
    );
    final playerCards = Map<String, GameCard>.from(playerGame.playerCards);
    playerCards[target] = game.startCards[target]!;

    socket.send(
      .game(.updateGame(playerGame.copyWith(playerCards: playerCards))),
    );
  }

  /// Engineer: swap this player's card with another player's.
  Future<void> _handleSwapWithPlayer(
    WebSocketChannel socket,
    String target,
  ) async {
    final context = await _resolve(socket);
    if (context == null) return;
    final (:player, :game) = context;

    if (!_requireTurn(socket, game, player, GameAction.swapWithPlayer(target)))
      return;

    if (target == player.id || !_isParticipant(game, target)) {
      logger.warning(
        "Ignoring swapWithPlayer from '${player.id}' to '$target'",
      );
      return;
    }

    final startCards = Map<String, GameCard>.from(game.startCards);
    final playerCard = startCards[player.id]!;
    startCards[player.id] = startCards[target]!;
    startCards[target] = playerCard;

    final updated = game.copyWith(startCards: startCards, endCards: startCards);
    await gameService.updateGame(updated);
    await _broadcastGameUpdate(updated);
  }

  /// Demoman: swap this player's card with a river card, blind.
  Future<void> _handleSwapWithRiver(WebSocketChannel socket, int index) async {
    final context = await _resolve(socket);
    if (context == null) return;
    final (:player, :game) = context;

    if (!_requireTurn(socket, game, player, GameAction.swapWithRiver(index)))
      return;

    if (index < 0 || index >= game.riverCards.length) {
      logger.warning(
        "Ignoring swapWithRiver from '${player.id}': index $index",
      );
      return;
    }

    final startCards = Map<String, GameCard>.from(game.startCards);
    final riverCards = List<GameCard>.of(game.riverCards);

    startCards[player.id] = riverCards[index];
    riverCards[index] = game.startCards[player.id]!;

    final updated = game.copyWith(
      startCards: startCards,
      riverCards: riverCards,
      endCards: startCards,
    );
    await gameService.updateGame(updated);
    await _broadcastGameUpdate(updated);
  }

  /// Pyro: swap two other players' cards, blind.
  Future<void> _handleSwapOtherPlayers(
    WebSocketChannel socket,
    Set<String> players,
  ) async {
    final context = await _resolve(socket);
    if (context == null) return;
    final (:player, :game) = context;

    if (!_requireTurn(
      socket,
      game,
      player,
      GameAction.swapOtherPlayers(players),
    )) {
      return;
    }

    final targets = players.toList();
    if (targets.length != 2 ||
        targets.contains(player.id) ||
        !targets.every((id) => _isParticipant(game, id))) {
      logger.warning("Ignoring swapOtherPlayers from '${player.id}': $players");
      return;
    }

    final startCards = Map<String, GameCard>.from(game.startCards);
    final first = startCards[targets[0]]!;
    startCards[targets[0]] = startCards[targets[1]]!;
    startCards[targets[1]] = first;

    final updated = game.copyWith(startCards: startCards, endCards: startCards);
    await gameService.updateGame(updated);
    await _broadcastGameUpdate(updated);
  }

  Future<void> _handleEndTurn(WebSocketChannel socket) async {
    final context = await _resolve(socket);
    if (context == null) return;
    final (:player, :game) = context;

    if (!_requireTurn(socket, game, player, const GameAction.endTurn())) return;

    final turnPlayerIds = GameHelpers.getCurrentTurnPlayerIds(game);
    final completions = _currentTurnCompletions.putIfAbsent(game.id, () => {});
    completions.add(player.id);

    if (completions.containsAll(turnPlayerIds)) {
      _currentTurnCompletions.remove(game.id);
      await _advanceTurn(game);
    }
  }

  Future<void> _advanceTurn(GameModel game) async {
    final nextTurnIndex = game.currentTurnIndex + 1;

    if (nextTurnIndex >= game.turns.length) {
      await _enterDiscussion(game);
      return;
    }

    final updated = game.copyWith(currentTurnIndex: nextTurnIndex);
    await gameService.updateGame(updated);
    await _broadcastGameUpdate(updated);
    await _skipOfflineTurns(updated.id);
  }

  Future<void> _transitionToPlaying(GameModel game) async {
    final updated = game.copyWith(
      state: GameState.playing,
      currentTurnIndex: 0,
    );
    await gameService.updateGame(updated);
    await _broadcastGameUpdate(updated);
  }

  Future<void> _enterDiscussion(GameModel game) async {
    final updated = game.copyWith(
      state: GameState.discussing,
      discussionEndsAt: DateTime.now().add(timings.discussion),
    );
    await gameService.updateGame(updated);
    await _broadcastGameUpdate(updated);

    _startPhaseTimer(
      updated.id,
      timings.discussion,
      () => _enterVoting(updated.id),
    );
  }

  Future<void> _enterVoting(String gameId) async {
    final game = await gameService.getGameById(gameId);
    if (game == null || game.state != GameState.discussing) return;

    final updated = game.copyWith(
      state: GameState.voting,
      discussionEndsAt: null,
    );
    await gameService.updateGame(updated);
    await _broadcastGameUpdate(updated);

    _startPhaseTimer(updated.id, timings.voting, () {
      return _finishVoting(updated.id);
    });
  }

  Future<void> _handleVote(WebSocketChannel socket, String target) async {
    final context = await _resolve(socket);
    if (context == null) return;
    final (:player, :game) = context;

    if (game.state != GameState.voting) {
      _replyError(
        socket,
        game.state == GameState.ended
            ? 'This game is already over'
            : 'Voting has not started yet',
      );
      return;
    }
    if (target == player.id) {
      _replyError(socket, "You can't vote for yourself");
      return;
    }
    if (!_isParticipant(game, target)) {
      _replyError(socket, 'That player is not in this game');
      return;
    }
    if (game.votes[player.id] == target) return;

    final votes = Map<String, String>.from(game.votes)..[player.id] = target;
    final updated = game.copyWith(votes: votes);
    await gameService.updateGame(updated);
    await _broadcastGameUpdate(updated);

    final players = await playerService.getAllPlayers();
    final gamePlayerIds = players
        .where((p) => p.roomCode == game.id)
        .map((p) => p.id)
        .toSet();

    if (votes.keys.toSet().containsAll(gamePlayerIds)) {
      await _finishVoting(game.id);
    }
  }

  Future<void> _finishVoting(String gameId) async {
    final game = await gameService.getGameById(gameId);
    if (game == null || game.state != GameState.voting) return;

    _cancelPhaseTimer(gameId);

    final ended = game.copyWith(
      state: GameState.ended,
      winner: GameHelpers.calculateWinner(game),
      endCards: game.startCards,
      discussionEndsAt: null,
    );
    await gameService.updateGame(ended);
    await _broadcastGameUpdate(ended);
  }

  /// If nobody in the current turn is connected, schedules a skip so the game
  /// cannot stall on a phone that went away.
  Future<void> _skipOfflineTurns(String gameId) async {
    final game = await gameService.getGameById(gameId);
    if (game == null || game.state != GameState.playing) return;

    final turnIds = GameHelpers.getCurrentTurnPlayerIds(game);
    if (turnIds.isEmpty) return;

    final online = await _onlinePlayerIds();
    if (turnIds.any(online.contains)) return;

    logger.info("Turn $turnIds has no connected players; skipping shortly");
    _startPhaseTimer(
      gameId,
      timings.offlineTurnSkip,
      () => _skipTurn(gameId, turnIds),
    );
  }

  Future<void> _skipTurn(String gameId, Set<String> playerIds) async {
    final game = await gameService.getGameById(gameId);
    if (game == null || game.state != GameState.playing) return;

    if (!GameHelpers.getCurrentTurnPlayerIds(game).containsAll(playerIds)) {
      return;
    }

    // They may have reconnected while the timer was pending.
    final online = await _onlinePlayerIds();
    if (playerIds.any(online.contains)) return;

    logger.info("Skipping turn of disconnected players $playerIds");
    await _advanceTurn(game);
  }

  Future<Set<String>> _onlinePlayerIds() async {
    final players = await playerService.getAllPlayers();
    return players
        .where((player) => player.isOnline)
        .map((player) => player.id)
        .toSet();
  }

  /// Projects [game] for every player in it and sends it to their socket.
  Future<void> _broadcastGameUpdate(GameModel game) async {
    final players = await playerService.getAllPlayers();
    final gamePlayers = players.where((p) => p.roomCode == game.id).toList();

    for (final player in gamePlayers) {
      final socketId = player.socketId;
      if (socketId == null) continue;
      final socket = await socketService.getSocketById(socketId);
      if (socket == null) continue;

      socket.send(
        .game(
          .updateGame(
            GameHelpers.getPlayerGameModel(game: game, player: player),
          ),
        ),
      );
    }
  }
}
