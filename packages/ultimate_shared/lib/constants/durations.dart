abstract class UltimateDurations {
  static const lobbyCountdown = Duration(seconds: 3);
  static const discussionTime = Duration(seconds: 120);
  static const votingTime = Duration(seconds: 60);

  /// How long a disconnected player is kept in their lobby so they can come
  /// back before being removed.
  static const disconnectGrace = Duration(seconds: 60);

  /// How long a turn waits for its players before being skipped when none of
  /// them are connected.
  static const offlineTurnSkip = Duration(seconds: 30);
}
