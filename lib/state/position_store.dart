import 'package:shared_preferences/shared_preferences.dart';

/// Remembers where the listener stopped: last surah and last ayah.
class PositionStore {
  static const _kSurah = 'last_surah';
  static const _kAyah = 'last_ayah';
  static const _kReciter = 'reciter_id';

  static Future<(int surah, int ayah)?> readLast() async {
    final prefs = await SharedPreferences.getInstance();
    final surah = prefs.getInt(_kSurah);
    final ayah = prefs.getInt(_kAyah);
    if (surah == null || ayah == null || surah < 1 || surah > 114) return null;
    return (surah, ayah);
  }

  static Future<void> saveLast(int surah, int ayah) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kSurah, surah);
    await prefs.setInt(_kAyah, ayah);
  }

  static Future<String?> readReciter() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kReciter);
  }

  static Future<void> saveReciter(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kReciter, id);
  }
}
