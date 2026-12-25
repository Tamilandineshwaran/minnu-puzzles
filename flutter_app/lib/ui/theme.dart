import 'package:flutter/material.dart';

import '../logic/models.dart';

// "Sunny storybook": cream paper, ink outlines, chunky shadows and bright fills.
const kPaper = Color(0xFFFFF6E3);
const kInk = Color(0xFF1F3B39);
const kSky = Color(0xFF7FD3F0);
const kGrass = Color(0xFF4FBF73);
const kLeaf = Color(0xFF7ED38F);
const kSand = Color(0xFFF7D9A6);
const kDots = Color(0xFFF0DDB4);
const kGreen = Color(0xFF1F9D55);

// Older names, still used across the screens.
const kSea = Color(0xFF0E7A74);
const kSeaDark = Color(0xFF085A56);
const kGlow = Color(0xFFFFD84D);
const kCoral = Color(0xFFFF7A59);
const kStar = Color(0xFFE2A400);

/// The app's one font: Baloo Thambi 2, bundled, with Tamil and Latin letters.
const kFont = 'BalooThambi2';

/// Noto Color Emoji, cut down to the emoji the app shows, so every phone draws
/// the same pictures. Built by tool/make_emoji_font.py.
const kEmojiFont = 'MinnuEmoji';
const kFontFallback = [kEmojiFont];

ThemeData buildTheme(Brightness b) {
  // One bright storybook look, whatever the phone's dark mode says.
  final scheme = ColorScheme.fromSeed(seedColor: kSea, brightness: Brightness.light).copyWith(
    primary: kSea,
    surface: Colors.white,
    onSurface: kInk,
    surfaceContainerHighest: Colors.white,
    outlineVariant: const Color(0xFFE6D3AE),
  );
  final text = Typography.material2021(platform: TargetPlatform.android).black.apply(
        fontFamily: kFont,
        fontFamilyFallback: kFontFallback,
        bodyColor: kInk,
        displayColor: kInk,
      );
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(18)),
    side: BorderSide(color: kInk, width: 2.5),
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: kFont,
    fontFamilyFallback: kFontFallback,
    scaffoldBackgroundColor: kPaper,
    useMaterial3: true,
    textTheme: text,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kGlow,
        foregroundColor: kInk,
        minimumSize: const Size(64, 52),
        shape: shape,
        elevation: 0,
        textStyle: const TextStyle(fontFamily: kFont, fontFamilyFallback: kFontFallback, fontSize: 20, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kInk,
        backgroundColor: Colors.white,
        side: const BorderSide(color: kInk, width: 2.5),
        shape: shape,
        textStyle: const TextStyle(fontFamily: kFont, fontFamilyFallback: kFontFallback, fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: kInk,
        textStyle: const TextStyle(fontFamily: kFont, fontFamilyFallback: kFontFallback, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(26)),
        side: BorderSide(color: kInk, width: 2.5),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: kPaper,
      dragHandleColor: kInk,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
  );
}

/// Each puzzle world has its own colour; null is today's mix.
Color worldColor(World? w) => switch (w) {
      World.pattern => const Color(0xFFFF6B4A),
      World.number => const Color(0xFF2A6FDB),
      World.odd => const Color(0xFF8E44AD),
      World.size => const Color(0xFFF77F00),
      World.maze => const Color(0xFF1F9D55),
      World.grid => const Color(0xFFE0457B),
      World.turn => const Color(0xFF0097A7),
      World.count => const Color(0xFFD64550),
      World.balance => const Color(0xFF5B5BD6),
      World.kolam => const Color(0xFFB5483A),
      null => kSea,
    };

/// A soft pastel of a world's colour, for card fills.
Color worldTint(World? w) => Color.lerp(worldColor(w), Colors.white, .8)!;
