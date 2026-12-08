import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muse_app/features/shorts/screens/shorts_screen.dart';

void main() {
  testWidgets('shorts are categorized and require a configured YouTube key', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: ShortsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sports'), findsOneWidget);
    expect(find.text('Gaming'), findsOneWidget);
    expect(
      find.text('Configure a YouTube Data API key to load Shorts.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Gaming'));
    await tester.pumpAndSettle();

    expect(
      find.text('Configure a YouTube Data API key to load Shorts.'),
      findsOneWidget,
    );
  });
}
