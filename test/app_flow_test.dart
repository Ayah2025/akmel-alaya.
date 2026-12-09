import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:akmel_alaya/ayah_audio.dart';
import 'package:akmel_alaya/rewards.dart';
import 'package:akmel_alaya/models.dart';
import 'package:akmel_alaya/quran_api.dart';
import 'package:akmel_alaya/mushaf/mushaf_prefs.dart';
import 'package:akmel_alaya/screens/home_screen.dart';
import 'package:akmel_alaya/screens/memorize_screen.dart';
import 'package:akmel_alaya/screens/quiz_screen.dart';
import 'package:akmel_alaya/screens/stories_screen.dart';
import 'package:akmel_alaya/screens/story_screen.dart';
import 'package:akmel_alaya/stories/story.dart';

class FakePlayer implements AyahPlayer {
  final List<String> played = <String>[];
  void Function()? _onComplete;

  /// Simulates the recitation of the current ayah finishing.
  void finish() => _onComplete?.call();

  final List<String> assets = <String>[];

  @override
  Future<void> playUrl(String url) async => played.add(url);

  @override
  Future<void> playAsset(String assetKey) async => assets.add(assetKey);

  @override
  Future<void> playDataUri(String dataUri) async => played.add(dataUri);

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> stop() async {}

  @override
  void onComplete(void Function()? callback) => _onComplete = callback;

  @override
  Future<void> dispose() async {}
}

class FakeTwoAyahApi extends QuranApi {
  @override
  Future<List<Surah>> fetchSurahs() async => const [
        Surah(number: 112, name: 'سورة الكوثر', ayahCount: 2),
      ];

  @override
  Future<List<Ayah>> fetchAyahs(int surahNumber) async => [
        for (var i = 1; i <= 2; i++)
          Ayah(
            numberInSurah: i,
            globalNumber: 6226 + i,
            text: 'نص آية الكوثر $i',
          ),
      ];
}

class FakeApi extends QuranApi {
  @override
  Future<List<Surah>> fetchSurahs() async => const [
        Surah(number: 112, name: 'سورة الإخلاص', ayahCount: 4),
        Surah(number: 1, name: 'سورة الفاتحة', ayahCount: 7),
      ];

  @override
  Future<List<Ayah>> fetchAyahs(int surahNumber) async => [
        for (var i = 1; i <= 4; i++)
          Ayah(
            numberInSurah: i,
            globalNumber: 6221 + i,
            text: 'نص الآية رقم $i',
          ),
      ];
}

Widget wrap(Widget child) => MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: child,
      ),
    );

