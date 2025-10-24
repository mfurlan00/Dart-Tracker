import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import '../../core/strings.dart';
import '../../core/utils.dart';
import '../../data/models/leg.dart';
import '../../data/models/match.dart';
import '../../data/models/player.dart';
import '../../data/repositories/matches_repo.dart';
import '../../data/repositories/players_repo.dart';

class MatchesHistoryPage extends ConsumerWidget {
  const MatchesHistoryPage({super.key});

  static const String routeName = '/history';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final matchesAsync = ref.watch(matchesStreamProvider);
    final playersAsync = ref.watch(playersStreamProvider);

    final players = playersAsync.maybeWhen(data: (data) => data, orElse: () => const <Player>[]);
    final playersById = {for (final player in players) player.id: player};

    return Scaffold(
      appBar: AppBar(title: Text(s.history)),
      body: matchesAsync.when(
        data: (matches) {
          if (matches.isEmpty) {
            return Center(child: Text(s.noMatches));
          }
          return ListView.builder(
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final match = matches[index];
              return ExpansionTile(
                title: Text('${match.gameType.label} • ${formatShortDate(match.date)}'),
                subtitle: Text(match.playerIds.map((id) => playersById[id]?.name ?? '—').join(' vs ')),
                children: match.legs
                    .asMap()
                    .entries
                    .map((entry) => _LegTile(
                          leg: entry.value,
                          index: entry.key,
                          players: playersById,
                        ))
                    .toList(),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
      ),
    );
  }
}

class _LegTile extends StatelessWidget {
  const _LegTile({
    required this.leg,
    required this.index,
    required this.players,
  });

  final Leg leg;
  final int index;
  final Map<String, Player> players;

  @override
  Widget build(BuildContext context) {
    final winner = players[leg.winnerPlayerId];
    return ListTile(
      title: Text('Leg ${index + 1}'),
      subtitle: Text(winner != null ? 'Ganador: ${winner.name}' : 'En progreso'),
      trailing: Text('${leg.turns.length} turnos'),
    );
  }
}