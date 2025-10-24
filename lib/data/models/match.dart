import "package:equatable/equatable.dart";

import "game_type.dart";
import "leg.dart";

class Match extends Equatable {
  const Match({
    required this.id,
    required this.date,
    required this.gameType,
    required this.playerIds,
    required this.legs,
    required this.startingScore,
    required this.legsToWin,
    required this.requireDoubleOut,
    this.startingPlayerId,
    this.winnerPlayerId,
    this.notes,
    this.isCompleted = false,
  });

  final String id;
  final DateTime date;
  final GameType gameType;
  final List<String> playerIds;
  final List<Leg> legs;
  final int startingScore;
  final int legsToWin;
  final bool requireDoubleOut;
  final String? startingPlayerId;
  final String? winnerPlayerId;
  final String? notes;
  final bool isCompleted;

  Leg get currentLeg => legs.last;
  Iterable<Leg> get completedLegs => legs.where((leg) => leg.isFinished);
  bool get hasWinner => winnerPlayerId != null;

  Match copyWith({
    String? id,
    DateTime? date,
    GameType? gameType,
    List<String>? playerIds,
    List<Leg>? legs,
    int? startingScore,
    int? legsToWin,
    bool? requireDoubleOut,
    String? startingPlayerId,
    String? winnerPlayerId,
    bool? isCompleted,
    String? notes,
  }) {
    return Match(
      id: id ?? this.id,
      date: date ?? this.date,
      gameType: gameType ?? this.gameType,
      playerIds: playerIds ?? List<String>.from(this.playerIds),
      legs: legs ?? List<Leg>.from(this.legs),
      startingScore: startingScore ?? this.startingScore,
      legsToWin: legsToWin ?? this.legsToWin,
      requireDoubleOut: requireDoubleOut ?? this.requireDoubleOut,
      startingPlayerId: startingPlayerId ?? this.startingPlayerId,
      winnerPlayerId: winnerPlayerId ?? this.winnerPlayerId,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "date": date.toIso8601String(),
      "gameType": gameType.toJson(),
      "playerIds": playerIds,
      "legs": legs.map((leg) => leg.toJson()).toList(),
      "startingScore": startingScore,
      "legsToWin": legsToWin,
      "requireDoubleOut": requireDoubleOut,
      "startingPlayerId": startingPlayerId,
      "winnerPlayerId": winnerPlayerId,
      "notes": notes,
      "isCompleted": isCompleted,
    };
  }

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      gameType: GameTypeX.fromJson(json['gameType'] as String),
      playerIds: (json['playerIds'] as List<dynamic>).cast<String>(),
      legs: (json['legs'] as List<dynamic>)
          .map((entry) => Leg.fromJson(entry as Map<String, dynamic>))
          .toList(),
      startingScore: json['startingScore'] as int,
      legsToWin: json['legsToWin'] as int,
      requireDoubleOut: json['requireDoubleOut'] as bool? ?? false,
      startingPlayerId: json['startingPlayerId'] as String?,
      winnerPlayerId: json['winnerPlayerId'] as String?,
      notes: json['notes'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        id,
        date,
        gameType,
        playerIds,
        legs,
        startingScore,
        legsToWin,
        requireDoubleOut,
        startingPlayerId,
        winnerPlayerId,
        notes,
        isCompleted,
      ];
}