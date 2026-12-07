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
      text: 'الصبح، الفيل برك على الأرض ومبقاش يتحرك خالص. '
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

const String _kdir = 'assets/stories/kahf';

const Story kahf = Story(
  id: 'kahf',
  title: 'أصحاب الكهف',
  subtitle: 'حكاية من سورة الكهف',
  cover: '$_kdir/page3.jpg',
  pages: [
    StoryPage(
      text: 'في مدينةٍ قديمة، عاش فتيةٌ شبابٌ يرفضون أن يسجدوا للأصنام. كان الناس يعبدون حجارةً منحوتة، '
          'أما هم فقلوبهم متعلقة بالله وحده. ولما كبر الأمر عليهم، أدركوا أنهم لا يستطيعون البقاء على هذا الحال في مدينتهم.',
      image: '$_kdir/page1.jpg',
      narration: '$_kdir/page1.mp3',
      verseText: 'نَّحْنُ نَقُصُّ عَلَيْكَ نَبَأَهُم بِٱلْحَقِّ ۚ إِنَّهُمْ فِتْيَةٌ ءَامَنُوا۟ بِرَبِّهِمْ وَزِدْنَٰهُمْ هُدًۭى',
      verseSurah: 18,
      verseAyahs: [13],
    ),
    StoryPage(
      text: 'قال بعضهم لبعض: ربنا رب السماوات والأرض، لن ندعو من دونه إلهاً أبداً. لو فعلنا ذلك لقلنا إذن قولاً عظيماً. '
          'وتذكروا قومهم الذين تركوا الحق، وقرروا أن يخرجوا من بينهم.',
      image: '$_kdir/page2.jpg',
      narration: '$_kdir/page2.mp3',
      verseText: 'وَرَبَطْنَا عَلَىٰ قُلُوبِهِمْ إِذْ قَامُوا۟ فَقَالُوا۟ رَبُّنَا رَبُّ ٱلسَّمَٰوَٰتِ وَٱلْأَرْضِ '
          'لَن نَّدْعُوَا۟ مِن دُونِهِۦٓ إِلَٰهًۭا ۖ لَّقَدْ قُلْنَآ إِذًۭا شَطَطًا',
      verseSurah: 18,
      verseAyahs: [14],
    ),
    StoryPage(
      text: 'خرج الفتية من المدينة ليلاً، يمشون بلا زادٍ ولا دليل، حتى وصلوا إلى كهفٍ في الجبل. '
          'وهناك، في الظلام والوحدة، التجأوا إلى الله وقالوا: ربنا آتنا من لدنك رحمة، وهيئ لنا من أمرنا رشداً.',
      image: '$_kdir/page3.jpg',
      narration: '$_kdir/page3.mp3',
      verseText: 'إِذْ أَوَى ٱلْفِتْيَةُ إِلَى ٱلْكَهْفِ فَقَالُوا۟ رَبَّنَآ ءَاتِنَا مِن لَّدُنكَ رَحْمَةًۭ '
          'وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًۭا',
      verseSurah: 18,
      verseAyahs: [10],
    ),
    StoryPage(
      text: 'فاستجاب الله لهم، وضرب على آذانهم النوم في الكهف، فناموا نومةً طويلة. وكانت الشمس تميل عن كهفهم، '
          'وتغيب عنهم ذات الشمال، وهم في فجوةٍ منه، في ظلٍّ لا يصيبهم فيه حرّ.',
      image: '$_kdir/page4.jpg',
      narration: '$_kdir/page4.mp3',
      verseText: 'فَضَرَبْنَا عَلَىٰٓ ءَاذَانِهِمْ فِى ٱلْكَهْفِ سِنِينَ عَدَدًۭا',
      verseSurah: 18,
      verseAyahs: [11],
    ),
    StoryPage(
      text: 'وفي داخل الكهف، كان الله يقلّبهم وهم نائمون، ذات اليمين وذات الشمال، وكلبهم باسطٌ ذراعيه بالوصيد. '
          'ومن نظر إليهم من بعيد حسبهم أيقاظاً، وهم رقودٌ نيام.',
      image: '$_kdir/page5.jpg',
      narration: '$_kdir/page5.mp3',
      verseText: 'وَتَحْسَبُهُمْ أَيْقَاظًۭا وَهُمْ رُقُودٌۭ ۚ وَنُقَلِّبُهُمْ ذَاتَ ٱلْيَمِينِ وَذَاتَ ٱلشِّمَالِ ۖ '
          'وَكَلْبُهُم بَٰسِطٌۭ ذِرَاعَيْهِ بِٱلْوَصِيدِ ۚ لَوِ ٱطَّلَعْتَ عَلَيْهِمْ لَوَلَّيْتَ مِنْهُمْ فِرَارًۭا '
          'وَلَمُلِئْتَ مِنْهُمْ رُعْبًۭا',
      verseSurah: 18,
      verseAyahs: [18],
    ),
    StoryPage(
      text: 'وبعد سنينَ طويلة، بعثهم الله من نومهم، فاستيقظوا وقال بعضهم: كم لبثنا؟ قالوا: لبثنا يوماً أو بعض يوم. '
          'قالوا: ربكم أعلم بما لبثتم.',
      image: '$_kdir/page6.jpg',
      narration: '$_kdir/page6.mp3',
      verseText: 'ثُمَّ بَعَثْنَٰهُمْ لِنَعْلَمَ أَىُّ ٱلْحِزْبَيْنِ أَحْصَىٰ لِمَا لَبِثُوٓا۟ أَمَدًۭا',
      verseSurah: 18,
      verseAyahs: [12],
    ),
    StoryPage(
      text: 'قال أحدهم: فابعثوا أحدكم بورقكم هذا إلى المدينة، فلينظر أيّ الطعام أزكى فليأتكم برزق منه، وليتلطف، '
          'ولا يشعرنّ بكم أحداً. فخرج الفتى إلى المدينة، فوجد قوماً لا يعرفهم، وبيوتاً قد تغيّرت من حوله.',
      image: '$_kdir/page7.jpg',
      narration: '$_kdir/page7.mp3',
      verseText: 'وَكَذَٰلِكَ بَعَثْنَٰهُمْ لِيَتَسَآءَلُوا۟ بَيْنَهُمْ ۚ قَالَ قَآئِلٌۭ مِّنْهُمْ كَمْ لَبِثْتُمْ ۖ '
          'قَالُوا۟ لَبِثْنَا يَوْمًا أَوْ بَعْضَ يَوْمٍۢ ۚ قَالُوا۟ رَبُّكُمْ أَعْلَمُ بِمَا لَبِثْتُمْ '
          'فَٱبْعَثُوٓا۟ أَحَدَكُم بِوَرِقِكُمْ هَٰذِهِۦٓ إِلَى ٱلْمَدِينَةِ فَلْيَنظُرْ أَيُّهَآ أَزْكَىٰ طَعَامًۭا '
          'فَلْيَأْتِكُم بِرِزْقٍۢ مِّنْهُ وَلْيَتَلَطَّفْ وَلَا يُشْعِرَنَّ بِكُمْ أَحَدًا',
      verseSurah: 18,
      verseAyahs: [19],
    ),
    StoryPage(
      text: 'وعرف الناس أن وعد الله حق. ولبثوا في كهفهم ثلاث مائة سنين وازدادوا تسعاً. '
          'وكل من جاء بعدهم يقول: ربنا أعلم بهم، ابنوا عليهم بنياناً.',
      image: '$_kdir/page8.jpg',
      narration: '$_kdir/page8.mp3',
      verseText: 'وَلَبِثُوا۟ فِى كَهْفِهِمْ ثَلَٰثُ مِا۟ئَةٍۢ سِنِينَ وَٱزْدَادُوا۟ تِسْعًۭا',
      verseSurah: 18,
      verseAyahs: [25],
    ),
  ],
);

