import 'package:material_ui/material_ui.dart';

import '../ayah_audio.dart';
import '../models.dart';
import '../stories/story.dart';
import '../theme.dart';

/// Page-by-page reader: illustration, narration, and the verse in its own box
/// recited by the reciter (never by a machine voice).
class StoryScreen extends StatefulWidget {
  final Story story;
  final AyahPlayer audio;

  const StoryScreen({super.key, required this.story, required this.audio});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  int index = 0;
  bool autoAdvance = true;
  bool playing = false;
  String status = '';
  int playbackId = 0;

  StoryPage get page => widget.story.pages[index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _precacheNearby());
  }

  /// Keeps the neighbouring pages decoded so a page change never shows an
  /// empty illustration slot while the image decodes.
  void _precacheNearby() {
    if (!mounted) return;
    for (final i in [index - 1, index + 1]) {
      if (i < 0 || i >= widget.story.pages.length) continue;
      precacheImage(AssetImage(widget.story.pages[i].image), context);
    }
  }

  @override
  void dispose() {
    widget.audio.stop();
    super.dispose();
  }

  Future<void> _playNarration() async {
    final id = ++playbackId;
    setState(() {
      playing = true;
      status = 'بتحميل الصوت...';
    });

    widget.audio.onComplete(() {
      if (!mounted || id != playbackId) return;
      setState(() {
        playing = false;
        status = '';
      });
      if (autoAdvance && index < widget.story.pages.length - 1) {
        _goTo(index + 1, autoplay: true);
      }
    });

    try {
      await widget.audio.playAsset(page.narration);
      if (!mounted || id != playbackId) return;
      setState(() {
        status = 'الحكاية بتتحكي...';
      });
    } catch (_) {
      if (!mounted || id != playbackId) return;
      setState(() {
        playing = false;
        status = 'تعذر تشغيل الصوت.';
      });
    }
  }

  Future<void> _playVerse(int position, int id) async {
    if (!page.hasVerse) return;
    final ayahs = page.verseAyahs;
    if (position >= ayahs.length) {
      if (!mounted || id != playbackId) return;
      setState(() {
        playing = false;
        status = '';
      });
      return;
    }

    widget.audio.onComplete(() {
      if (!mounted || id != playbackId) return;
      _playVerse(position + 1, id);
    });

    setState(() {
      playing = true;
      status = 'بتتلى الآية...';
    });

    try {
      await widget.audio.playUrl(
        alAjmi.urlFor(page.verseSurah!, ayahs[position]),
      );
    } catch (_) {
      if (!mounted || id != playbackId) return;
      setState(() {
        playing = false;
        status = 'تعذر تشغيل التلاوة.';
      });
    }
  }

  void _startVerse() {
    final id = ++playbackId;
    _playVerse(0, id);
  }

  void _stop() {
    playbackId++;
    widget.audio.stop();
    setState(() {
      playing = false;
      status = '';
    });
  }

  void _goTo(int target, {bool autoplay = false}) {
    if (target < 0 || target >= widget.story.pages.length) return;
    playbackId++;
    widget.audio.stop();
    setState(() {
      index = target;
      playing = false;
      status = '';
    });
    _precacheNearby();
    if (autoplay) {
      _playNarration();
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.story.pages.length;
    final screenH = MediaQuery.sizeOf(context).height;
    final shortScreen = screenH < 760;
    final textSize = screenH < 700 ? 17.0 : 19.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.story.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            widget.audio.stop();
            Navigator.of(context).pop();
          },
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Text('${index + 1} من $total'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cardPad = shortScreen ? 12.0 : 18.0;
                      final style = TextStyle(
                        fontSize: textSize,
                        height: 1.8,
                      );
                      final textPainter = TextPainter(
                        text: TextSpan(text: page.text, style: style),
                        textDirection: TextDirection.rtl,
                      )..layout(
                          maxWidth: constraints.maxWidth - 32 - cardPad * 2,
                        );
                      final maxImage = (constraints.maxWidth * 0.75).clamp(
                        110.0,
                        300.0,
                      );
                      // The illustration gives up its space first, so the page
                      // text and the narration button always fit on a phone.
                      var imageHeight =
                          constraints.maxHeight -
                          textPainter.height -
                          cardPad * 2 -
                          100;
                      imageHeight = imageHeight.clamp(80.0, maxImage);

                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: SizedBox(
                                height: imageHeight,
                                width: double.infinity,
                                child: Image.asset(
                                  page.image,
                                  fit: BoxFit.cover,
                                  frameBuilder: (context, child, frame, sync) {
                                    if (sync) return child;
                                    return AnimatedOpacity(
                                      opacity: frame == null ? 0 : 1,
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      child: child,
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: EdgeInsets.all(cardPad),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: kLine),
                              ),
                              child: Text(page.text, style: style),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: playing ? _stop : _playNarration,
                              icon: Icon(
                                playing ? Icons.stop : Icons.volume_up,
                              ),
                              label: Text(
                                playing ? 'إيقاف الحكاية' : 'اسمعي الحكاية',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                            if (status.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  status,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                if (page.hasVerse)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: _VerseBox(
                      page: page,
                      height: (screenH * 0.24).clamp(96.0, 165.0),
                      playing: playing,
                      onListen: playing ? _stop : _startVerse,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: index == 0
                                  ? null
                                  : () => _goTo(index - 1),
                              child: const Text('السابق'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: index == total - 1
                                  ? null
                                  : () => _goTo(index + 1),
                              child: const Text('التالي'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List<Widget>.generate(total, (i) {
                          return Container(
                            width: i == index ? 18 : 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: i == index ? kGreen : kLine,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      SizedBox(
                        height: 32,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'انتقال تلقائي',
                              style: TextStyle(fontSize: 13),
                            ),
                            Switch(
                              value: autoAdvance,
                              onChanged: (value) =>
                                  setState(() => autoAdvance = value),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The verse box: always fully visible above the page nav, with a font size
/// fitted to the space it has, so the whole ayah (and its diacritics) can be
/// read without scrolling on a short window.
class _VerseBox extends StatelessWidget {
  const _VerseBox({
    required this.page,
    required this.height,
    required this.playing,
    required this.onListen,
  });

  final StoryPage page;
  final double height;
  final bool playing;
  final VoidCallback onListen;

  static const TextStyle _base = TextStyle(
    fontFamily: kQuranFont,
    height: 1.75,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3EFE4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kGold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_stories, size: 16, color: kGreen),
              const SizedBox(width: 6),
              const Text(
                'الآية',
                style: TextStyle(
                  color: kGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Text(
                'سورة ${surahNameOf(page.verseSurah!)}: ${page.verseAyahs.join('-')}',
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
              IconButton(
                onPressed: onListen,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 34,
                  minHeight: 34,
                ),
                tooltip: 'استمعي للآية',
                icon: Icon(
                  playing ? Icons.stop_circle_outlined : Icons.play_circle_outline,
                  color: kGreen,
                ),
              ),
            ],
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final style = _fittedStyle(
                  page.verseText!,
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
                return Center(
                  child: Text(
                    page.verseText!,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: style,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Largest font size that still fits the whole ayah in the space available.
  /// The extra 8% leaves room for the diacritics above and below the letters.
  TextStyle _fittedStyle(String text, double maxWidth, double maxHeight) {
    var size = 24.0;
    while (size > 10) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: _base.copyWith(fontSize: size)),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      )..layout(maxWidth: maxWidth);
      if (painter.height * 1.08 <= maxHeight) break;
      size -= 0.5;
    }
    return _base.copyWith(fontSize: size);
  }
}
