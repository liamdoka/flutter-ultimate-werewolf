import 'package:test/test.dart';
import 'package:ultimate_server/utils/game_helpers.dart';
import 'package:ultimate_shared/models/game_card.dart';
import 'package:ultimate_shared/models/game_model.dart';
import 'package:ultimate_shared/models/player_model.dart';

const _cards = <String, GameCard>{
  'a': GameCard.bluSpy,
  'b': GameCard.medic,
  'c': GameCard.soldier,
};

const _alice = PlayerModel(id: 'a', nickname: 'alice', roomCode: '123456');
const _bob = PlayerModel(id: 'b', nickname: 'bob', roomCode: '123456');

GameModel _game({
  GameState state = GameState.playing,
  DateTime? discussionEndsAt,
  Winner? winner,
  Map<String, String> votes = const {},
}) {
  return GameModel(
    id: '123456',
    startCards: _cards,
    riverCards: const [GameCard.pyro, GameCard.scout, GameCard.spy],
    turns: const [
      {'a'},
      {'b'},
      {'c'},
    ],
    state: state,
    votes: votes,
    discussionEndsAt: discussionEndsAt,
    winner: winner,
  );
}

void main() {
  group('getPlayerGameModel', () {
    test('only reveals the requesting player\'s own card while playing', () {
      final model = GameHelpers.getPlayerGameModel(
        game: _game(),
        player: _alice,
      );

      expect(model.playerCards['a'], GameCard.bluSpy);
      expect(model.playerCards['b'], GameCard.unknown);
      expect(model.playerCards['c'], GameCard.unknown);
      expect(model.riverCards, everyElement(GameCard.unknown));
      expect(model.riverCards, hasLength(3));
    });

    test('reveals every card once the game has ended', () {
      final model = GameHelpers.getPlayerGameModel(
        game: _game(state: GameState.ended, winner: Winner.team),
        player: _bob,
      );

      expect(model.playerCards, _cards);
      expect(model.riverCards, [GameCard.pyro, GameCard.scout, GameCard.spy]);
      expect(model.winner, Winner.team);
    });

    test('reports whose turn it is', () {
      final game = _game();

      expect(
        GameHelpers.getPlayerGameModel(game: game, player: _alice).isPlayerTurn,
        isTrue,
      );
      expect(
        GameHelpers.getPlayerGameModel(game: game, player: _bob).isPlayerTurn,
        isFalse,
      );
      expect(
        GameHelpers.getPlayerGameModel(
          game: game.copyWith(state: GameState.discussing),
          player: _alice,
        ).isPlayerTurn,
        isFalse,
      );
    });

    test('reports the remaining discussion time only while discussing', () {
      final discussing = GameHelpers.getPlayerGameModel(
        game: _game(
          state: GameState.discussing,
          discussionEndsAt: DateTime.now().add(const Duration(seconds: 90)),
        ),
        player: _alice,
      );

      expect(discussing.discussionTimeRemaining, greaterThan(85));
      expect(discussing.discussionTimeRemaining, lessThanOrEqualTo(90));

      final playing = GameHelpers.getPlayerGameModel(
        game: _game(),
        player: _alice,
      );
      expect(playing.discussionTimeRemaining, 0);
    });

    test('treats an expired discussion deadline as zero', () {
      final model = GameHelpers.getPlayerGameModel(
        game: _game(
          state: GameState.discussing,
          discussionEndsAt: DateTime.now().subtract(const Duration(minutes: 1)),
        ),
        player: _alice,
      );

      expect(model.discussionTimeRemaining, 0);
    });

    test('reports whether the player has voted', () {
      final game = _game(state: GameState.voting, votes: const {'a': 'b'});

      expect(
        GameHelpers.getPlayerGameModel(game: game, player: _alice).hasVoted,
        isTrue,
      );
      expect(
        GameHelpers.getPlayerGameModel(game: game, player: _bob).hasVoted,
        isFalse,
      );
    });

    test('rejects a player who is not in the game', () {
      expect(
        () => GameHelpers.getPlayerGameModel(
          game: _game(),
          player: const PlayerModel(id: 'zz', nickname: 'zz', roomCode: '1'),
        ),
        throwsArgumentError,
      );
    });
  });

  group('canAct', () {
    test('is only true for the current turn during the playing phase', () {
      final game = _game();

      expect(GameHelpers.canAct(game, 'a'), isTrue);
      expect(GameHelpers.canAct(game, 'b'), isFalse);

      final nextTurn = game.copyWith(currentTurnIndex: 1);
      expect(GameHelpers.canAct(nextTurn, 'a'), isFalse);
      expect(GameHelpers.canAct(nextTurn, 'b'), isTrue);

      expect(
        GameHelpers.canAct(game.copyWith(state: GameState.voting), 'a'),
        isFalse,
      );
    });
  });
}
