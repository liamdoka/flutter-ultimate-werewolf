import 'dart:async';

import 'package:stream_channel/stream_channel.dart';
import 'package:ultimate_shared/models/actions/action_model.dart';
import 'package:ultimate_shared/models/actions/game_action.dart';
import 'package:ultimate_shared/models/actions/server_action.dart';
import 'package:ultimate_shared/models/game_model.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// A [WebSocketChannel] that records what the server sends and lets a test push
/// messages back in, without a real socket.
///
/// `WebSocketChannel.id` is an extension over `hashCode`, so the id is derived
/// from the instance just like a real socket.
class FakeWebSocketChannel
    with StreamChannelMixin<dynamic>
    implements WebSocketChannel {
  FakeWebSocketChannel();

  final List<ActionModel> sent = [];
  final StreamController<dynamic> _incoming =
      StreamController<dynamic>.broadcast();
  late final _FakeWebSocketSink _sink = _FakeWebSocketSink(this);

  String get id => hashCode.toString();

  /// Sends [action] to the server as if the client had sent it.
  void receive(ActionModel action) => _incoming.add(action.toJson());

  /// Error messages the server sent to this socket.
  List<String> get errors => sent
      .where((action) => action.type == ActionType.server)
      .map((action) => ServerAction.fromJson(action.payload))
      .whereType<ServerError>()
      .map((error) => error.message)
      .toList();

  /// The most recent game projection the server sent to this socket.
  PlayerGameModel? get latestGame {
    for (final action in sent.reversed) {
      if (action.type != ActionType.game) continue;
      final game = GameAction.fromJson(action.payload);
      if (game is GameUpdateGame) return game.game;
    }
    return null;
  }

  @override
  Stream<dynamic> get stream => _incoming.stream;

  @override
  WebSocketSink get sink => _sink;

  @override
  Future<void> get ready => Future<void>.value();

  @override
  String? get protocol => null;

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;
}

class _FakeWebSocketSink implements WebSocketSink {
  _FakeWebSocketSink(this._channel);

  final FakeWebSocketChannel _channel;
  final Completer<void> _done = Completer<void>();

  @override
  void add(dynamic data) {
    _channel.sent.add(ActionModel.fromDynamic(data));
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<dynamic> stream) => stream.forEach(add);

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {
    if (!_done.isCompleted) _done.complete();
  }

  @override
  Future<void> get done => _done.future;
}
