// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GameModel {

 String get id; Map<String, GameCard> get startCards; Map<String, GameCard> get endCards; List<GameCard> get riverCards; List<Set<String>> get turns; Map<String, String> get votes; GameState get state; int get currentTurnIndex;/// When the discussion phase ends. Null outside of `discussing`.
 DateTime? get discussionEndsAt;/// Set once the game reaches `ended`.
 Winner? get winner;
/// Create a copy of GameModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameModelCopyWith<GameModel> get copyWith => _$GameModelCopyWithImpl<GameModel>(this as GameModel, _$identity);

  /// Serializes this GameModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GameModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameModel&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.startCards, _this.startCards)&&const DeepCollectionEquality().equals(other.endCards, _this.endCards)&&const DeepCollectionEquality().equals(other.riverCards, _this.riverCards)&&const DeepCollectionEquality().equals(other.turns, _this.turns)&&const DeepCollectionEquality().equals(other.votes, _this.votes)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.currentTurnIndex, _this.currentTurnIndex) || other.currentTurnIndex == _this.currentTurnIndex)&&(identical(other.discussionEndsAt, _this.discussionEndsAt) || other.discussionEndsAt == _this.discussionEndsAt)&&(identical(other.winner, _this.winner) || other.winner == _this.winner));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GameModel;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.startCards),const DeepCollectionEquality().hash(_this.endCards),const DeepCollectionEquality().hash(_this.riverCards),const DeepCollectionEquality().hash(_this.turns),const DeepCollectionEquality().hash(_this.votes),_this.state,_this.currentTurnIndex,_this.discussionEndsAt,_this.winner);
}

@override
String toString() {
  final _this = this as GameModel;
  return 'GameModel(id: ${_this.id}, startCards: ${_this.startCards}, endCards: ${_this.endCards}, riverCards: ${_this.riverCards}, turns: ${_this.turns}, votes: ${_this.votes}, state: ${_this.state}, currentTurnIndex: ${_this.currentTurnIndex}, discussionEndsAt: ${_this.discussionEndsAt}, winner: ${_this.winner})';
}


}

/// @nodoc
abstract mixin class $GameModelCopyWith<$Res>  {
  factory $GameModelCopyWith(GameModel value, $Res Function(GameModel) _then) = _$GameModelCopyWithImpl;
@useResult
$Res call({
 String id, Map<String, GameCard> startCards, Map<String, GameCard> endCards, List<GameCard> riverCards, List<Set<String>> turns, Map<String, String> votes, GameState state, int currentTurnIndex, DateTime? discussionEndsAt, Winner? winner
});




}
/// @nodoc
class _$GameModelCopyWithImpl<$Res>
    implements $GameModelCopyWith<$Res> {
  _$GameModelCopyWithImpl(this._self, this._then);

  final GameModel _self;
  final $Res Function(GameModel) _then;

/// Create a copy of GameModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? startCards = null,Object? endCards = null,Object? riverCards = null,Object? turns = null,Object? votes = null,Object? state = null,Object? currentTurnIndex = null,Object? discussionEndsAt = freezed,Object? winner = freezed,}) {
  return _then(GameModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startCards: null == startCards ? _self.startCards : startCards // ignore: cast_nullable_to_non_nullable
as Map<String, GameCard>,endCards: null == endCards ? _self.endCards : endCards // ignore: cast_nullable_to_non_nullable
as Map<String, GameCard>,riverCards: null == riverCards ? _self.riverCards : riverCards // ignore: cast_nullable_to_non_nullable
as List<GameCard>,turns: null == turns ? _self.turns : turns // ignore: cast_nullable_to_non_nullable
as List<Set<String>>,votes: null == votes ? _self.votes : votes // ignore: cast_nullable_to_non_nullable
as Map<String, String>,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as GameState,currentTurnIndex: null == currentTurnIndex ? _self.currentTurnIndex : currentTurnIndex // ignore: cast_nullable_to_non_nullable
as int,discussionEndsAt: freezed == discussionEndsAt ? _self.discussionEndsAt : discussionEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,winner: freezed == winner ? _self.winner : winner // ignore: cast_nullable_to_non_nullable
as Winner?,
  ));
}

}


