import 'package:material_ui/material_ui.dart';

import '../ayah_audio.dart';
import '../models.dart';
import '../quran_api.dart';
import '../mushaf/mushaf_prefs.dart';
import '../theme.dart';
import 'memorize_screen.dart';
import 'mushaf_screen.dart';
import 'quiz_screen.dart';
import 'stories_screen.dart';

/// Loads the surah index once, then lets Aya pick a mode.
class HomeScreen extends StatefulWidget {
  final QuranApi api;
  final AyahPlayer audio;
  final MushafPrefs prefs;

  const HomeScreen({
    super.key,
    required this.api,
    required this.audio,
    required this.prefs,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Surah> surahs = const [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final list = await widget.api.fetchSurahs();
      if (!mounted) return;
      setState(() {
        surahs = list;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'تعذر تحميل فهرس السور. تأكدي من الاتصال بالإنترنت ثم أعيدي المحاولة.';
      });
    }
  }

  void _open(Widget screen) {
    widget.audio.stop();
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen))
        .then((_) => widget.audio.stop());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('أكمل الآية'),
        leading: const Icon(Icons.menu_book),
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
                  : _homeView(),
        ),
      ),
    );
  }

  Widget _errorView() {
    return Column(
      children: [
        const SizedBox(height: 40),
        const Icon(Icons.wifi_off, color: Colors.red, size: 44),
        const SizedBox(height: 16),
        Text(error!, textAlign: TextAlign.center),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _load,
            child: const Text('إعادة المحاولة'),
          ),
        ),
        const SizedBox(height: 26),
        _ModeCard(
          icon: Icons.menu_book,
          title: 'المصحف',
          subtitle: 'المصحف كاملاً، ٦٠٤ صفحات، يعمل بدون إنترنت',
          onTap: () => _open(MushafScreen(prefs: widget.prefs)),
        ),
      ],
    );
  }

  Widget _homeView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: kGreen,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              const Icon(Icons.auto_stories, size: 62, color: kGold),
              const SizedBox(height: 14),
              const Text(
                'رحلتك مع القرآن الكريم',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'حفظ ومراجعة بصوت الشيخ أحمد بن علي العجمي',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _ModeCard(
          icon: Icons.menu_book,
          title: 'المصحف',
          subtitle: 'المصحف كاملاً، ٦٠٤ صفحات، يعمل بدون إنترنت',
          onTap: () => _open(MushafScreen(prefs: widget.prefs)),
        ),
        const SizedBox(height: 14),
        _ModeCard(
          icon: Icons.record_voice_over,
          title: 'وضع التحفيظ',
          subtitle: 'السورة كاملة تتلى وتتكرر والآية على الشاشة',
          onTap: () => _open(
            MemorizeScreen(surahs: surahs, api: widget.api, audio: widget.audio),
          ),
        ),
        const SizedBox(height: 14),
        _ModeCard(
          icon: Icons.quiz,
          title: 'اختبار الحفظ',
          subtitle: 'اسمع الآية واختر التي تليها',
          onTap: () => _open(
            QuizScreen(surahs: surahs, api: widget.api, audio: widget.audio),
          ),
        ),
        const SizedBox(height: 14),
        _ModeCard(
          icon: Icons.auto_stories,
          title: 'قصص الأنبياء والصحابة',
          subtitle: 'حكايات بصوت وصور للأطفال',
          onTap: () => _open(StoriesScreen(audio: widget.audio)),
        ),
        const SizedBox(height: 24),
        const Text(
          'القرآن الكريم - 114 سورة\nالتلاوة: أحمد بن علي العجمي',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, height: 1.8),
        ),
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: kLine),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3EFE7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: kGreen, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: kGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left, color: kGreen),
            ],
          ),
        ),
      ),
    );
  }
}
