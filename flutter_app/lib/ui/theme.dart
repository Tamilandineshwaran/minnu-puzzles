import 'package:flutter/material.dart';

import '../logic/models.dart';

const kSea = Color(0xFF0B6E69);
const kSeaDark = Color(0xFF085A56);
const kGlow = Color(0xFFFFD84D);
const kCoral = Color(0xFFFF6B4A);
const kStar = Color(0xFFE2A400);

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: kSea, brightness: b).copyWith(
    surface: dark ? const Color(0xFF16302E) : const Color(0xFFFFF7E8),
    onSurface: dark ? const Color(0xFFF4EFE4) : const Color(0xFF1D2B2A),
    surfaceContainerHighest: dark ? const Color(0xFF21403D) : Colors.white,
    outlineVariant: dark ? const Color(0xFF2F5450) : const Color(0xFFE6D9C2),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: kSea,
    useMaterial3: true,
    // Android ships Noto Sans Tamil, so no font file is bundled. See README to bundle Baloo Thambi 2.
    textTheme: Typography.material2021(platform: TargetPlatform.android).black.apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      ),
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
