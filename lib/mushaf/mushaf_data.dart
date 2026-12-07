import 'dart:convert';

import 'package:flutter/services.dart';

/// One ayah as it sits on a mushaf page.
class MushafAyah {
  final int surah;
  final int ayah;
  final String text;

  const MushafAyah(this.surah, this.ayah, this.text);
}

/// A surah's entry in the index.
class SurahInfo {
  final int number;
  final String name;
  final String type; // مكية / مدنية
  final int ayahCount;
  final int firstPage;

  const SurahInfo({
    required this.number,
    required this.name,
    required this.type,
    required this.ayahCount,
    required this.firstPage,
  });

  /// Matches "الكهف" and "سورة الكهف", with or without diacritics.
  bool matches(String query) {
    final q = _plain(query);
    if (q.isEmpty) return true;
    return _plain(name).contains(q) || _plain('سورة $name').contains(q);
  }

  static String _plain(String s) {
    const diacritics = 'ًٌٍَُِّْـٰٓۡۖۗۘۙۚۛۜ۝';
    final b = StringBuffer();
    for (final rune in s.runes) {
      final ch = String.fromCharCode(rune);
      if (diacritics.contains(ch)) continue;
      b.write(ch == 'أ' || ch == 'إ' || ch == 'آ' ? 'ا' : ch);
    }
    return b.toString().replaceAll('سورة ', '').trim();
  }
}

/// The whole mushaf, bundled as an asset so it never needs the network.
class MushafData {
  final List<SurahInfo> surahs;
  final List<List<MushafAyah>> pages;

  const MushafData(this.surahs, this.pages);

  static const int pageCount = 604;

  static MushafData? _cached;

  static Future<MushafData> load() async {
    final cached = _cached;
    if (cached != null) return cached;

    final raw = await rootBundle.loadString('assets/quran/mushaf.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;

    final firstPages = (map['firstPage'] as List<dynamic>).cast<int?>();
    final surahs = <SurahInfo>[];
    for (final row in (map['surahs'] as List<dynamic>)) {
      final r = row as List<dynamic>;
      final number = r[0] as int;
      surahs.add(SurahInfo(
        number: number,
        name: r[1] as String,
        type: r[2] as String,
        ayahCount: r[3] as int,
        firstPage: firstPages[number - 1] ?? 1,
      ));
    }

    final pages = <List<MushafAyah>>[];
    for (final page in (map['pages'] as List<dynamic>)) {
      final ayahs = <MushafAyah>[];
      for (final row in (page as List<dynamic>)) {
        final r = row as List<dynamic>;
        ayahs.add(MushafAyah(r[0] as int, r[1] as int, r[2] as String));
      }
      pages.add(ayahs);
    }

    final data = MushafData(surahs, pages);
    _cached = data;
    return data;
  }

  SurahInfo surah(int number) => surahs[number - 1];

  List<MushafAyah> page(int number) => pages[number - 1];

  /// The surah and page of the first ayah on a page.
  int surahAtPage(int pageNumber) {
    final ayahs = page(pageNumber);
    return ayahs.isEmpty ? 1 : ayahs.first.surah;
  }
}

/// Arabic-Indic digits, the way a printed mushaf numbers its pages.
String arabicDigits(int n) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return n
      .toString()
      .split('')
      .map((d) => digits[int.parse(d)])
      .join();
}
