import 'package:flutter/material.dart';
import 'package:ultimate_shared/models/game_card.dart';

class RiverCardSelectDialog extends StatelessWidget {
  final String title;
  final List<GameCard> riverCards;
  final void Function(int index) onSelected;
  final VoidCallback? onCancel;
  final bool showCards;

  const RiverCardSelectDialog({
    super.key,
    required this.title,
    required this.riverCards,
    required this.onSelected,
    this.onCancel,
    this.showCards = true,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 300,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(riverCards.length, (index) {
            return GestureDetector(
              onTap: () => onSelected(index),
              child: Container(
                width: 72,
                height: 96,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                ),
                child: Center(
                  child: showCards
                      ? Text(riverCards[index].name)
                      : const Text("?"),
                ),
              ),
            );
          }),
        ),
      ),
      actions: [
        if (onCancel != null)
          TextButton(onPressed: onCancel, child: const Text("Cancel")),
      ],
    );
  }
}
