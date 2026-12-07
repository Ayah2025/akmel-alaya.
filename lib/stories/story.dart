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

const String _ydir = 'assets/stories/yunus';

const Story yunus = Story(
  id: 'yunus',
  title: 'يونس عليه السلام',
  subtitle: 'حكاية من سورتي الصافات والأنبياء',
  cover: '$_ydir/page5.jpg',
  pages: [
    StoryPage(
      text: 'في مدينة اسمها نينوى، بعت ربنا نبي اسمه يونس عشان ينصح الناس ويعبدوا ربنا لوحدهم.',
      image: '$_ydir/page1.jpg',
      narration: '$_ydir/page1.mp3',
    ),
    StoryPage(
      text: 'الناس ما سمعوش كلامه وسخروا منه. يونس زعل جدًا وساب المدينة من غير ما يستأذن ربنا.',
      image: '$_ydir/page2.jpg',
      narration: '$_ydir/page2.mp3',
      verseText: 'وَإِنَّ يُونُسَ لَمِنَ ٱلْمُرْسَلِينَ',
      verseSurah: 37,
      verseAyahs: [139],
    ),
    StoryPage(
      text: 'ركب مركب في البحر، وفجأة البحر هاج والموج بقى عالي جدًا.',
      image: '$_ydir/page3.jpg',
      narration: '$_ydir/page3.mp3',
    ),
    StoryPage(
      text: 'الخوف دخل في قلوب الناس، فقرروا يقسموا عشان يعرفوا مين اللي هيتلقي في البحر.',
      image: '$_ydir/page4.jpg',
      narration: '$_ydir/page4.mp3',
      verseText: 'فَسَاهَمَ فَكَانَ مِنَ ٱلْمُدْحَضِينَ',
      verseSurah: 37,
      verseAyahs: [141],
    ),
    StoryPage(
      text: 'طلع اسم يونس. رموه في البحر، وجاله حوت كبير وبلعه.',
      image: '$_ydir/page5.jpg',
      narration: '$_ydir/page5.mp3',
      verseText: 'فَٱلْتَقَمَهُ ٱلْحُوتُ وَهُوَ مُلِيمٌۭ',
      verseSurah: 37,
      verseAyahs: [142],
    ),
    StoryPage(
      text: 'في بطن الحوت، في الضلمة، يونس ما يئسش. نادى ربنا ودعاه، واعترف إنه كان غلطان.',
      image: '$_ydir/page6.jpg',
      narration: '$_ydir/page6.mp3',
      verseText: 'وَذَا ٱلنُّونِ إِذ ذَّهَبَ مُغَٰضِبًۭا فَظَنَّ أَن لَّن نَّقْدِرَ عَلَيْهِ فَنَادَىٰ فِى ٱلظُّلُمَٰتِ أَن لَّآ إِلَٰهَ إِلَّآ أَنتَ سُبْحَٰنَكَ إِنِّى كُنتُ مِنَ ٱلظَّٰلِمِينَ',
      verseSurah: 21,
      verseAyahs: [87],
    ),
    StoryPage(
      text: 'ربنا سمع دعاءه ونجاه من الغم.',
      image: '$_ydir/page7.jpg',
      narration: '$_ydir/page7.mp3',
      verseText: 'فَٱسْتَجَبْنَا لَهُۥ وَنَجَّيْنَٰهُ مِنَ ٱلْغَمِّ ۚ وَكَذَٰلِكَ نُۨجِى ٱلْمُؤْمِنِينَ',
      verseSurah: 21,
      verseAyahs: [88],
    ),
    StoryPage(
      text: 'الحوت رماه على الشط، وربنا أنبت عليه شجرة يقطين تظلله. ورجع يونس لقومه، فآمنوا بربنا.',
      image: '$_ydir/page8.jpg',
      narration: '$_ydir/page8.mp3',
      verseText: 'وَأَنۢبَتْنَا عَلَيْهِ شَجَرَةًۭ مِّن يَقْطِينٍۢ',
      verseSurah: 37,
      verseAyahs: [146],
    ),
  ],
);

const String _ndir = 'assets/stories/nuh';

