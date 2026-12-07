import 'package:material_ui/material_ui.dart';

import '../mushaf/mushaf_data.dart';
import '../mushaf/mushaf_prefs.dart';

/// Reads the mushaf page by page, exactly as it is printed.
class MushafReader extends StatefulWidget {
  final MushafData data;
  final MushafPrefs prefs;
  final int startPage;

  const MushafReader({
    super.key,
    required this.data,
    required this.prefs,
    required this.startPage,
  });

  @override
  State<MushafReader> createState() => _MushafReaderState();
}

class _MushafReaderState extends State<MushafReader> {
  late final PageController _controller;
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = widget.startPage.clamp(1, MushafData.pageCount);
    _controller = PageController(initialPage: _page - 1);
    WidgetsBinding.instance.addPostFrameCallback((_) => _remember());
  }

  @override
  void dispose() {
    _controller.dispose();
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
        final bg = night ? const Color(0xFF0E1512) : const Color(0xFFF8F5EC);
        final fg = night ? const Color(0xFFE8E1D2) : const Color(0xFF1B1B1B);
        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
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

class _MushafPage extends StatelessWidget {
  final MushafData data;
  final int pageNumber;
  final double fontSize;
  final bool night;
  final Color foreground;
  final Color background;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const _MushafPage({
    required this.data,
    required this.pageNumber,
    required this.fontSize,
    required this.night,
    required this.foreground,
    required this.background,
    required this.onNext,
    required this.onPrevious,
  });

  static const String _basmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

  /// The smallest size a page is ever drawn at, whatever she picked: a page
  /// never shrinks below وسط. If it still does not fit, it scrolls.
  static const double _minSize = 28;

  /// The page as an ordered list of blocks: a run of ayahs, or a surah head.
  List<_PageBlock> _blocks() {
    final ayahs = data.page(pageNumber);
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
      spans.add(TextSpan(text: '${ayah.text} '));
      spans.add(TextSpan(
        text: ' ﴿${arabicDigits(ayah.ayah)}﴾ ',
        style: const TextStyle(
          fontFamily: 'AmiriQuran',
          color: Color(0xFFB08B3E),
          fontSize: 20,
        ),
      ));
    }
    flush();
    return blocks;
  }

  TextStyle _textStyle(double size) => TextStyle(
        fontFamily: 'AmiriQuran',
        fontSize: size,
        height: 1.9,
        color: foreground,
      );

  /// How tall the page is at a given size, measured before it is drawn, so a
  /// page fits its own text instead of being sliced at the page edge.
  double _heightAt(double width, double size) {
    var total = 0.0;
    for (final block in _blocks()) {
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
              color: night ? const Color(0xFF16241E) : const Color(0xFFEDE4D0),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: night ? const Color(0xFF2A4034) : const Color(0xFFDCCDA8),
              ),
            ),
            child: Text(
              'سورة ${surah.name}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: 20,
                color: night ? const Color(0xFFD9C48C) : const Color(0xFF7A5A1E),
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
                    var size = fontSize;
                    if (_heightAt(width, size) > height && size > _minSize) {
                      size = _minSize;
                    }
                    final scrolls = _heightAt(width, size) > height + 1;
                    final column = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final block in _blocks())
                          _blockWidget(context, block, size),
                      ],
                    );
                    if (!scrolls) return ClipRect(child: column);
                    return ClipRect(
                      child: _ScrollablePage(
                        column: column,
                        availableHeight: height,
                        lineHeight: size * 1.9,
                        hintColor: night
                            ? const Color(0xFF9FB5A8)
                            : const Color(0xFF7A6A45),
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
            onTap: onPrevious,
          ),
        ),
        Positioned(
          top: 0,
          bottom: 46,
          left: 0,
          width: 34,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onNext,
          ),
        ),
      ],
    );
  }

  Widget _pageFooter() {
    final line = night ? const Color(0xFF2A4034) : const Color(0xFFDCCDA8);
    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 4, 30, 10),
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: line)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              arabicDigits(pageNumber),
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: 17,
                color: night ? const Color(0xFF9FB5A8) : const Color(0xFF7A6A45),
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
