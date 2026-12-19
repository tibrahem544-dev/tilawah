import 'package:flutter_test/flutter_test.dart';
import 'package:tilawah/data/quran.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled Tanzil text is complete and untouched', () async {
    final quran = await Quran.load();
    expect(quran.surahs.length, 114);
    expect(quran.surahs.fold<int>(0, (a, s) => a + s.ayahCount), 6236);
    expect(quran.byNumber(1).ayahCount, 7);
    expect(quran.byNumber(2).ayahCount, 286);
    expect(quran.byNumber(114).ayahCount, 6);
    expect(quran.sourceUrl, contains('tanzil.net'));
    expect(quran.license.toLowerCase(), contains('tanzil'));

    // Ayah 1 of Al-Baqara is displayed without the repeated basmala prefix,
    // which is shown once as the surah header instead.
    expect(quran.byNumber(2).ayah(1).startsWith(quran.basmala), isFalse);
    expect(quran.byNumber(9).hasBasmalaHeader, isFalse);
    expect(quran.byNumber(1).hasBasmalaHeader, isFalse);
    for (final s in quran.surahs) {
      for (final a in s.ayahs) {
        expect(a.trim(), isNotEmpty);
      }
    }
  });
}
