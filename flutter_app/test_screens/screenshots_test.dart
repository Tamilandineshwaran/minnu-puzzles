// Play Store phone screenshots, drawn by the real app widgets with real fonts.
// flutter test test_screens --update-goldens   -> test_screens/shots/*.png (1080x1920)
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minnu_puzzles/app_state.dart';
import 'package:minnu_puzzles/logic/models.dart';
import 'package:minnu_puzzles/ui/art.dart';
import 'package:minnu_puzzles/ui/home_screen.dart';
import 'package:minnu_puzzles/ui/play_screen.dart';
import 'package:minnu_puzzles/ui/sfx.dart';
import 'package:minnu_puzzles/ui/sticker_screen.dart';
import 'package:minnu_puzzles/ui/theme.dart';
import 'package:minnu_puzzles/ui/voice.dart';
import 'package:minnu_puzzles/ui/worlds_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadFont(String family, List<String> paths) async {
  final l = FontLoader(family);
  for (final p in paths) {
    l.addFont(Future.value(ByteData.view(File(p).readAsBytesSync().buffer)));
  }
  await l.load();
}

const fallback = ['NotoSansTamil', 'NotoColorEmoji', 'DejaVuSans'];

void main() {
  final flutter = Platform.environment['FLUTTER_ROOT'] ?? '/opt/sdk/flutter';
  final fonts = '$flutter/bin/cache/artifacts/material_fonts';
  setUpAll(() async {
    await loadFont('Roboto', ['$fonts/Roboto-Regular.ttf', '$fonts/Roboto-Medium.ttf', '$fonts/Roboto-Bold.ttf']);
    await loadFont('MaterialIcons', ['$fonts/MaterialIcons-Regular.otf']);
    final emoji = Platform.environment['EMOJI_FONT'] ?? '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf';
    if (File(emoji).existsSync()) await loadFont('NotoColorEmoji', [emoji]);
    final tamil = Platform.environment['TAMIL_FONT'] ?? '/home/user/fonts/NotoSansTamil-Regular.ttf';
    if (File(tamil).existsSync()) await loadFont('NotoSansTamil', [tamil]);
    const dejavu = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';
    if (File(dejavu).existsSync()) await loadFont('DejaVuSans', [dejavu]);
  });

  Future<AppState> state({bool english = true}) async {
    Sfx.enabled = false;
    Voice.enabled = false;
    MinnuView.animate = false;
    String stars(List<int> l) => l.join(',');
    SharedPreferences.setMockInitialValues({
      'english': english,
      'stars.pattern': stars([3, 3, 2, 0]).split(','),
      'stars.number': stars([3, 2, 0, 0]).split(','),
      'stars.odd': stars([3, 3, 3, 1]).split(','),
      'stars.size': stars([2, 0, 0, 0]).split(','),
      'stickers': ['0', '1', '2', '3', '4', '5', '6', '7', '8'],
      'garden': ['0:0.2:0.25', '1:0.7:0.2', '2:0.45:0.45', '3:0.15:0.65', '4:0.8:0.6', '5:0.5:0.8'],
      'days': ['2026-12-17', '2026-12-18', '2026-12-19'],
      'sprintBest': 340,
      'seenDemo': World.values.map((w) => w.name).toList(),
    });
    return AppState(await SharedPreferences.getInstance(), clock: () => DateTime(2026, 12, 19, 17, 30));
  }

  Future<void> shot(WidgetTester tester, String name, Widget screen, {Future<void> Function()? then, bool english = true}) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final s = await state(english: english);
    final base = buildTheme(Brightness.light);
    final theme = base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: 'Roboto', fontFamilyFallback: fallback),
      filledButtonTheme: FilledButtonThemeData(
        style: base.filledButtonTheme.style!.copyWith(
          textStyle: const WidgetStatePropertyAll(
              TextStyle(fontSize: 20, fontWeight: FontWeight.w800, fontFamily: 'Roboto', fontFamilyFallback: fallback)),
        ),
      ),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Roboto', fontFamilyFallback: fallback),
    );
    await tester.pumpWidget(AppScope(
      state: s,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: DefaultTextStyle.merge(
          style: TextStyle(fontFamily: 'Roboto', fontFamilyFallback: fallback),
          child: screen,
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    if (then != null) await then();
    await tester.pump(const Duration(seconds: 1));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));
  }

  testWidgets('1 home', (t) => shot(t, '1-home', const HomeScreen()));
  testWidgets('2 journey', (t) => shot(t, '2-journey', const WorldsScreen()));
  testWidgets('3 kolam', (t) => shot(t, '3-kolam', const PlayScreen(world: World.kolam, level: 1, seed: 7, adaptive: false)));
  testWidgets('4 garden', (t) => shot(t, '4-garden', const StickerScreen()));
  testWidgets('5 home in Tamil', (t) => shot(t, '5-home-tamil', const HomeScreen(), english: false));
}