const String _idir = 'assets/stories/ibrahim';

const Story ibrahim = Story(
  id: 'ibrahim',
  title: 'إبراهيم عليه السلام والنار',
  subtitle: 'حكاية من سور الأنعام والصافات والأنبياء',
  cover: '$_idir/page5.jpg',
  pages: [
    StoryPage(
      text: 'في ليلةٍ صافية، وقف إبراهيم ينظر إلى السماء. رأى نجماً لامعاً فظنّه ربه، فلما غاب قال: لا أحب ما يغيب. '
          'ثم طلع القمر، ثم الشمس، وكلها تغيب وتزول. فأدرك أن الذي لا يغيب ولا يزول هو الله وحده.',
      image: '$_idir/page1.jpg',
      narration: '$_idir/page1.mp3',
      verseText: 'فَلَمَّا جَنَّ عَلَيْهِ ٱلَّيْلُ رَءَا كَوْكَبًۭا ۖ قَالَ هَٰذَا رَبِّى ۖ '
          'فَلَمَّآ أَفَلَ قَالَ لَآ أُحِبُّ ٱلْءَافِلِينَ',
      verseSurah: 6,
      verseAyahs: [76],
    ),
    StoryPage(
      text: 'كان قوم إبراهيم ينحتون أصناماً من الحجر بأيديهم ثم يسجدون لها. '
          'فوقف فيهم وسألهم سؤالاً واحداً: كيف تعبدون حجارةً صنعتموها بأيديكم؟ فلم يجدوا جواباً.',
      image: '$_idir/page2.jpg',
      narration: '$_idir/page2.mp3',
      verseText: 'قَالَ أَتَعْبُدُونَ مَا تَنْحِتُونَ',
      verseSurah: 37,
      verseAyahs: [95],
    ),
    StoryPage(
      text: 'وفي يومٍ من الأيام، دخل إبراهيم معبد الأصنام وحده. نظر إليها صفوفاً صامتة لا تسمع ولا تتكلم، '
          'فجعلها قطعاً صغيرة، وترك كبيرها وحده، لعلهم يرجعون إليه ويسألونه.',
      image: '$_idir/page3.jpg',
      narration: '$_idir/page3.mp3',
      verseText: 'فَجَعَلَهُمْ جُذَٰذًا إِلَّا كَبِيرًۭا لَّهُمْ لَعَلَّهُمْ إِلَيْهِ يَرْجِعُونَ',
      verseSurah: 21,
      verseAyahs: [58],
    ),
    StoryPage(
      text: 'فلما رجع القوم ورأوا ما حدث، صرخوا: من فعل هذا بآلهتنا؟ فقال إبراهيم بهدوء: اسألوا كبيرهم هذا، '
          'فإن كانوا ينطقون فسيسألونه. فسكت القوم، وعرفوا أن الحجر لا ينطق ولا ينفع.',
      image: '$_idir/page4.jpg',
      narration: '$_idir/page4.mp3',
      verseText: 'قَالَ بَلْ فَعَلَهُۥ كَبِيرُهُمْ هَٰذَا فَسْـَٔلُوهُمْ إِن كَانُوا۟ يَنطِقُونَ',
      verseSurah: 21,
      verseAyahs: [63],
    ),
    StoryPage(
      text: 'لكن الغضب عاد إليهم، فاتفقوا على أن يحرقوه انتصاراً لأصنامهم. '
          'فجمعوا حطباً كثيراً، وأشعلوا ناراً عظيمة، وألقوا إبراهيم فيها.',
      image: '$_idir/page5.jpg',
      narration: '$_idir/page5.mp3',
      verseText: 'قَالُوا۟ حَرِّقُوهُ وَٱنصُرُوٓا۟ ءَالِهَتَكُمْ إِن كُنتُمْ فَٰعِلِينَ',
      verseSurah: 21,
      verseAyahs: [68],
    ),
    StoryPage(
      text: 'والنار تشتعل، فأمر الله النار ألا تحرقه ولا تؤذيه. فخبا لهيبها، وصارت برداً عليه، '
          'وإبراهيم في وسطها سليم.',
      image: '$_idir/page6.jpg',
      narration: '$_idir/page6.mp3',
      verseText: 'قُلْنَا يَٰنَارُ كُونِى بَرْدًۭا وَسَلَٰمًا عَلَىٰٓ إِبْرَٰهِيمَ',
      verseSurah: 21,
      verseAyahs: [69],
    ),
    StoryPage(
      text: 'خرج إبراهيم من النار ولم تصبه بأذى، والناس ينظرون ولا يصدقون. '
          'أرادوا به كيداً، فجعلهم الله الأخسرين، وظهر الحق ولو كرهوا.',
      image: '$_idir/page7.jpg',
      narration: '$_idir/page7.mp3',
      verseText: 'وَأَرَادُوا۟ بِهِۦ كَيْدًۭا فَجَعَلْنَٰهُمُ ٱلْأَخْسَرِينَ',
      verseSurah: 21,
      verseAyahs: [70],
    ),
    StoryPage(
      text: 'ثم قال إبراهيم: إني ذاهبٌ إلى ربي، سأترك هذه المدينة وأعبد الله حراً. '
          'فبارك الله فيه، وجعل في ذريته النبوة والكتاب، وصارت قصته تُحكى إلى اليوم.',
      image: '$_idir/page8.jpg',
      narration: '$_idir/page8.mp3',
      verseText: 'وَنَجَّيْنَٰهُ وَلُوطًا إِلَى ٱلْأَرْضِ ٱلَّتِى بَٰرَكْنَا فِيهَا لِلْعَٰلَمِينَ',
      verseSurah: 21,
      verseAyahs: [71],
    ),
  ],
);

