import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;

const Color kLime = Color(0xFFB8F53E);
const Color kBlue = Color(0xFF6FC6E0);
const Color kCard = Color(0xFF1C1C1C);
const Color kField = Color(0xFF282828);
const Color kBorder = Color(0xFF333333);
const Color kMuted = Color(0xFF9A9A9A);
const Color kDanger = Color(0xFFFF6B5B);
const Color kWarning = Color(0xFFFFC94D);
const Color kNavBg = Color(0xFF101010);

const Color kDangerBg = Color(0xFF3A2220);
const Color kWarningBg = Color(0xFF3A3018);
const Color kOkBg = Color(0xFF1F2E1B);
const Color kBlueBg = Color(0xFF1D3540);
const Color kHeroBg = Color(0xFF263A1E);

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.black,
    colorScheme: const ColorScheme.dark(
        primary: kLime, secondary: kBlue, surface: kCard),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
    }),
    sliderTheme: const SliderThemeData(
      trackHeight: 4,
      activeTrackColor: Color(0xFF3A3A3A),
      inactiveTrackColor: Color(0xFF3A3A3A),
      thumbColor: kLime,
      overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 9),
    ),
  );
}
