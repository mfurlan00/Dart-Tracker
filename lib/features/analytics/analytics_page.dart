import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import '../../core/strings.dart';
import '../../core/utils.dart';
import '../../data/models/game_type.dart';
import '../../data/models/match.dart';
import '../../data/models/player.dart';
import '../../data/models/stats.dart';
import '../../data/repositories/matches_repo.dart';
import '../../data/repositories/players_repo.dart';
import 'charts/averages_chart.dart';
import 'charts/doubles_chart.dart';
import 'charts/heatmap_chart.dart';

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  static const String routeName = '/analytics';

  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage> {
  String? _selectedPlayerId;
  GameType? _selectedGameType;
  DateTimeRange? _range;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final playersAsync = ref.watch(playersStreamProvider);
    final matchesAsync = ref.watch(matchesStreamProvider);
    final repo = ref.watch(matchesRepositoryProvider);

    final players = playersAsync.maybeWhen(
      data: (list) => list,
      orElse: () => const <Player>[],
    );

    final matches = matchesAsync.maybeWhen(
      data: (list) => repo.filterMatches(
        playerId: _selectedPlayerId,
        range: _range,
        gameType: _selectedGameType,
      ),
      orElse: () => const <Match>[],
    );

    final stats = _computeStats(matches, _selectedPlayerId);
    final averagePoints = _buildAveragePoints(matches, _selectedPlayerId);
    final checkoutPoints = _buildCheckoutPoints(matches, _selectedPlayerId);
    final heatmapData = _buildHeatmap(matches, _selectedPlayerId);

    return Scaffold(
      appBar: AppBar(title: Text(s.analytics)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _FiltersCard(
            players: players,
            selectedPlayerId: _selectedPlayerId,
            onPlayerChanged: (value) => setState(() => _selectedPlayerId = value),
            selectedGameType: _selectedGameType,
            onGameChanged: (value) => setState(() => _selectedGameType = value),
            range: _range,
            onRangeChanged: (value) => setState(() => _range = value),
          ),
          const SizedBox(height: 16),
          _KpiRow(stats: stats, matchesCount: matches.length),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(height: 220, child: AveragesChart(data: averagePoints)),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(height: 220, child: DoublesChart(data: checkoutPoints)),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(height: 220, child: HeatmapChart(data: heatmapData)),
            ),
          ),
        ],
      ),
    );
  }

  Stats _computeStats(List<Match> matches, String? playerId) {
    if (matches.isEmpty) {
      return Stats.empty();
    }
    final perMatch = matches
        .map((match) => playerId != null
            ? Stats.aggregate(match: match, playerId: playerId)
            : _aggregateMatchAllPlayers(match))
        .toList();
    return Stats(
      threeDartAverage: perMatch.map((e) => e.threeDartAverage).safeAverage,
      firstNineAverage: perMatch.map((e) => e.firstNineAverage).safeAverage,
      checkoutPercent: perMatch.map((e) => e.checkoutPercent).safeAverage,
      doublesHit: perMatch.fold(0, (sum, e) => sum + e.doublesHit),
      doublesAttempts: perMatch.fold(0, (sum, e) => sum + e.doublesAttempts),
      highestScore: perMatch.fold(0, (max, e) => e.highestScore > max ? e.highestScore : max),
      bestLegDarts: perMatch
          .where((e) => e.bestLegDarts != null)
          .map((e) => e.bestLegDarts!)
          .minOrNull,
      consistencyIndex: perMatch.map((e) => e.consistencyIndex).safeAverage,
    );
  }

  Stats _aggregateMatchAllPlayers(Match match) {
    if (match.playerIds.isEmpty) {
      return Stats.empty();
    }
    final perPlayer = match.playerIds
        .map((id) => Stats.aggregate(match: match, playerId: id))
        .toList();
    return Stats(
      threeDartAverage: perPlayer.map((e) => e.threeDartAverage).safeAverage,
      firstNineAverage: perPlayer.map((e) => e.firstNineAverage).safeAverage,
      checkoutPercent: perPlayer.map((e) => e.checkoutPercent).safeAverage,
      doublesHit: perPlayer.fold(0, (sum, e) => sum + e.doublesHit),
      doublesAttempts: perPlayer.fold(0, (sum, e) => sum + e.doublesAttempts),
      highestScore: perPlayer.fold(0, (max, e) => e.highestScore > max ? e.highestScore : max),
      bestLegDarts: perPlayer
          .where((e) => e.bestLegDarts != null)
          .map((e) => e.bestLegDarts!)
          .minOrNull,
      consistencyIndex: perPlayer.map((e) => e.consistencyIndex).safeAverage,
    );
  }

  List<AveragePoint> _buildAveragePoints(List<Match> matches, String? playerId) {
    return matches
        .map((match) {
          final stats = playerId != null
              ? Stats.aggregate(match: match, playerId: playerId)
              : _aggregateMatchAllPlayers(match);
          return AveragePoint(date: match.date, value: stats.threeDartAverage);
        })
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  List<CheckoutPoint> _buildCheckoutPoints(List<Match> matches, String? playerId) {
    return matches
        .map((match) {
          final stats = playerId != null
              ? Stats.aggregate(match: match, playerId: playerId)
              : _aggregateMatchAllPlayers(match);
          return CheckoutPoint(
            label: formatShortDate(match.date),
            percent: stats.checkoutPercent.clamp(0, 100),
          );
        })
        .toList();
  }

  List<ScoreFrequency> _buildHeatmap(List<Match> matches, String? playerId) {
    final counts = <int, int>{};
    for (final match in matches) {
      for (final leg in match.legs) {
        for (final turn in leg.turns) {
          if (playerId != null && turn.playerId != playerId) {
            continue;
          }
          final score = turn.score;
          final bucket = (score ~/ 20) * 20;
          counts.update(bucket, (value) => value + 1, ifAbsent: () => 1);
        }
      }
    }
    final buckets = counts.keys.toList()..sort();
    return buckets
        .map((bucket) => ScoreFrequency(
              bucketLabel: '${bucket}-${bucket + 19}',
              count: counts[bucket]!,
            ))
        .toList();
  }
}

