import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../ayah_audio.dart';
import '../models.dart';
import '../quran_api.dart';
import '../theme.dart';

enum MemorizeStep { setup, listen, repeat, test, result }

/// Memorization flow: listen to each ayah, repeat it aloud, then test recall.
class MemorizeScreen extends StatefulWidget {
  final List<Surah> surahs;
  final QuranApi api;
  final AyahPlayer audio;

  const MemorizeScreen({
    super.key,
    required this.surahs,
    required this.api,
    required this.audio,
  });

  @override
  State<MemorizeScreen> createState() => _MemorizeScreenState();
}

class _MemorizeScreenState extends State<MemorizeScreen> {
  int selectedSurah = 112;
  int questionCount = 5;
  int startAyah = 1;

  List<Ayah> surahAyahs = const [];
  List<Ayah> chosen = const [];

  MemorizeStep step = MemorizeStep.setup;
  int index = 0;
  int score = 0;

  bool loading = false;
  String? error;
  String audioStatus = '';
  int playbackId = 0;

  List<Ayah> testOptions = const [];
  int? testChoice;
  bool testChecked = false;

  Surah get currentSurah => widget.surahs.firstWhere(
        (s) => s.number == selectedSurah,
        orElse: () => widget.surahs.first,
      );

  Ayah get currentAyah => chosen[index];

