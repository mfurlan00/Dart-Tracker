import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import '../../core/strings.dart';
import '../../core/utils.dart';
import '../../data/models/player.dart';
import '../../data/repositories/players_repo.dart';

class PlayerFormPageArgs {
  const PlayerFormPageArgs({this.playerId});

  final String? playerId;
}

class PlayerFormPage extends ConsumerStatefulWidget {
  const PlayerFormPage({super.key, this.args});

  static const String routeName = '/players/form';

  final PlayerFormPageArgs? args;

  @override
  ConsumerState<PlayerFormPage> createState() => _PlayerFormPageState();
}

class _PlayerFormPageState extends ConsumerState<PlayerFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _nicknameController;
  String? _hand;

  @override
  void initState() {
    super.initState();
    final playerId = widget.args?.playerId;
    final player = playerId != null ? ref.read(playerProvider(playerId)) : null;
    _nameController = TextEditingController(text: player?.name ?? '');
    _nicknameController = TextEditingController(text: player?.nickname ?? '');
    _hand = player?.hand;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final repo = ref.watch(playersRepositoryProvider);
    final editing = widget.args?.playerId != null;

    return Scaffold(
      appBar: AppBar(title: Text(editing ? s.editPlayer : s.addPlayer)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: s.playerName),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Introduce un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nicknameController,
                decoration: InputDecoration(labelText: s.nickname),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _hand,
                decoration: InputDecoration(labelText: s.throwingHand),
                items: [
                  DropdownMenuItem(value: 'diestro', child: Text(s.rightHanded)),
                  DropdownMenuItem(value: 'zurdo', child: Text(s.leftHanded)),
                ],
                onChanged: (value) => setState(() => _hand = value),
                isExpanded: true,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) {
                    return;
                  }
                  final name = _nameController.text.trim();
                  final nickname = _nicknameController.text.trim().isEmpty
                      ? null
                      : _nicknameController.text.trim();

                  final existing = repo.nameExists(name, excludingId: widget.args?.playerId);
                  if (existing) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ya existe un jugador con ese nombre.')),
                    );
                    return;
                  }

                  final playerId = widget.args?.playerId ?? generateId();
                  final player = Player(
                    id: playerId,
                    name: name,
                    nickname: nickname,
                    hand: _hand,
                    createdAt: widget.args?.playerId == null
                        ? DateTime.now()
                        : ref.read(playerProvider(playerId))?.createdAt ?? DateTime.now(),
                  );

                  if (editing) {
                    await repo.updatePlayer(player);
                  } else {
                    await repo.addPlayer(player);
                  }

                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.save),
                label: Text(s.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}