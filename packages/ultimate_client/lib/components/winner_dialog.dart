import 'package:flutter/material.dart';
import 'package:ultimate_client/constants/sizes.dart';
import 'package:ultimate_shared/models/game_model.dart';

class WinnerDialog extends StatelessWidget {
  final Winner winner;
  final VoidCallback? onPlayAgain;

  const WinnerDialog({super.key, required this.winner, this.onPlayAgain});

  @override
  Widget build(BuildContext context) {
    final isTeamWin = winner == Winner.team;

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isTeamWin ? Icons.emoji_events : Icons.warning,
              size: 64,
              color: isTeamWin
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: Spacing.md),
            Text(
              isTeamWin ? "Team Wins!" : "Blu Spy Wins!",
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: Spacing.lg),
            if (onPlayAgain != null)
              ElevatedButton(
                onPressed: onPlayAgain,
                child: const Text("Play Again"),
              ),
          ],
        ),
      ),
    );
  }
}
