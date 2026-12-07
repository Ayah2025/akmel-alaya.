import 'package:material_ui/material_ui.dart';

import 'ayah_audio.dart';
import 'quran_api.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

void main() => runApp(const AkmelAlayaApp());

class AkmelAlayaApp extends StatelessWidget {
  const AkmelAlayaApp({super.key});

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
      home: HomeScreen(api: QuranApi(), audio: AyahAudio()),
    );
  }
}