const String _sul = 'assets/stories/sulaiman';

const Story sulaiman = Story(
  id: 'sulaiman',
  title: 'سليمان عليه السلام والهدهد وملكة سبأ',
  subtitle: 'حكاية من سورة النمل',
  cover: '$_sul/page1.jpg',
  pages: [
    StoryPage(
      text: 'كان سليمان عليه السلام ملكاً ونبياً، أعطاه الله ملكاً عظيماً، وسخّر له الريح والجن، وعلّمه لغة الطير. '
          'فكان يفهم ما تقوله الطيور، ويعرف أخبارها.',
      image: '$_sul/page1.jpg',
      narration: '$_sul/page1.mp3',
      verseText: 'وَوَرِثَ سُلَيْمَٰنُ دَاوُۥدَ ۖ وَقَالَ يَٰٓأَيُّهَا ٱلنَّاسُ عُلِّمْنَا مَنطِقَ ٱلطَّيْرِ '
          'وَأُوتِينَا مِن كُلِّ شَىْءٍ ۖ إِنَّ هَٰذَا لَهُوَ ٱلْفَضْلُ ٱلْمُبِينُ',
      verseSurah: 27,
      verseAyahs: [16],
    ),
    StoryPage(
      text: 'وفي يومٍ من الأيام، تفقّد سليمان طيوره، فبحث عن الهدهد فلم يجده بينها. '
          'فسأل عنه، وغضب لأنه ذهب من غير إذنه.',
      image: '$_sul/page2.jpg',
      narration: '$_sul/page2.mp3',
      verseText: 'وَتَفَقَّدَ ٱلطَّيْرَ فَقَالَ مَا لِىَ لَآ أَرَى ٱلْهُدْهُدَ أَمْ كَانَ مِنَ ٱلْغَآئِبِينَ',
      verseSurah: 27,
      verseAyahs: [20],
    ),
    StoryPage(
      text: 'ثم جاء الهدهد، فقال: إني رأيت شيئاً عجيباً. في أرضٍ بعيدة ملكةٌ تحكم شعباً، ولها سرير عظيم، '
          'وقومها يعبدون الشمس من دون الله.',
      image: '$_sul/page3.jpg',
      narration: '$_sul/page3.mp3',
      verseText: 'فَمَكَثَ غَيْرَ بَعِيدٍۢ فَقَالَ أَحَطتُ بِمَا لَمْ تُحِطْ بِهِۦ وَجِئْتُكَ مِن سَبَإٍۭ بِنَبَإٍۢ يَقِينٍ',
      verseSurah: 27,
      verseAyahs: [22],
    ),
    StoryPage(
      text: 'فكتب سليمان رسالةً إلى الملكة، وقال للهدهد: خذها وألقها بين يديها، ثم انتظر واعرف ماذا ستفعل. '
          'فطار الهدهد بالرسالة إلى قصرها، وألقاها أمامها.',
      image: '$_sul/page4.jpg',
      narration: '$_sul/page4.mp3',
      verseText: 'ٱذْهَب بِّكِتَٰبِى هَٰذَا فَأَلْقِهْ إِلَيْهِمْ ثُمَّ تَوَلَّ عَنْهُمْ فَٱنظُرْ مَاذَا يَرْجِعُونَ',
      verseSurah: 27,
      verseAyahs: [28],
    ),
    StoryPage(
      text: 'فتحت الملكة الرسالة وقرأتها، فوجدتها تبدأ باسم الله، وتدعوها إلى ألا تتكبر، وأن تأتي مسلمة لله. '
          'فجمعت كبار قومها واستشارتهم في الأمر.',
      image: '$_sul/page5.jpg',
      narration: '$_sul/page5.mp3',
      verseText: 'إِنَّهُۥ مِن سُلَيْمَٰنَ وَإِنَّهُۥ بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
      verseSurah: 27,
      verseAyahs: [30],
    ),
    StoryPage(
      text: 'فجمعت الملكة وزراءها وقالت: أشيروا عليّ في هذا الأمر. '
          'قالوا: نحن أصحاب قوة، والقرار قرارك، فاختاري ما ترين.',
      image: '$_sul/page6.jpg',
      narration: '$_sul/page6.mp3',
      verseText: 'قَالُوا۟ نَحْنُ أُو۟لُوا۟ قُوَّةٍۢ وَأُو۟لُوا۟ بَأْسٍۢ شَدِيدٍۢ وَٱلْأَمْرُ إِلَيْكِ فَٱنظُرِى مَاذَا تَأْمُرِينَ',
      verseSurah: 27,
      verseAyahs: [33],
    ),
    StoryPage(
      text: 'وأراد سليمان أن يُريها قدرة الله، فسأل من حوله: من يأتي بعرشها؟ فقام رجل صالح وقال: '
          'أنا آتيك به في لمح البصر. وفي لحظة، إذا بالعرش واقف أمام سليمان.',
      image: '$_sul/page7.jpg',
      narration: '$_sul/page7.mp3',
      verseText: 'قَالَ ٱلَّذِى عِندَهُۥ عِلْمٌۭ مِّنَ ٱلْكِتَٰبِ أَنَا۠ ءَاتِيكَ بِهِۦ قَبْلَ أَن يَرْتَدَّ إِلَيْكَ طَرْفُكَ',
      verseSurah: 27,
      verseAyahs: [40],
    ),
    StoryPage(
      text: 'وجاءت الملكة إلى سليمان، فسألها: أهذا عرشك؟ فأجابت: يشبهه كثيراً. وعرفت أن ما رأته ملكٌ من الله لا خدعة. '
          'فقالت: كنت ظالمة لنفسي، والآن أعبد الله وحده رب العالمين.',
      image: '$_sul/page8.jpg',
      narration: '$_sul/page8.mp3',
      verseText: 'قَالَتْ رَبِّ إِنِّى ظَلَمْتُ نَفْسِى وَأَسْلَمْتُ مَعَ سُلَيْمَٰنَ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ',
      verseSurah: 27,
      verseAyahs: [44],
    ),
  ],
);

