import "dart:math";

import "game_type.dart";
import "leg.dart";
import "match.dart";
import "turn.dart";

class Stats {
  const Stats({
    required this.threeDartAverage,
    required this.firstNineAverage,
    required this.checkoutPercent,
    required this.doublesHit,
    required this.doublesAttempts,
    required this.highestScore,
    required this.bestLegDarts,
    required this.consistencyIndex,
  });

  final double threeDartAverage;
  final double firstNineAverage;
  final double checkoutPercent;
  final int doublesHit;
  final int doublesAttempts;
  final int highestScore;
  final int? bestLegDarts;
  final double consistencyIndex;

  static Stats empty() => const Stats(
        threeDartAverage: 0,
        firstNineAverage: 0,
        checkoutPercent: 0,
        doublesHit: 0,
        doublesAttempts: 0,
        highestScore: 0,
        bestLegDarts: null,
        consistencyIndex: 0,
      );

  static Stats aggregate({
    required Match match,
    required String playerId,
  }) {
    final turns = match.legs
        .expand((leg) => leg.turns)
        .where((turn) => turn.playerId == playerId)
        .toList();

    if (turns.isEmpty) {
      return Stats.empty();
    }

    final totalScore = turns.fold<int>(0, (sum, turn) => sum + turn.score);
    final totalDarts = turns.fold<int>(0, (sum, turn) => sum + turn.dartsUsed);
    final threeDartAverage = totalDarts == 0 ? 0 : (totalScore / totalDarts) * 3;

    final firstNineTurns = turns.take(3).toList();
    final firstNineScore = firstNineTurns.fold<int>(0, (sum, turn) => sum + turn.score);
    final firstNineDarts = firstNineTurns.fold<int>(0, (sum, turn) => sum + turn.dartsUsed);
    final firstNineAverage = firstNineDarts == 0 ? 0 : (firstNineScore / firstNineDarts) * 3;

    int doublesHit = 0;
    int doublesAttempts = 0;
    int? bestLegDarts;

    for (final leg in match.legs) {
      final playerTurns = leg.turns.where((turn) => turn.playerId == playerId);
      final closingTurn = playerTurns.lastWhere(
        (turn) => turn.closesLeg,
        orElse: () => const Turn(
          playerId: '',
          score: 0,
          dartsUsed: 0,
          isBust: true,
          remainingAfter: 0,
          timestamp: DateTime.fromMillisecondsSinceEpoch(0),
        ),
      );

      if (closingTurn.playerId == playerId && closingTurn.closesLeg) {
        if (closingTurn.wasCheckoutDouble) {
          doublesHit++;
        }
        final dartsUsedInLeg = playerTurns.fold<int>(0, (sum, turn) => sum + turn.dartsUsed);
        bestLegDarts = bestLegDarts == null
            ? dartsUsedInLeg
            : min(bestLegDarts!, dartsUsedInLeg);
      }

      doublesAttempts += playerTurns
          .where((turn) => turn.remainingAfter <= 170 && !turn.isBust)
          .length;
    }

    final checkoutPercent = doublesAttempts == 0 ? 0 : (doublesHit / doublesAttempts) * 100;

    final highestScore = turns.fold<int>(0, (current, turn) => max(current, turn.score));
    final scores = turns.map((turn) => turn.score.toDouble()).toList();
    final mean = scores.reduce((a, b) => a + b) / scores.length;
    final variance = scores.isEmpty
        ? 0
        : scores.map((score) => pow(score - mean, 2)).reduce((a, b) => a + b) / scores.length;
    final consistencyIndex = sqrt(variance);

    return Stats(
      threeDartAverage: threeDartAverage,
      firstNineAverage: firstNineAverage,
      checkoutPercent: checkoutPercent,
      doublesHit: doublesHit,
      doublesAttempts: doublesAttempts,
      highestScore: highestScore,
      bestLegDarts: bestLegDarts,
      consistencyIndex: consistencyIndex,
    );
  }
}