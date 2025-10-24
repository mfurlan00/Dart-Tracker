import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import '../../core/strings.dart';
import '../../core/utils.dart';
import '../../data/models/leg.dart';
import '../../data/models/match.dart';
import '../../data/models/player.dart';
import '../../data/models/turn.dart';
import '../../data/repositories/matches_repo.dart';
import '../../data/repositories/players_repo.dart';
import '../settings/settings_controller.dart';
import 'keypad.dart';

class ScoringPageArgs {
  const ScoringPageArgs({required this.matchId});
  final String matchId;
}

class ScoringPage extends ConsumerStatefulWidget {
  const ScoringPage({super.key, required this.args});

  static const String routeName = '/scoring';

  final ScoringPageArgs args;

  @override
  ConsumerState<ScoringPage> createState() => _ScoringPageState();
}

class _ScoringPageState extends ConsumerState<ScoringPage> {
  String _input = '';
  int _dartsUsed = 3;
  bool _checkoutDouble = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final matchAsync = ref.watch(matchProvider(widget.args.matchId));
    final playersAsync = ref.watch(playersStreamProvider);
    final settings = ref.watch(settingsControllerProvider);

    final players = playersAsync.maybeWhen(
      data: (list) => {for (final player in list) player.id: player},
      orElse: () => <String, Player>{},
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marcador'),
        actions: [
          TextButton(
            onPressed: () async {
              final repo = ref.read(matchesRepositoryProvider);
              final match = matchAsync.asData?.value;
              if (match != null) {
                await repo.saveMatch(match.copyWith(isCompleted: true));
                if (!mounted) return;
                Navigator.of(context).pop();
              }
            },
            child: Text(s.finishMatch, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: matchAsync.when(
        data: (match) {
          if (match == null) {
            return const Center(child: Text('Partida no encontrada'));
          }

          final currentLegIndex = match.legs.length - 1;
          final currentLeg = match.legs[currentLegIndex];
          final order = _orderForLeg(match, currentLegIndex);
          final currentPlayerId = _currentPlayer(order, currentLeg);
          final remaining = _remainingByPlayer(match, currentLeg);
          final wins = _winsByPlayer(match);

          if (match.isCompleted) {
            final winnerName = players[match.winnerPlayerId]?.name ?? '-';
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Partida finalizada', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Text('Gano $winnerName'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(s.close),
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _Scoreboard(
                  match: match,
                  players: players,
                  remaining: remaining,
                  wins: wins,
                  currentPlayerId: currentPlayerId,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _dartsUsed,
                        onChanged: (value) => setState(() => _dartsUsed = value ?? 3),
                        decoration: InputDecoration(labelText: s.dartsUsedLabel),
                        items: const [1, 2, 3]
                            .map((value) => DropdownMenuItem(value: value, child: Text('$value')))
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Checkbox(
                      value: _checkoutDouble,
                      onChanged: (value) => setState(() => _checkoutDouble = value ?? false),
                    ),
                    Expanded(child: Text(s.doubleOutRequired, maxLines: 2)),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Keypad(
                    displayValue: _input,
                    onNumber: (number) => setState(() => _input = '${_input}$number'),
                    onPreset: (preset) => setState(() => _input = preset.toString()),
                    onBust: () => _submitTurn(
                      match,
                      currentLegIndex,
                      currentPlayerId,
                      currentLeg,
                      remaining[currentPlayerId] ?? match.startingScore,
                      isBust: true,
                      requireDoubleOut: settings.requireDoubleOut,
                    ),
                    onUndo: () => _undo(match),
                    onSubmit: () => _submitTurn(
                      match,
                      currentLegIndex,
                      currentPlayerId,
                      currentLeg,
                      remaining[currentPlayerId] ?? match.startingScore,
                      requireDoubleOut: settings.requireDoubleOut,
                    ),
                    onClear: () => setState(() => _input = ''),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  List<String> _orderForLeg(Match match, int legIndex) {
    final base = rotateStartingOrder(match.playerIds, match.startingPlayerId);
    final start = base[legIndex % base.length];
    return rotateStartingOrder(base, start);
  }

  String _currentPlayer(List<String> order, Leg leg) {
    final position = leg.turns.length % order.length;
    return order[position];
  }

  Map<String, int> _remainingByPlayer(Match match, Leg leg) {
    final result = <String, int>{};
    for (final id in match.playerIds) {
      final turns = leg.turns.where((turn) => turn.playerId == id);
      result[id] = turns.isEmpty ? match.startingScore : turns.last.remainingAfter;
    }
    return result;
  }

  Map<String, int> _winsByPlayer(Match match) {
    final wins = {for (final id in match.playerIds) id: 0};
    for (final leg in match.legs) {
      final winner = leg.winnerPlayerId;
      if (winner != null) {
        wins.update(winner, (value) => value + 1, ifAbsent: () => 1);
      }
    }
    return wins;
  }

  Future<void> _submitTurn(
    Match match,
    int legIndex,
    String playerId,
    Leg leg,
    int currentRemaining, {
    bool isBust = false,
    required bool requireDoubleOut,
  }) async {
    final repo = ref.read(matchesRepositoryProvider);
    final now = DateTime.now();
    final parsedScore = int.tryParse(_input);
    final score = isBust ? 0 : (parsedScore ?? 0);

    if (!isBust) {
      if (_input.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Introduce una puntuacion')),
        );
        return;
      }
      if (score < 0 || score > 180) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Puntuacion invalida (0-180).')),
        );
        return;
      }
      if (score > currentRemaining) {
        isBust = true;
      }
    }

    var remainingAfter = currentRemaining;
    var closesLeg = false;
    var usedDouble = _checkoutDouble;

    if (!isBust) {
      remainingAfter -= score;
      if (remainingAfter < 0) {
        isBust = true;
        remainingAfter = currentRemaining;
      } else if (remainingAfter == 0) {
        if (requireDoubleOut && !usedDouble) {
          isBust = true;
          remainingAfter = currentRemaining;
        } else {
          closesLeg = true;
        }
      }
    }

    final turn = Turn(
      playerId: playerId,
      score: score,
      dartsUsed: _dartsUsed,
      isBust: isBust,
      remainingAfter: isBust ? currentRemaining : remainingAfter,
      wasCheckoutDouble: closesLeg ? usedDouble : false,
      timestamp: now,
    );

    final updatedLegs = match.legs.toList();
    final updatedTurns = [...leg.turns, turn];
    var updatedLeg = leg.copyWith(turns: updatedTurns);

    String? matchWinner = match.winnerPlayerId;
    var matchCompleted = match.isCompleted;

    if (closesLeg) {
      updatedLeg = updatedLeg.copyWith(
        winnerPlayerId: playerId,
        finishedAt: now,
      );
      final wins = _winsByPlayer(match);
      wins.update(playerId, (value) => value + 1, ifAbsent: () => 1);
      if (wins[playerId]! >= match.legsToWin) {
        matchWinner = playerId;
        matchCompleted = true;
      } else {
        final nextLeg = Leg(
          id: generateId(),
          startingScore: match.startingScore,
          turns: const <Turn>[],
          winnerPlayerId: null,
          startedAt: now,
          finishedAt: null,
        );
        updatedLegs.add(nextLeg);
      }
    }

    updatedLegs[legIndex] = updatedLeg;
    final updatedMatch = match.copyWith(
      legs: updatedLegs,
      winnerPlayerId: matchWinner,
      isCompleted: matchCompleted,
    );

    await repo.saveMatch(updatedMatch);

    setState(() {
      _input = '';
      _checkoutDouble = false;
    });
  }

  Future<void> _undo(Match match) async {
    final repo = ref.read(matchesRepositoryProvider);
    final legs = match.legs.toList();
    if (legs.isEmpty) {
      return;
    }

    var legIndex = legs.length - 1;
    var leg = legs[legIndex];

    if (leg.turns.isEmpty && legs.length > 1) {
      legs.removeLast();
      legIndex = legs.length - 1;
      leg = legs[legIndex];
    }

    if (leg.turns.isEmpty) {
      return;
    }

    final updatedTurns = leg.turns.toList()..removeLast();
    legs[legIndex] = leg.copyWith(
      turns: updatedTurns,
      winnerPlayerId: null,
      finishedAt: null,
    );

    final recalculated = _recalculateMatch(match, legs);
    await repo.saveMatch(recalculated);

    setState(() {
      _input = '';
      _checkoutDouble = false;
    });
  }

  Match _recalculateMatch(Match match, List<Leg> legs) {
    final wins = {for (final id in match.playerIds) id: 0};
    for (final leg in legs) {
      final winner = leg.winnerPlayerId;
      if (winner != null) {
        wins.update(winner, (value) => value + 1, ifAbsent: () => 1);
      }
    }
    String? overallWinner;
    for (final entry in wins.entries) {
      if (entry.value >= match.legsToWin) {
        overallWinner = entry.key;
        break;
      }
    }
    return match.copyWith(
      legs: legs,
      winnerPlayerId: overallWinner,
      isCompleted: overallWinner != null,
    );
  }
}

class _Scoreboard extends StatelessWidget {
  const _Scoreboard({
    required this.match,
    required this.players,
    required this.remaining,
    required this.wins,
    required this.currentPlayerId,
  });

  final Match match;
  final Map<String, Player> players;
  final Map<String, int> remaining;
  final Map<String, int> wins;
  final String currentPlayerId;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Leg ${match.legs.length}', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final id in match.playerIds)
              _ScoreRow(
                name: players[id]?.name ?? '-',
                remaining: remaining[id] ?? match.startingScore,
                wins: wins[id] ?? 0,
                highlight: id == currentPlayerId,
              ),
          ],
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({
    required this.name,
    required this.remaining,
    required this.wins,
    required this.highlight,
  });

  final String name;
  final int remaining;
  final int wins;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final background = highlight ? Theme.of(context).colorScheme.primaryContainer : null;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(name, style: Theme.of(context).textTheme.titleMedium)),
          Text('Restan $remaining'),
          const SizedBox(width: 12),
          Chip(label: Text('$wins')),
        ],
      ),
    );
  }
}