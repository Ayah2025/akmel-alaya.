import 'package:material_ui/material_ui.dart';

import '../ayah_audio.dart';
import '../models.dart';
import '../quran_api.dart';
import '../theme.dart';

/// Memorization mode: the whole surah plays continuously, with the ayah text
/// on screen, and the recitation repeats as many times as she chooses.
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

  /// 1, 2, 3, or 0 for repeat until stopped.
  int repeatTarget = 1;

  List<Ayah> ayat = const [];
  int index = 0;
  int finishedLoops = 0;

  bool started = false;
  bool loading = false;
  bool playing = false;
  String? error;
  String status = '';
  int playbackId = 0;

  /// How much of the ayah is hidden for self-testing: 0 nothing, 4 all of it.
  int hideLevel = 0;

  Surah get currentSurah => widget.surahs.firstWhere(
        (s) => s.number == selectedSurah,
        orElse: () => widget.surahs.first,
      );

  Ayah get currentAyah => ayat[index];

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
      if (all.isEmpty) {
        throw Exception('empty surah');
      }
      if (!mounted) return;
      setState(() {
        ayat = all;
        index = 0;
        finishedLoops = 0;
        started = true;
        loading = false;
        status = '';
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

  Future<void> _playCurrent() async {
    final id = ++playbackId;
    final url = alAjmi.urlFor(selectedSurah, currentAyah.numberInSurah);

    setState(() {
      playing = true;
      status = 'جاري التشغيل...';
    });

    widget.audio.onComplete(() {
      if (!mounted || id != playbackId) return;
      _onAyahFinished();
    });

    try {
      await widget.audio.playUrl(url);
    } catch (_) {
      if (!mounted || id != playbackId) return;
      setState(() {
        playing = false;
        status = 'تعذر تشغيل التلاوة. تحققي من الاتصال ثم اضغطي تشغيل.';
      });
    }
  }

  void _onAyahFinished() {
    if (index < ayat.length - 1) {
      setState(() => index++);
      _playCurrent();
      return;
    }

    // End of the surah.
    final loops = finishedLoops + 1;
    final keepGoing = repeatTarget == 0 || loops < repeatTarget;
    if (keepGoing) {
      setState(() {
        finishedLoops = loops;
        index = 0;
      });
      _playCurrent();
    } else {
      setState(() {
        finishedLoops = loops;
        playing = false;
        status = 'انتهت السورة';
      });
    }
  }

  void _togglePlay() {
    if (playing) {
      setState(() {
        playing = false;
        status = 'متوقف مؤقتًا';
      });
      widget.audio.pause();
    } else {
      setState(() {
        playing = true;
        status = 'جاري التشغيل...';
      });
      widget.audio.resume();
    }
  }

  void _restart() {
    setState(() {
      index = 0;
      finishedLoops = 0;
      status = '';
    });
    _playCurrent();
  }

  void _stop() {
    widget.audio.stop();
    setState(() {
      playing = false;
      index = 0;
      finishedLoops = 0;
      status = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(started ? currentSurah.name : 'وضع التحفيظ'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            widget.audio.stop();
            if (started) {
              setState(() {
                started = false;
                playing = false;
                index = 0;
                finishedLoops = 0;
                status = '';
              });
            } else {
              Navigator.of(context).pop();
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
                  : started
                      ? _playerView()
                      : _setupView(),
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

  String get _repeatLabel {
    switch (repeatTarget) {
      case 0:
        return 'تكرار مستمر';
      case 1:
        return 'مرة واحدة';
      case 2:
        return 'مرتين';
      default:
        return '$repeatTarget مرات';
    }
  }

  Widget _setupView() {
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
              const SizedBox(height: 22),
              const Text(
                'التكرار',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _repeatChip('مرة', 1),
                  _repeatChip('مرتين', 2),
                  _repeatChip('٣ مرات', 3),
                  _repeatChip('مستمر', 0),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'تشتغل السورة كاملة من أولها لآخرها، والآية بتظهر على الشاشة وهي بتتلى. '
                'كرري بصوتك مع الشيخ.',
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

  Widget _repeatChip(String label, int value) {
    return ChoiceChip(
      label: Text(label),
      selected: repeatTarget == value,
      onSelected: (_) => setState(() => repeatTarget = value),
    );
  }


  /// The ayah as spans, with the last words covered so the child can say them.
  List<InlineSpan> _ayahSpans(String text, int level) {
    final words = text.split(' ').where((w) => w.trim().isNotEmpty).toList();
    if (level <= 0) return [TextSpan(text: text)];
    final hidden = ((words.length * level) / 4).round().clamp(0, words.length);
    final firstHidden = words.length - hidden;
    final spans = <InlineSpan>[];
    for (var i = 0; i < words.length; i++) {
      if (i >= firstHidden) {
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            width: (words[i].length * 11.0).clamp(26.0, 120.0),
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE3EFE7),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        ));
      } else {
        spans.add(TextSpan(text: '${words[i]} '));
      }
    }
    return spans;
  }

  Widget _hideBar() {
    return _panel(
      Column(
        children: [
          const Text(
            'وضع الحفظ',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: kGreen,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hideLevel == 0
                ? 'اضغطي «أخفي كلمة زيادة» شوية بشوية، وخلي الطفل يقول الباقي لوحده.'
                : 'المخفي ${((hideLevel * 100) / 4).round()}٪ من آخر الآية.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, height: 1.6),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: hideLevel >= 4
                      ? null
                      : () => setState(() => hideLevel++),
                  icon: const Icon(Icons.visibility_off),
                  label: const Text('أخفي كلمة زيادة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: hideLevel == 0
                      ? null
                      : () => setState(() => hideLevel = 0),
                  icon: const Icon(Icons.visibility),
                  label: const Text('أظهري الآية'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _playerView() {
    final progress = (index + 1) / ayat.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'الآية ${currentAyah.numberInSurah} من ${ayat.length}',
          style: const TextStyle(
            fontSize: 16,
            color: kGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: progress, minHeight: 8, color: kGreen),
        const SizedBox(height: 8),
        Text(
          repeatTarget == 0
              ? 'تكرار مستمر • الدورة ${finishedLoops + 1}'
              : '$_repeatLabel • الدورة ${(finishedLoops + 1).clamp(1, repeatTarget)} من $repeatTarget',
          style: const TextStyle(color: Colors.grey, fontSize: 13),
        ),
        const SizedBox(height: 16),
        _panel(
          Column(
            children: [
              const Icon(Icons.menu_book, size: 34, color: kGold),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  style: kAyahText,
                  children: _ayahSpans(currentAyah.text, hideLevel),
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 10),
              Text(status, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _hideBar(),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _togglePlay,
                icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                label: Text(playing ? 'إيقاف مؤقت' : 'تشغيل'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _stop,
                icon: const Icon(Icons.stop),
                label: const Text('من الأول'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        OutlinedButton(
          onPressed: _restart,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.all(14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('إعادة السورة من البداية'),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _repeatChip('مرة', 1),
            _repeatChip('مرتين', 2),
            _repeatChip('٣ مرات', 3),
            _repeatChip('مستمر', 0),
          ],
        ),
      ],
    );
  }
}
