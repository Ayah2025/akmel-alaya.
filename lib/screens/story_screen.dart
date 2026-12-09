import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../ayah_audio.dart';
import '../models.dart';
import '../rewards.dart';
import '../stories/story.dart';
import '../theme.dart';

/// Page-by-page reader: illustration, narration, and the verse in its own box
/// recited by the reciter (never by a machine voice).
class StoryScreen extends StatefulWidget {
  final Story story;
  final AyahPlayer audio;
  final Rewards rewards;

  const StoryScreen({
    super.key,
    required this.story,
    required this.audio,
    required this.rewards,
  });

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  int index = 0;
  bool autoAdvance = true;
  bool playing = false;
  String status = '';
  int playbackId = 0;

  /// Bundled stories keep their pages in assets/stories/ID/pN.json.
  final Map<int, Map<String, dynamic>> _bundle = {};
  Uint8List? _illustration;

  StoryPage get page => widget.story.pages[index];

  Future<Map<String, dynamic>?> _loadPage(int i) async {
    if (!widget.story.bundled) return null;
    var data = _bundle[i];
    if (data == null) {
      try {
        final raw = await rootBundle.loadString(
          'assets/stories/${widget.story.id}/p${i + 1}.json',
        );
        data = jsonDecode(raw) as Map<String, dynamic>;
        _bundle[i] = data;
      } catch (_) {
        return null;
      }
    }
    if (mounted && index == i) {
      final bytes = base64Decode(data['image'] as String);
      if (_illustration == null) setState(() => _illustration = bytes);
    }
    return data;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheNearby();
      _loadPage(index);
    });
  }

  /// Keeps the neighbouring pages decoded so a page change never shows an
  /// empty illustration slot while the image decodes.
  void _precacheNearby() {
    if (!mounted || widget.story.bundled) return;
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
      final bundled = await _loadPage(index);
      if (bundled != null) {
        await widget.audio.playDataUri(
          'data:audio/mpeg;base64,${bundled['audio']}',
        );
      } else {
        await widget.audio.playAsset(page.narration);
      }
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

  /// Reaching the last page finishes the story and earns its star once.
  Future<void> _maybeAwardStar() async {
    if (index != widget.story.pages.length - 1) return;
    final earned = await widget.rewards.finishStory(widget.story.id);
    if (!earned || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('خلصتي القصة! خدتي نجمة ⭐'),
        duration: Duration(seconds: 3),
      ),
    );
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
      _illustration = null;
    });
    _precacheNearby();
    _loadPage(target);
    _maybeAwardStar();
    if (autoplay) {
      _playNarration();
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.story.pages.length;
    final screenH = MediaQuery.sizeOf(context).height;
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final h = (constraints.maxWidth * 0.66).clamp(
                              120.0,
                              260.0,
                            );
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: SizedBox(
                                height: h,
                                width: double.infinity,
                                child: widget.story.bundled
                                    ? (_illustration != null
                                          ? Image.memory(
                                              _illustration!,
                                              fit: BoxFit.cover,
                                            )
                                          : const ColoredBox(
                                              color: Color(0xFFE8EFE6),
                                            ))
                                    : Image.asset(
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
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: kLine),
                          ),
                          child: Text(
                            page.text,
                            style: TextStyle(fontSize: textSize, height: 1.8),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: playing ? _stop : _playNarration,
                          icon: Icon(playing ? Icons.stop : Icons.volume_up),
                          label: Text(
                            playing ? 'إيقاف الحكاية' : 'اسمعي الحكاية',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        if (status.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              status,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        if (page.hasVerse) ...[
                          const SizedBox(height: 12),
                          _VerseBox(
                            page: page,
                            playing: playing,
                            onListen: playing ? _stop : _startVerse,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFFBF7EC),
                    border: Border(top: BorderSide(color: kLine)),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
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
    required this.playing,
    required this.onListen,
  });

  final StoryPage page;
  final bool playing;
  final VoidCallback onListen;

  static const TextStyle _base = TextStyle(
    fontFamily: kQuranFont,
    height: 1.75,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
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
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) {
              final style = _fittedStyle(
                page.verseText!,
                constraints.maxWidth,
                200,
              );
              return Text(
                page.verseText!,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: style,
              );
            },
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
