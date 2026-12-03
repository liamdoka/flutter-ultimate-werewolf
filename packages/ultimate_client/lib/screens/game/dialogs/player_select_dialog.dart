import 'package:flutter/material.dart';

class PlayerSelectDialog extends StatelessWidget {
  final String title;
  final List<PlayerSelectOption> players;
  final void Function(String playerId) onSelected;
  final VoidCallback? onCancel;

  const PlayerSelectDialog({
    super.key,
    required this.title,
    required this.players,
    required this.onSelected,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 300,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: players.length,
          itemBuilder: (context, index) {
            final player = players[index];
            return ListTile(
              title: Text(player.nickname),
              subtitle: player.isSelf ? const Text("(You)") : null,
              onTap: player.isDisabled
                  ? null
                  : () => onSelected(player.playerId),
              enabled: !player.isDisabled,
            );
          },
        ),
      ),
      actions: [
        if (onCancel != null)
          TextButton(onPressed: onCancel, child: const Text("Cancel")),
      ],
    );
  }
}

class PlayerSelectOption {
  final String playerId;
  final String nickname;
  final bool isSelf;
  final bool isDisabled;

  const PlayerSelectOption({
    required this.playerId,
    required this.nickname,
    this.isSelf = false,
    this.isDisabled = false,
  });
}