const Story nuh = Story(
  id: 'nuh',
  title: 'نوح عليه السلام',
  subtitle: 'حكاية من سور نوح وهود والقمر',
  cover: '$_ndir/page3.jpg',
  pages: [
    StoryPage(
      text: 'بعد آدم، الناس عاشوا زمان طويل، وبعدين نسوا ربنا وبدأوا يعبدوا تماثيل. '
          'ربنا بعت لهم نبي اسمه نوح عشان يرجّعهم.',
      image: '$_ndir/page1.jpg',
      narration: '$_ndir/page1.mp3',
    ),
    StoryPage(
      text: 'نوح فضل ينصحهم سنين طويلة، بالليل والنهار، لكنهم سدّوا ودنهم وسخروا منه.',
      image: '$_ndir/page2.jpg',
      narration: '$_ndir/page2.mp3',
      verseText: 'قَالَ رَبِّ إِنِّى دَعَوْتُ قَوْمِى لَيْلًۭا وَنَهَارًۭا',
      verseSurah: 71,
      verseAyahs: [5],
    ),
    StoryPage(
      text: 'ربنا قال لنوح يبني سفينة كبيرة. والسفينة في الصحرا حاجة غريبة، فالناس ضحكوا عليه.',
      image: '$_ndir/page3.jpg',
      narration: '$_ndir/page3.mp3',
      verseText: 'وَيَصْنَعُ ٱلْفُلْكَ وَكُلَّمَا مَرَّ عَلَيْهِ مَلَأٌۭ مِّن قَوْمِهِۦ سَخِرُوا۟ مِنْهُ ۚ '
          'قَالَ إِن تَسْخَرُوا۟ مِنَّا فَإِنَّا نَسْخَرُ مِنكُمْ كَمَا تَسْخَرُونَ',
      verseSurah: 11,
      verseAyahs: [38],
    ),
    StoryPage(
      text: 'لما خلصت السفينة، ربنا أمر نوح ياخد من كل حيوان اتنين، وياخد معاه المؤمنين.',
      image: '$_ndir/page4.jpg',
      narration: '$_ndir/page4.mp3',
      verseText: 'حَتَّىٰٓ إِذَا جَآءَ أَمْرُنَا وَفَارَ ٱلتَّنُّورُ قُلْنَا ٱحْمِلْ فِيهَا مِن كُلٍّۢ زَوْجَيْنِ ٱثْنَيْنِ '
          'وَأَهْلَكَ إِلَّا مَن سَبَقَ عَلَيْهِ ٱلْقَوْلُ وَمَنْ ءَامَنَ ۚ وَمَآ ءَامَنَ مَعَهُۥٓ إِلَّا قَلِيلٌۭ',
      verseSurah: 11,
      verseAyahs: [40],
    ),
    StoryPage(
      text: 'المطر نزل بغزارة، والميه طلعت من الأرض، والدنيا بقت بحر.',
      image: '$_ndir/page5.jpg',
      narration: '$_ndir/page5.mp3',
      verseText: 'فَفَتَحْنَآ أَبْوَٰبَ ٱلسَّمَآءِ بِمَآءٍۢ مُّنْهَمِرٍۢ',
      verseSurah: 54,
      verseAyahs: [11],
    ),
    StoryPage(
      text: 'السفينة مشيت في الميه بين موج زي الجبال، ونوح كان خايف على ابنه اللي ما آمنش.',
      image: '$_ndir/page6.jpg',
      narration: '$_ndir/page6.mp3',
      verseText: 'وَهِىَ تَجْرِى بِهِمْ فِى مَوْجٍۢ كَٱلْجِبَالِ وَنَادَىٰ نُوحٌ ٱبْنَهُۥ وَكَانَ فِى مَعْزِلٍۢ '
          'يَٰبُنَىَّ ٱرْكَب مَّعَنَا وَلَا تَكُن مَّعَ ٱلْكَٰفِرِينَ',
      verseSurah: 11,
      verseAyahs: [42],
    ),
    StoryPage(
      text: 'ربنا أمر الميه تنزل، والسفينة وقفت على جبل اسمه الجودي.',
      image: '$_ndir/page7.jpg',
      narration: '$_ndir/page7.mp3',
      verseText: 'وَقِيلَ يَٰٓأَرْضُ ٱبْلَعِى مَآءَكِ وَيَٰسَمَآءُ أَقْلِعِى وَغِيضَ ٱلْمَآءُ وَقُضِىَ ٱلْأَمْرُ '
          'وَٱسْتَوَتْ عَلَى ٱلْجُودِىِّ ۖ وَقِيلَ بُعْدًۭا لِّلْقَوْمِ ٱلظَّٰلِمِينَ',
      verseSurah: 11,
      verseAyahs: [44],
    ),
    StoryPage(
      text: 'نوح نزل هو واللي معاه، وربنا بارك فيهم، وبدأت الحياة من جديد.',
      image: '$_ndir/page8.jpg',
      narration: '$_ndir/page8.mp3',
    ),
  ],
);

const List<Story> allStories = [abuAlFeel, yunus, nuh];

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