  @override
  void dispose() {
    widget.audio.stop();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final all = await widget.api.fetchAyahs(selectedSurah);
      if (all.length < 2) {
        throw Exception('short surah');
      }

      final start = min(max(startAyah - 1, 0), all.length - 1);
      final end = min(all.length, start + questionCount);
      final slice = all.sublist(start, end);

      if (!mounted) return;
      setState(() {
        surahAyahs = all;
        chosen = slice;
        index = 0;
        score = 0;
        step = MemorizeStep.listen;
        loading = false;
        audioStatus = '';
      });
      _playCurrent();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'تعذر تحميل آيات السورة. تأكدي من الاتصال بالإنترنت ثم أعيدي المحاولة.';
      });
    }
  }

  Future<void> _play(Ayah ayah) async {
    final id = ++playbackId;
    final url = alAjmi.urlFor(selectedSurah, ayah.numberInSurah);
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

  void _playCurrent() => _play(currentAyah);

  void _move(int delta) {
    final next = index + delta;
    if (next < 0 || next >= chosen.length) return;
    setState(() {
      index = next;
      audioStatus = '';
    });
    _playCurrent();
  }

  void _goToStep(MemorizeStep next) {
    setState(() {
      step = next;
      index = 0;
      audioStatus = '';
    });
    if (next == MemorizeStep.test) {
      _buildTestOptions();
    }
    _playCurrent();
  }

  void _buildTestOptions() {
    final random = Random();
    final correct = chosen[index];
    final pool = surahAyahs
        .where((a) => a.numberInSurah != correct.numberInSurah)
        .toList()
      ..shuffle(random);

    testOptions = <Ayah>[correct, ...pool.take(2)]..shuffle(random);
    testChoice = null;
    testChecked = false;
  }

  void _confirmTest() {
    if (testChoice == null || testChecked) return;
    final correct = testOptions[testChoice!].numberInSurah == currentAyah.numberInSurah;
    setState(() {
      testChecked = true;
      if (correct) score++;
    });
  }

  void _nextTest() {
    if (index < chosen.length - 1) {
      setState(() {
        index++;
        _buildTestOptions();
        audioStatus = '';
      });
      _playCurrent();
    } else {
      widget.audio.stop();
      setState(() => step = MemorizeStep.result);
    }
  }

  void _restartSame() {
    setState(() {
      step = MemorizeStep.listen;
      index = 0;
      score = 0;
      audioStatus = '';
    });
    _playCurrent();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            widget.audio.stop();
            if (step == MemorizeStep.setup) {
              Navigator.of(context).pop();
            } else {
              setState(() {
                step = MemorizeStep.setup;
                index = 0;
                audioStatus = '';
              });
            }
          },
        ),
      ),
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
                  : _body(),
        ),
      ),
    );
  }

  String get _title {
    switch (step) {
      case MemorizeStep.setup:
        return 'وضع التحفيظ';
      case MemorizeStep.listen:
        return '١ - استمعي';
      case MemorizeStep.repeat:
        return '٢ - كرري';
      case MemorizeStep.test:
        return '٣ - اختبري حفظك';
      case MemorizeStep.result:
        return 'النتيجة';
    }
  }

  Widget _body() {
    switch (step) {
      case MemorizeStep.setup:
        return _setupView();
      case MemorizeStep.listen:
        return _listenView();
      case MemorizeStep.repeat:
        return _repeatView();
      case MemorizeStep.test:
        return _testView();
      case MemorizeStep.result:
        return _resultView();
    }
  }

  Widget _errorView() {
    return Column(
      children: [
        const SizedBox(height: 30),
        const Icon(Icons.wifi_off, color: Colors.red, size: 42),
        const SizedBox(height: 14),
        Text(error!, textAlign: TextAlign.center),
        const SizedBox(height: 18),
        _button('إعادة المحاولة', _start),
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
          padding: const EdgeInsets.all(16),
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

  Widget _progress() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'الآية ${index + 1} من ${chosen.length}',
          style: const TextStyle(
            fontSize: 17,
            color: kGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (index + 1) / chosen.length,
          minHeight: 8,
          color: kGreen,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _setupView() {
    final maxAyah = currentSurah.ayahCount;
    final startOptions = List<int>.generate(maxAyah, (i) => i + 1);
    final effectiveStart = min(startAyah, maxAyah);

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
                  setState(() {
                    selectedSurah = value;
                    startAyah = 1;
                  });
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'من أي آية نبدأ؟',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                initialValue: effectiveStart,
                isExpanded: true,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: startOptions.map((n) {
                  return DropdownMenuItem<int>(value: n, child: Text('الآية $n'));
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => startAyah = value);
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'كم آية نحفظ؟',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                children: kQuestionCounts.map((n) {
                  return ChoiceChip(
                    label: Text('$n'),
                    selected: questionCount == n,
                    onSelected: (_) => setState(() => questionCount = n),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              const Text(
                'الطريقة: استمعي للآية، كرريها بصوت عالٍ، ثم اختاري الآية التي سمعتِها.',
                style: TextStyle(color: Colors.grey, height: 1.7),
              ),
              const SizedBox(height: 20),
              _button('ابدئي التحفيظ', _start),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ayahPanel({required bool showText}) {
    return _panel(
      Column(
        children: [
          Text(
            currentSurah.name,
            style: const TextStyle(fontSize: 18, color: kGreen),
          ),
          const SizedBox(height: 6),
          Text(
            'الآية ${currentAyah.numberInSurah}',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          if (showText)
            Text(
              currentAyah.text,
              textAlign: TextAlign.center,
              style: kAyahText,
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                color: const Color(0xFFF3EFE4),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                children: [
                  Icon(Icons.hearing, color: kGreen, size: 34),
                  SizedBox(height: 8),
                  Text('استمعي جيدًا ثم اختاري الآية'),
                ],
              ),
            ),
          const SizedBox(height: 16),
          _button('🔊 استمعي للآية', _playCurrent),
          const SizedBox(height: 8),
          Text(audioStatus, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _listenView() {
    final isLast = index == chosen.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _progress(),
        _ayahPanel(showText: true),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: index == 0 ? null : () => _move(-1),
                child: const Text('السابق'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: isLast ? null : () => _move(1),
                child: const Text('التالي'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _button(
          isLast ? 'انتقلي للتكرار' : 'سمعتُ الآية، التالي',
          isLast ? () => _goToStep(MemorizeStep.repeat) : () => _move(1),
        ),
      ],
    );
  }

  Widget _repeatView() {
    final isLast = index == chosen.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _progress(),
        _ayahPanel(showText: true),
        const SizedBox(height: 16),
        const Text(
          'كرري الآية ثلاث مرات بصوت عالٍ، ثم انتقلي للتالية.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, height: 1.7),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: index == 0 ? null : () => _move(-1),
                child: const Text('السابق'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: isLast ? null : () => _move(1),
                child: const Text('كررتُ، التالي'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _button(
          isLast ? 'ابدئي الاختبار' : 'كررتُ الآية، التالية',
          isLast
              ? () => _goToStep(MemorizeStep.test)
              : () => _move(1),
        ),
      ],
    );
  }

  Widget _testView() {
    final isLast = index == chosen.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _progress(),
        _ayahPanel(showText: false),
        const SizedBox(height: 16),
        ...List<Widget>.generate(testOptions.length, (i) {
          final option = testOptions[i];
          final isCorrect = option.numberInSurah == currentAyah.numberInSurah;
          final isSelected = testChoice == i;

          Color bg = Colors.white;
          Color border = Colors.black12;

          if (testChecked && isCorrect) {
            bg = Colors.green.shade100;
            border = Colors.green;
          } else if (testChecked && isSelected) {
            bg = Colors.red.shade100;
            border = Colors.red;
          } else if (isSelected) {
            bg = const Color(0xFFE3EFE7);
            border = kGreen;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: testChecked ? null : () => setState(() => testChoice = i),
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
        if (testChecked)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 6),
            child: _panel(
              Column(
                children: [
                  Icon(
                    testOptions[testChoice!].numberInSurah ==
                            currentAyah.numberInSurah
                        ? Icons.check_circle
                        : Icons.cancel,
                    size: 38,
                    color: testOptions[testChoice!].numberInSurah ==
                            currentAyah.numberInSurah
                        ? Colors.green
                        : Colors.red,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    testOptions[testChoice!].numberInSurah ==
                            currentAyah.numberInSurah
                        ? 'أحسنتِ!'
                        : 'الآية الصحيحة:',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentAyah.text,
                    textAlign: TextAlign.center,
                    style: kAyahTextSmall,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 10),
        _button(
          testChecked
              ? (isLast ? 'عرض النتيجة' : 'الآية التالية')
              : 'تأكيد الاختيار',
          testChecked ? _nextTest : (testChoice == null ? null : _confirmTest),
        ),
      ],
    );
  }

  Widget _resultView() {
    final percent = chosen.isEmpty ? 0 : (score / chosen.length * 100).round();
    return _panel(
      Column(
        children: [
          const Icon(Icons.emoji_events, color: kGold, size: 72),
          const SizedBox(height: 14),
          const Text(
            'انتهى التحفيظ',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            '$percent%',
            style: const TextStyle(
              fontSize: 46,
              color: kGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$score من ${chosen.length} آيات صحيحة',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 20),
          _button('أعيدي التحفيظ من البداية', _restartSame),
          const SizedBox(height: 10),
          _button(
            'اختاري سورة أخرى',
            () => setState(() {
              step = MemorizeStep.setup;
              index = 0;
              score = 0;
            }),
          ),
        ],
      ),
    );
  }
}
