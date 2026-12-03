import 'package:ultimate_shared/constants/durations.dart';

/// Phase durations for a game.
///
/// Defaults come from [UltimateDurations]; tests and local development can pass
/// shorter ones instead of waiting minutes for a phase to end.
class GameTimings {
  const GameTimings({
    this.discussion = UltimateDurations.discussionTime,
    this.voting = UltimateDurations.votingTime,
    this.lobbyCountdown = UltimateDurations.lobbyCountdown,
    this.disconnectGrace = UltimateDurations.disconnectGrace,
    this.offlineTurnSkip = UltimateDurations.offlineTurnSkip,
  });

  final Duration discussion;
  final Duration voting;
  final Duration lobbyCountdown;

  /// How long a disconnected player is kept in their lobby so they can
  /// reconnect before being removed.
  final Duration disconnectGrace;

  /// How long a turn waits for its players before being skipped when none of
  /// them are connected.
  final Duration offlineTurnSkip;
}
