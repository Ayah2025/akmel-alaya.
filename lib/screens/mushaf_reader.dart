import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/gestures.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../mushaf/mushaf_data.dart';
import '../mushaf/mushaf_prefs.dart';
import '../theme.dart';

// The word tap lives here with the reader: where each drawn word is heard in
// Al-Ajmi's recitation, and the player that seeks to it.

/// Where one word of the page is heard in Al-Ajmi's surah recording.
class WordSlice {
  final int startMs;
  final int endMs;

  const WordSlice(this.startMs, this.endMs);

  int get lengthMs => endMs - startMs;
}

/// The word map for the mushaf, built when the site is deployed.
///
/// Every word the mushaf draws has a place in the reciter's surah recording,
/// except the basmala that a couple of surahs carry inside their first ayah;
/// those are left empty and play the whole ayah instead.
class WordTimings {
  final Map<String, List<WordSlice?>> _ayahs;

  const WordTimings(this._ayahs);

  /// Loaded from the built site, not bundled: it is 1.3 MB, and the page must
  /// still open when the network is slow or gone.
  static const String path = 'assets/quran/word_timings.json';

  static WordTimings? _cached;
  static Future<WordTimings?>? _loading;

  /// Returns null when the map cannot be read; the reader then plays ayahs.
  static Future<WordTimings?> load({http.Client? client}) {
    final cached = _cached;
    if (cached != null) return Future<WordTimings?>.value(cached);
    final pending = _loading;
    if (pending != null) return pending;
    final future = _fetch(client ?? http.Client());
    _loading = future;
    return future;
  }

  static Future<WordTimings?> _fetch(http.Client client) async {
    try {
      final uri = Uri.base.resolve(path);
      final response = await client.get(uri);
      if (response.statusCode != 200) return null;
      final map = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final parsed = WordTimings.fromJson(map);
      _cached = parsed;
      return parsed;
    } catch (_) {
      return null;
    } finally {
      _loading = null;
    }
  }

  static WordTimings fromJson(Map<String, dynamic> json) {
    final ayahs = <String, List<WordSlice?>>{};
    json.forEach((surah, value) {
      (value as Map<String, dynamic>).forEach((ayah, words) {
        ayahs['$surah:$ayah'] = (words as List<dynamic>).map((entry) {
          if (entry == null) return null;
          final pair = entry as List<dynamic>;
          return WordSlice((pair[0] as num).toInt(), (pair[1] as num).toInt());
        }).toList(growable: false);
      });
    });
    return WordTimings(ayahs);
  }

  /// The slice for the [index]th word the mushaf draws in this ayah, if any.
  WordSlice? slice(int surah, int ayah, int index) {
    final words = _ayahs['$surah:$ayah'];
    if (words == null || index < 0 || index >= words.length) return null;
    return words[index];
  }
}

/// Plays a single word out of the reciter's surah recording, or the whole
/// ayah when the word has no timing of its own.
abstract class WordPlayer {
  Future<void> playWord(int surah, int startMs, int endMs);

  Future<void> playAyah(int surah, int ayah);

  Future<void> stop();

  Future<void> dispose();
}

/// Al-Ajmi's recitation: the surah file from mp3quran, seeked to the word.
class AjmiWordAudio implements WordPlayer {
  static const String _surahBase = 'https://cdn.mp3quran.net/audio/ahmad-ajmi/r1/';
  static const String _ayahBase =
      'https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps/';

  final AudioPlayer _player = AudioPlayer();
  Timer? _stopAt;
  String? _loaded;

  AjmiWordAudio() {
    _player.setReleaseMode(ReleaseMode.stop);
  }

  static String surahUrl(int surah) =>
      '$_surahBase${surah.toString().padLeft(3, '0')}.mp3';

  static String ayahUrl(int surah, int ayah) =>
      '$_ayahBase${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  @override
  Future<void> playWord(int surah, int startMs, int endMs) async {
    _stopAt?.cancel();
    final url = surahUrl(surah);
    final length = (endMs - startMs).clamp(120, 20000);
    try {
      if (_loaded == url) {
        await _player.seek(Duration(milliseconds: startMs));
        await _player.resume();
      } else {
        await _player.play(UrlSource(url), position: Duration(milliseconds: startMs));
        _loaded = url;
      }
      _stopAt = Timer(Duration(milliseconds: length + 60), () {
        _player.pause();
      });
    } catch (_) {
      // The surah file is out of reach (offline, or mp3quran did not answer):
      // fall back to the whole ayah in the same voice.
      await playAyah(surah, 0);
    }
  }

