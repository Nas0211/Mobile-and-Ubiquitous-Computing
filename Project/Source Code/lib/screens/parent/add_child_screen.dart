import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/app_theme.dart';
import '../../core/session.dart';
import '../../core/ui_helpers.dart';
import '../../core/widgets.dart';
import '../../data/models/child.dart';
import '../../data/repositories/child_repository.dart';

/// Create a child, or edit one when [child] is passed.
class AddChildScreen extends StatefulWidget {
  final Child? child;
  const AddChildScreen({super.key, this.child});
  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nick = TextEditingController(text: widget.child?.nickname ?? '');
  late final TextEditingController _age = TextEditingController(text: widget.child?.age.toString() ?? '');

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ChildRepository();
    final c = Child(
      id: widget.child?.id,
      userId: Session.user!.id!,
      nickname: _nick.text.trim(),
      age: int.parse(_age.text.trim()),
    );
    widget.child == null ? await repo.create(c) : await repo.update(c);
    if (!mounted) return;
    showMsg(context, AppStrings.t('saved'));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    final editing = widget.child != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? t('editChild') : t('addChild'))),
      body: AppPage(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            // illustration
            HeroBadge(
              icon: editing ? Icons.edit : Icons.child_care,
              color: editing ? AppColors.cyanDark : AppColors.purple,
            ),
            const SizedBox(height: 20),

            // privacy note (kept outside the field so it never touches the next input)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(children: [
                const Icon(Icons.lock_outline, color: AppColors.cyanDark),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    t('privacyNote'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),

            // form card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _form,
                  child: Column(children: [
                    TextFormField(
                      controller: _nick,
                      decoration: InputDecoration(
                        labelText: t('nickname'),
                        prefixIcon: const Icon(Icons.face),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? t('required') : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _age,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: t('age'),
                        prefixIcon: const Icon(Icons.cake),
                      ),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n < 1 || n > 12) ? t('ageInvalid') : null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: Text(t('save').toUpperCase()),
                    ),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}