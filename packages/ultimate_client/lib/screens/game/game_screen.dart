import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_client/components/card_reveal_widget.dart';
import 'package:ultimate_client/components/timer_widget.dart';
import 'package:ultimate_client/components/vote_widget.dart';
import 'package:ultimate_client/constants/sizes.dart';
import 'package:ultimate_client/domain/client/client_provider.dart';
import 'package:ultimate_client/domain/game_provider.dart';
import 'package:ultimate_client/domain/lobby/lobby_provider.dart';
import 'package:ultimate_client/domain/player/player_provider.dart';
import 'package:ultimate_client/router/router.gr.dart';
import 'package:ultimate_client/screens/game/dialogs/dialogs.dart';
import 'package:ultimate_client/utils/theme_extensions.dart';
import 'package:ultimate_shared/models/game_card.dart';
import 'package:ultimate_shared/models/game_model.dart';
import 'package:ultimate_shared/models/lobby_model.dart';
import 'package:ultimate_shared/models/actions/game_action.dart';
import 'package:ultimate_shared/models/actions/server_action.dart';

@RoutePage()
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  @override
  Widget build(BuildContext context) {
    final client = ref.watch(clientProvider);
    final lobby = ref.watch(lobbyProvider);
    final game = ref.watch(gameProvider);

    if (client.isNotInLobby) {
      context.router.replaceAll([const LoginRoute()]);
      return const SizedBox.shrink();
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Column(
            spacing: BigSpacing.lg,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Spacer(),
                  Expanded(
                    flex: 4,
                    child: Text(
                      "Ultimate Werewolf",
                      style: context.fonts.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: lobby.admin == ref.watch(playerProvider).id
                        ? IconButton(
                            tooltip: 'Game options',
                            icon: const Icon(Icons.more_horiz),
                            onPressed: () => _showHostOptions(context, ref),
                          )
                        : null,
                  ),
                ],
              ),
              _buildGameStateBanner(context, game.state),
              Expanded(
                child: switch (game.state) {
                  GameState.dealing => _buildDealingState(
                    context,
                    ref,
                    game,
                    lobby,
                  ),
                  GameState.playing => _buildPlayingState(
                    context,
                    ref,
                    game,
                    lobby,
                  ),
                  GameState.discussing => _buildDiscussingState(
                    context,
                    ref,
                    game,
                    lobby,
                  ),
                  GameState.voting => _buildVotingState(
                    context,
                    ref,
                    game,
                    lobby,
                  ),
                  GameState.ended => _buildEndedState(
                    context,
                    ref,
                    game,
                    lobby,
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Host-only controls. Currently just "end the game and go back", which is
  /// the escape hatch when a game cannot be finished.
  Future<void> _showHostOptions(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("End this game?"),
        content: const Text("Everyone goes back to the lobby."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Keep playing"),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("End game"),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    ref
        .read(clientProvider.notifier)
        .sendServerAction(const ServerAction.cancelGame());
  }

  Widget _buildGameStateBanner(BuildContext context, GameState state) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer,
        borderRadius: Rounding.xs,
      ),
      child: Text(
        state.name.toUpperCase(),
        style: context.fonts.titleMedium,
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildDealingState(
    BuildContext context,
    WidgetRef ref,
    PlayerGameModel game,
    LobbyModel lobby,
  ) {
    final player = ref.watch(playerProvider);

    return Column(
      children: [
        Text("Waiting for players...", style: context.fonts.titleLarge),
        const SizedBox(height: Spacing.md),
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: game.playerCards.entries.map((entry) {
                final nickname = lobby.players
                    .firstWhereOrNull((p) => p.id == entry.key)
                    ?.nickname;
                if (nickname == null) return const SizedBox.shrink();
                final isSelf = player.nickname == nickname;
                return PlayerCard(
                  nickname: nickname,
                  card: isSelf ? entry.value : GameCard.unknown,
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayingState(
    BuildContext context,
    WidgetRef ref,
    PlayerGameModel game,
    LobbyModel lobby,
  ) {
    final player = ref.watch(playerProvider);
    final myCard = game.playerCards[player.nickname] ?? GameCard.unknown;

    return Column(
      children: [
        if (game.isPlayerTurn) ...[
          Text("Your Turn!", style: context.fonts.titleLarge),
          const SizedBox(height: Spacing.sm),
          Text(myCard.description, style: context.fonts.bodyMedium),
          const SizedBox(height: Spacing.md),
          _buildActionButtons(context, ref, game, myCard),
        ] else ...[
          Text("Waiting for other players...", style: context.fonts.titleLarge),
        ],
        const SizedBox(height: Spacing.md),
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: game.playerCards.entries.map((entry) {
                final nickname = lobby.players
                    .firstWhereOrNull((p) => p.id == entry.key)
                    ?.nickname;
                if (nickname == null) return const SizedBox.shrink();
                final isSelf = player.nickname == nickname;
                return PlayerCard(
                  nickname: nickname,
                  card: isSelf ? entry.value : GameCard.unknown,
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    PlayerGameModel game,
    GameCard myCard,
  ) {
    switch (myCard) {
      case GameCard.soldier:
        return ElevatedButton(
          onPressed: () {
            ref
                .read(clientProvider.notifier)
                .sendGameAction(const GameAction.endTurn());
          },
          child: const Text("End Turn"),
        );
      case GameCard.engineer:
        return _buildPlayerSelectButton(
          context,
          ref,
          "Swap with Player",
          game,
          (target) {
            ref
                .read(clientProvider.notifier)
                .sendGameAction(GameAction.swapWithPlayer(target));
          },
        );
      case GameCard.medic:
        return ElevatedButton(
          onPressed: () {
            ref
                .read(clientProvider.notifier)
                .sendGameAction(GameAction.checkCard(myCard));
          },
          child: const Text("Check Card"),
        );
      case GameCard.pyro:
        return _buildPyroButton(context, ref, game);
      case GameCard.scout:
        return _buildRiverCardButton(
          context,
          ref,
          "Look at 2 River Cards",
          game.riverCards,
          (index) {
            ref
                .read(clientProvider.notifier)
                .sendGameAction(GameAction.checkRiver({index, index + 1}));
          },
        );
      case GameCard.spy:
        return _buildPlayerSelectButton(
          context,
          ref,
          "Look at Player's Card",
          game,
          (target) {
            ref
                .read(clientProvider.notifier)
                .sendGameAction(GameAction.assumeForm(target));
          },
        );
      case GameCard.demoman:
        return _buildRiverCardButton(
          context,
          ref,
          "Swap with River Card",
          game.riverCards,
          (index) {
            ref
                .read(clientProvider.notifier)
                .sendGameAction(GameAction.swapWithRiver(index));
          },
          showCards: false,
        );
      case GameCard.bluSpy:
        return _buildRiverCardButton(
          context,
          ref,
          "Look at River Card",
          game.riverCards,
          (index) {
            ref
                .read(clientProvider.notifier)
                .sendGameAction(GameAction.checkRiver({index}));
          },
        );
      case GameCard.unknown:
        return const SizedBox.shrink();
    }
  }

  Widget _buildPlayerSelectButton(
    BuildContext context,
    WidgetRef ref,
    String label,
    PlayerGameModel game,
    void Function(String) onSelected,
  ) {
    final player = ref.watch(playerProvider);
    final lobby = ref.watch(lobbyProvider);

    return ElevatedButton(
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (context) => PlayerSelectDialog(
            title: label,
            players: lobby.players
                .where((p) => p.id != player.id)
                .map(
                  (p) =>
                      PlayerSelectOption(playerId: p.id, nickname: p.nickname),
                )
                .toList(),
            onSelected: onSelected,
            onCancel: () => Navigator.of(context).pop(),
          ),
        );
      },
      child: Text(label),
    );
  }

  Widget _buildPyroButton(
    BuildContext context,
    WidgetRef ref,
    PlayerGameModel game,
  ) {
    final player = ref.watch(playerProvider);
    final lobby = ref.watch(lobbyProvider);

    return ElevatedButton(
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (context) => PlayerSelectDialog(
            title: "Swap Players (Select first)",
            players: lobby.players
                .where((p) => p.id != player.id)
                .map(
                  (p) =>
                      PlayerSelectOption(playerId: p.id, nickname: p.nickname),
                )
                .toList(),
            onSelected: (first) {
              Navigator.of(context).pop();
              showDialog<void>(
                context: context,
                builder: (context) => PlayerSelectDialog(
                  title: "Swap Players (Select second)",
                  players: lobby.players
                      .where((p) => p.id != player.id && p.id != first)
                      .map(
                        (p) => PlayerSelectOption(
                          playerId: p.id,
                          nickname: p.nickname,
                        ),
                      )
                      .toList(),
                  onSelected: (second) {
                    ref
                        .read(clientProvider.notifier)
                        .sendGameAction(
                          GameAction.swapOtherPlayers({first, second}),
                        );
                  },
                  onCancel: () => Navigator.of(context).pop(),
                ),
              );
            },
            onCancel: () => Navigator.of(context).pop(),
          ),
        );
      },
      child: const Text("Swap Two Players"),
    );
  }

  Widget _buildRiverCardButton(
    BuildContext context,
    WidgetRef ref,
    String label,
    List<GameCard> riverCards,
    void Function(int) onSelected, {
    bool showCards = true,
  }) {
    if (riverCards.isEmpty) {
      return const SizedBox.shrink();
    }

    return ElevatedButton(
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (context) => RiverCardSelectDialog(
            title: label,
            riverCards: riverCards,
            showCards: showCards,
            onSelected: onSelected,
            onCancel: () => Navigator.of(context).pop(),
          ),
        );
      },
      child: Text(label),
    );
  }

  Widget _buildDiscussingState(
    BuildContext context,
    WidgetRef ref,
    PlayerGameModel game,
    LobbyModel lobby,
  ) {
    return Column(
      children: [
        Text("Time to discuss!", style: context.fonts.titleLarge),
        const SizedBox(height: Spacing.md),
        const TimerWidget(),
        const SizedBox(height: Spacing.lg),
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: game.playerCards.entries.map((entry) {
                final nickname = lobby.players
                    .firstWhereOrNull((p) => p.id == entry.key)
                    ?.nickname;
                if (nickname == null) return const SizedBox.shrink();
                return PlayerCard(nickname: nickname, card: GameCard.unknown);
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVotingState(
    BuildContext context,
    WidgetRef ref,
    PlayerGameModel game,
    LobbyModel lobby,
  ) {
    return Column(
      children: [
        const VoteWidget(),
        const SizedBox(height: Spacing.lg),
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: game.playerCards.entries.map((entry) {
                final nickname = lobby.players
                    .firstWhereOrNull((p) => p.id == entry.key)
                    ?.nickname;
                if (nickname == null) return const SizedBox.shrink();
                return PlayerCard(nickname: nickname, card: GameCard.unknown);
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEndedState(
    BuildContext context,
    WidgetRef ref,
    PlayerGameModel game,
    LobbyModel lobby,
  ) {
    final isHost = lobby.admin == ref.watch(playerProvider).id;

    return Column(
      children: [
        Text(
          game.winner == Winner.team ? "Team Wins!" : "Blu Spy Wins!",
          style: context.fonts.displayMedium,
        ),
        const SizedBox(height: Spacing.md),
        if (isHost)
          FilledButton.icon(
            onPressed: () => ref
                .read(clientProvider.notifier)
                .sendServerAction(const ServerAction.playAgain()),
            icon: const Icon(Icons.replay),
            label: const Text("Play again"),
          )
        else
          Text(
            "Waiting for the host to start another game…",
            style: context.fonts.bodyMedium,
          ),
        const SizedBox(height: Spacing.lg),
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: game.playerCards.entries.map((entry) {
                final nickname = lobby.players
                    .firstWhereOrNull((p) => p.id == entry.key)
                    ?.nickname;
                if (nickname == null) return const SizedBox.shrink();
                return _RevealedCard(nickname: nickname, card: entry.value);
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _RevealedCard extends StatelessWidget {
  final String nickname;
  final GameCard card;

  const _RevealedCard({required this.nickname, required this.card});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(nickname, style: context.fonts.titleSmall),
        const SizedBox(height: Spacing.xs),
        CardRevealWidget(card: card),
      ],
    );
  }
}

class PlayerCard extends ConsumerWidget {
  final String nickname;
  final GameCard card;

  const PlayerCard({super.key, required this.nickname, required this.card});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelf = ref.watch(playerProvider).nickname == nickname;

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer,
        borderRadius: Rounding.xs,
        border: isSelf
            ? Border.all(color: context.colors.primaryContainer, width: 2)
            : null,
      ),
      padding: const EdgeInsets.all(Spacing.xs),
      child: Column(
        spacing: Spacing.sm,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(nickname, style: context.fonts.titleLarge),
          Container(
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHigh,
              borderRadius: Rounding.xxs,
            ),
            height: 96,
            width: 72,
            child: Center(
              child: Text(card.name, style: context.fonts.titleMedium),
            ),
          ),
        ],
      ),
    );
  }
}
