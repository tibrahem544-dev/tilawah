import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tilawah/main.dart';

/// Runs on a real Android device/emulator in CI: the app must open, list the
/// surahs and render a surah with its ayahs.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  testWidgets('app opens the surah list and shows Al-Fatiha', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TilawahApp());
    await settle(tester);

    expect(find.text('القرآن الكريم'), findsOneWidget);
    expect(find.text('الفاتحة'), findsWidgets);

    await tester.tap(find.text('الفاتحة').first);
    await settle(tester);

    expect(find.textContaining('﴿١﴾', findRichText: true), findsWidgets);
  });
}
