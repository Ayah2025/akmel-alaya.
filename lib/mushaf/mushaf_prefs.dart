import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reading position and display settings, remembered between openings.
class MushafPrefs extends ChangeNotifier {
  static const _kPage = 'mushaf_last_page';
  static const _kSurah = 'mushaf_last_surah';
  static const _kFont = 'mushaf_font_index';
  static const _kNight = 'mushaf_night';

  int? lastPage;
  int? lastSurah;
  int fontIndex = 1;
  bool night = false;

  static const List<double> fontSizes = [22, 28, 34];
  static const List<String> fontLabels = ['صغير', 'وسط', 'كبير'];

  double get fontSize => fontSizes[fontIndex.clamp(0, fontSizes.length - 1)];

  static Future<MushafPrefs> load() async {
    final prefs = MushafPrefs();
    try {
      final sp = await SharedPreferences.getInstance();
      prefs.lastPage = sp.getInt(_kPage);
      prefs.lastSurah = sp.getInt(_kSurah);
      prefs.fontIndex = sp.getInt(_kFont) ?? 1;
      prefs.night = sp.getBool(_kNight) ?? false;
    } catch (_) {
      // A browser that blocks storage still gets a working mushaf.
    }
    return prefs;
  }

  Future<void> remember(int page, int surah) async {
    lastPage = page;
    lastSurah = surah;
    notifyListeners();
    await _write((sp) async {
      await sp.setInt(_kPage, page);
      await sp.setInt(_kSurah, surah);
    });
  }

  Future<void> setFontIndex(int index) async {
    fontIndex = index;
    notifyListeners();
    await _write((sp) => sp.setInt(_kFont, index));
  }

  Future<void> setNight(bool value) async {
    night = value;
    notifyListeners();
    await _write((sp) => sp.setBool(_kNight, value));
  }

  Future<void> _write(Future<void> Function(SharedPreferences) action) async {
    try {
      final sp = await SharedPreferences.getInstance();
      await action(sp);
    } catch (_) {
      // Ignore storage failures; the session still works.
    }
  }
}
