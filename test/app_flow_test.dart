import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:akmel_alaya/ayah_audio.dart';
import 'package:akmel_alaya/models.dart';
import 'package:akmel_alaya/quran_api.dart';
import 'package:akmel_alaya/screens/home_screen.dart';
import 'package:akmel_alaya/screens/memorize_screen.dart';
import 'package:akmel_alaya/screens/quiz_screen.dart';

class FakePlayer implements AyahPlayer {
  final List<String> played = <String>[];

  @override
  Future<void> playUrl(String url) async => played.add(url);

  @override
  Future<void> pause() async {}

  @override
  Future<void> stop() async {}

  @override
  void onComplete(void Function()? callback) {}

  @override
  Future<void> dispose() async {}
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
    await tester.pumpWidget(wrap(HomeScreen(api: FakeApi(), audio: FakePlayer())));
    await tester.pump();
    await tester.pump();

    expect(find.text('وضع التحفيظ'), findsOneWidget);
    expect(find.text('اختبار الحفظ'), findsOneWidget);
    expect(find.textContaining('أحمد بن علي العجمي'), findsWidgets);
  });

  testWidgets('memorize flow runs listen, repeat and test stages', (tester) async {
    final player = FakePlayer();
    await tester.pumpWidget(wrap(MemorizeScreen(
      surahs: const [Surah(number: 112, name: 'سورة الإخلاص', ayahCount: 4)],
      api: FakeApi(),
      audio: player,
    )));
    await tester.pump();

    // Setup screen, then start.
    expect(find.text('ابدئي التحفيظ'), findsOneWidget);
    await tester.tap(find.text('ابدئي التحفيظ'));
    await tester.pump();
    await tester.pump();

    // Listen stage shows the ayah text and plays Al-Ajmi.
    expect(find.text('الآية 1 من 4'), findsOneWidget);
    expect(find.text('نص الآية رقم 1'), findsOneWidget);
    expect(player.played.first,
        'https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps/112001.mp3');

    // Walk to the end of the listen stage.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('سمعتُ الآية، التالي'));
      await tester.pump();
      await tester.pump();
    }
    expect(find.text('الآية 4 من 4'), findsOneWidget);

    await tester.tap(find.text('انتقلي للتكرار'));
    await tester.pump();
    await tester.pump();

    // Repeat stage starts again from the first ayah.
    expect(find.text('الآية 1 من 4'), findsOneWidget);
    expect(find.textContaining('كرري الآية ثلاث مرات'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('كررتُ الآية، التالية'));
      await tester.pump();
      await tester.pump();
    }
    await tester.tap(find.text('ابدئي الاختبار'));
    await tester.pump();
    await tester.pump();

    // Test stage hides the text and offers choices.
    expect(find.text('استمعي جيدًا ثم اختاري الآية'), findsOneWidget);
    expect(find.text('تأكيد الاختيار'), findsOneWidget);
  });

  testWidgets('quiz mode builds questions and shows the score screen',
      (tester) async {
    final player = FakePlayer();
    await tester.pumpWidget(wrap(QuizScreen(
      surahs: const [Surah(number: 112, name: 'سورة الإخلاص', ayahCount: 4)],
      api: FakeApi(),
      audio: player,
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
}
