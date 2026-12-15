import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/l10n/l10n.dart';
import 'package:iran_app/features/auth/login_screen.dart';

/// Widget tests for the login screen. Riverpod widgets need a ProviderScope above them,
/// just like in main.dart; that was the "No ProviderScope found" error.
Widget _app() => const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LoginScreen(),
      ),
    );

void main() {
  testWidgets('shows email and password fields and a log in button', (tester) async {
    await tester.pumpWidget(_app());

    expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Log in'), findsOneWidget);
  });

  testWidgets('password is hidden until the eye icon is tapped', (tester) async {
    await tester.pumpWidget(_app());

    EditableText password() => tester.widget<EditableText>(
          find.descendant(of: find.widgetWithText(TextFormField, 'Password'), matching: find.byType(EditableText)),
        );

    expect(password().obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(password().obscureText, isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(password().obscureText, isTrue);
  });

  testWidgets('switching to sign-up shows the name field', (tester) async {
    await tester.pumpWidget(_app());

    expect(find.widgetWithText(TextFormField, 'Your name'), findsNothing);
    await tester.tap(find.text('Create an account'));
    await tester.pump();
    expect(find.widgetWithText(TextFormField, 'Your name'), findsOneWidget);
  });

  testWidgets('demo button fills in the demo login', (tester) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.text('Use the demo family'));
    await tester.pump();
    expect(find.text('demo@iran.app'), findsOneWidget);
  });

  testWidgets('sign-up needs the Terms & Privacy box ticked', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.byType(Checkbox), findsNothing); // not on the login form
    await tester.tap(find.text('Create an account'));
    await tester.pump();
    expect(find.byType(Checkbox), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Your name'), 'Ada');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'ada@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'longenough1');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Create account'));
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pump();
    expect(find.textContaining('Please accept the Terms of Use'), findsOneWidget);
  });

  testWidgets('legal links are on the login screen', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Terms of Use'), findsOneWidget);
  });
}
