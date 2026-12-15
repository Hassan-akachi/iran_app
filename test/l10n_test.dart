import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/features/auth/login_screen.dart';
import 'package:iran_app/l10n/l10n.dart';

Widget _login(Locale locale) => ProviderScope(
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LoginScreen(),
      ),
    );

void main() {
  testWidgets('sign-in screen in French', (tester) async {
    await tester.pumpWidget(_login(const Locale('fr')));
    await tester.pump();
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
  });

  testWidgets('Arabic is laid out right to left', (tester) async {
    await tester.pumpWidget(_login(const Locale('ar')));
    await tester.pump();
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(LoginScreen))), TextDirection.rtl);
  });

  test('every English string has a French and an Arabic translation', () {
    Map<String, dynamic> read(String lang) =>
        jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
    final keys = read('en').keys.where((k) => !k.startsWith('@')).toSet();
    for (final lang in ['fr', 'ar']) {
      final other = read(lang).keys.where((k) => !k.startsWith('@')).toSet();
      expect(keys.difference(other), isEmpty, reason: 'missing in $lang');
    }
  });

  test('plurals pick the right Arabic form', () async {
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    expect(ar.inDays(1), 'بعد يوم واحد');
    expect(ar.inDays(2), 'بعد يومين');
    expect(ar.inDays(5), endsWith('أيام')); // 3–10: plural "few"
    expect(ar.inDays(11), endsWith('يومًا')); // 11+: "other"
    final fr = await AppLocalizations.delegate.load(const Locale('fr'));
    expect(fr.showPeople(1), 'Afficher 1 personne');
    expect(fr.showPeople(3), 'Afficher 3 personnes');
  });
}
