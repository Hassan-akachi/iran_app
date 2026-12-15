import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/l10n/l10n.dart';
import 'package:iran_app/core/tour/spotlight_tour.dart';

void main() {
  final a = GlobalKey(), b = GlobalKey(), missing = GlobalKey();
  var done = 0;

  Future<BuildContext> pumpHost(WidgetTester tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(builder: (c) {
          ctx = c;
          return Column(children: [
            ElevatedButton(key: a, onPressed: () {}, child: const Text('Tree')),
            const SizedBox(height: 300),
            ElevatedButton(key: b, onPressed: () {}, child: const Text('Search')),
          ]);
        }),
      ),
    ));
    return ctx;
  }

  List<TourStep> steps() => [
        TourStep(target: a, title: 'First', body: 'The tree.'),
        TourStep(target: missing, title: 'Ghost', body: 'Not on screen, so skipped.'),
        TourStep(target: b, title: 'Second', body: 'The search box.'),
      ];

  testWidgets('walks through visible steps, skipping missing ones', (tester) async {
    done = 0;
    final ctx = await pumpHost(tester);
    SpotlightTour.show(ctx, steps(), onDone: () => done++);
    await tester.pumpAndSettle();

    expect(find.text('1 OF 2'), findsOneWidget);
    expect(find.text('First'), findsOneWidget);
    expect(find.text('Back'), findsNothing);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('2 OF 2'), findsOneWidget);
    expect(find.text('Second'), findsOneWidget);
    expect(find.text('Ghost'), findsNothing);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Let’s go'));
    await tester.pumpAndSettle();
    expect(SpotlightTour.isShowing, isFalse);
    expect(find.text('Second'), findsNothing);
    expect(done, 1);
  });

  testWidgets('Escape closes the tour', (tester) async {
    done = 0;
    final ctx = await pumpHost(tester);
    SpotlightTour.show(ctx, steps(), onDone: () => done++);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(SpotlightTour.isShowing, isFalse);
    expect(done, 1);
  });
}
