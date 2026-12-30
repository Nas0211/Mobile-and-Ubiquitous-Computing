import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/app_theme.dart';
import '../../core/ui_helpers.dart';
import '../../core/widgets.dart';
import '../../data/models/reading_log.dart';
import '../../data/repositories/log_repository.dart';

/// Admin: view all reading logs, update and delete them.
class AdminLogsScreen extends StatefulWidget {
  const AdminLogsScreen({super.key});
  @override
  State<AdminLogsScreen> createState() => _AdminLogsScreenState();
}

class _AdminLogsScreenState extends State<AdminLogsScreen> {
  late Future<List<ReadingLog>> _future = LogRepository().all();

  void _reload() => setState(() {
    _future = LogRepository().all();
  });

  Future<void> _edit(ReadingLog l) async {
    final t = AppStrings.t;
    final minutes = TextEditingController(text: '${l.minutes}');
    final notes = TextEditingController(text: l.notes ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${t('edit')}: ${l.childName}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: minutes, keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: t('minutes'))),
          const SizedBox(height: 12),
          TextField(controller: notes, decoration: InputDecoration(labelText: t('notes'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t('save'))),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final m = int.tryParse(minutes.text.trim());
    if (m == null || m < 1 || m > 600) {
      showMsg(context, t('minutesInvalid'), error: true);
      return;
    }
    await LogRepository().update(ReadingLog(
      id: l.id,
      childId: l.childId,
      bookId: l.bookId,
      minutes: m,
      logDate: l.logDate,
      notes: notes.text.trim().isEmpty ? null : notes.text.trim(),
    ));
    if (!mounted) return;
    showMsg(context, t('saved'));
    _reload();
  }

  Future<void> _delete(ReadingLog l) async {
    if (!await confirmDialog(context, AppStrings.t('deleteQuestion'))) return;
    await LogRepository().delete(l.id!);
    if (!mounted) return;
    showMsg(context, AppStrings.t('deleted'));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(title: Text(t('manageLogs'))),
      body: AppPage(
        child: FutureBuilder<List<ReadingLog>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final logs = snap.data!;
            if (logs.isEmpty) {
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const HeroBadge(icon: Icons.list_alt, color: AppColors.purple, size: 90),
                  const SizedBox(height: 16),
                  Text(t('noData'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ]),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: logs.length,
              itemBuilder: (_, i) {
                final l = logs[i];
                final color = AppColors.cardColors[i % AppColors.cardColors.length];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                    isThreeLine: true,
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: color,
                      child: Text('${l.minutes}',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w900)),
                    ),
                    title: Text('${l.childName}',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                        '${l.minutes} min  |  ${l.logDate}\n${l.bookTitle ?? t('noBook')}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: AppColors.purple),
                        tooltip: t('edit'),
                        onPressed: () => _edit(l),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: AppColors.red),
                        tooltip: t('delete'),
                        onPressed: () => _delete(l),
                      ),
                    ]),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}