/// Adds pattern-matching-related methods to [GameModel].
extension GameModelPatterns on GameModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameModel value)  $default,){
final _that = this;
switch (_that) {
case _GameModel():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameModel value)?  $default,){
final _that = this;
switch (_that) {
case _GameModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  Map<String, GameCard> startCards,  Map<String, GameCard> endCards,  List<GameCard> riverCards,  List<Set<String>> turns,  Map<String, String> votes,  GameState state,  int currentTurnIndex,  DateTime? discussionEndsAt,  Winner? winner)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameModel() when $default != null:
return $default(_that.id,_that.startCards,_that.endCards,_that.riverCards,_that.turns,_that.votes,_that.state,_that.currentTurnIndex,_that.discussionEndsAt,_that.winner);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  Map<String, GameCard> startCards,  Map<String, GameCard> endCards,  List<GameCard> riverCards,  List<Set<String>> turns,  Map<String, String> votes,  GameState state,  int currentTurnIndex,  DateTime? discussionEndsAt,  Winner? winner)  $default,) {final _that = this;
switch (_that) {
case _GameModel():
return $default(_that.id,_that.startCards,_that.endCards,_that.riverCards,_that.turns,_that.votes,_that.state,_that.currentTurnIndex,_that.discussionEndsAt,_that.winner);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  Map<String, GameCard> startCards,  Map<String, GameCard> endCards,  List<GameCard> riverCards,  List<Set<String>> turns,  Map<String, String> votes,  GameState state,  int currentTurnIndex,  DateTime? discussionEndsAt,  Winner? winner)?  $default,) {final _that = this;
switch (_that) {
case _GameModel() when $default != null:
return $default(_that.id,_that.startCards,_that.endCards,_that.riverCards,_that.turns,_that.votes,_that.state,_that.currentTurnIndex,_that.discussionEndsAt,_that.winner);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GameModel implements GameModel {
  const _GameModel({required this.id,  Map<String, GameCard> startCards = const {},  Map<String, GameCard> endCards = const {},  List<GameCard> riverCards = const [],  List<Set<String>> turns = const [],  Map<String, String> votes = const {}, this.state = GameState.dealing, this.currentTurnIndex = 0, this.discussionEndsAt, this.winner}): _startCards = startCards,_endCards = endCards,_riverCards = riverCards,_turns = turns,_votes = votes;
  factory _GameModel.fromJson(Map<String, dynamic> json) => _$GameModelFromJson(json);

@override final  String id;
 final  Map<String, GameCard> _startCards;
@override@JsonKey() Map<String, GameCard> get startCards {
  if (_startCards is EqualUnmodifiableMapView) return _startCards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_startCards);
}

 final  Map<String, GameCard> _endCards;
@override@JsonKey() Map<String, GameCard> get endCards {
  if (_endCards is EqualUnmodifiableMapView) return _endCards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_endCards);
}

 final  List<GameCard> _riverCards;
@override@JsonKey() List<GameCard> get riverCards {
  if (_riverCards is EqualUnmodifiableListView) return _riverCards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_riverCards);
}

 final  List<Set<String>> _turns;
@override@JsonKey() List<Set<String>> get turns {
  if (_turns is EqualUnmodifiableListView) return _turns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_turns);
}

 final  Map<String, String> _votes;
@override@JsonKey() Map<String, String> get votes {
  if (_votes is EqualUnmodifiableMapView) return _votes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_votes);
}

@override@JsonKey() final  GameState state;
@override@JsonKey() final  int currentTurnIndex;
/// When the discussion phase ends. Null outside of `discussing`.
@override final  DateTime? discussionEndsAt;
/// Set once the game reaches `ended`.
@override final  Winner? winner;

/// Create a copy of GameModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameModelCopyWith<_GameModel> get copyWith => __$GameModelCopyWithImpl<_GameModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GameModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameModel&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.startCards, _startCards)&&const DeepCollectionEquality().equals(other.endCards, _endCards)&&const DeepCollectionEquality().equals(other.riverCards, _riverCards)&&const DeepCollectionEquality().equals(other.turns, _turns)&&const DeepCollectionEquality().equals(other.votes, _votes)&&(identical(other.state, state) || other.state == state)&&(identical(other.currentTurnIndex, currentTurnIndex) || other.currentTurnIndex == currentTurnIndex)&&(identical(other.discussionEndsAt, discussionEndsAt) || other.discussionEndsAt == discussionEndsAt)&&(identical(other.winner, winner) || other.winner == winner));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_startCards),const DeepCollectionEquality().hash(_endCards),const DeepCollectionEquality().hash(_riverCards),const DeepCollectionEquality().hash(_turns),const DeepCollectionEquality().hash(_votes),state,currentTurnIndex,discussionEndsAt,winner);
}

