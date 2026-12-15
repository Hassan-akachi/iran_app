import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// `context.l10n.familyDues` instead of `AppLocalizations.of(context).familyDues`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The languages the app speaks. Arabic is laid out right to left automatically.
const appLanguages = <({String code, String name})>[
  (code: 'en', name: 'English'),
  (code: 'fr', name: 'Français'),
  (code: 'ar', name: 'العربية'),
];

/// The chosen language, or null to follow the phone's.
final localeProvider = NotifierProvider<LocaleController, Locale?>(LocaleController.new);

class LocaleController extends Notifier<Locale?> {
  static const _key = 'iran.locale';

  @override
  Locale? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final saved = (await SharedPreferences.getInstance()).getString(_key);
    if (saved != null && appLanguages.any((l) => l.code == saved)) state = Locale(saved);
  }

  Future<void> set(String? code) async {
    state = code == null ? null : Locale(code);
    final prefs = await SharedPreferences.getInstance();
    if (code == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, code);
    }
  }
}
