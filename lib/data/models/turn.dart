import 'package:equatable/equatable.dart';

class Turn extends Equatable {
  const Turn({
    required this.playerId,
    required this.score,
    required this.dartsUsed,
    required this.isBust,
    required this.remainingAfter,
    this.wasCheckoutDouble = false,
    required this.timestamp,
  });

  final String playerId;
  final int score;
  final int dartsUsed;
  final bool isBust;
  final int remainingAfter;
  final bool wasCheckoutDouble;
  final DateTime timestamp;

  bool get closesLeg => remainingAfter == 0 && !isBust;

  Turn copyWith({
    String? playerId,
    int? score,
    int? dartsUsed,
    bool? isBust,
    int? remainingAfter,
    bool? wasCheckoutDouble,
    DateTime? timestamp,
  }) {
    return Turn(
      playerId: playerId ?? this.playerId,
      score: score ?? this.score,
      dartsUsed: dartsUsed ?? this.dartsUsed,
      isBust: isBust ?? this.isBust,
      remainingAfter: remainingAfter ?? this.remainingAfter,
      wasCheckoutDouble: wasCheckoutDouble ?? this.wasCheckoutDouble,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'playerId': playerId,
      'score': score,
      'dartsUsed': dartsUsed,
      'isBust': isBust,
      'remainingAfter': remainingAfter,
      'wasCheckoutDouble': wasCheckoutDouble,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Turn.fromJson(Map<String, dynamic> json) {
    return Turn(
      playerId: json['playerId'] as String,
      score: json['score'] as int,
      dartsUsed: json['dartsUsed'] as int,
      isBust: json['isBust'] as bool,
      remainingAfter: json['remainingAfter'] as int,
      wasCheckoutDouble: json['wasCheckoutDouble'] as bool? ?? false,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  @override
  List<Object?> get props => [playerId, score, dartsUsed, isBust, remainingAfter, wasCheckoutDouble, timestamp];
}