  @override
  Future<void> playAyah(int surah, int ayah) async {
    _stopAt?.cancel();
    if (ayah <= 0) return;
    await _player.play(UrlSource(ayahUrl(surah, ayah)));
    _loaded = null;
  }

  @override
  Future<void> stop() async {
    _stopAt?.cancel();
    await _player.stop();
  }

  @override
  Future<void> dispose() async {
    _stopAt?.cancel();
    await _player.dispose();
  }
}


/// Reads the mushaf page by page, exactly as it is printed.
class MushafReader extends StatefulWidget {
  final MushafData data;
  final MushafPrefs prefs;
  final int startPage;

  /// Plays one word of the page. Created here when not handed in.
  final WordPlayer? wordAudio;

  /// The word map; loaded from the site when not handed in.
  final WordTimings? timings;

  const MushafReader({
    super.key,
    required this.data,
    required this.prefs,
    required this.startPage,
    this.wordAudio,
    this.timings,
  });

  @override
  State<MushafReader> createState() => _MushafReaderState();
}

class _MushafReaderState extends State<MushafReader> {
  late final PageController _controller;
  late int _page;

  late final WordPlayer _audio;
  bool _ownAudio = false;
  WordTimings? _timings;

  @override
  void initState() {
    super.initState();
    _page = widget.startPage.clamp(1, MushafData.pageCount);
    _controller = PageController(initialPage: _page - 1);
    _audio = widget.wordAudio ?? AjmiWordAudio();
    _ownAudio = widget.wordAudio == null;
    _timings = widget.timings;
    if (_timings == null) _loadTimings();
    WidgetsBinding.instance.addPostFrameCallback((_) => _remember());
  }

  Future<void> _loadTimings() async {
    final timings = await WordTimings.load();
    if (!mounted) return;
    setState(() => _timings = timings);
  }