class _FiltersCard extends StatelessWidget {
  const _FiltersCard({
    required this.players,
    required this.selectedPlayerId,
    required this.onPlayerChanged,
    required this.selectedGameType,
    required this.onGameChanged,
    required this.range,
    required this.onRangeChanged,
  });

  final List<Player> players;
  final String? selectedPlayerId;
  final ValueChanged<String?> onPlayerChanged;
  final GameType? selectedGameType;
  final ValueChanged<GameType?> onGameChanged;
  final DateTimeRange? range;
  final ValueChanged<DateTimeRange?> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.filters, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedPlayerId,
              decoration: InputDecoration(labelText: s.players),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todos')),
                ...players.map(
                  (player) => DropdownMenuItem(
                    value: player.id,
                    child: Text(player.name),
                  ),
                ),
              ],
              onChanged: onPlayerChanged,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<GameType?>(
              value: selectedGameType,
              decoration: InputDecoration(labelText: s.gameType),
              items: const [null, GameType.x301, GameType.x501, GameType.cricket]
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(type == null ? 'Todos' : type.label),
                    ),
                  )
                  .toList(),
              onChanged: onGameChanged,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(range == null
                      ? s.dateRange
                      : '${formatShortDate(range!.start)} - ${formatShortDate(range!.end)}'),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(now.year - 5),
                      lastDate: DateTime(now.year + 1),
                      initialDateRange: range,
                    );
                    onRangeChanged(picked);
                  },
                  icon: const Icon(Icons.date_range),
                  label: Text(s.dateRange),
                ),
                if (range != null)
                  IconButton(
                    onPressed: () => onRangeChanged(null),
                    icon: const Icon(Icons.clear),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiRow extends StatelessWidget {
  const _KpiRow({required this.stats, required this.matchesCount});

  final Stats stats;
  final int matchesCount;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final items = [
      _Kpi(label: s.stats3DartAvg, value: formatDouble(stats.threeDartAverage)),
      _Kpi(label: s.statsFirst9Avg, value: formatDouble(stats.firstNineAverage)),
      _Kpi(label: s.statsCheckout, value: formatPercent(stats.checkoutPercent)),
      _Kpi(label: s.statsConsistency, value: formatDouble(stats.consistencyIndex)),
      _Kpi(label: s.statsHighestScore, value: stats.highestScore.toString()),
      if (stats.bestLegDarts != null) _Kpi(label: s.statsBestLeg, value: stats.bestLegDarts.toString()),
      _Kpi(label: 'Partidas', value: matchesCount.toString()),
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: items,
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.label, required this.value});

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

extension _DoubleIterableX on Iterable<double> {
  double get safeAverage {
    if (isEmpty) return 0;
    return reduce((value, element) => value + element) / length;
  }
}

extension _IntIterableX on Iterable<int> {
  int? get minOrNull {
    if (isEmpty) return null;
    return reduce((value, element) => value < element ? value : element);
  }
}