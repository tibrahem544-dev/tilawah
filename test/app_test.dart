import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tilawah/data/quran.dart';
import 'package:tilawah/screens/surah_list_screen.dart';
import 'package:tilawah/state/player.dart';

void main() {
  late Quran quran;

  setUpAll(() async {
    quran = await Quran.load();
  });

  testWidgets('surah list opens a surah and renders its ayahs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final player = TilawahPlayer();
    addTearDown(player.dispose);

    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: SurahListScreen(
          quran: quran,
          player: player,
          lastPosition: null,
          onPositionChanged: (_) {},
        ),
      ),
    ));
    await tester.pump();

    expect(find.text('القرآن الكريم'), findsOneWidget);
    expect(find.text('الفاتحة'), findsWidgets);
    expect(find.text('البقرة'), findsWidgets);

    await tester.tap(find.text('الفاتحة').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('مكية · ٧ آيات'), findsWidgets);
    expect(find.text('آية ١ من ٧'), findsOneWidget);
    expect(find.textContaining('﴿١﴾', findRichText: true), findsWidgets);
    expect(find.textContaining('﴿٢﴾', findRichText: true), findsWidgets);
  });
}
