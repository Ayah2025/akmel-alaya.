/// Story data for the children's section.
///
/// Narration audio is bundled per page. Qur'anic verses are never narrated by
/// a machine voice: they are recited by the reciter, from the per-ayah audio.
class StoryPage {
  final String text;
  final String image;
  final String narration;

  /// The verse shown in the "الآية" box, recited on demand.
  final String? verseText;
  final int? verseSurah;
  final List<int> verseAyahs;

  const StoryPage({
    required this.text,
    required this.image,
    required this.narration,
    this.verseText,
    this.verseSurah,
    this.verseAyahs = const [],
  });

  bool get hasVerse => verseText != null && verseAyahs.isNotEmpty;
}

class Story {
  final String id;
  final String title;
  final String subtitle;
  final String cover;
  final List<StoryPage> pages;

  const Story({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.cover,
    required this.pages,
  });
}

const String _dir = 'assets/stories/fil';

const Story abuAlFeel = Story(
  id: 'fil',
  title: 'أصحاب الفيل',
  subtitle: 'حكاية من سورة الفيل',
  cover: '$_dir/page2.jpg',
  pages: [
    StoryPage(
      text: 'في بلاد اليمن، من زمان جدًا، كان فيه ملك اسمه أبرهة. '
          'بنى كنيسة كبيرة جدًا، وكان عايز الناس كلها تسيب الكعبة وتروح تصلي هناك.',
      image: '$_dir/page1.jpg',
      narration: '$_dir/page1.mp3',
    ),
    StoryPage(
      text: 'أبرهة زعل، وجمّع جيش كبير، ومعه فيل ضخم. '
          'الجيش كله اتحرك ناحية مكة عشان يهدّوا الكعبة.',
      image: '$_dir/page2.jpg',
      narration: '$_dir/page2.mp3',
      verseText: 'أَلَمْ تَرَ كَيْفَ فَعَلَ رَبُّكَ بِأَصْحَابِ الْفِيلِ',
      verseSurah: 105,
      verseAyahs: [1],
    ),
    StoryPage(
      text: 'الناس في مكة خافوا جدًا. جدّ النبي محمد صلى الله عليه وسلم، '
          'عبد المطلب، راح للملك وكلّمه بهدوء وطلب منه يرجع.',
      image: '$_dir/page3.jpg',
      narration: '$_dir/page3.mp3',
    ),
    StoryPage(
      text: 'أبرهة رفض وقال: أنا جاي أهدّ الكعبة. '
          'فرجع عبد المطلب وقال للناس: الكعبة ليها رب يحميها.',
      image: '$_dir/page4.jpg',
      narration: '$_dir/page4.mp3',
    ),
    StoryPage(
      text: 'الصبح، الفيل برك على الأرض ومشي خالص. '
          'الجيش حاول يزقه ويشده، ما قدرش يحركه.',
      image: '$_dir/page5.jpg',
      narration: '$_dir/page5.mp3',
    ),
    StoryPage(
      text: 'وفجأة، جت طيور كتير من ناحية البحر، ومعاها حجارة صغيرة من طين.',
      image: '$_dir/page6.jpg',
      narration: '$_dir/page6.mp3',
      verseText: 'وَأَرْسَلَ عَلَيْهِمْ طَيْرًا أَبَابِيلَ',
      verseSurah: 105,
      verseAyahs: [3],
    ),
    StoryPage(
      text: 'الطيور رمت الحجارة على الجيش، والجيش اتلخبط وهرب. '
          'وربنا جعلهم زي ورق زرع اتاكل.',
      image: '$_dir/page7.jpg',
      narration: '$_dir/page7.mp3',
      verseText: 'تَرْمِيهِم بِحِجَارَةٍ مِّن سِجِّيلٍ ۝ فَجَعَلَهُمْ كَعَصْفٍ مَّأْكُولٍ',
      verseSurah: 105,
      verseAyahs: [4, 5],
    ),
    StoryPage(
      text: 'الكعبة فضلت واقفة، والناس عرفوا إن ربنا هو اللي حمى بيته. '
          'وفي نفس السنة دي اتولد النبي محمد صلى الله عليه وسلم.',
      image: '$_dir/page8.jpg',
      narration: '$_dir/page8.mp3',
      verseText: 'أَلَمْ تَرَ كَيْفَ فَعَلَ رَبُّكَ بِأَصْحَابِ الْفِيلِ',
      verseSurah: 105,
      verseAyahs: [1],
    ),
  ],
);

const List<Story> allStories = [abuAlFeel];

/// Arabic names for the surahs the stories quote.
const Map<int, String> kSurahNames = {
  11: 'هود',
  21: 'الأنبياء',
  37: 'الصافات',
  54: 'القمر',
  71: 'نوح',
  105: 'الفيل',
};

String surahNameOf(int number) => kSurahNames[number] ?? 'سورة $number';