  /// A tap on one word: that word alone when the map knows where it is,
  /// the whole ayah in the same voice when it does not.
  void _tapWord(int surah, int ayah, int index) {
    final slice = _timings?.slice(surah, ayah, index);
    if (slice != null) {
      _audio.playWord(surah, slice.startMs, slice.endMs);
    } else {
      _audio.playAyah(surah, ayah);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    if (_ownAudio) _audio.dispose();
    super.dispose();
  }

  void _remember() {
    widget.prefs.remember(_page, widget.data.surahAtPage(_page));
  }

  void _goTo(int page) {
    final target = page.clamp(1, MushafData.pageCount);
    _controller.jumpToPage(target - 1);
  }

  void _step(int delta) {
    final target = _page + delta;
    if (target < 1 || target > MushafData.pageCount) return;
    _controller.animateToPage(
      target - 1,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  Future<void> _askPage() async {
    final controller = TextEditingController(text: '$_page');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('اذهبي إلى صفحة'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'من ١ إلى ٦٠٤',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (v) => Navigator.of(ctx).pop(int.tryParse(v.trim())),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.of(ctx).pop(int.tryParse(controller.text.trim())),
            child: const Text('اذهبي'),
          ),
        ],
      ),
    );
    if (result != null) _goTo(result);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.prefs,
      builder: (context, _) {
        final night = widget.prefs.night;
        final bg = night ? kMushafNightPaper : kMushafPaper;
        final fg = night ? kMushafNightInk : kMushafInk;
        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: kMushafGreen,
            title: Text('صفحة ${arabicDigits(_page)}'),
            actions: [
              IconButton(
                tooltip: 'اذهبي إلى صفحة',
                icon: const Icon(Icons.tune),
                onPressed: _askPage,
              ),
            ],
          ),
          body: SafeArea(
            child: PageView.builder(
              controller: _controller,
              itemCount: MushafData.pageCount,
              onPageChanged: (index) {
                setState(() => _page = index + 1);
                _remember();
              },
              itemBuilder: (context, index) => _MushafPage(
                data: widget.data,
                pageNumber: index + 1,
                fontSize: widget.prefs.fontSize,
                night: night,
                foreground: fg,
                background: bg,
                onNext: () => _step(1),
                onPrevious: () => _step(-1),
                onWordTap: _tapWord,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PageBlock {
  final List<InlineSpan>? spans;
  final int? surah;

  const _PageBlock.ayahs(this.spans) : surah = null;
  const _PageBlock.surahHead(this.surah) : spans = null;
}

class _MushafPage extends StatefulWidget {
  final MushafData data;
  final int pageNumber;
  final double fontSize;
  final bool night;
  final Color foreground;
  final Color background;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final void Function(int surah, int ayah, int wordIndex)? onWordTap;

  const _MushafPage({
    required this.data,
    required this.pageNumber,
    required this.fontSize,
    required this.night,
    required this.foreground,
    required this.background,
    required this.onNext,
    required this.onPrevious,
    this.onWordTap,
  });

  @override
  State<_MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<_MushafPage> {
  static const String _basmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

  /// The smallest size a page is ever drawn at, whatever she picked: a page
  /// never shrinks below وسط. If it still does not fit, it scrolls.
  static const double _minSize = 28;

  /// Diacritics, waqf signs and the small marks: a token made only of these is
  /// a pause sign, not a word, and is never a thing to tap.
  static final RegExp _marks = RegExp(
      '[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u08D3-\u08FF\u0640\uFEFF]');

  static bool _isMarkOnly(String token) =>
      token.replaceAll(_marks, '').trim().isEmpty;

  final List<TapGestureRecognizer> _recognizers = <TapGestureRecognizer>[];
  String? _selected;
  Timer? _clearSelection;

  MushafData get data => widget.data;
  bool get night => widget.night;
  Color get foreground => widget.foreground;

  @override
  void dispose() {
    _clearSelection?.cancel();
    _releaseRecognizers();
    super.dispose();
  }

  void _releaseRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  void _tapWord(int surah, int ayah, int index) {
    final key = '$surah:$ayah:$index';
    setState(() => _selected = key);
    _clearSelection?.cancel();
    _clearSelection = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _selected = null);
    });
    widget.onWordTap?.call(surah, ayah, index);
  }

  /// The page as an ordered list of blocks: a run of ayahs, or a surah head.
  /// When [interactive] is set, every drawn word carries its own tap handler.
  List<_PageBlock> _blocks({bool interactive = false}) {
    if (interactive) _releaseRecognizers();
    final ayahs = data.page(widget.pageNumber);
    final blocks = <_PageBlock>[];
    final spans = <InlineSpan>[];
    int? openSurah;

    void flush() {
      if (spans.isEmpty) return;
      blocks.add(_PageBlock.ayahs(List<InlineSpan>.from(spans)));
      spans.clear();
    }

    for (final ayah in ayahs) {
      if (ayah.ayah == 1) {
        flush();
        if (openSurah != ayah.surah || blocks.isEmpty) {
          blocks.add(_PageBlock.surahHead(ayah.surah));
        }
        openSurah = ayah.surah;
      }
      spans.addAll(_wordSpans(ayah, interactive));
      spans.add(TextSpan(
        text: ' ﴿${arabicDigits(ayah.ayah)}﴾ ',
        style: TextStyle(
          fontFamily: 'AmiriQuran',
          color: night ? kMushafNightGold : kMushafGold,
          fontSize: 20,
        ),
      ));
    }
    flush();
    return blocks;
  }

  /// One ayah, word by word, so a tap knows which word it landed on.
  List<InlineSpan> _wordSpans(MushafAyah ayah, bool interactive) {
    final spans = <InlineSpan>[];
    final tokens = ayah.text.split(' ');
    var wordIndex = 0;
    for (final token in tokens) {
      if (token.isEmpty) continue;
      if (_isMarkOnly(token)) {
        spans.add(TextSpan(text: '$token '));
        continue;
      }
      final index = wordIndex++;
      if (!interactive) {
        spans.add(TextSpan(text: '$token '));
        continue;
      }
      final key = '${ayah.surah}:${ayah.ayah}:$index';
      final recognizer = TapGestureRecognizer()
        ..onTap = () => _tapWord(ayah.surah, ayah.ayah, index);
      _recognizers.add(recognizer);
      spans.add(TextSpan(
        text: '$token ',
        recognizer: recognizer,
        style: _selected == key
            ? TextStyle(
                backgroundColor: (night ? kMushafNightGold : kMushafGold)
                    .withValues(alpha: 0.32),
              )
            : null,
      ));
    }
    return spans;
  }

  TextStyle _textStyle(double size) => TextStyle(
        fontFamily: 'AmiriQuran',
        fontSize: size,
        height: 1.9,
        color: foreground,
      );

  /// How tall the page is at a given size, measured before it is drawn, so a
  /// page fits its own text instead of being sliced at the page edge.
  double _heightAt(double width, double size, List<_PageBlock> blocks) {
    var total = 0.0;
    for (final block in blocks) {
      final surah = block.surah;
      if (surah != null) {
        total += _headerHeight(surah, size);
      } else {
        final painter = TextPainter(
          text: TextSpan(style: _textStyle(size), children: block.spans),
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
        )..layout(maxWidth: width);
        total += painter.height;
      }
    }
    return total;
  }

  double _headerHeight(int surahNumber, double size) {
    final title = TextPainter(
      text: TextSpan(
        text: 'سورة ${data.surah(surahNumber).name}',
        style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 20),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
    )..layout();
    var height = title.height + 24;
    if (surahNumber != 1 && surahNumber != 9) {
      final basmala = TextPainter(
        text: TextSpan(
          text: _basmala,
          style: TextStyle(fontFamily: 'AmiriQuran', fontSize: size * 0.85),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
      )..layout();
      height += 8 + basmala.height;
    }
    return height;
  }

  Widget _blockWidget(BuildContext context, _PageBlock block, double size) {
    final surah = block.surah;
    if (surah != null) return _surahHeader(context, surah, size);
    return RichText(
      textAlign: TextAlign.justify,
      textDirection: TextDirection.rtl,
      text: TextSpan(style: _textStyle(size), children: block.spans),
    );
  }

  Widget _surahHeader(BuildContext context, int surahNumber, double size) {
    final surah = data.surah(surahNumber);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: night ? kMushafNightBand : kMushafBand,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: night ? kMushafNightGold : kMushafGold,
                width: 0.8,
              ),
            ),
            child: Text(
              'سورة ${surah.name}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: 20,
                color: night ? kMushafNightGold : kMushafGold,
              ),
            ),
          ),
          if (surahNumber != 1 && surahNumber != 9)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _basmala,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: size * 0.85,
                  color: foreground,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocks = _blocks(interactive: widget.onWordTap != null);
    return Stack(
      children: [
        Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = constraints.maxHeight;
                    var size = widget.fontSize;
                    if (_heightAt(width, size, blocks) > height && size > _minSize) {
                      size = _minSize;
                    }
                    final scrolls = _heightAt(width, size, blocks) > height + 1;
                    final column = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final block in blocks)
                          _blockWidget(context, block, size),
                      ],
                    );
                    if (!scrolls) return ClipRect(child: column);
                    return ClipRect(
                      child: _ScrollablePage(
                        column: column,
                        availableHeight: height,
                        lineHeight: size * 1.9,
                        hintColor: night ? kMushafNightGold : kMushafGold,
                      ),
                    );
                  },
                ),
              ),
            ),
            _pageFooter(),
          ],
        ),
        // Page turning: the right edge goes back, the left edge goes on,
        // the way the printed mushaf turns.
        Positioned(
          top: 0,
          bottom: 46,
          right: 0,
          width: 34,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPrevious,
          ),
        ),
        Positioned(
          top: 0,
          bottom: 46,
          left: 0,
          width: 34,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onNext,
          ),
        ),
      ],
    );
  }

  Widget _pageFooter() {
    final line = night ? kMushafNightLine : kMushafLine;
    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 4, 30, 10),
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: line)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              arabicDigits(widget.pageNumber),
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: 17,
                color: night ? kMushafNightGold : kMushafGold,
              ),
            ),
          ),
          Expanded(child: Container(height: 1, color: line)),
        ],
      ),
    );
  }
}

