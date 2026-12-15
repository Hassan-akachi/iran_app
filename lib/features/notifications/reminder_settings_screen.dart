import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/push_service.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';

final _settingsProvider = FutureProvider.autoDispose<ReminderSettings>((ref) => ref.watch(apiProvider).reminderSettings());

/// When reminders arrive: on the day, plus N days before, at a chosen hour in your time zone.
class ReminderSettingsScreen extends ConsumerStatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  ConsumerState<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends ConsumerState<ReminderSettingsScreen> {
  ReminderSettings? _edit;
  bool _saving = false;

  static const _zones = [
    'Africa/Lagos', 'Africa/Accra', 'Africa/Nairobi', 'Africa/Johannesburg', 'Africa/Cairo',
    'Europe/London', 'Europe/Dublin', 'Europe/Berlin', 'Europe/Paris',
    'America/New_York', 'America/Chicago', 'America/Denver', 'America/Los_Angeles', 'America/Toronto',
    'Asia/Dubai', 'Asia/Kolkata', 'Australia/Sydney', 'UTC',
  ];

  Future<void> _save(ReminderSettings s) async {
    setState(() => _saving = true);
    try {
      final saved = await ref.read(apiProvider).updateReminderSettings(s);
      setState(() => _edit = saved);
      _snack('Saved');
    } catch (e) {
      _snack('$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _test() async {
    try {
      _snack(await ref.read(apiProvider).sendTestNotification());
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) ref.invalidate(inboxProvider);
      });
    } catch (e) {
      _snack('$e');
    }
  }

  void _snack(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  ReminderSettings _copy(ReminderSettings s,
          {bool? enabled, int? daysBefore, int? hour, String? timeZone, bool? emailReminders, bool? weeklyDigest}) =>
      ReminderSettings(
        enabled: enabled ?? s.enabled,
        daysBefore: daysBefore ?? s.daysBefore,
        hour: hour ?? s.hour,
        timeZone: timeZone ?? s.timeZone,
        emailReminders: emailReminders ?? s.emailReminders,
        weeklyDigest: weeklyDigest ?? s.weeklyDigest,
      );

  @override
  Widget build(BuildContext context) {
    final loaded = ref.watch(_settingsProvider);
    final detected = guessTimeZone();

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reminders)),
      body: loaded.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (server) {
          final s = _edit ?? server;
          final zones = {..._zones, s.timeZone, detected}.toList();
          String hourLabel(int h) => MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: h, minute: 0));
          return AbsorbPointer(
            absorbing: _saving,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.remindersMaster),
                  value: s.enabled,
                  onChanged: (v) => _save(_copy(s, enabled: v)),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.remindAhead),
                  subtitle: Text(context.l10n.remindAheadSubtitle),
                  trailing: DropdownButton<int>(
                    value: s.daysBefore,
                    items: [
                      for (final d in const [0, 1, 2, 3, 7, 14])
                        DropdownMenuItem(
                            value: d, child: Text(context.l10n.daysBefore(d))),
                    ],
                    onChanged: s.enabled ? (v) => _save(_copy(s, daysBefore: v)) : null,
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.remindAt),
                  trailing: DropdownButton<int>(
                    value: s.hour,
                    items: [for (var h = 0; h < 24; h++) DropdownMenuItem(value: h, child: Text(hourLabel(h)))],
                    onChanged: s.enabled ? (v) => _save(_copy(s, hour: v)) : null,
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.timeZone),
                  subtitle: detected != s.timeZone
                      ? TextButton(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: AlignmentDirectional.centerStart),
                          onPressed: () => _save(_copy(s, timeZone: detected)),
                          child: Text(context.l10n.usePhoneZone(detected)),
                        )
                      : Text(context.l10n.matchesPhone),
                  trailing: DropdownButton<String>(
                    value: s.timeZone,
                    items: [for (final z in zones) DropdownMenuItem(value: z, child: Text(z.replaceAll('_', ' ')))],
                    onChanged: (v) => _save(_copy(s, timeZone: v)),
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(context.l10n.emailHeading, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                SwitchListTile(
                  title: Text(context.l10n.emailReminders),
                  subtitle: Text(context.l10n.emailRemindersSubtitle),
                  value: s.emailReminders,
                  onChanged: s.enabled ? (v) => _save(_copy(s, emailReminders: v)) : null,
                ),
                SwitchListTile(
                  title: Text(context.l10n.weeklyDigest),
                  subtitle: Text(context.l10n.weeklyDigestSubtitle),
                  value: s.weeklyDigest,
                  onChanged: (v) => _save(_copy(s, weeklyDigest: v)),
                ),
                const Divider(),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _test,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(context.l10n.sendTest),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.remindersWhere,
                  style: const TextStyle(color: IranColors.muted, fontSize: 12),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
