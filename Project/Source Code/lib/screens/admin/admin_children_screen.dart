import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/app_theme.dart';
import '../../core/ui_helpers.dart';
import '../../core/widgets.dart';
import '../../data/models/child.dart';
import '../../data/repositories/child_repository.dart';

/// Admin: view all children (with parent name), update and delete.
class AdminChildrenScreen extends StatefulWidget {
  const AdminChildrenScreen({super.key});
  @override
  State<AdminChildrenScreen> createState() => _AdminChildrenScreenState();
}

class _AdminChildrenScreenState extends State<AdminChildrenScreen> {
  late Future<List<Child>> _future = ChildRepository().all();

  void _reload() => setState(() {
    _future = ChildRepository().all();
  });

  Future<void> _edit(Child c) async {
    final t = AppStrings.t;
    final nick = TextEditingController(text: c.nickname);
    final age = TextEditingController(text: '${c.age}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('editChild')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nick, decoration: InputDecoration(labelText: t('nickname'))),
          const SizedBox(height: 12),
          TextField(controller: age, keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: t('age'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t('save'))),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final a = int.tryParse(age.text.trim());
    if (nick.text.trim().isEmpty) {
      showMsg(context, t('required'), error: true);
      return;
    }
    if (a == null || a < 1 || a > 12) {
      showMsg(context, t('ageInvalid'), error: true);
      return;
    }
    await ChildRepository().update(Child(id: c.id, userId: c.userId, nickname: nick.text.trim(), age: a));
    if (!mounted) return;
    showMsg(context, t('saved'));
    _reload();
  }

  Future<void> _delete(Child c) async {
    if (!await confirmDialog(context, AppStrings.t('deleteQuestion'))) return;
    await ChildRepository().delete(c.id!);
    if (!mounted) return;
    showMsg(context, AppStrings.t('deleted'));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(title: Text(t('manageChildren'))),
      body: AppPage(
        child: FutureBuilder<List<Child>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final list = snap.data!;
            if (list.isEmpty) {
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const HeroBadge(icon: Icons.child_care, color: AppColors.purple, size: 90),
                  const SizedBox(height: 16),
                  Text(t('noData'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ]),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final c = list[i];
                final color = AppColors.cardColors[i % AppColors.cardColors.length];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: color,
                      child: Text(
                        c.nickname.isEmpty ? '?' : c.nickname[0].toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20),
                      ),
                    ),
                    title: Text('${c.nickname} (${c.age})',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${t('parent')}: ${c.parentName ?? '-'}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: AppColors.purple),
                        tooltip: t('edit'),
                        onPressed: () => _edit(c),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: AppColors.red),
                        tooltip: t('delete'),
                        onPressed: () => _delete(c),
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