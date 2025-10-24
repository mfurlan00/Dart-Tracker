import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import '../../core/strings.dart';
import '../../core/utils.dart';
import '../../data/models/match.dart';
import '../../data/models/player.dart';
import '../../data/repositories/matches_repo.dart';
import '../../data/repositories/players_repo.dart';
import '../analytics/analytics_page.dart';
import '../new_match/new_match_wizard_page.dart';
import '../players/players_page.dart';
import '../settings/settings_page.dart';
import 'matches_history_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const String routeName = '/';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final matchesAsync = ref.watch(matchesStreamProvider);
    final playersAsync = ref.watch(playersStreamProvider);

    final playersById = <String, Player>{};
    playersAsync.whenData((players) {
      for (final player in players) {
        playersById[player.id] = player;
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(s.appTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.homeIntro,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _HomeActionCard(
                  icon: Icons.add_circle_outline,
                  label: s.newMatch,
                  onTap: () => Navigator.of(context).pushNamed(NewMatchWizardPage.routeName),
                ),
                _HomeActionCard(
                  icon: Icons.people_alt_outlined,
                  label: s.players,
                  onTap: () => Navigator.of(context).pushNamed(PlayersPage.routeName),
                ),
                _HomeActionCard(
                  icon: Icons.history,
                  label: s.history,
                  onTap: () => Navigator.of(context).pushNamed(MatchesHistoryPage.routeName),
                ),
                _HomeActionCard(
                  icon: Icons.insights_outlined,
                  label: s.analytics,
                  onTap: () => Navigator.of(context).pushNamed(AnalyticsPage.routeName),
                ),
                _HomeActionCard(
                  icon: Icons.settings_outlined,
                  label: s.settings,
                  onTap: () => Navigator.of(context).pushNamed(SettingsPage.routeName),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              s.lastMatches,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            matchesAsync.when(
              data: (matches) {
                if (matches.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: Text(s.noMatches)),
                  );
                }
                final recent = matches.take(5).toList();
                return Column(
                  children: recent
                      .map((match) => _MatchCard(
                            match: match,
                            players: playersById,
                          ))
                      .toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text('Error: $error'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeActionCard extends StatelessWidget {
  const _HomeActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 120,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 36),
                const SizedBox(height: 12),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.match,
    required this.players,
  });

  final Match match;
  final Map<String, Player> players;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final winner = players[match.winnerPlayerId];
    final playerNames = match.playerIds.map((id) => players[id]?.name ?? '—').join(' vs ');

    return Card(
      child: ListTile(
        title: Text('${match.gameType.label} • $playerNames'),
        subtitle: Text('${formatShortDate(match.date)}${winner != null ? ' • Ganador: ${winner.name}' : ''}'),
        trailing: Wrap(
          spacing: 8,
          children: [
            Chip(label: Text(match.gameType.chipLabel)),
            if (winner != null) Chip(label: Text('Ganó ${winner.name}')),
          ],
        ),
        onTap: () => Navigator.of(context).pushNamed(
          MatchesHistoryPage.routeName,
        ),
      ),
    );
  }
}