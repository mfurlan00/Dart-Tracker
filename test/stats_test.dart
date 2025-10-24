import 'package:flutter_test/flutter_test.dart';

import 'package:dart_tracker/data/models/game_type.dart';
import 'package:dart_tracker/data/models/leg.dart';
import 'package:dart_tracker/data/models/match.dart';
import 'package:dart_tracker/data/models/stats.dart';
import 'package:dart_tracker/data/models/turn.dart';

void main() {
  test('stats aggregate basic values', () {
    final turns = [
      Turn(
        playerId: 'p1',
        score: 100,
        dartsUsed: 3,
        isBust: false,
        remainingAfter: 401,
        wasCheckoutDouble: false,
        timestamp: DateTime.utc(2024, 1, 1, 12),
      ),
      Turn(
        playerId: 'p2',
        score: 60,
        dartsUsed: 3,
        isBust: false,
        remainingAfter: 441,
        wasCheckoutDouble: false,
        timestamp: DateTime.utc(2024, 1, 1, 12, 1),
      ),
      Turn(
        playerId: 'p1',
        score: 140,
        dartsUsed: 3,
        isBust: false,
        remainingAfter: 261,
        wasCheckoutDouble: false,
        timestamp: DateTime.utc(2024, 1, 1, 12, 2),
      ),
      Turn(
        playerId: 'p1',
        score: 61,
        dartsUsed: 2,
        isBust: false,
        remainingAfter: 0,
        wasCheckoutDouble: true,
        timestamp: DateTime.utc(2024, 1, 1, 12, 3),
      ),
    ];
    final leg = Leg(
      id: 'l1',
      startingScore: 501,
      turns: turns,
      winnerPlayerId: 'p1',
      startedAt: DateTime.utc(2024, 1, 1, 12),
      finishedAt: DateTime.utc(2024, 1, 1, 12, 5),
    );
    final match = Match(
      id: 'm1',
      date: DateTime.utc(2024, 1, 1),
      gameType: GameType.x501,
      playerIds: const ['p1', 'p2'],
      legs: [leg],
      startingScore: 501,
      legsToWin: 3,
      requireDoubleOut: true,
      startingPlayerId: 'p1',
      notes: null,
      winnerPlayerId: 'p1',
      isCompleted: true,
    );

    final stats = Stats.aggregate(match: match, playerId: 'p1');
    expect(stats.doublesHit, 1);
    expect(stats.doublesAttempts, greaterThanOrEqualTo(1));
    expect(stats.highestScore, 140);
    expect(stats.bestLegDarts, isNotNull);
    expect(stats.threeDartAverage, closeTo((100 + 140 + 61) / 8 * 3, 0.1));
  });
}