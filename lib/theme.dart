import 'package:material_ui/material_ui.dart';

const Color kGreen = Color(0xFF124C3A);
const Color kGold = Color(0xFFD5AE69);
const Color kCream = Color(0xFFF8F5EC);
const Color kLine = Color(0xFFEAE0CD);

/// Font used for Quran text only. UI labels keep the platform font.
const String kQuranFont = 'AmiriQuran';

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: kCream,
    colorScheme: ColorScheme.fromSeed(seedColor: kGreen),
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: kGreen,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFFE3EFE7),
      side: const BorderSide(color: kLine),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

const TextStyle kAyahText = TextStyle(
  fontFamily: kQuranFont,
  fontSize: 25,
  height: 2,
);

const TextStyle kAyahTextSmall = TextStyle(
  fontFamily: kQuranFont,
  fontSize: 19,
  height: 1.9,
);

/// The mushaf's own palette: warm paper, deep ink and gold, the way a printed
/// mushaf reads, with a night set that is truly dark.
const Color kMushafPaper = Color(0xFFFBF7EB);
const Color kMushafInk = Color(0xFF1E2A24);
const Color kMushafGreen = Color(0xFF0E3A2C);
const Color kMushafGold = Color(0xFFA97C2F);
const Color kMushafLine = Color(0xFFE9DDC6);
const Color kMushafBand = Color(0xFFF1E7D0);
const Color kMushafNightPaper = Color(0xFF0C1411);
const Color kMushafNightInk = Color(0xFFEAE3D1);
const Color kMushafNightBand = Color(0xFF16261F);
const Color kMushafNightLine = Color(0xFF24382E);
const Color kMushafNightGold = Color(0xFFCBA75A);
