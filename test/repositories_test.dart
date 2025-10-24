import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:dart_tracker/core/hive_adapters.dart';
import 'package:dart_tracker/core/utils.dart';
import 'package:dart_tracker/data/models/game_type.dart';
import 'package:dart_tracker/data/models/player.dart';
import 'package:dart_tracker/data/models/match.dart';
import 'package:dart_tracker/data/models/turn.dart';
import 'package:dart_tracker/data/repositories/matches_repo.dart';
import 'package:dart_tracker/data/repositories/players_repo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late PlayersRepository playersRepo;
  late MatchesRepository matchesRepo;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('dart_tracker_test');
    Hive.init(tempDir.path);
    registerHiveAdapters();
    await Hive.openBox<Player>(playersBoxName);
    await Hive.openBox<Match>(matchesBoxName);
    playersRepo = PlayersRepository(Hive.box<Player>(playersBoxName));
    matchesRepo = MatchesRepository(Hive.box<Match>(matchesBoxName));
  });

  tearDown(() async {
    await Hive.box<Player>(playersBoxName).clear();
    await Hive.box(matchesBoxName).clear();
  });

  tearDownAll(() async {
    await Hive.box<Player>(playersBoxName).close();
    await Hive.box(matchesBoxName).close();
    await tempDir.delete(recursive: true);
  });

  test('players repo add and search', () async {
    final player = Player(
      id: generateId(),
      name: 'Jugador Uno',
      nickname: 'J1',
      hand: 'diestro',
      createdAt: DateTime.now(),
    );
    await playersRepo.addPlayer(player);
    expect(playersRepo.getPlayers(), contains(player));
    final search = playersRepo.search('jugador');
    expect(search.length, 1);
  });

  test('matches repo create and append turn', () async {
    final p1 = Player(
      id: generateId(),
      name: 'A',
      nickname: null,
      hand: null,
      createdAt: DateTime.now(),
    );
    final p2 = Player(
      id: generateId(),
      name: 'B',
      nickname: null,
      hand: null,
      createdAt: DateTime.now(),
    );
    await playersRepo.addPlayer(p1);
    await playersRepo.addPlayer(p2);

    final match = await matchesRepo.createMatch(
      gameType: GameType.x301,
      players: [p1, p2],
      startingScore: 301,
      legsToWin: 1,
      requireDoubleOut: false,
      startingPlayerId: p1.id,
      notes: null,
    );

    final turn = Turn(
      playerId: p1.id,
      score: 60,
      dartsUsed: 3,
      isBust: false,
      remainingAfter: 241,
      wasCheckoutDouble: false,
      timestamp: DateTime.now(),
    );

    await matchesRepo.appendTurn(match: match, turn: turn, legIndex: 0);
    final stored = matchesRepo.getMatch(match.id);
    expect(stored?.legs.first.turns.length, 1);
  });
}