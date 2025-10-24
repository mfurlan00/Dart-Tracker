import "dart:async";
import "dart:convert";
import "dart:math" as math;

import "package:collection/collection.dart";
import "package:csv/csv.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:hive/hive.dart";
import "package:intl/intl.dart";

import '../../core/hive_adapters.dart';
import '../../core/utils.dart';
import '../models/game_type.dart';
import '../models/leg.dart';
import '../models/match.dart';
import '../models/player.dart';
import '../models/stats.dart';
import '../models/turn.dart';
import 'players_repo.dart';

final matchesRepositoryProvider = Provider<MatchesRepository>((ref) {
  final box = Hive.box<Match>(matchesBoxName);
  return MatchesRepository(box);
});

final matchesStreamProvider = StreamProvider<List<Match>>((ref) {
  final repo = ref.watch(matchesRepositoryProvider);
  return repo.watchMatches();
});

final matchProvider = StreamProvider.family<Match?, String>((ref, id) {
  final repo = ref.watch(matchesRepositoryProvider);
  return repo.watchMatch(id);
});

class MatchesRepository {
  MatchesRepository(this._box);

  final Box<Match> _box;

  Stream<List<Match>> watchMatches() async* {
    yield getMatches();
    yield* _box.watch().map((_) => getMatches());
  }

  Stream<Match?> watchMatch(String id) async* {
    yield _box.get(id);
    yield* _box.watch(key: id).map((event) => event.value as Match?);
  }

  List<Match> getMatches() {
    final matches = _box.values.toList(growable: false);
    matches.sort((a, b) => b.date.compareTo(a.date));
    return matches;
  }

  Match? getMatch(String id) => _box.get(id);

  Future<void> saveMatch(Match match) async {
    await _box.put(match.id, match);
  }

  Future<void> deleteMatch(String id) async {
    await _box.delete(id);
  }

  Future<Match> createMatch({
    required GameType gameType,
    required List<Player> players,
    required int startingScore,
    required int legsToWin,
    required bool requireDoubleOut,
    String? startingPlayerId,
    String? notes,
  }) async {
    final id = generateId();
    final leg = Leg(
      id: generateId(),
      startingScore: startingScore,
      turns: const <Turn>[],
      winnerPlayerId: null,
      startedAt: DateTime.now(),
      finishedAt: null,
    );
    final match = Match(
      id: id,
      date: DateTime.now(),
      gameType: gameType,
      playerIds: players.map((e) => e.id).toList(),
      legs: [leg],
      startingScore: startingScore,
      legsToWin: legsToWin,
      requireDoubleOut: requireDoubleOut,
      startingPlayerId: startingPlayerId ?? players.first.id,
      notes: notes,
      winnerPlayerId: null,
      isCompleted: false,
    );
    await saveMatch(match);
    return match;
  }

  Future<void> appendTurn({
    required Match match,
    required Turn turn,
    required int legIndex,
  }) async {
    final updatedLegs = match.legs.toList();
    final leg = updatedLegs[legIndex];
    updatedLegs[legIndex] = leg.copyWith(turns: [...leg.turns, turn]);
    await saveMatch(match.copyWith(legs: updatedLegs));
  }

  Future<void> updateLeg({
    required Match match,
    required int legIndex,
    required Leg leg,
  }) async {
    final updatedLegs = match.legs.toList();
    updatedLegs[legIndex] = leg;
    await saveMatch(match.copyWith(legs: updatedLegs));
  }

  Future<void> addLeg({required Match match, required Leg leg}) async {
    final updatedLegs = [...match.legs, leg];
    await saveMatch(match.copyWith(legs: updatedLegs));
  }

  Future<String> exportAsJson({required List<Player> players}) async {
    final data = {
      'version': 1,
      'generatedAt': DateTime.now().toIso8601String(),
      'players': players.map((player) => player.toJson()).toList(),
      'matches': _box.values.map((match) => match.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<String> exportAsCsv({required List<Player> players}) async {
    final rows = <List<dynamic>>[
      ['fecha', 'matchId', 'jugador', 'score', 'remaining', 'bust', 'dartsUsed', 'gameType'],
    ];
    final playerIndex = {for (final p in players) p.id: p};
    for (final match in getMatches()) {
      for (final leg in match.legs) {
        for (final turn in leg.turns) {
          final player = playerIndex[turn.playerId];
          rows.add([
            DateFormat('yyyy-MM-dd HH:mm:ss').format(turn.timestamp),
            match.id,
            player?.name ?? 'Desconocido',
            turn.score,
            turn.remainingAfter,
            turn.isBust,
            turn.dartsUsed,
            match.gameType.label,
          ]);
        }
      }
    }
    return const ListToCsvConverter().convert(rows);
  }

  Future<void> importFromJson(
    String json, {
    required PlayersRepository playersRepository,
  }) async {
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    final playersJson = (decoded['players'] as List<dynamic>).cast<Map<String, dynamic>>();
    for (final entry in playersJson) {
      final player = Player.fromJson(entry);
      await playersRepository.updatePlayer(player);
    }
    final matchesJson = (decoded['matches'] as List<dynamic>).cast<Map<String, dynamic>>();
    for (final entry in matchesJson) {
      final match = Match.fromJson(entry);
      await saveMatch(match);
    }
  }

  List<Match> filterMatches({
    String? playerId,
    DateTimeRange? range,
    GameType? gameType,
  }) {
    return getMatches().where((match) {
      final matchesPlayer = playerId == null || match.playerIds.contains(playerId);
      final matchesGame = gameType == null || match.gameType == gameType;
      final matchesRange = range == null ||
          (match.date.isAfter(range.start) || match.date.isAtSameMomentAs(range.start)) &&
              (match.date.isBefore(range.end) || match.date.isAtSameMomentAs(range.end));
      return matchesPlayer && matchesGame && matchesRange;
    }).toList();
  }

  Stats computeStatsForPlayer({required String playerId}) {
    final matches = getMatches().where((match) => match.playerIds.contains(playerId)).toList();
    if (matches.isEmpty) {
      return Stats.empty();
    }
    final aggregated = matches
        .map((match) => Stats.aggregate(match: match, playerId: playerId))
        .toList();
    return Stats(
      threeDartAverage: aggregated.map((e) => e.threeDartAverage).safeAverage,
      firstNineAverage: aggregated.map((e) => e.firstNineAverage).safeAverage,
      checkoutPercent: aggregated.map((e) => e.checkoutPercent).safeAverage,
      doublesHit: aggregated.fold<int>(0, (sum, e) => sum + e.doublesHit),
      doublesAttempts: aggregated.fold<int>(0, (sum, e) => sum + e.doublesAttempts),
      highestScore: aggregated.fold<int>(0, (current, e) => math.max(current, e.highestScore)),
      bestLegDarts: aggregated
          .where((e) => e.bestLegDarts != null)
          .map((e) => e.bestLegDarts!)
          .minOrNull,
      consistencyIndex: aggregated.map((e) => e.consistencyIndex).safeAverage,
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