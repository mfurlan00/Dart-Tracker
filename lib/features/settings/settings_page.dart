import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:hive/hive.dart";

import '../../core/hive_adapters.dart';
import '../../core/strings.dart';
import '../../core/utils.dart';
import '../../data/models/player.dart';
import '../../data/repositories/matches_repo.dart';
import '../../data/repositories/players_repo.dart';
import 'settings_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const String routeName = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final players = ref.watch(playersStreamProvider).maybeWhen(
          data: (list) => list,
          orElse: () => const <Player>[],
        );
    final matchesRepo = ref.read(matchesRepositoryProvider);
    final playersRepo = ref.read(playersRepositoryProvider);

    Future<void> exportJson() async {
      final json = await matchesRepo.exportAsJson(players: players);
      await controller.recordBackup(content: json);
      if (context.mounted) {
        await _showExportDialog(context, s.exportJson, json);
      }
    }

    Future<void> exportCsv() async {
      final csv = await matchesRepo.exportAsCsv(players: players);
      if (context.mounted) {
        await _showExportDialog(context, s.exportCsv, csv);
      }
    }

    Future<void> importJson() async {
      final backup = await matchesRepo.exportAsJson(players: players);
      await controller.recordBackup(content: backup);
      final data = await _showImportDialog(context);
      if (data != null && data.isNotEmpty) {
        await matchesRepo.importFromJson(data, playersRepository: playersRepo);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.importSuccess)),
          );
        }
      }
    }

    Future<void> resetData() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(s.resetData),
          content: Text(s.confirmReset),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(s.accept)),
          ],
        ),
      );
      if (confirmed == true) {
        await Hive.box<Player>(playersBoxName).clear();
        await Hive.box(matchesBoxName).clear();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.resetSuccess)),
          );
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.theme, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ThemeMode>(
                    value: settings.themeMode,
                    items: const [
                      DropdownMenuItem(value: ThemeMode.system, child: Text('Sistema')),
                      DropdownMenuItem(value: ThemeMode.light, child: Text('Claro')),
                      DropdownMenuItem(value: ThemeMode.dark, child: Text('Oscuro')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        controller.updateThemeMode(value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: settings.requireDoubleOut,
                    onChanged: controller.updateRequireDoubleOut,
                    title: Text(s.requireDoubleOut),
                  ),
                  if (settings.lastBackup != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('Ultimo backup: ${formatShortDate(settings.lastBackup!)}'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.exportData, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ElevatedButton.icon(
                        onPressed: exportJson,
                        icon: const Icon(Icons.file_download),
                        label: Text(s.exportJson),
                      ),
                      OutlinedButton.icon(
                        onPressed: exportCsv,
                        icon: const Icon(Icons.file_download),
                        label: Text(s.exportCsv),
                      ),
                      ElevatedButton.icon(
                        onPressed: importJson,
                        icon: const Icon(Icons.file_upload),
                        label: Text(s.importData),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                onPressed: resetData,
                icon: const Icon(Icons.delete_forever),
                label: Text(s.resetData),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showExportDialog(BuildContext context, String title, String content) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(content),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: content));
              Navigator.pop(context);
            },
            child: const Text('Copiar y cerrar'),
          ),
        ],
      ),
    );
  }

  Future<String?> _showImportDialog(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Importar JSON'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: controller,
            maxLines: 10,
            decoration: const InputDecoration(hintText: 'Pega el JSON aqui'),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, null), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Importar')),
        ],
      ),
    );
    controller.dispose();
    return result;
  }
}