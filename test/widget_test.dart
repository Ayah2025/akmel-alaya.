import 'package:flutter_test/flutter_test.dart';

import 'package:akmel_alaya/models.dart';

void main() {
  test('Al-Ajmi recitation URLs follow the everyayah sssaaa.mp3 pattern', () {
    expect(alAjmi.urlFor(1, 1),
        'https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps/001001.mp3');
    expect(alAjmi.urlFor(112, 4),
        'https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps/112004.mp3');
    expect(alAjmi.urlFor(2, 255),
        'https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps/002255.mp3');
  });

  test('Surah and Ayah parse the api.alquran.cloud payload shape', () {
    final surah = Surah.fromJson(<String, dynamic>{
      'number': 112,
      'name': 'سورة الإخلاص',
      'numberOfAyahs': 4,
    });
    expect(surah.number, 112);
    expect(surah.ayahCount, 4);

    final ayah = Ayah.fromJson(<String, dynamic>{
      'number': 6222,
      'numberInSurah': 1,
      'text': 'قُلْ هُوَ ٱللَّهُ أَحَدٌ',
    });
    expect(ayah.globalNumber, 6222);
    expect(ayah.numberInSurah, 1);
    expect(ayah.text.isNotEmpty, true);
  });
}
