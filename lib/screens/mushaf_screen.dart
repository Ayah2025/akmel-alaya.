import 'package:material_ui/material_ui.dart';

import '../mushaf/mushaf_data.dart';
import '../mushaf/mushaf_prefs.dart';
import '../theme.dart';
import 'mushaf_reader.dart';

/// The مصحف tab: the 114 surahs, a search box, and where she stopped.
class MushafScreen extends StatefulWidget {
  final MushafPrefs prefs;

  const MushafScreen({super.key, required this.prefs});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  final TextEditingController _search = TextEditingController();
  MushafData? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await MushafData.load();
      if (!mounted) return;
      setState(() => _data = data);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'تعذر فتح المصحف.');
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(int page) {
    final data = _data;
    if (data == null) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MushafReader(data: data, prefs: widget.prefs, startPage: page),
    ));
  }

  Future<void> _openSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => AnimatedBuilder(
        animation: widget.prefs,
        builder: (ctx, _) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('حجم الخط',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < MushafPrefs.fontLabels.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: ChoiceChip(
                        label: Text(MushafPrefs.fontLabels[i]),
                        selected: widget.prefs.fontIndex == i,
                        onSelected: (_) => widget.prefs.setFontIndex(i),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('الوضع الليلي'),
                subtitle: const Text('خلفية داكنة مريحة للعين'),
                value: widget.prefs.night,
                onChanged: (v) => widget.prefs.setNight(v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      appBar: AppBar(
        title: const Text('المصحف'),
        actions: [
          IconButton(
            tooltip: 'الخط والوضع الليلي',
            icon: const Icon(Icons.text_fields),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: data == null
            ? Center(
                child: _error != null
                    ? Text(_error!)
                    : const CircularProgressIndicator(),
              )
            : AnimatedBuilder(
                animation: widget.prefs,
                builder: (context, _) => _body(data),
              ),
      ),
    );
  }

  Widget _body(MushafData data) {
    final prefs = widget.prefs;
    final query = _search.text.trim();
    final list = data.surahs.where((s) => s.matches(query)).toList();

    return Column(
      children: [
        if (prefs.lastPage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Material(
              color: kGreen,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _open(prefs.lastPage!),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.bookmark, color: kGold),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'كملي من هنا',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'سورة ${data.surah(prefs.lastSurah ?? data.surahAtPage(prefs.lastPage!)).name}'
                              ' - صفحة ${arabicDigits(prefs.lastPage!)}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_back, color: Colors.white70),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'ابحثي عن سورة',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        setState(() {});
                      },
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: kLine),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: kLine),
              ),
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('لا توجد سورة بهذا الاسم'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final surah = list[index];
                    return ListTile(
                      onTap: () => _open(surah.firstPage),
                      leading: Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3EFE7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          arabicDigits(surah.number),
                          style: const TextStyle(
                            color: kGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        'سورة ${surah.name}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: kGreen,
                        ),
                      ),
                      subtitle: Text(
                        '${surah.type} - ${arabicDigits(surah.ayahCount)} آية'
                        ' - صفحة ${arabicDigits(surah.firstPage)}',
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
