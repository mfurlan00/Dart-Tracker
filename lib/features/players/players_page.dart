import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import '../../core/strings.dart';
import '../../core/utils.dart';
import '../../data/models/player.dart';
import '../../data/repositories/players_repo.dart';
import '../home/home_page.dart';
import 'player_detail_page.dart';
import 'player_form_page.dart';

class PlayersPage extends ConsumerStatefulWidget {
  const PlayersPage({super.key});

  static const String routeName = '/players';

  @override
  ConsumerState<PlayersPage> createState() => _PlayersPageState();
}

class _PlayersPageState extends ConsumerState<PlayersPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final repo = ref.watch(playersRepositoryProvider);
    final playersAsync = ref.watch(playersStreamProvider);

    final players = playersAsync.maybeWhen(data: (data) => data, orElse: () => const <Player>[]);
    final filtered = _query.isEmpty ? players : repo.search(_query);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.players),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                labelText: s.searchPlayers,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: playersAsync.when(
              data: (_) => ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final player = filtered[index];
                  return ListTile(
                    title: Text(player.name),
                    subtitle: Text(player.nickname ?? ''),
                    trailing: Text(formatShortDate(player.createdAt)),
                    onTap: () => Navigator.of(context).pushNamed(
                      PlayerDetailPage.routeName,
                      arguments: PlayerDetailPageArgs(playerId: player.id),
                    ),
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed(PlayerFormPage.routeName),
        icon: const Icon(Icons.add),
        label: Text(s.addPlayer),
      ),
    );
  }
}