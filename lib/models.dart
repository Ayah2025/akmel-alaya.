/// Data models and reciter configuration for أكمل الآية.
class Surah {
  final int number;
  final String name;
  final int ayahCount;

  const Surah({
    required this.number,
    required this.name,
    required this.ayahCount,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      number: json['number'] as int,
      name: json['name'] as String,
      ayahCount: json['numberOfAyahs'] as int,
    );
  }
}

class Ayah {
  final int numberInSurah;
  final int globalNumber;
  final String text;

  const Ayah({
    required this.numberInSurah,
    required this.globalNumber,
    required this.text,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    return Ayah(
      numberInSurah: json['numberInSurah'] as int,
      globalNumber: json['number'] as int,
      text: json['text'] as String,
    );
  }
}

/// A per-ayah recitation source.
///
/// everyayah.com stores one mp3 per ayah, named sssaaa.mp3
/// (three digits of surah number, three digits of ayah number).
class Reciter {
  final String id;
  final String name;
  final String baseUrl;

  const Reciter({
    required this.id,
    required this.name,
    required this.baseUrl,
  });

  String urlFor(int surahNumber, int ayahNumber) {
    final surah = surahNumber.toString().padLeft(3, '0');
    final ayah = ayahNumber.toString().padLeft(3, '0');
    return '$baseUrl$surah$ayah.mp3';
  }
}

/// الشيخ أحمد بن علي العجمي - the reciter Aya asked for.
const Reciter alAjmi = Reciter(
  id: 'alajmi',
  name: 'أحمد بن علي العجمي',
  baseUrl: 'https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps/',
);

const List<int> kQuestionCounts = [5, 10, 20];
