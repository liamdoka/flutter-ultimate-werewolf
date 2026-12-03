import 'package:collection/collection.dart';
import 'package:ultimate_shared/constants/numbers.dart';
import 'package:ultimate_shared/models/game_card.dart';
import 'package:ultimate_shared/models/game_model.dart';
import 'package:ultimate_shared/models/lobby_model.dart';
import 'package:ultimate_shared/models/player_model.dart';
import 'package:ultimate_shared/utils/nullables.dart';

abstract class GameHelpers {
  /// Converts a Map of player and their cards
  /// to a list of sets of socket ids,
  /// which allows players to make turns concurrently.
  static List<Set<String>> calculateTurnOrder(Map<String, GameCard> cards) {
    // Group player ids by the card they have
    final grouped = <GameCard, Set<String>>{};
    cards.forEach((playerId, card) {
      if (grouped[card].isNullOrEmpty) {
        grouped[card] = {playerId};
      } else {
        grouped[card]!.add(playerId);
      }
    });

    // Sort players into their turn order.
    final list = <Set<String>>[];
    for (final card in GameCard.turnOrder) {
      final players = grouped[card];
      if (players.isNotNullOrEmpty) {
        list.add(players!);
      }
    }

    return list;
  }

  /// The default deck for a lobby of [playerCount] players: exactly one Blu Spy
  /// and enough Soldiers to fill the player cards plus the river.
  static List<GameCard> deckForPlayers(int playerCount) {
    final soldiers =
        playerCount + UltimateNumbers.riverCards - 1; // one card is the spy
    return [GameCard.bluSpy, ...List.filled(soldiers, GameCard.soldier)];
  }

  /// Creates a game from a lobby, dealing one card per player and exactly
  /// [UltimateNumbers.riverCards] cards to the river.
  ///
  /// The Blu Spy is always dealt to a player (never to the river). If the
  /// lobby's deck is too small for the player count, [deckForPlayers] is used
  /// instead so a lobby can always start.
  static GameModel createGameFromLobby(LobbyModel lobby) {
    if (lobby.players.length < 2) {
      throw ArgumentError('A game needs at least 2 players');
    }

    final deck = _deckFor(lobby);
    final players = lobby.players.shuffled();

    // Take the Blu Spy out of the deck and hand it to a random player.
    final remaining = List<GameCard>.of(deck)..remove(GameCard.bluSpy);
    remaining.shuffle();

    final spyHolder = players.first;
    final startCards = <String, GameCard>{spyHolder.id: GameCard.bluSpy};

    var next = 0;
    for (final player in players.skip(1)) {
      startCards[player.id] = remaining[next++];
    }

    final riverCards = remaining
        .skip(next)
        .take(UltimateNumbers.riverCards)
        .toList();

    return GameModel(
      id: lobby.id,
      startCards: startCards,
      riverCards: riverCards,
      turns: calculateTurnOrder(startCards),
      state: GameState.dealing,
    );
  }

  static List<GameCard> _deckFor(LobbyModel lobby) {
    final required = lobby.players.length + UltimateNumbers.riverCards;
    final deck = lobby.deck.length >= required
        ? lobby.deck
        : deckForPlayers(lobby.players.length);

    if (!deck.contains(GameCard.bluSpy)) {
      throw ArgumentError('Deck must contain a Blu Spy');
    }

    return deck;
  }

  static bool isPlayerTurn(GameModel game, String playerId) {
    if (game.state != GameState.playing) return false;
    if (game.currentTurnIndex >= game.turns.length) return false;
    return game.turns[game.currentTurnIndex].contains(playerId);
  }

  static Set<String> getCurrentTurnPlayerIds(GameModel game) {
    if (game.currentTurnIndex >= game.turns.length) return {};
    return game.turns[game.currentTurnIndex];
  }

  /// Whether [player] may perform one of their card's actions right now.
  static bool canAct(GameModel game, String playerId) {
    if (game.state != GameState.playing) return false;
    return isPlayerTurn(game, playerId);
  }

  /// The majority-voted player decides the game: if they are a Blu Spy the
  /// team wins, otherwise the Blu Spy wins. A tie, or no votes at all, means
  /// nobody was voted out and the Blu Spy wins.
  static Winner calculateWinner(GameModel game) {
    if (game.votes.isEmpty) return Winner.bluSpy;

    final counts = <String, int>{};
    for (final target in game.votes.values) {
      counts.update(target, (count) => count + 1, ifAbsent: () => 1);
    }

    final highest = counts.values.reduce((a, b) => a > b ? a : b);
    final mostVoted = counts.entries
        .where((entry) => entry.value == highest)
        .map((entry) => entry.key)
        .toList();

    if (mostVoted.length != 1) return Winner.bluSpy;

    return game.startCards[mostVoted.single] == GameCard.bluSpy
        ? Winner.team
        : Winner.bluSpy;
  }

  /// What [player] is allowed to see of [game].
  ///
  /// Players only see their own card until the game ends, at which point every
  /// card and the river are revealed.
  static PlayerGameModel getPlayerGameModel({
    required GameModel game,
    required PlayerModel player,
  }) {
    final playerCard = game.startCards[player.id];
    if (playerCard == null) {
      throw ArgumentError('Player ${player.id} is not in game ${game.id}');
    }

    final revealed = game.state == GameState.ended;

    final playerCards = game.startCards.map(
      (id, card) =>
          MapEntry(id, revealed || id == player.id ? card : GameCard.unknown),
    );

    final riverCards = game.riverCards
        .map((card) => revealed ? card : GameCard.unknown)
        .toList();

    return PlayerGameModel(
      gameId: game.id,
      playerId: player.id,
      playerCards: playerCards,
      riverCards: riverCards,
      state: game.state,
      isPlayerTurn: isPlayerTurn(game, player.id),
      discussionTimeRemaining: discussionTimeRemaining(game),
      hasVoted: game.votes.containsKey(player.id),
      winner: game.winner,
    );
  }

  /// Seconds left in the discussion phase, or 0 outside of it.
  static int discussionTimeRemaining(GameModel game) {
    final endsAt = game.discussionEndsAt;
    if (endsAt == null) return 0;
    final remaining = endsAt.difference(DateTime.now()).inSeconds;
    return remaining < 0 ? 0 : remaining;
  }
}
