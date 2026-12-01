import 'package:flutter_test/flutter_test.dart';
import 'package:muse_app/app/muse_app.dart';

void main() {
  testWidgets('Muse app loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MuseApp());

    expect(find.byType(MuseApp), findsOneWidget);
  });
}
