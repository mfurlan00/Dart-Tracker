import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import '../../core/strings.dart';
import '../../core/utils.dart';
import '../../data/models/match.dart';
import '../../data/models/player.dart';
import '../../data/models/stats.dart';
import '../../data/repositories/matches_repo.dart';
import '../../data/repositories/players_repo.dart';
import '../new_match/new_match_wizard_page.dart';

class PlayerDetailPageArgs {
  const PlayerDetailPageArgs({required this.playerId});
  final String playerId;
}

class PlayerDetailPage extends ConsumerWidget {
  const PlayerDetailPage({super.key, required this.args});

  static const String routeName = '/players/detail';

  final PlayerDetailPageArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final player = ref.watch(playerProvider(args.playerId));
    final matches = ref.watch(matchesStreamProvider).maybeWhen(
          data: (data) => data
              .where((match) => match.playerIds.contains(args.playerId))
              .toList(),
          orElse: () => const <Match>[],
        );
    final repo = ref.watch(matchesRepositoryProvider);
    final stats = repo.computeStatsForPlayer(playerId: args.playerId);

    if (player == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.players)),
        body: Center(child: Text('Jugador no encontrado')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(player.name)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed(
          NewMatchWizardPage.routeName,
          arguments: NewMatchWizardArguments(preselectedPlayers: [player]),
        ),
        icon: const Icon(Icons.play_arrow),
        label: Text(s.startMatchWithPlayer),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildInfoCard(context, player, stats, matches.length),
          const SizedBox(height: 16),
          Text(s.lastResults, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (matches.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text(s.noMatches)),
            )
          else
            ...matches.take(5).map((match) => _MatchTile(match: match, playerId: player.id)),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, Player player, Stats stats, int matchesPlayed) {
    final s = S.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.playerStats,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _StatChip(label: s.stats3DartAvg, value: formatDouble(stats.threeDartAverage)),
                _StatChip(label: s.statsFirst9Avg, value: formatDouble(stats.firstNineAverage)),
                _StatChip(label: s.statsCheckout, value: formatPercent(stats.checkoutPercent)),
                _StatChip(label: s.statsConsistency, value: formatDouble(stats.consistencyIndex)),
                _StatChip(label: s.statsHighestScore, value: stats.highestScore.toString()),
                if (stats.bestLegDarts != null)
                  _StatChip(label: s.statsBestLeg, value: stats.bestLegDarts.toString()),
                _StatChip(label: 'Partidas', value: matchesPlayed.toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchTile extends ConsumerWidget {
  const _MatchTile({required this.match, required this.playerId});

  final Match match;
  final String playerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opponentNames = match.playerIds
        .where((id) => id != playerId)
        .map((id) => ref.watch(playerProvider(id))?.name ?? '—')
        .join(' vs ');
    final winner = ref.watch(playerProvider(match.winnerPlayerId ?? ''))?.name;

    return Card(
      child: ListTile(
        title: Text('${match.gameType.label} • ${formatShortDate(match.date)}'),
        subtitle: Text(opponentNames.isEmpty ? 'Individual' : opponentNames),
        trailing: winner != null ? Text('Ganó $winner') : null,
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: Theme.of(context).textTheme.titleMedium),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}