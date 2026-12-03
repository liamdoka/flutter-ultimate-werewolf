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
  });

  final Duration discussion;
  final Duration voting;
  final Duration lobbyCountdown;
}