/// A page that carries more text than fits. It scrolls in a window that is a
/// whole number of lines tall, so a line is never sliced at the edge, and it
/// shows a small down arrow while there is still text below.
class _ScrollablePage extends StatefulWidget {
  final Widget column;
  final double availableHeight;
  final double lineHeight;
  final Color hintColor;

  const _ScrollablePage({
    required this.column,
    required this.availableHeight,
    required this.lineHeight,
    required this.hintColor,
  });

  @override
  State<_ScrollablePage> createState() => _ScrollablePageState();
}

class _ScrollablePageState extends State<_ScrollablePage> {
  final ScrollController _controller = ScrollController();
  bool _more = false;

  @override
  void initState() {
    super.initState();
    // Start out believing there is more below, and let the first layout and
    // every scroll say otherwise: a page that can scroll always shows the hint.
    _more = true;
    _controller.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _update() {
    if (!_controller.hasClients) return;
    if (!_controller.position.hasContentDimensions) return;
    final more = _controller.offset <
        _controller.position.maxScrollExtent - 4;
    if (more != _more && mounted) setState(() => _more = more);
  }

  @override
  Widget build(BuildContext context) {
    final visible =
        (widget.availableHeight / widget.lineHeight).floor() * widget.lineHeight;
    return Stack(
      children: [
        Center(
          child: SizedBox(
            height: visible,
            child: SingleChildScrollView(
              controller: _controller,
              child: widget.column,
            ),
          ),
        ),
        if (_more)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 22,
                  color: widget.hintColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
