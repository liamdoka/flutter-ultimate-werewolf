import 'package:test/test.dart';
import 'package:ultimate_server/utils/game_helpers.dart';
import 'package:ultimate_shared/models/game_card.dart';
import 'package:ultimate_shared/models/game_model.dart';

GameModel _game({
  required Map<String, GameCard> cards,
  required Map<String, String> votes,
}) {
  return GameModel(
    id: '123456',
    startCards: cards,
    votes: votes,
    state: GameState.voting,
  );
}

void main() {
  const cards = <String, GameCard>{
    'a': GameCard.bluSpy,
    'b': GameCard.soldier,
    'c': GameCard.soldier,
    'd': GameCard.soldier,
  };

  group('calculateWinner', () {
    test('the team wins when the voted-out player is a Blu Spy', () {
      final winner = GameHelpers.calculateWinner(
        _game(
          cards: cards,
          votes: const {'b': 'a', 'c': 'a', 'd': 'a', 'a': 'b'},
        ),
      );

      expect(winner, Winner.team);
    });

    test('the Blu Spy wins when the voted-out player is not a Blu Spy', () {
      final winner = GameHelpers.calculateWinner(
        _game(
          cards: cards,
          votes: const {'a': 'b', 'c': 'b', 'd': 'b', 'b': 'a'},
        ),
      );

      expect(winner, Winner.bluSpy);
    });

    test('uses the majority, not any vote for a spy', () {
      // Three votes for a soldier, one vote for the spy: the soldier is voted
      // out, so the Blu Spy wins.
      final winner = GameHelpers.calculateWinner(
        _game(
          cards: cards,
          votes: const {'b': 'c', 'c': 'c', 'd': 'c', 'a': 'a'},
        ),
      );

      expect(winner, Winner.bluSpy);
    });

    test('a tie means nobody is voted out and the Blu Spy wins', () {
      expect(
        GameHelpers.calculateWinner(
          _game(cards: cards, votes: const {'b': 'a', 'c': 'b'}),
        ),
        Winner.bluSpy,
      );
    });

    test('no votes means the Blu Spy wins', () {
      expect(
        GameHelpers.calculateWinner(_game(cards: cards, votes: const {})),
        Winner.bluSpy,
      );
    });

    test('votes for players outside the game are ignored for the result', () {
      final winner = GameHelpers.calculateWinner(
        _game(cards: cards, votes: const {'b': 'nobody', 'c': 'a', 'd': 'a'}),
      );

      expect(winner, Winner.team);
    });
  });
}
