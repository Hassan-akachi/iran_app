import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/features/legal/legal_screens.dart';

void main() {
  testWidgets('renders headings, paragraphs, bullets and bold', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: SimpleMarkdown('# Policy\n\nWe **never** sell data.\n\n## Rights\n- access\n- delete')),
    ));
    expect(find.text('Policy'), findsOneWidget);
    expect(find.text('Rights'), findsOneWidget);
    expect(find.textContaining('never', findRichText: true), findsOneWidget);
    expect(find.textContaining('delete', findRichText: true), findsOneWidget);
  });
}
