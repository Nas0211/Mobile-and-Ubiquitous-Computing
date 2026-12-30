import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/app_theme.dart';
import '../../core/ui_helpers.dart';
import '../../core/widgets.dart';
import '../../services/notification_service.dart';
import '../../services/settings_service.dart';

/// Language + daily reading reminder (notification feature).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _on = false;
  TimeOfDay _time = const TimeOfDay(hour: 19, minute: 0);

  @override
  void initState() {
    super.initState();
    () async {
      final on = await SettingsService.reminderEnabled();
      final time = await SettingsService.reminderTime();
      if (mounted) setState(() { _on = on; _time = time; });
    }();
  }

  Future<void> _apply(bool on, TimeOfDay time) async {
    final t = AppStrings.t;
    if (on) {
      final allowed = await NotificationService.requestPermission();
      if (!mounted) return;
      if (!allowed) {
        showMsg(context, t('permissionDenied'), error: true);
        return;
      }
      await NotificationService.scheduleDaily(time.hour, time.minute, t('reminderTitle'), t('reminderBody'));
    } else {
      await NotificationService.cancelReminder();
    }
    await SettingsService.saveReminder(on, time);
    if (!mounted) return;
    setState(() { _on = on; _time = time; });
    showMsg(context, on ? t('reminderOn') : t('reminderOff'));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) await _apply(_on, picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(title: Text(t('settings'))),
      body: AppPage(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // illustration
            const Center(
              child: HeroBadge(icon: Icons.settings, color: AppColors.purple),
            ),
            const SizedBox(height: 20),

            // language card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.language, color: AppColors.cyanDark),
                      const SizedBox(width: 10),
                      Text(
                        t('language'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'en', label: Text('English')),
                          ButtonSegment(value: 'ms', label: Text('Bahasa Malaysia')),
                        ],
                        selected: {AppStrings.lang.value},
                        // app restarts at home screen
                        onSelectionChanged: (s) => SettingsService.setLanguage(s.first),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // reminder card
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_active, color: AppColors.orange),
                    title: Text(
                      t('reminder'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    value: _on,
                    onChanged: (v) => _apply(v, _time),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.access_time,
                      color: _on ? AppColors.cyanDark : Colors.grey,
                    ),
                    title: Text(
                      t('reminderTime'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(_time.format(context)),
                    trailing: const Icon(Icons.chevron_right),
                    enabled: _on,
                    onTap: _on ? _pickTime : null,
                  ),
                ],
              ),
            ),

            // note shown when notifications are not supported (web)
            if (!NotificationService.supported)
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(children: [
                  const Icon(Icons.info_outline, color: AppColors.cyanDark),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      t('reminderNote'),
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}