@override
String toString() {
    return 'GameModel(id: $id, startCards: $startCards, endCards: $endCards, riverCards: $riverCards, turns: $turns, votes: $votes, state: $state, currentTurnIndex: $currentTurnIndex, discussionEndsAt: $discussionEndsAt, winner: $winner)';
}


}

/// @nodoc
abstract mixin class _$GameModelCopyWith<$Res> implements $GameModelCopyWith<$Res> {
  factory _$GameModelCopyWith(_GameModel value, $Res Function(_GameModel) _then) = __$GameModelCopyWithImpl;
@override @useResult
$Res call({
 String id, Map<String, GameCard> startCards, Map<String, GameCard> endCards, List<GameCard> riverCards, List<Set<String>> turns, Map<String, String> votes, GameState state, int currentTurnIndex, DateTime? discussionEndsAt, Winner? winner
});




}
/// @nodoc
class __$GameModelCopyWithImpl<$Res>
    implements _$GameModelCopyWith<$Res> {
  __$GameModelCopyWithImpl(this._self, this._then);

  final _GameModel _self;
  final $Res Function(_GameModel) _then;

/// Create a copy of GameModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? startCards = null,Object? endCards = null,Object? riverCards = null,Object? turns = null,Object? votes = null,Object? state = null,Object? currentTurnIndex = null,Object? discussionEndsAt = freezed,Object? winner = freezed,}) {
  return _then(_GameModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startCards: null == startCards ? _self._startCards : startCards // ignore: cast_nullable_to_non_nullable
as Map<String, GameCard>,endCards: null == endCards ? _self._endCards : endCards // ignore: cast_nullable_to_non_nullable
as Map<String, GameCard>,riverCards: null == riverCards ? _self._riverCards : riverCards // ignore: cast_nullable_to_non_nullable
as List<GameCard>,turns: null == turns ? _self._turns : turns // ignore: cast_nullable_to_non_nullable
as List<Set<String>>,votes: null == votes ? _self._votes : votes // ignore: cast_nullable_to_non_nullable
as Map<String, String>,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as GameState,currentTurnIndex: null == currentTurnIndex ? _self.currentTurnIndex : currentTurnIndex // ignore: cast_nullable_to_non_nullable
as int,discussionEndsAt: freezed == discussionEndsAt ? _self.discussionEndsAt : discussionEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,winner: freezed == winner ? _self.winner : winner // ignore: cast_nullable_to_non_nullable
as Winner?,
  ));
}


}


/// @nodoc
mixin _$PlayerGameModel {

 String get gameId; String get playerId; Map<String, GameCard> get playerCards; List<GameCard> get riverCards; GameState get state; bool get isPlayerTurn; int get discussionTimeRemaining; bool get hasVoted; Winner? get winner;
/// Create a copy of PlayerGameModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerGameModelCopyWith<PlayerGameModel> get copyWith => _$PlayerGameModelCopyWithImpl<PlayerGameModel>(this as PlayerGameModel, _$identity);

  /// Serializes this PlayerGameModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlayerGameModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerGameModel&&(identical(other.gameId, _this.gameId) || other.gameId == _this.gameId)&&(identical(other.playerId, _this.playerId) || other.playerId == _this.playerId)&&const DeepCollectionEquality().equals(other.playerCards, _this.playerCards)&&const DeepCollectionEquality().equals(other.riverCards, _this.riverCards)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.isPlayerTurn, _this.isPlayerTurn) || other.isPlayerTurn == _this.isPlayerTurn)&&(identical(other.discussionTimeRemaining, _this.discussionTimeRemaining) || other.discussionTimeRemaining == _this.discussionTimeRemaining)&&(identical(other.hasVoted, _this.hasVoted) || other.hasVoted == _this.hasVoted)&&(identical(other.winner, _this.winner) || other.winner == _this.winner));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlayerGameModel;
  return Object.hash(runtimeType,_this.gameId,_this.playerId,const DeepCollectionEquality().hash(_this.playerCards),const DeepCollectionEquality().hash(_this.riverCards),_this.state,_this.isPlayerTurn,_this.discussionTimeRemaining,_this.hasVoted,_this.winner);
}

@override
String toString() {
  final _this = this as PlayerGameModel;
  return 'PlayerGameModel(gameId: ${_this.gameId}, playerId: ${_this.playerId}, playerCards: ${_this.playerCards}, riverCards: ${_this.riverCards}, state: ${_this.state}, isPlayerTurn: ${_this.isPlayerTurn}, discussionTimeRemaining: ${_this.discussionTimeRemaining}, hasVoted: ${_this.hasVoted}, winner: ${_this.winner})';
}


}

