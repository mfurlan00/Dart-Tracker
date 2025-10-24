import "package:hive/hive.dart";

import '../data/models/game_type.dart';
import '../data/models/leg.dart';
import '../data/models/match.dart';
import '../data/models/player.dart';
import '../data/models/turn.dart';

const String playersBoxName = "players";
const String matchesBoxName = "matches";
const String settingsBoxName = "settings";

bool _registered = false;

void registerHiveAdapters() {
  if (_registered) {
    return;
  }
  Hive
    ..registerAdapter(PlayerAdapter())
    ..registerAdapter(GameTypeAdapter())
    ..registerAdapter(TurnAdapter())
    ..registerAdapter(LegAdapter())
    ..registerAdapter(MatchAdapter());
  _registered = true;
}

class PlayerAdapter extends TypeAdapter<Player> {
  @override
  final int typeId = 0;

  @override
  Player read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Player(
      id: fields[0] as String,
      name: fields[1] as String,
      nickname: fields[2] as String?,
      hand: fields[3] as String?,
      createdAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Player obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.nickname)
      ..writeByte(3)
      ..write(obj.hand)
      ..writeByte(4)
      ..write(obj.createdAt);
  }
}

class GameTypeAdapter extends TypeAdapter<GameType> {
  @override
  final int typeId = 1;

  @override
  GameType read(BinaryReader reader) {
    final index = reader.readByte();
    return GameType.values[index];
  }

  @override
  void write(BinaryWriter writer, GameType obj) {
    writer.writeByte(obj.index);
  }
}

class TurnAdapter extends TypeAdapter<Turn> {
  @override
  final int typeId = 2;

  @override
  Turn read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Turn(
      playerId: fields[0] as String,
      score: fields[1] as int,
      dartsUsed: fields[2] as int,
      isBust: fields[3] as bool,
      remainingAfter: fields[4] as int,
      wasCheckoutDouble: fields[5] as bool? ?? false,
      timestamp: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Turn obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.playerId)
      ..writeByte(1)
      ..write(obj.score)
      ..writeByte(2)
      ..write(obj.dartsUsed)
      ..writeByte(3)
      ..write(obj.isBust)
      ..writeByte(4)
      ..write(obj.remainingAfter)
      ..writeByte(5)
      ..write(obj.wasCheckoutDouble)
      ..writeByte(6)
      ..write(obj.timestamp);
  }
}

class LegAdapter extends TypeAdapter<Leg> {
  @override
  final int typeId = 3;

  @override
  Leg read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Leg(
      id: fields[0] as String,
      startingScore: fields[1] as int,
      turns: (fields[2] as List).cast<Turn>(),
      winnerPlayerId: fields[3] as String?,
      startedAt: fields[4] as DateTime,
      finishedAt: fields[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Leg obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.startingScore)
      ..writeByte(2)
      ..write(obj.turns)
      ..writeByte(3)
      ..write(obj.winnerPlayerId)
      ..writeByte(4)
      ..write(obj.startedAt)
      ..writeByte(5)
      ..write(obj.finishedAt);
  }
}

class MatchAdapter extends TypeAdapter<Match> {
  @override
  final int typeId = 4;

  @override
  Match read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Match(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      gameType: fields[2] as GameType,
      playerIds: (fields[3] as List).cast<String>(),
      legs: (fields[4] as List).cast<Leg>(),
      startingScore: fields[5] as int,
      legsToWin: fields[6] as int,
      requireDoubleOut: fields[7] as bool,
      startingPlayerId: fields[8] as String?,
      winnerPlayerId: fields[9] as String?,
      notes: fields[10] as String?,
      isCompleted: fields[11] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Match obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.gameType)
      ..writeByte(3)
      ..write(obj.playerIds)
      ..writeByte(4)
      ..write(obj.legs)
      ..writeByte(5)
      ..write(obj.startingScore)
      ..writeByte(6)
      ..write(obj.legsToWin)
      ..writeByte(7)
      ..write(obj.requireDoubleOut)
      ..writeByte(8)
      ..write(obj.startingPlayerId)
      ..writeByte(9)
      ..write(obj.winnerPlayerId)
      ..writeByte(10)
      ..write(obj.notes)
      ..writeByte(11)
      ..write(obj.isCompleted);
  }
}