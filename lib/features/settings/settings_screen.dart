import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/theme_mode.dart';
import '../../core/tour/spotlight_tour.dart';
import '../../data/providers.dart';
import '../notifications/reminder_settings_screen.dart';
import '../kinship/kinship_language.dart';
import '../../data/models.dart';
import '../legal/legal_screens.dart';
import 'delete_account.dart';
import 'faq_screen.dart';
import '../../core/data_saver.dart';
import '../../l10n/l10n.dart';

/// Account, appearance, reminders and help in one place.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;
    final mode = ref.watch(themeModeProvider);

    Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(title.toUpperCase(),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: IranColors.muted)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settings)),
      body: ListView(
        children: [
          if (user != null)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: IranColors.indigo,
                child: Text(user.displayName.isEmpty ? '?' : user.displayName[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
              title: Text(user.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(user.email),
            ),
          section(context.l10n.appearance),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.system, label: Text(context.l10n.themeSystem), icon: const Icon(Icons.brightness_auto_outlined)),
                ButtonSegment(value: ThemeMode.light, label: Text(context.l10n.themeLight), icon: const Icon(Icons.light_mode_outlined)),
                ButtonSegment(value: ThemeMode.dark, label: Text(context.l10n.themeDark), icon: const Icon(Icons.dark_mode_outlined)),
              ],
              selected: {mode},
              onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).set(s.first),
            ),
          ),
          section(context.l10n.dataSection),
          ValueListenableBuilder<bool>(
            valueListenable: DataSaver.on,
            builder: (context, on, _) => SwitchListTile(
              secondary: const Icon(Icons.data_saver_on_outlined),
              title: Text(context.l10n.dataSaver),
              subtitle: Text(context.l10n.dataSaverSubtitle),
              value: on,
              onChanged: DataSaver.set,
            ),
          ),
          section(context.l10n.language),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(context.l10n.appLanguage),
            subtitle: Text(() {
              final code = ref.watch(localeProvider)?.languageCode;
              final match = appLanguages.where((l) => l.code == code);
              return match.isEmpty ? context.l10n.followPhone : match.first.name;
            }()),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showAppLanguagePicker(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(context.l10n.relationshipWords),
            subtitle: Text(() {
              final code = ref.watch(kinshipLanguageProvider).valueOrNull ?? 'EN';
              final match = kinshipLanguages.where((l) => l.$1 == code);
              return match.isEmpty ? 'English' : '${match.first.$2} · ${match.first.$3}';
            }()),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showKinshipLanguagePicker(context, ref),
          ),
          section(context.l10n.notifications),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: Text(context.l10n.reminders),
            subtitle: Text(context.l10n.remindersSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReminderSettingsScreen())),
          ),
          section('Help'),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: Text(context.l10n.helpFaqs),
            subtitle: Text(context.l10n.helpFaqsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FaqScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.tour_outlined),
            title: Text(context.l10n.replayTour),
            subtitle: Text(context.l10n.replayTourSubtitle),
            onTap: () async {
              await TourMemory.reset(TourMemory.treeTour);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.replayTourDone)),
              );
            },
          ),
          section(context.l10n.privacyLegal),
          SwitchListTile(
            secondary: const Icon(Icons.health_and_safety_outlined),
            title: Text(context.l10n.allowHealth),
            subtitle: Text(context.l10n.allowHealthSubtitle),
            value: user?.healthConsent ?? false,
            onChanged: user == null
                ? null
                : (v) async {
                    try {
                      final updated = await ref.read(apiProvider).setHealthConsent(v);
                      ref.read(authProvider.notifier).updated(updated);
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                      }
                    }
                  },
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(context.l10n.privacyPolicy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openLegal(context, LegalDoc.privacy),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(context.l10n.termsOfUse),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openLegal(context, LegalDoc.terms),
          ),
          section(context.l10n.about),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Ìran'),
            subtitle: Text(context.l10n.tagline),
          ),
          ListTile(
            leading: const Icon(Icons.dns_outlined),
            title: Text(context.l10n.server),
            subtitle: Text(AppConfig.apiUrl),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                ref.read(authProvider.notifier).logout();
              },
              icon: const Icon(Icons.logout),
              label: Text(context.l10n.logOut),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const DeleteAccountScreen())),
              icon: const Icon(Icons.delete_forever_outlined),
              label: Text(context.l10n.deleteMyAccount),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// English, Français, العربية, or follow the phone. Arabic switches the layout to right-to-left.
Future<void> showAppLanguagePicker(BuildContext context, WidgetRef ref) async {
  final current = ref.read(localeProvider)?.languageCode;
  final picked = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
          leading: Icon(current == null ? Icons.radio_button_checked : Icons.radio_button_unchecked),
          title: Text(sheet.l10n.followPhone),
          onTap: () => Navigator.pop(sheet, ''),
        ),
        for (final l in appLanguages)
          ListTile(
            leading: Icon(current == l.code ? Icons.radio_button_checked : Icons.radio_button_unchecked),
            title: Text(l.name),
            onTap: () => Navigator.pop(sheet, l.code),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Text(sheet.l10n.englishOnlyNote, style: const TextStyle(color: IranColors.muted, fontSize: 12)),
        ),
      ]),
    ),
  );
  if (picked == null) return;
  await ref.read(localeProvider.notifier).set(picked.isEmpty ? null : picked);
}
