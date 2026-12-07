import 'package:material_ui/material_ui.dart';

import 'ayah_audio.dart';
import 'mushaf/mushaf_prefs.dart';
import 'quran_api.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await MushafPrefs.load();
  runApp(AkmelAlayaApp(prefs: prefs));
}

class AkmelAlayaApp extends StatelessWidget {
  final MushafPrefs prefs;

  const AkmelAlayaApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'أكمل الآية',
      theme: buildAppTheme(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: HomeScreen(api: QuranApi(), audio: AyahAudio(), prefs: prefs),
    );
  }
}
