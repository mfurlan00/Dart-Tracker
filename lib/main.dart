import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:hive/hive.dart";
import "package:hive_flutter/hive_flutter.dart";
import "package:intl/date_symbol_data_local.dart";

import 'app.dart';
import 'core/hive_adapters.dart';
import 'core/utils.dart';
import 'data/models/leg.dart';
import 'data/models/match.dart';
import 'data/models/player.dart';
import 'data/models/turn.dart';
import 'data/models/game_type.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_ES');
  await Hive.initFlutter();
  registerHiveAdapters();

  final playersBox = await Hive.openBox<Player>(playersBoxName);
  final matchesBox = await Hive.openBox<Match>(matchesBoxName);
  await Hive.openBox(settingsBoxName);

  await _seedData(playersBox, matchesBox);

  runApp(const ProviderScope(child: DartTrackerApp()));
}

Future<void> _seedData(Box<Player> playersBox, Box<Match> matchesBox) async {
  if (playersBox.isEmpty) {
    final mario = Player(
      id: generateId(),
      name: 'Mario',
      nickname: 'Super',
      hand: 'diestro',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    );
    final lucia = Player(
      id: generateId(),
      name: 'Lucía',
      nickname: null,
      hand: 'zurdo',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    );
    final carlos = Player(
      id: generateId(),
      name: 'Carlos',
      nickname: 'Carli',
      hand: 'diestro',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    );
    await playersBox.put(mario.id, mario);
    await playersBox.put(lucia.id, lucia);
    await playersBox.put(carlos.id, carlos);

    if (matchesBox.isEmpty) {
      final leg = Leg(
        id: generateId(),
        startingScore: 301,
        turns: [
          Turn(
            playerId: mario.id,
            score: 60,
            dartsUsed: 3,
            isBust: false,
            remainingAfter: 241,
            wasCheckoutDouble: false,
            timestamp: DateTime.now().subtract(const Duration(days: 7, minutes: 30)),
          ),
          Turn(
            playerId: lucia.id,
            score: 45,
            dartsUsed: 3,
            isBust: false,
            remainingAfter: 256,
            wasCheckoutDouble: false,
            timestamp: DateTime.now().subtract(const Duration(days: 7, minutes: 28)),
          ),
          Turn(
            playerId: mario.id,
            score: 100,
            dartsUsed: 3,
            isBust: false,
            remainingAfter: 141,
            wasCheckoutDouble: false,
            timestamp: DateTime.now().subtract(const Duration(days: 7, minutes: 26)),
          ),
          Turn(
            playerId: lucia.id,
            score: 60,
            dartsUsed: 3,
            isBust: false,
            remainingAfter: 196,
            wasCheckoutDouble: false,
            timestamp: DateTime.now().subtract(const Duration(days: 7, minutes: 24)),
          ),
          Turn(
            playerId: mario.id,
            score: 80,
            dartsUsed: 3,
            isBust: false,
            remainingAfter: 61,
            wasCheckoutDouble: false,
            timestamp: DateTime.now().subtract(const Duration(days: 7, minutes: 22)),
          ),
          Turn(
            playerId: lucia.id,
            score: 26,
            dartsUsed: 3,
            isBust: false,
            remainingAfter: 170,
            wasCheckoutDouble: false,
            timestamp: DateTime.now().subtract(const Duration(days: 7, minutes: 20)),
          ),
          Turn(
            playerId: mario.id,
            score: 45,
            dartsUsed: 3,
            isBust: false,
            remainingAfter: 16,
            wasCheckoutDouble: false,
            timestamp: DateTime.now().subtract(const Duration(days: 7, minutes: 18)),
          ),
          Turn(
            playerId: lucia.id,
            score: 60,
            dartsUsed: 3,
            isBust: false,
            remainingAfter: 110,
            wasCheckoutDouble: false,
            timestamp: DateTime.now().subtract(const Duration(days: 7, minutes: 16)),
          ),
          Turn(
            playerId: mario.id,
            score: 16,
            dartsUsed: 2,
            isBust: false,
            remainingAfter: 0,
            wasCheckoutDouble: true,
            timestamp: DateTime.now().subtract(const Duration(days: 7, minutes: 15)),
          ),
        ],
        winnerPlayerId: mario.id,
        startedAt: DateTime.now().subtract(const Duration(days: 7, minutes: 35)),
        finishedAt: DateTime.now().subtract(const Duration(days: 7, minutes: 14)),
      );

      final match = Match(
        id: generateId(),
        date: DateTime.now().subtract(const Duration(days: 7)),
        gameType: GameType.x301,
        playerIds: [mario.id, lucia.id],
        legs: [leg],
        startingScore: 301,
        legsToWin: 1,
        requireDoubleOut: true,
        startingPlayerId: mario.id,
        notes: 'Partida de demostración',
        winnerPlayerId: mario.id,
        isCompleted: true,
      );

      await matchesBox.put(match.id, match);
    }
  }
}