import 'dart:convert';
import 'package:flutter/services.dart';

/// Immutable Quran data loaded from the bundled Tanzil asset.
///
/// The asset is the Tanzil Quran text (Uthmani, v1.1) exactly as published;
/// nothing in this file rewrites, corrects or regenerates the text. The only
/// transformation is display-level: Tanzil includes the basmala as a prefix of
/// ayah 1 in every surah except Al-Fatiha and At-Tawba, so that exact prefix is
/// lifted out into a header line instead of being repeated inside ayah 1.
class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.translitName,
    required this.revelationType,
    required this.ayahs,
  });

  final int number;
  final String name;
  final String translitName;
  final String revelationType;
  final List<String> ayahs;

  int get ayahCount => ayahs.length;

  /// True for every surah that opens with the basmala as a separate line.
  bool get hasBasmalaHeader => number != 1 && number != 9;

  String ayah(int number1Based) => ayahs[number1Based - 1];
}

class Quran {
  Quran._({
    required this.basmala,
    required this.surahs,
    required this.sourceText,
    required this.sourceUrl,
    required this.license,
  });

  final String basmala;
  final List<Surah> surahs;
  final String sourceText;
  final String sourceUrl;
  final String license;

  Surah byNumber(int n) => surahs[n - 1];

  static Quran? _cached;

  static Future<Quran> load() async {
    if (_cached != null) return _cached!;
    final raw = await rootBundle.loadString('assets/quran.json');
    final data = json.decode(raw) as Map<String, dynamic>;
    final basmala = (data['basmala'] as String).trim();
    final source = data['source'] as Map<String, dynamic>;

    final surahs = <Surah>[];
    for (final s in (data['surahs'] as List<dynamic>)) {
      final m = s as Map<String, dynamic>;
      final rawAyahs = (m['ayahs'] as List<dynamic>).cast<String>();
      final number = m['n'] as int;
      final ayahs = <String>[];
      for (var i = 0; i < rawAyahs.length; i++) {
        var text = rawAyahs[i].trim();
        if (i == 0 && number != 1 && number != 9 && text.startsWith(basmala)) {
          text = text.substring(basmala.length).trim();
        }
        ayahs.add(text);
      }
      surahs.add(Surah(
        number: number,
        name: m['name'] as String,
        translitName: m['tname'] as String,
        revelationType: m['type'] as String,
        ayahs: ayahs,
      ));
    }

    _cached = Quran._(
      basmala: basmala,
      surahs: surahs,
      sourceText: source['text'] as String,
      sourceUrl: source['url'] as String,
      license: source['license'] as String,
    );
    return _cached!;
  }
}

/// Arabic-Indic digits, the way ayah numbers are printed in a mushaf.
const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

String arabicNumber(int n) =>
    n.toString().split('').map((d) => _arabicDigits[int.parse(d)]).join();

/// Arabic plural rules for counting ayahs: 1, 2, 3–10 and 11+ each read
/// differently, so the count is never printed with the wrong noun form.
String ayahCountLabel(int n) {
  if (n == 1) return 'آية واحدة';
  if (n == 2) return 'آيتان';
  if (n >= 3 && n <= 10) return '${arabicNumber(n)} آيات';
  return '${arabicNumber(n)} آية';
}