const String _ayb = 'assets/stories/ayoub';

const Story ayoub = Story(
  id: 'ayoub',
  title: 'أيوب عليه السلام',
  subtitle: 'حكاية من سورة الأنعام والأنبياء',
  cover: '$_ayb/page1.jpg',
  pages: [
    StoryPage(
      text: 'كان أيوب عليه السلام نبياً كريماً، أعطاه الله مالاً كثيراً وولداً، '
          'وكان يعبد الله ويشكره في كل حال. وكان الناس يحبونه لأنه رحيم بالفقير، '
          'يعين الضعيف ولا يرد سائلاً.',
      image: '$_ayb/page1.jpg',
      narration: '$_ayb/page1.mp3',
      verseText: 'وَوَهَبْنَا لَهُۥٓ إِسْحَٰقَ وَيَعْقُوبَ ۚ كُلًّا هَدَيْنَا ۚ وَنُوحًا هَدَيْنَا مِن قَبْلُ ۖ '
          'وَمِن ذُرِّيَّتِهِۦ دَاوُۥدَ وَسُلَيْمَٰنَ وَأَيُّوبَ وَيُوسُفَ وَمُوسَىٰ وَهَٰرُونَ ۚ '
          'وَكَذَٰلِكَ نَجْزِى ٱلْمُحْسِنِينَ',
      verseSurah: 6,
      verseAyahs: [84],
    ),
    StoryPage(
      text: 'ثم أراد الله أن يختبره، فذهب ماله، ومات أولاده، وبقي وحده. '
          'لم يغضب أيوب ولم يسخط، بل قال: الله أعطاني، والله أخذ، وله الحمد على كل حال.',
      image: '$_ayb/page2.jpg',
      narration: '$_ayb/page2.mp3',
      verseText: 'وَلَنَبْلُوَنَّكُم بِشَىْءٍۢ مِّنَ ٱلْخَوْفِ وَٱلْجُوعِ وَنَقْصٍۢ مِّنَ ٱلْأَمْوَٰلِ '
          'وَٱلْأَنفُسِ وَٱلثَّمَرَٰتِ ۗ وَبَشِّرِ ٱلصَّٰبِرِينَ',
      verseSurah: 2,
      verseAyahs: [155],
    ),
    StoryPage(
      text: 'ثم مرض مرضاً شديداً، وطال المرض سنين، حتى صار لا يقدر على الحركة، '
          'وبقي في مكانه لا يشتكي ولا يتسخط. وكان الناس يبتعدون عنه، '
          'وتبقى معه زوجته ترعاه.',
      image: '$_ayb/page3.jpg',
      narration: '$_ayb/page3.mp3',
      verseText: 'ٱلَّذِينَ إِذَآ أَصَٰبَتْهُم مُّصِيبَةٌۭ قَالُوٓا۟ إِنَّا لِلَّهِ وَإِنَّآ إِلَيْهِ رَٰجِعُونَ',
      verseSurah: 2,
      verseAyahs: [156],
    ),
    StoryPage(
      text: 'كان أيوب يصبر ويدعو الله في قلبه، ولا يقول إلا خيراً. '
          'وكانت زوجته تعمل لتطعمه، وتقول له: ادعُ ربك أن يشفيك. '
          'فيقول: كيف أشكو إليه وهو الذي أعطاني؟',
      image: '$_ayb/page4.jpg',
      narration: '$_ayb/page4.mp3',
      verseText: 'أُو۟لَٰٓئِكَ عَلَيْهِمْ صَلَوَٰتٌۭ مِّن رَّبِّهِمْ وَرَحْمَةٌۭ ۖ وَأُو۟لَٰٓئِكَ هُمُ ٱلْمُهْتَدُونَ',
      verseSurah: 2,
      verseAyahs: [157],
    ),
    StoryPage(
      text: 'وبعد سنين طويلة، رفع أيوب يديه ودعا ربه، يشكو إليه ضعفه، '
          'ويسأله الرحمة، ولا يسأل أحداً غيره.',
      image: '$_ayb/page5.jpg',
      narration: '$_ayb/page5.mp3',
      verseText: 'وَأَيُّوبَ إِذْ نَادَىٰ رَبَّهُۥٓ أَنِّى مَسَّنِىَ ٱلضُّرُّ وَأَنتَ أَرْحَمُ ٱلرَّٰحِمِينَ',
      verseSurah: 21,
      verseAyahs: [83],
    ),
    StoryPage(
      text: 'فاستجاب الله له، وأمره أن يضرب الأرض برجله. فضربها، '
          'فانفجر له ماء بارد، فاغتسل منه وشرب، فذهب عنه المرض.',
      image: '$_ayb/page6.jpg',
      narration: '$_ayb/page6.mp3',
      verseText: 'ٱرْكُضْ بِرِجْلِكَ ۖ هَٰذَا مُغْتَسَلٌۢ بَارِدٌۭ وَشَرَابٌۭ',
      verseSurah: 38,
      verseAyahs: [42],
    ),
    StoryPage(
      text: 'وشفاه الله، وردّ إليه أهله، وأعطاه مثلهم معهم، رحمةً من الله، '
          'وعبرةً لكل من يعبد الله. فعادت إليه الصحة والمال والولد، '
          'وعاد يشكر الله كما كان.',
      image: '$_ayb/page7.jpg',
      narration: '$_ayb/page7.mp3',
      verseText: 'فَٱسْتَجَبْنَا لَهُۥ فَكَشَفْنَا مَا بِهِۦ مِن ضُرٍّۢ ۖ وَءَاتَيْنَٰهُ أَهْلَهُۥ وَمِثْلَهُم مَّعَهُمْ '
          'رَحْمَةًۭ مِّنْ عِندِنَا وَذِكْرَىٰ لِلْعَٰبِدِينَ',
      verseSurah: 21,
      verseAyahs: [84],
    ),
    StoryPage(
      text: 'وصار أيوب مثلاً في الصبر يذكره الناس إلى اليوم، وأثنى الله عليه، '
          'وصفه بأنه عبدٌ صالحٌ كثير الرجوع إلى ربه.',
      image: '$_ayb/page8.jpg',
      narration: '$_ayb/page8.mp3',
      verseText: 'وَخُذْ بِيَدِكَ ضِغْثًۭا فَٱضْرِب بِّهِۦ وَلَا تَحْنَثْ ۗ إِنَّا وَجَدْنَٰهُ صَابِرًۭا ۚ '
          'نِّعْمَ ٱلْعَبْدُ ۖ إِنَّهُۥٓ أَوَّابٌۭ',
      verseSurah: 38,
      verseAyahs: [44],
    ),
  ],
);

const List<Story> allStories = [abuAlFeel, yunus, nuh, kahf, ibrahim, sulaiman, ayoub];

/// Arabic names for the surahs the stories quote.
const Map<int, String> kSurahNames = {
  2: 'البقرة',
  6: 'الأنعام',
  18: 'الكهف',
  11: 'هود',
  21: 'الأنبياء',
  37: 'الصافات',
  54: 'القمر',
  27: 'النمل',
  71: 'نوح',
  105: 'الفيل',
  38: 'ص',
};

String surahNameOf(int number) => kSurahNames[number] ?? 'سورة $number';
