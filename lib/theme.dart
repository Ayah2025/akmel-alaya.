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
