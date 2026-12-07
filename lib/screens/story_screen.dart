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
      status = 'الحكاية بتتحكي...';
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
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final height = (constraints.maxWidth * 0.75).clamp(
                              170.0,
                              340.0,
                            );
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: SizedBox(
                                height: height,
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
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: kLine),
                          ),
                          child: Text(
                            page.text,
                            style: const TextStyle(fontSize: 19, height: 1.9),
                          ),
                        ),
                        if (page.hasVerse) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(16),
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
                                    const Icon(
                                      Icons.auto_stories,
                                      size: 18,
                                      color: kGreen,
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'الآية',
                                      style: TextStyle(
                                        color: kGreen,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      'سورة ${surahNameOf(page.verseSurah!)}: ${page.verseAyahs.join('-')}',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  page.verseText!,
                                  textAlign: TextAlign.center,
                                  style: kAyahTextSmall,
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed: playing ? _stop : _startVerse,
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text('استمعي للآية'),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        if (status.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              status,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ),
                        ElevatedButton.icon(
                          onPressed: playing ? _stop : _playNarration,
                          icon: Icon(playing ? Icons.stop : Icons.volume_up),
                          label: Text(playing ? 'إيقاف' : 'اسمعي الحكاية'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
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
                      const SizedBox(height: 4),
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
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: autoAdvance,
                        onChanged: (value) => setState(() => autoAdvance = value),
                        title: const Text('انتقال تلقائي للصفحة اللي بعدها'),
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
