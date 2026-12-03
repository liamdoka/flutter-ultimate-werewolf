import 'package:test/test.dart';
import 'package:ultimate_server/utils/game_helpers.dart';
import 'package:ultimate_shared/models/game_card.dart';
import 'package:ultimate_shared/models/lobby_model.dart';
import 'package:ultimate_shared/models/player_model.dart';

LobbyModel _lobby(int playerCount, {List<GameCard>? deck}) {
  return LobbyModel(
    id: '123456',
    deck: deck ?? const [],
    players: List.generate(
      playerCount,
      (i) => PlayerModel(id: 'p$i', nickname: 'p$i', roomCode: '123456'),
    ),
  );
}

int _bluSpiesIn(Map<String, GameCard> cards) =>
    cards.values.where((card) => card == GameCard.bluSpy).length;

void main() {
  group('createGameFromLobby', () {
    test('deals one card per player and exactly three river cards', () {
      for (final count in [2, 3, 5, 8]) {
        final game = GameHelpers.createGameFromLobby(_lobby(count));

        expect(game.startCards, hasLength(count), reason: '$count players');
        expect(game.riverCards, hasLength(3), reason: '$count players');
      }
    });

    test('uses the lobby deck when it is large enough', () {
      const deck = [
        GameCard.bluSpy,
        GameCard.engineer,
        GameCard.medic,
        GameCard.pyro,
        GameCard.scout,
        GameCard.spy,
      ];

      final game = GameHelpers.createGameFromLobby(_lobby(3, deck: deck));

      final dealt = [...game.startCards.values, ...game.riverCards];
      expect(dealt.toSet(), deck.toSet());
      expect(dealt, hasLength(deck.length));
    });

    test(
      'always deals exactly one Blu Spy to a player, never to the river',
      () {
        for (var run = 0; run < 25; run++) {
          final game = GameHelpers.createGameFromLobby(_lobby(6));

          expect(_bluSpiesIn(game.startCards), 1);
          expect(game.riverCards, isNot(contains(GameCard.bluSpy)));
        }
      },
    );

    test('ignores cards beyond the players and the river', () {
      final deck = [GameCard.bluSpy, ...List.filled(12, GameCard.soldier)];

      final game = GameHelpers.createGameFromLobby(_lobby(3, deck: deck));

      expect(game.startCards, hasLength(3));
      expect(game.riverCards, hasLength(3));
    });

    test('requires at least two players', () {
      expect(
        () => GameHelpers.createGameFromLobby(_lobby(1)),
        throwsArgumentError,
      );
    });

    test('rejects a deck without a Blu Spy', () {
      expect(
        () => GameHelpers.createGameFromLobby(
          _lobby(3, deck: List.filled(6, GameCard.soldier)),
        ),
        throwsArgumentError,
      );
    });

    test('turn order contains every player exactly once', () {
      final game = GameHelpers.createGameFromLobby(_lobby(5));
      final turnPlayers = game.turns.expand((turn) => turn).toList();

      expect(turnPlayers, hasLength(5));
      expect(turnPlayers.toSet(), game.startCards.keys.toSet());
    });
  });

  group('deckForPlayers', () {
    test('is exactly big enough for the players and the river', () {
      expect(GameHelpers.deckForPlayers(2), hasLength(5));
      expect(GameHelpers.deckForPlayers(6), hasLength(9));
      expect(GameHelpers.deckForPlayers(6), contains(GameCard.bluSpy));
    });
  });
}