/// @nodoc
abstract mixin class $PlayerGameModelCopyWith<$Res>  {
  factory $PlayerGameModelCopyWith(PlayerGameModel value, $Res Function(PlayerGameModel) _then) = _$PlayerGameModelCopyWithImpl;
@useResult
$Res call({
 String gameId, String playerId, Map<String, GameCard> playerCards, List<GameCard> riverCards, GameState state, bool isPlayerTurn, int discussionTimeRemaining, bool hasVoted, Winner? winner
});




}
/// @nodoc
class _$PlayerGameModelCopyWithImpl<$Res>
    implements $PlayerGameModelCopyWith<$Res> {
  _$PlayerGameModelCopyWithImpl(this._self, this._then);

  final PlayerGameModel _self;
  final $Res Function(PlayerGameModel) _then;

/// Create a copy of PlayerGameModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gameId = null,Object? playerId = null,Object? playerCards = null,Object? riverCards = null,Object? state = null,Object? isPlayerTurn = null,Object? discussionTimeRemaining = null,Object? hasVoted = null,Object? winner = freezed,}) {
  return _then(PlayerGameModel(
gameId: null == gameId ? _self.gameId : gameId // ignore: cast_nullable_to_non_nullable
as String,playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,playerCards: null == playerCards ? _self.playerCards : playerCards // ignore: cast_nullable_to_non_nullable
as Map<String, GameCard>,riverCards: null == riverCards ? _self.riverCards : riverCards // ignore: cast_nullable_to_non_nullable
as List<GameCard>,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as GameState,isPlayerTurn: null == isPlayerTurn ? _self.isPlayerTurn : isPlayerTurn // ignore: cast_nullable_to_non_nullable
as bool,discussionTimeRemaining: null == discussionTimeRemaining ? _self.discussionTimeRemaining : discussionTimeRemaining // ignore: cast_nullable_to_non_nullable
as int,hasVoted: null == hasVoted ? _self.hasVoted : hasVoted // ignore: cast_nullable_to_non_nullable
as bool,winner: freezed == winner ? _self.winner : winner // ignore: cast_nullable_to_non_nullable
as Winner?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlayerGameModel].
extension PlayerGameModelPatterns on PlayerGameModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerGameModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerGameModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerGameModel value)  $default,){
final _that = this;
switch (_that) {
case _PlayerGameModel():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerGameModel value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerGameModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String gameId,  String playerId,  Map<String, GameCard> playerCards,  List<GameCard> riverCards,  GameState state,  bool isPlayerTurn,  int discussionTimeRemaining,  bool hasVoted,  Winner? winner)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerGameModel() when $default != null:
return $default(_that.gameId,_that.playerId,_that.playerCards,_that.riverCards,_that.state,_that.isPlayerTurn,_that.discussionTimeRemaining,_that.hasVoted,_that.winner);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String gameId,  String playerId,  Map<String, GameCard> playerCards,  List<GameCard> riverCards,  GameState state,  bool isPlayerTurn,  int discussionTimeRemaining,  bool hasVoted,  Winner? winner)  $default,) {final _that = this;
switch (_that) {
case _PlayerGameModel():
return $default(_that.gameId,_that.playerId,_that.playerCards,_that.riverCards,_that.state,_that.isPlayerTurn,_that.discussionTimeRemaining,_that.hasVoted,_that.winner);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String gameId,  String playerId,  Map<String, GameCard> playerCards,  List<GameCard> riverCards,  GameState state,  bool isPlayerTurn,  int discussionTimeRemaining,  bool hasVoted,  Winner? winner)?  $default,) {final _that = this;
switch (_that) {
case _PlayerGameModel() when $default != null:
return $default(_that.gameId,_that.playerId,_that.playerCards,_that.riverCards,_that.state,_that.isPlayerTurn,_that.discussionTimeRemaining,_that.hasVoted,_that.winner);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlayerGameModel implements PlayerGameModel {
  const _PlayerGameModel({required this.gameId, required this.playerId,  Map<String, GameCard> playerCards = const {},  List<GameCard> riverCards = const [], this.state = GameState.dealing, this.isPlayerTurn = false, this.discussionTimeRemaining = 0, this.hasVoted = false, this.winner}): _playerCards = playerCards,_riverCards = riverCards;
  factory _PlayerGameModel.fromJson(Map<String, dynamic> json) => _$PlayerGameModelFromJson(json);

@override final  String gameId;
@override final  String playerId;
 final  Map<String, GameCard> _playerCards;
@override@JsonKey() Map<String, GameCard> get playerCards {
  if (_playerCards is EqualUnmodifiableMapView) return _playerCards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_playerCards);
}

 final  List<GameCard> _riverCards;
@override@JsonKey() List<GameCard> get riverCards {
  if (_riverCards is EqualUnmodifiableListView) return _riverCards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_riverCards);
}

@override@JsonKey() final  GameState state;
@override@JsonKey() final  bool isPlayerTurn;
@override@JsonKey() final  int discussionTimeRemaining;
@override@JsonKey() final  bool hasVoted;
@override final  Winner? winner;

/// Create a copy of PlayerGameModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerGameModelCopyWith<_PlayerGameModel> get copyWith => __$PlayerGameModelCopyWithImpl<_PlayerGameModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlayerGameModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerGameModel&&(identical(other.gameId, gameId) || other.gameId == gameId)&&(identical(other.playerId, playerId) || other.playerId == playerId)&&const DeepCollectionEquality().equals(other.playerCards, _playerCards)&&const DeepCollectionEquality().equals(other.riverCards, _riverCards)&&(identical(other.state, state) || other.state == state)&&(identical(other.isPlayerTurn, isPlayerTurn) || other.isPlayerTurn == isPlayerTurn)&&(identical(other.discussionTimeRemaining, discussionTimeRemaining) || other.discussionTimeRemaining == discussionTimeRemaining)&&(identical(other.hasVoted, hasVoted) || other.hasVoted == hasVoted)&&(identical(other.winner, winner) || other.winner == winner));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,gameId,playerId,const DeepCollectionEquality().hash(_playerCards),const DeepCollectionEquality().hash(_riverCards),state,isPlayerTurn,discussionTimeRemaining,hasVoted,winner);
}

