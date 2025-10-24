import "dart:async";

import "package:collection/collection.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:hive/hive.dart";

import '../../core/hive_adapters.dart';
import '../models/player.dart';

final playersRepositoryProvider = Provider<PlayersRepository>((ref) {
  final box = Hive.box<Player>(playersBoxName);
  return PlayersRepository(box);
});

final playersStreamProvider = StreamProvider<List<Player>>((ref) {
  final repo = ref.watch(playersRepositoryProvider);
  return repo.watchPlayers();
});

final playerProvider = Provider.family<Player?, String>((ref, id) {
  final players = ref.watch(playersStreamProvider).maybeWhen(data: (data) => data, orElse: () => const <Player>[]);
  return players.firstWhereOrNull((player) => player.id == id);
});

class PlayersRepository {
  PlayersRepository(this._box);

  final Box<Player> _box;

  Stream<List<Player>> watchPlayers() async* {
    yield getPlayers();
    yield* _box.watch().map((_) => getPlayers());
  }

  List<Player> getPlayers() {
    final list = _box.values.toList(growable: false);
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  Future<void> addPlayer(Player player) async {
    await _box.put(player.id, player);
  }

  Future<void> updatePlayer(Player player) async {
    await _box.put(player.id, player);
  }

  Future<void> deletePlayer(String id) async {
    await _box.delete(id);
  }

  bool nameExists(String name, {String? excludingId}) {
    return _box.values.any((player) {
      if (excludingId != null && player.id == excludingId) {
        return false;
      }
      return player.name.toLowerCase() == name.toLowerCase();
    });
  }

  List<Player> search(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return getPlayers();
    }
    return _box.values
        .where((player) =>
            player.name.toLowerCase().contains(normalized) ||
            (player.nickname?.toLowerCase().contains(normalized) ?? false))
        .sorted((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
}