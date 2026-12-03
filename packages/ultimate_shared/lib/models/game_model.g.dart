// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GameModel _$GameModelFromJson(Map<String, dynamic> json) => _GameModel(
  id: json['id'] as String,
  startCards:
      (json['startCards'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, $enumDecode(_$GameCardEnumMap, e)),
      ) ??
      const {},
  endCards:
      (json['endCards'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, $enumDecode(_$GameCardEnumMap, e)),
      ) ??
      const {},
  riverCards:
      (json['riverCards'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$GameCardEnumMap, e))
          .toList() ??
      const [],
  turns:
      (json['turns'] as List<dynamic>?)
          ?.map((e) => (e as List<dynamic>).map((e) => e as String).toSet())
          .toList() ??
      const [],
  votes:
      (json['votes'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const {},
  state:
      $enumDecodeNullable(_$GameStateEnumMap, json['state']) ??
      GameState.dealing,
  currentTurnIndex: (json['currentTurnIndex'] as num?)?.toInt() ?? 0,
  discussionEndsAt: json['discussionEndsAt'] == null
      ? null
      : DateTime.parse(json['discussionEndsAt'] as String),
  winner: $enumDecodeNullable(_$WinnerEnumMap, json['winner']),
);

Map<String, dynamic> _$GameModelToJson(
  _GameModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'startCards': instance.startCards.map(
    (k, e) => MapEntry(k, _$GameCardEnumMap[e]!),
  ),
  'endCards': instance.endCards.map(
    (k, e) => MapEntry(k, _$GameCardEnumMap[e]!),
  ),
  'riverCards': instance.riverCards.map((e) => _$GameCardEnumMap[e]!).toList(),
  'turns': instance.turns.map((e) => e.toList()).toList(),
  'votes': instance.votes,
  'state': _$GameStateEnumMap[instance.state]!,
  'currentTurnIndex': instance.currentTurnIndex,
  'discussionEndsAt': instance.discussionEndsAt?.toIso8601String(),
  'winner': _$WinnerEnumMap[instance.winner],
};

const _$GameCardEnumMap = {
  GameCard.soldier: 'soldier',
  GameCard.engineer: 'engineer',
  GameCard.medic: 'medic',
  GameCard.pyro: 'pyro',
  GameCard.scout: 'scout',
  GameCard.spy: 'spy',
  GameCard.demoman: 'demoman',
  GameCard.bluSpy: 'bluSpy',
  GameCard.unknown: 'unknown',
};

const _$GameStateEnumMap = {
  GameState.dealing: 'dealing',
  GameState.playing: 'playing',
  GameState.discussing: 'discussing',
  GameState.voting: 'voting',
  GameState.ended: 'ended',
};

const _$WinnerEnumMap = {Winner.team: 'team', Winner.bluSpy: 'bluSpy'};

_PlayerGameModel _$PlayerGameModelFromJson(Map<String, dynamic> json) =>
    _PlayerGameModel(
      gameId: json['gameId'] as String,
      playerId: json['playerId'] as String,
      playerCards:
          (json['playerCards'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, $enumDecode(_$GameCardEnumMap, e)),
          ) ??
          const {},
      riverCards:
          (json['riverCards'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$GameCardEnumMap, e))
              .toList() ??
          const [],
      state:
          $enumDecodeNullable(_$GameStateEnumMap, json['state']) ??
          GameState.dealing,
      isPlayerTurn: json['isPlayerTurn'] as bool? ?? false,
      discussionTimeRemaining:
          (json['discussionTimeRemaining'] as num?)?.toInt() ?? 0,
      hasVoted: json['hasVoted'] as bool? ?? false,
      winner: $enumDecodeNullable(_$WinnerEnumMap, json['winner']),
    );

Map<String, dynamic> _$PlayerGameModelToJson(
  _PlayerGameModel instance,
) => <String, dynamic>{
  'gameId': instance.gameId,
  'playerId': instance.playerId,
  'playerCards': instance.playerCards.map(
    (k, e) => MapEntry(k, _$GameCardEnumMap[e]!),
  ),
  'riverCards': instance.riverCards.map((e) => _$GameCardEnumMap[e]!).toList(),
  'state': _$GameStateEnumMap[instance.state]!,
  'isPlayerTurn': instance.isPlayerTurn,
  'discussionTimeRemaining': instance.discussionTimeRemaining,
  'hasVoted': instance.hasVoted,
  'winner': _$WinnerEnumMap[instance.winner],
};
