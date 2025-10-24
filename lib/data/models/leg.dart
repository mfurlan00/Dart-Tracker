import 'package:equatable/equatable.dart';

import 'turn.dart';

class Leg extends Equatable {
  const Leg({
    required this.id,
    required this.startingScore,
    required this.turns,
    this.winnerPlayerId,
    required this.startedAt,
    this.finishedAt,
  });

  final String id;
  final int startingScore;
  final List<Turn> turns;
  final String? winnerPlayerId;
  final DateTime startedAt;
  final DateTime? finishedAt;

  bool get isFinished => winnerPlayerId != null;

  Leg copyWith({
    String? id,
    int? startingScore,
    List<Turn>? turns,
    String? winnerPlayerId,
    DateTime? startedAt,
    DateTime? finishedAt,
  }) {
    return Leg(
      id: id ?? this.id,
      startingScore: startingScore ?? this.startingScore,
      turns: turns ?? List<Turn>.from(this.turns),
      winnerPlayerId: winnerPlayerId ?? this.winnerPlayerId,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startingScore': startingScore,
      'turns': turns.map((t) => t.toJson()).toList(),
      'winnerPlayerId': winnerPlayerId,
      'startedAt': startedAt.toIso8601String(),
      'finishedAt': finishedAt?.toIso8601String(),
    };
  }

  factory Leg.fromJson(Map<String, dynamic> json) {
    return Leg(
      id: json['id'] as String,
      startingScore: json['startingScore'] as int,
      turns: (json['turns'] as List<dynamic>)
          .map((entry) => Turn.fromJson(entry as Map<String, dynamic>))
          .toList(),
      winnerPlayerId: json['winnerPlayerId'] as String?,
      startedAt: DateTime.parse(json['startedAt'] as String),
      finishedAt:
          json['finishedAt'] != null ? DateTime.parse(json['finishedAt'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [id, startingScore, turns, winnerPlayerId, startedAt, finishedAt];
}
