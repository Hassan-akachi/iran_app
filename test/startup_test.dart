import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/core/animated_splash.dart';
import 'package:iran_app/data/models.dart';
import 'package:iran_app/data/providers.dart';
import 'package:iran_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The server is asleep: "who am I?" never answers.
class _SleepingServer extends AuthController {
  @override
  Future<AppUser?> build() => Completer<AppUser?>().future;
}

void main() {
  test('the waking message appears after 6 seconds and gets longer after 20', () {
    expect(AnimatedSplash.waitStage(const Duration(seconds: 3)), SplashWait.quiet);
    expect(AnimatedSplash.waitStage(const Duration(seconds: 6)), SplashWait.waking);
    expect(AnimatedSplash.waitStage(const Duration(seconds: 25)), SplashWait.long);
  });

  // Before the fix, the app read its translations above MaterialApp after 6 seconds of waiting:
  // that threw, and phones showed a blank grey screen instead of the splash.
  testWidgets('a sleeping server shows a spinner and a message, not a blank screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(ProviderScope(
      overrides: [authProvider.overrideWith(_SleepingServer.new)],
      child: const IranApp(),
    ));
    await tester.pump(const Duration(seconds: 3));            // the intro has played
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('Waking up the server'), findsNothing);

    await tester.pump(const Duration(seconds: 7));            // still asleep after 10 s
    expect(tester.takeException(), isNull);
    expect(find.text('Waking up the server…'), findsOneWidget);

    await tester.pump(const Duration(seconds: 15));           // 25 s
    expect(find.textContaining('up to a minute'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());                // stop the splash's timers
    await tester.pump(const Duration(seconds: 2));
  });
}