void main() {
  testWidgets('home lists both modes', (tester) async {
    await tester.pumpWidget(wrap(HomeScreen(api: FakeApi(), audio: FakePlayer(), prefs: MushafPrefs(), rewards: Rewards())));
    await tester.pump();
    await tester.pump();

    expect(find.text('وضع التحفيظ'), findsOneWidget);
    expect(find.text('اختبار الحفظ'), findsOneWidget);
    expect(find.textContaining('أحمد بن علي العجمي'), findsWidgets);
  });

  testWidgets('memorize mode plays the whole surah continuously',
      (tester) async {
    final player = FakePlayer();
    await tester.pumpWidget(wrap(MemorizeScreen(
      surahs: const [Surah(number: 112, name: 'سورة الإخلاص', ayahCount: 4)],
      api: FakeApi(),
      audio: player,
    )));
    await tester.pump();

    expect(find.text('ابدئي التحفيظ'), findsOneWidget);
    expect(find.text('التكرار'), findsOneWidget);
    expect(find.textContaining('من أي آية'), findsNothing);

    await tester.tap(find.text('ابدئي التحفيظ'));
    await tester.pump();
    await tester.pump();

    expect(find.text('الآية 1 من 4'), findsOneWidget);
    expect(find.text('نص الآية رقم 1'), findsOneWidget);
    expect(player.played.single,
        'https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps/112001.mp3');

    // Advances on its own, ayah by ayah, without any tap.
    player.finish();
    await tester.pump();
    await tester.pump();
    expect(find.text('الآية 2 من 4'), findsOneWidget);
    expect(player.played.last,
        'https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps/112002.mp3');

    for (var i = 0; i < 3; i++) {
      player.finish();
      await tester.pump();
      await tester.pump();
    }
    expect(find.text('انتهت السورة'), findsOneWidget);
  });

  testWidgets('continuous repeat loops the surah until stopped', (tester) async {
    final player = FakePlayer();
    await tester.pumpWidget(wrap(MemorizeScreen(
      surahs: const [Surah(number: 112, name: 'سورة الإخلاص', ayahCount: 4)],
      api: FakeApi(),
      audio: player,
    )));
    await tester.pump();

    await tester.tap(find.text('مستمر'));
    await tester.pump();
    await tester.tap(find.text('ابدئي التحفيظ'));
    await tester.pump();
    await tester.pump();

    for (var i = 0; i < 4; i++) {
      player.finish();
      await tester.pump();
      await tester.pump();
    }

    expect(find.text('الآية 1 من 4'), findsOneWidget);
    expect(find.text('انتهت السورة'), findsNothing);
    expect(player.played.length, 5);
  });

  testWidgets('adhkar open from home and show the morning adhkar',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(HomeScreen(
      api: FakeApi(),
      audio: FakePlayer(),
      prefs: MushafPrefs(),
      rewards: Rewards(),
    )));
    await tester.pump();
    await tester.pump();

    await tester.ensureVisible(find.text('أذكار وأدعية'));
    await tester.pump();
    await tester.tap(find.text('أذكار وأدعية'));
    await tester.pumpAndSettle();

    expect(find.text('أذكار الصباح'), findsOneWidget);
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    expect(find.textContaining('أَصْبَحْنَا'), findsWidgets);
    expect(find.textContaining('تقولها أول ما تفتح عينك'), findsOneWidget);
  });

  testWidgets('quiz mode builds questions and shows the score screen',
      (tester) async {
    final player = FakePlayer();
    await tester.pumpWidget(wrap(QuizScreen(
      surahs: const [Surah(number: 112, name: 'سورة الإخلاص', ayahCount: 4)],
      api: FakeApi(),
      audio: player,
      rewards: Rewards(),
    )));
    await tester.pump();

    await tester.tap(find.text('ابدئي الاختبار'));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('السؤال 1 من'), findsOneWidget);
    expect(find.text('ما الآية التالية؟'), findsOneWidget);
    expect(find.text('اضغطي للاستماع إلى الآية'), findsOneWidget);

    // Picking an option and confirming plays the Al-Ajmi recitation of the answer.
    final option = find.byType(InkWell).first;
    await tester.ensureVisible(option);
    await tester.pump();
    await tester.tap(option);
    await tester.pump();

    final confirm = find.text('تأكيد الإجابة وسماع التكملة');
    await tester.ensureVisible(confirm);
    await tester.pump();
    await tester.tap(confirm);
    await tester.pump();
    await tester.pump();
    expect(player.played, isNotEmpty);
    expect(player.played.first,
        startsWith('https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps/112'));
  });


  testWidgets('quiz is a fixed 10 questions and scores out of what it can ask',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // A surah that can give the full ten.
    await tester.pumpWidget(wrap(QuizScreen(
      key: const ValueKey('ten'),
      surahs: const [Surah(number: 112, name: 'سورة الإخلاص', ayahCount: 12)],
      api: FakeApi(),
      audio: FakePlayer(),
      rewards: Rewards(),
    )));
    await tester.pump();
    expect(find.text('الاختبار 10 أسئلة، ودرجتك من 10.'), findsOneWidget);

    // A two-ayah surah cannot: it says so plainly and scores out of one.
    final player = FakePlayer();
    await tester.pumpWidget(wrap(QuizScreen(
      key: const ValueKey('one'),
      surahs: const [Surah(number: 112, name: 'سورة الكوثر', ayahCount: 2)],
      api: FakeTwoAyahApi(),
      audio: player,
      rewards: Rewards(),
    )));
    await tester.pump();
    expect(find.text('الاختبار سؤال واحد، ودرجتك من 1.'), findsOneWidget);
    expect(find.textContaining('فمش ممكن نجيب 10 أسئلة'), findsOneWidget);

    await tester.tap(find.text('ابدئي الاختبار'));
    await tester.pump();
    await tester.pump();
    expect(find.text('السؤال 1 من 1'), findsOneWidget);

    final option = find.text('نص آية الكوثر 2');
    await tester.ensureVisible(option);
    await tester.pump();
    await tester.tap(option);
    await tester.pump();
    final confirm = find.text('تأكيد الإجابة وسماع التكملة');
    await tester.ensureVisible(confirm);
    await tester.pump();
    await tester.tap(confirm);
    await tester.pump();
    await tester.pump();
    final result = find.text('عرض النتيجة');
    await tester.ensureVisible(result);
    await tester.pump();
    await tester.tap(result);
    await tester.pump();

    expect(find.textContaining(RegExp(r'^\d+ من 1$')), findsOneWidget);
    expect(find.textContaining('فالاختبار كان سؤال واحد بس'), findsOneWidget);
  });

  testWidgets('story reader pages through and recites the verse with the reciter',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 12000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final player = FakePlayer();
    await tester.pumpWidget(wrap(StoriesScreen(audio: player, rewards: Rewards())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('أصحاب الفيل'), findsOneWidget);
    await tester.tap(find.text('أصحاب الفيل'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.textContaining('في بلاد اليمن'), findsOneWidget);

    await tester.ensureVisible(find.text('التالي'));
    await tester.pump();
    await tester.tap(find.text('التالي'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('الآية'), findsOneWidget);
    expect(find.textContaining('أَصْحَابِ الْفِيلِ'), findsWidgets);

    await tester.ensureVisible(find.byTooltip('استمعي للآية'));
    await tester.pump();
    await tester.tap(find.byTooltip('استمعي للآية'));
    await tester.pump();
    await tester.pump();

    expect(player.played.last,
        'https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps/105001.mp3');
    expect(player.assets, isEmpty);
  });

  testWidgets('the story screen fits a small phone without overflowing',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(StoryScreen(
      story: allStories.first,
      audio: FakePlayer(),
      rewards: Rewards(),
    )));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    expect(find.text('التالي'), findsOneWidget);
    expect(find.text('انتقال تلقائي'), findsOneWidget);
  });

  testWidgets('recorder screen opens from home and says recording is available',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(HomeScreen(
      api: FakeApi(),
      audio: FakePlayer(),
      prefs: MushafPrefs(),
      rewards: Rewards(),
    )));
    await tester.pump();
    await tester.pump();
    await tester.ensureVisible(find.text('سجّلي صوتك'));
    await tester.pump();
    await tester.tap(find.text('سجّلي صوتك'));
    await tester.pumpAndSettle();
    expect(find.text('سجّلي صوتك'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('story narration plays the bundled page audio', (tester) async {
    tester.view.physicalSize = const Size(1200, 12000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final player = FakePlayer();
    await tester.pumpWidget(wrap(StoriesScreen(audio: player, rewards: Rewards())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('أصحاب الفيل'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    await tester.ensureVisible(find.text('اسمعي الحكاية'));
    await tester.pump();
    await tester.tap(find.text('اسمعي الحكاية'));
    await tester.pump();
    await tester.pump();

    expect(player.assets.single, 'assets/stories/fil/page1.mp3');
  });
}
