import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_client/constants/sizes.dart';
import 'package:ultimate_client/domain/client/client_provider.dart';
import 'package:ultimate_client/domain/game_provider.dart';
import 'package:ultimate_client/domain/lobby/lobby_provider.dart';
import 'package:ultimate_client/domain/player/player_provider.dart';
import 'package:ultimate_shared/models/actions/game_action.dart';

class VoteWidget extends ConsumerWidget {
  const VoteWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final lobby = ref.watch(lobbyProvider);
    final player = ref.watch(playerProvider);
    final hasVoted = game.hasVoted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: Spacing.md,
      children: [
        if (hasVoted)
          Container(
            padding: const EdgeInsets.all(Spacing.md),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
            child: Text(
              "Vote submitted!",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          )
        else
          Text(
            "Select who you think is the Blu Spy:",
            style: Theme.of(context).textTheme.titleMedium,
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: lobby.players.where((p) => p.id != player.id).map((player) {
            return _VoteButton(
              nickname: player.nickname,
              isDisabled: hasVoted,
              onPressed: hasVoted
                  ? null
                  : () {
                      ref.read(gameProvider.notifier).setHasVoted(true);
                      ref
                          .read(clientProvider.notifier)
                          .sendGameAction(GameAction.vote(player.id));
                    },
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _VoteButton extends StatelessWidget {
  final String nickname;
  final bool isDisabled;
  final VoidCallback? onPressed;

  const _VoteButton({
    required this.nickname,
    required this.isDisabled,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.md,
        ),
      ),
      child: Text(nickname),
    );
  }
}