@override
String toString() {
    return 'PlayerGameModel(gameId: $gameId, playerId: $playerId, playerCards: $playerCards, riverCards: $riverCards, state: $state, isPlayerTurn: $isPlayerTurn, discussionTimeRemaining: $discussionTimeRemaining, hasVoted: $hasVoted, winner: $winner)';
}


}

/// @nodoc
abstract mixin class _$PlayerGameModelCopyWith<$Res> implements $PlayerGameModelCopyWith<$Res> {
  factory _$PlayerGameModelCopyWith(_PlayerGameModel value, $Res Function(_PlayerGameModel) _then) = __$PlayerGameModelCopyWithImpl;
@override @useResult
$Res call({
 String gameId, String playerId, Map<String, GameCard> playerCards, List<GameCard> riverCards, GameState state, bool isPlayerTurn, int discussionTimeRemaining, bool hasVoted, Winner? winner
});




}
/// @nodoc
class __$PlayerGameModelCopyWithImpl<$Res>
    implements _$PlayerGameModelCopyWith<$Res> {
  __$PlayerGameModelCopyWithImpl(this._self, this._then);

  final _PlayerGameModel _self;
  final $Res Function(_PlayerGameModel) _then;

/// Create a copy of PlayerGameModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gameId = null,Object? playerId = null,Object? playerCards = null,Object? riverCards = null,Object? state = null,Object? isPlayerTurn = null,Object? discussionTimeRemaining = null,Object? hasVoted = null,Object? winner = freezed,}) {
  return _then(_PlayerGameModel(
gameId: null == gameId ? _self.gameId : gameId // ignore: cast_nullable_to_non_nullable
as String,playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,playerCards: null == playerCards ? _self._playerCards : playerCards // ignore: cast_nullable_to_non_nullable
as Map<String, GameCard>,riverCards: null == riverCards ? _self._riverCards : riverCards // ignore: cast_nullable_to_non_nullable
as List<GameCard>,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as GameState,isPlayerTurn: null == isPlayerTurn ? _self.isPlayerTurn : isPlayerTurn // ignore: cast_nullable_to_non_nullable
as bool,discussionTimeRemaining: null == discussionTimeRemaining ? _self.discussionTimeRemaining : discussionTimeRemaining // ignore: cast_nullable_to_non_nullable
as int,hasVoted: null == hasVoted ? _self.hasVoted : hasVoted // ignore: cast_nullable_to_non_nullable
as bool,winner: freezed == winner ? _self.winner : winner // ignore: cast_nullable_to_non_nullable
as Winner?,
  ));
}


}

// dart format on
