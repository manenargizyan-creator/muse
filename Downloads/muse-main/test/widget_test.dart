import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:muse_app/app/muse_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  testWidgets('Muse app loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MuseApp()),
    );

    expect(find.byType(MuseApp), findsOneWidget);
  });
}
