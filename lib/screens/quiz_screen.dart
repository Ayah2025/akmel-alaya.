import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../ayah_audio.dart';
import '../models.dart';
import '../quran_api.dart';
import '../mushaf/mushaf_data.dart';
import '../rewards.dart';
import '../theme.dart';

class QuizQuestion {
  final Ayah prompt;
  final Ayah answer;
  final List<Ayah> options;

  const QuizQuestion({
    required this.prompt,
    required this.answer,
    required this.options,
  });
}

/// The original mode: hear a verse, pick the verse that follows it.
class QuizScreen extends StatefulWidget {
  final List<Surah> surahs;
  final QuranApi api;
  final AyahPlayer audio;
  final Rewards rewards;

  const QuizScreen({
    super.key,
    required this.surahs,
    required this.api,
    required this.audio,
    required this.rewards,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int selectedSurah = 112;

  /// اختبار الحفظ دايمًا 10 أسئلة.
  static const int questionCount = 10;

  List<QuizQuestion> quiz = const [];
  int index = 0;
  int score = 0;
  int gainedStars = 0;
  int? selectedOption;

  bool loading = false;
  bool checked = false;
  bool finished = false;
  bool started = false;

  String? error;
  String audioStatus = '';
  int playbackId = 0;

  /// صياغة عدد الأسئلة بالعربي من غير ما تبقى غلط في المفرد والتثنية.
  static String questionWord(int n) {
    if (n == 1) return 'سؤال واحد';
    if (n == 2) return 'سؤالين';
    return '$n أسئلة';
  }

  /// عدد الأسئلة اللي السورة تقدر تديها فعلًا: كل سؤال محتاج آية بعدها.
  static int possibleQuestions(Surah surah) {
    final available = surah.ayahCount - 1;
    if (available < 1) return 1;
    return available < questionCount ? available : questionCount;
  }

  Surah get currentSurah => widget.surahs.firstWhere(
        (s) => s.number == selectedSurah,
        orElse: () => widget.surahs.first,
      );

  Future<void> startQuiz() async {
    setState(() {
      loading = true;
      error = null;
      finished = false;
    });

    try {
      final ayat = await widget.api.fetchAyahs(selectedSurah);
      if (ayat.length < 2) {
        throw Exception('short surah');
      }

      final random = Random();
      final positions = List<int>.generate(ayat.length - 1, (i) => i)
        ..shuffle(random);
      final chosen = positions.take(min(questionCount, positions.length)).toList();

      final generated = <QuizQuestion>[];
      for (final pos in chosen) {
        final correct = ayat[pos + 1];
        final distractors = ayat
            .where((a) => a.numberInSurah != correct.numberInSurah)
            .toList()
          ..shuffle(random);

        final options = <Ayah>[correct, ...distractors.take(2)]..shuffle(random);
        generated.add(
          QuizQuestion(prompt: ayat[pos], answer: correct, options: options),
        );
      }

      if (!mounted) return;
      setState(() {
        quiz = generated;
        index = 0;
        score = 0;
        gainedStars = 0;
        selectedOption = null;
        checked = false;
        started = true;
        loading = false;
        audioStatus = 'اضغطي للاستماع إلى الآية';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'تعذر تحميل آيات السورة. تحققي من الاتصال ثم أعيدي المحاولة.';
      });
    }
  }

  Future<void> playAyah(int ayahNumber) async {
    final id = ++playbackId;
    final url = alAjmi.urlFor(selectedSurah, ayahNumber);
    setState(() => audioStatus = 'جاري تشغيل التلاوة...');

    widget.audio.onComplete(() {
      if (!mounted || id != playbackId) return;
      setState(() => audioStatus = 'انتهت التلاوة');
    });

    try {
      await widget.audio.playUrl(url);
    } catch (_) {
      if (!mounted || id != playbackId) return;
      setState(() => audioStatus = 'تعذر تشغيل التلاوة. تحققي من الاتصال.');
    }
  }

  void confirmAnswer() {
    if (selectedOption == null || checked) return;
    final question = quiz[index];
    final chosen = question.options[selectedOption!];

    setState(() {
      checked = true;
      if (chosen.numberInSurah == question.answer.numberInSurah) {
        score++;
      }
    });

    playAyah(question.answer.numberInSurah);
  }

  void nextQuestion() {
    widget.audio.stop();
    final last = index == quiz.length - 1;
    setState(() {
      if (last) {
        finished = true;
      } else {
        index++;
        selectedOption = null;
        checked = false;
        audioStatus = 'اضغطي للاستماع إلى الآية';
      }
    });
    if (last) _awardStars();
  }

  /// Stars for this run, counting only what beats her best on this surah.
  Future<void> _awardStars() async {
    final gained = await widget.rewards.finishQuiz(
      '${currentSurah.number}',
      score,
    );
    if (!mounted) return;
    setState(() => gainedStars = gained);
  }

  void restart() {
    widget.audio.stop();
    startQuiz();
  }

  @override
  void dispose() {
    widget.audio.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اختبار الحفظ')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: loading
              ? const Padding(
                  padding: EdgeInsets.all(45),
                  child: Center(child: CircularProgressIndicator()),
                )
              : error != null
                  ? _errorView()
                  : !started
                      ? _setupView()
                      : finished
                          ? _resultView()
                          : _quizView(),
        ),
      ),
    );
  }

  Widget _errorView() {
    return Column(
      children: [
        const SizedBox(height: 30),
        const Icon(Icons.wifi_off, color: Colors.red, size: 42),
        const SizedBox(height: 14),
        Text(error!, textAlign: TextAlign.center),
        const SizedBox(height: 18),
        _button('إعادة المحاولة', startQuiz),
      ],
    );
  }

  Widget _button(String text, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: kGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(17),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17),
        ),
      ),
    );
  }

  Widget _panel(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kLine),
      ),
      child: child,
    );
  }

  Widget _setupView() {
    final maxCount = currentSurah.ayahCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'اختاري السورة',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kGreen,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: selectedSurah,
                isExpanded: true,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: widget.surahs.map((s) {
                  return DropdownMenuItem<int>(
                    value: s.number,
                    child: Text(
                      '${s.number} - ${s.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => selectedSurah = value);
                },
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EFE4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kGold),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'الاختبار ${questionWord(possibleQuestions(currentSurah))}، '
                      'ودرجتك من ${possibleQuestions(currentSurah)}.',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: kGreen,
                      ),
                    ),
                    if (possibleQuestions(currentSurah) < questionCount) ...[
                      const SizedBox(height: 8),
                      Text(
                        'سورة ${currentSurah.name} فيها $maxCount آيات، '
                        'فمش ممكن نجيب 10 أسئلة منها. الاختبار هيكون '
                        '${questionWord(possibleQuestions(currentSurah))}، '
                        'والدرجة من ${possibleQuestions(currentSurah)}.',
                        style: const TextStyle(color: Colors.grey, height: 1.7),
                      ),
                    ] else ...[
                      const SizedBox(height: 8),
                      const Text(
                        'كل سؤال: تسمعي آية، وتختاري الآية اللي بعدها.',
                        style: TextStyle(color: Colors.grey, height: 1.7),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _button('ابدئي الاختبار', startQuiz),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quizView() {
    final question = quiz[index];
    final correct = question.options.isNotEmpty &&
        selectedOption != null &&
        question.options[selectedOption!].numberInSurah ==
            question.answer.numberInSurah;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'السؤال ${index + 1} من ${quiz.length}',
          style: const TextStyle(
            fontSize: 18,
            color: kGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: (index + 1) / quiz.length,
          minHeight: 8,
          color: kGreen,
        ),
        const SizedBox(height: 20),
        _panel(
          Column(
            children: [
              const Icon(Icons.menu_book, size: 40, color: kGold),
              const SizedBox(height: 10),
              Text(
                currentSurah.name,
                style: const TextStyle(fontSize: 19, color: kGreen),
              ),
              const SizedBox(height: 8),
              Text(
                'الآية ${question.prompt.numberInSurah}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Text(
                question.prompt.text,
                textAlign: TextAlign.center,
                style: kAyahText,
              ),
              const SizedBox(height: 12),
              const Text(
                '﴿ ........ ﴾',
                style: TextStyle(fontSize: 27, color: kGold),
              ),
              const SizedBox(height: 16),
              _button('🔊 استمعي إلى القارئ', () => playAyah(question.prompt.numberInSurah)),
              const SizedBox(height: 10),
              Text(audioStatus, textAlign: TextAlign.center),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'ما الآية التالية؟',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...List<Widget>.generate(question.options.length, (i) {
          final option = question.options[i];
          final isSelected = selectedOption == i;
          final isCorrect = option.numberInSurah == question.answer.numberInSurah;

          Color bg = Colors.white;
          Color border = Colors.black12;

          if (checked && isCorrect) {
            bg = Colors.green.shade100;
            border = Colors.green;
          } else if (checked && isSelected) {
            bg = Colors.red.shade100;
            border = Colors.red;
          } else if (isSelected) {
            bg = const Color(0xFFE3EFE7);
            border = kGreen;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: checked ? null : () => setState(() => selectedOption = i),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: border, width: 1.5),
                ),
                child: Text(option.text, style: kAyahTextSmall),
              ),
            ),
          );
        }),
        if (checked)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _panel(
              Column(
                children: [
                  Icon(
                    correct ? Icons.check_circle : Icons.cancel,
                    size: 40,
                    color: correct ? Colors.green : Colors.red,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    correct ? 'أحسنتِ! إجابة صحيحة' : 'إجابة غير صحيحة',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'الإجابة الصحيحة:\n${question.answer.text}',
                    textAlign: TextAlign.center,
                    style: kAyahTextSmall,
                  ),
                  const SizedBox(height: 14),
                  _button(
                    '🔊 استمعي إلى التكملة',
                    () => playAyah(question.answer.numberInSurah),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        _button(
          checked
              ? (index == quiz.length - 1 ? 'عرض النتيجة' : 'السؤال التالي')
              : 'تأكيد الإجابة وسماع التكملة',
          checked
              ? nextQuestion
              : (selectedOption == null ? null : confirmAnswer),
        ),
      ],
    );
  }

  Widget _resultView() {
    return _panel(
      Column(
        children: [
          const Icon(Icons.emoji_events, color: kGold, size: 72),
          const SizedBox(height: 14),
          const Text(
            'اكتمل الاختبار!',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 18),
          Text(
            '$score من ${quiz.length}',
            style: const TextStyle(
              fontSize: 46,
              color: kGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'إجابات صحيحة',
            style: const TextStyle(fontSize: 19),
          ),
          if (gainedStars > 0) ...[
            const SizedBox(height: 14),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: kGold, size: 32),
                const SizedBox(width: 6),
                Text(
                  'خدتي ${arabicDigits(gainedStars)} نجمة',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: kGold,
                  ),
                ),
              ],
            ),
          ],
          if (quiz.length < questionCount) ...[
            const SizedBox(height: 14),
            Text(
              'سورة ${currentSurah.name} فيها ${currentSurah.ayahCount} آيات، '
              'فالاختبار كان ${questionWord(quiz.length)} بس، '
              'والدرجة من ${quiz.length}.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, height: 1.7),
            ),
          ],
          const SizedBox(height: 22),
          _button('إعادة الاختبار', restart),
          const SizedBox(height: 10),
          _button(
            'اختيار سورة أخرى',
            () => setState(() {
              started = false;
              finished = false;
            }),
          ),
        ],
      ),
    );
  }
}
