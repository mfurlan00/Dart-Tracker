import "dart:math";

import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import '../../core/strings.dart';
import '../../core/utils.dart';
import '../../data/models/game_type.dart';
import '../../data/models/player.dart';
import '../../data/repositories/matches_repo.dart';
import '../../data/repositories/players_repo.dart';
import '../scoring/scoring_page.dart';
import '../settings/settings_controller.dart';

class NewMatchWizardArguments {
  const NewMatchWizardArguments({this.preselectedPlayers = const []});

  final List<Player> preselectedPlayers;
}

class NewMatchWizardPage extends ConsumerStatefulWidget {
  const NewMatchWizardPage({super.key, this.arguments});

  static const String routeName = '/new-match';

  final NewMatchWizardArguments? arguments;

  @override
  ConsumerState<NewMatchWizardPage> createState() => _NewMatchWizardPageState();
}

class _NewMatchWizardPageState extends ConsumerState<NewMatchWizardPage> {
  int _stepIndex = 0;
  GameType _selectedGameType = GameType.x501;
  final Set<String> _selectedPlayers = {};
  int _startingScore = 501;
  int _legsToWin = 3;
  String? _startingPlayerId;
  bool _randomStart = false;
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final preselected = widget.arguments?.preselectedPlayers ?? [];
    for (final player in preselected) {
      _selectedPlayers.add(player.id);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final playersAsync = ref.watch(playersStreamProvider);
    final repo = ref.watch(matchesRepositoryProvider);

    final players = playersAsync.maybeWhen(data: (data) => data, orElse: () => const <Player>[]);

    return Scaffold(
      appBar: AppBar(title: Text(s.newMatch)),
      body: Stepper(
        currentStep: _stepIndex,
        onStepTapped: (index) => setState(() => _stepIndex = index),
        onStepContinue: () {
          if (_stepIndex == 0) {
            setState(() {
              _stepIndex = 1;
              _updateStartingScore();
            });
          } else if (_stepIndex == 1) {
            if (_selectedPlayers.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Selecciona al menos un jugador.')),
              );
              return;
            }
            setState(() => _stepIndex = 2);
          } else {
            _createMatch(context, repo, players, settings.requireDoubleOut);
          }
        },
        onStepCancel: () {
          if (_stepIndex > 0) {
            setState(() => _stepIndex -= 1);
          } else {
            Navigator.of(context).pop();
          }
        },
        controlsBuilder: (context, details) {
          final isLast = _stepIndex == 2;
          return Row(
            children: [
              ElevatedButton(
                onPressed: details.onStepContinue,
                child: Text(isLast ? s.begin : s.next),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: details.onStepCancel,
                child: Text(s.cancel),
              ),
            ],
          );
        },
        steps: [
          Step(
            title: Text(s.gameType),
            isActive: _stepIndex >= 0,
            content: Column(
              children: [
                RadioListTile<GameType>(
                  value: GameType.x301,
                  groupValue: _selectedGameType,
                  title: const Text('301'),
                  onChanged: (value) => setState(() {
                    _selectedGameType = value!;
                    _updateStartingScore();
                  }),
                ),
                RadioListTile<GameType>(
                  value: GameType.x501,
                  groupValue: _selectedGameType,
                  title: const Text('501'),
                  onChanged: (value) => setState(() {
                    _selectedGameType = value!;
                    _updateStartingScore();
                  }),
                ),
                RadioListTile<GameType>(
                  value: GameType.cricket,
                  groupValue: _selectedGameType,
                  title: const Text('Cricket (prÃ³ximamente)'),
                  onChanged: null,
                ),
              ],
            ),
          ),
          Step(
            title: Text(s.playersSelection),
            isActive: _stepIndex >= 1,
            content: playersAsync.when(
              data: (list) {
                if (list.isEmpty) {
                  return const Text('Agrega jugadores antes de comenzar.');
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: list
                      .map(
                        (player) => CheckboxListTile(
                          value: _selectedPlayers.contains(player.id),
                          onChanged: (checked) {
                            setState(() {
                              if (checked ?? false) {
                                _selectedPlayers.add(player.id);
                              } else {
                                _selectedPlayers.remove(player.id);
                              }
                            });
                          },
                          title: Text(player.name),
                          subtitle: Text(player.nickname ?? ''),
                        ),
                      )
                      .toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Text('Error: $error'),
            ),
          ),
          Step(
            title: Text(s.options),
            isActive: _stepIndex >= 2,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  initialValue: _startingScore.toString(),
                  decoration: InputDecoration(labelText: s.startingScore),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final parsed = int.tryParse(value);
                    if (parsed != null) {
                      _startingScore = parsed;
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _legsToWin.toString(),
                  decoration: InputDecoration(labelText: s.legsToWin),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final parsed = int.tryParse(value);
                    if (parsed != null) {
                      _legsToWin = parsed;
                    }
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  value: _randomStart,
                  onChanged: (value) => setState(() => _randomStart = value),
                  title: Text('${s.whoStarts} ${_randomStart ? '(aleatorio)' : ''}'),
                ),
                if (!_randomStart)
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: s.whoStarts),
                    value: _startingPlayerId,
                    items: _selectedPlayers
                        .map((id) => DropdownMenuItem(
                              value: id,
                              child: Text(players.firstWhere((player) => player.id == id).name),
                            ))
                        .toList(),
                    onChanged: (value) => setState(() => _startingPlayerId = value),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(labelText: 'Notas'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  value: settings.requireDoubleOut,
                  onChanged: (_) {},
                  title: Text(s.requireDoubleOut),
                  subtitle: const Text('Configurable en Ajustes'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _updateStartingScore() {
    _startingScore = _selectedGameType.defaultStartingScore;
  }

  Future<void> _createMatch(
    BuildContext context,
    MatchesRepository repo,
    List<Player> players,
    bool requireDoubleOut,
  ) async {
    final selectedPlayers = players.where((player) => _selectedPlayers.contains(player.id)).toList();
    if (selectedPlayers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona jugadores vÃ�!lidos.')),
      );
      return;
    }

    final startingPlayerId = _randomStart
        ? selectedPlayers[Random().nextInt(selectedPlayers.length)].id
        : (_startingPlayerId ?? selectedPlayers.first.id);

    final match = await repo.createMatch(
      gameType: _selectedGameType,
      players: selectedPlayers,
      startingScore: _startingScore,
      legsToWin: _legsToWin,
      requireDoubleOut: requireDoubleOut,
      startingPlayerId: startingPlayerId,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      ScoringPage.routeName,
      arguments: ScoringPageArgs(matchId: match.id),
    );
  }
}
