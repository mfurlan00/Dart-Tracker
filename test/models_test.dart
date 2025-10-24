import 'package:flutter_test/flutter_test.dart';

import 'package:dart_tracker/data/models/game_type.dart';
import 'package:dart_tracker/data/models/leg.dart';
import 'package:dart_tracker/data/models/match.dart';
import 'package:dart_tracker/data/models/player.dart';
import 'package:dart_tracker/data/models/turn.dart';

void main() {
  test('player json roundtrip', () {
    final player = Player(
      id: 'p1',
      name: 'Mario',
      nickname: 'Super',
      hand: 'diestro',
      createdAt: DateTime.utc(2024, 1, 1),
    );
    final json = player.toJson();
    final restored = Player.fromJson(json);
    expect(restored, player);
  });

  test('match json roundtrip', () {
    final turn = Turn(
      playerId: 'p1',
      score: 60,
      dartsUsed: 3,
      isBust: false,
      remainingAfter: 441,
      wasCheckoutDouble: false,
      timestamp: DateTime.utc(2024, 1, 2),
    );
    final leg = Leg(
      id: 'l1',
      startingScore: 501,
      turns: [turn],
      winnerPlayerId: 'p1',
      startedAt: DateTime.utc(2024, 1, 2),
      finishedAt: DateTime.utc(2024, 1, 2, 0, 5),
    );
    final match = Match(
      id: 'm1',
      date: DateTime.utc(2024, 1, 2),
      gameType: GameType.x501,
      playerIds: const ['p1', 'p2'],
      legs: [leg],
      startingScore: 501,
      legsToWin: 3,
      requireDoubleOut: true,
      startingPlayerId: 'p1',
      notes: 'test',
      winnerPlayerId: 'p1',
      isCompleted: true,
    );
    final json = match.toJson();
    final restored = Match.fromJson(json);
    expect(restored, match);
  });
}