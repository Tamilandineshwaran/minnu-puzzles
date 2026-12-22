import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minnu_puzzles/app_state.dart';
import 'package:minnu_puzzles/l10n/strings.dart';
import 'package:minnu_puzzles/logic/generators.dart';
import 'package:minnu_puzzles/logic/history.dart';
import 'package:minnu_puzzles/logic/models.dart';
import 'package:minnu_puzzles/main.dart';
import 'package:minnu_puzzles/ui/parents_screen.dart';
import 'package:minnu_puzzles/logic/rewards.dart';
import 'package:minnu_puzzles/ui/play_screen.dart';
import 'package:minnu_puzzles/ui/sfx.dart';
import 'package:minnu_puzzles/ui/sprint_screen.dart';
import 'package:minnu_puzzles/ui/sticker_screen.dart';
import 'package:minnu_puzzles/ui/voice.dart';
import 'package:minnu_puzzles/ui/art.dart';
import 'package:minnu_puzzles/ui/worlds_screen.dart';
import 'package:minnu_puzzles/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:minnu_puzzles/services/ads.dart';
import 'package:minnu_puzzles/services/ad_free.dart';
import 'package:minnu_puzzles/services/links.dart';
import 'package:minnu_puzzles/ui/home_screen.dart';
import 'package:minnu_puzzles/ui/result_screen.dart';

DateTime fakeNow = DateTime(2026, 12, 19, 17, 30);

class FakeAds extends Ads {
  int rounds = 0, breakShown = 0, bonusPlayed = 0;
  bool isOff = false, bonus = true;
  @override
  Widget? banner(AdPlace place) => isOff ? null : SizedBox(key: Key('banner-${place.name}'), height: 50);
  @override
  void roundFinished() => rounds++;
  @override
  Future<void> maybeShowBreakAd() async {
    if (!isOff && rounds % kRoundsBetweenBreakAds == 0) breakShown++;
  }
  @override
  bool get bonusReady => bonus && !isOff;
  @override
  Future<bool> playBonus() async {
    bonusPlayed++;
    return true;
  }
  @override
  set off(bool v) => isOff = v;
}

Future<AppState> freshState() async {
  Sfx.enabled = false; // no audio plugin in tests
  Voice.enabled = false;
  MinnuView.animate = false; // a looping animation never settles
  fakeNow = DateTime(2026, 12, 19, 17, 30);
  SharedPreferences.setMockInitialValues({});
  final s = AppState(await SharedPreferences.getInstance(), clock: () => fakeNow);
  s.markAllDemosSeen(); // most tests skip the guided first puzzle
  return s;
}

Future<void> solve(WidgetTester tester, Puzzle p) async {
  switch (p) {
    case PatternPuzzle q:
      await tester.tap(find.byKey(Key('opt-${q.answer}')));
    case NumberPuzzle q:
      await tester.tap(find.byKey(Key('opt-${q.answer}')));
    case OddPuzzle q:
      await tester.tap(find.byKey(Key('opt-${q.answer}')));
    case SizePuzzle q:
      for (final i in q.answer) {
        await tester.tap(find.byKey(Key('size-$i')));
        await tester.pump();
      }
    case MazePuzzle q:
      for (final d in shortestPath(q)) {
        await tester.tap(find.byKey(Key('dir-${d.name}')));
        await tester.pump();
      }
    case TurnPuzzle q:
      await tester.tap(find.byKey(Key('opt-${q.answer}')));
    case CountPuzzle q:
      await tester.tap(find.byKey(Key('opt-${q.answer}')));
    case BalancePuzzle q:
      await tester.tap(find.byKey(Key('opt-${q.answer}')));
    case KolamPuzzle q:
      await tester.tap(find.byKey(Key('opt-${q.answer}')));
    case GridPuzzle q:
      for (var i = 0; i < q.puzzle.length; i++) {
        if (q.puzzle[i] != null) continue;
        await tester.tap(find.byKey(Key('cell-$i')));
        await tester.pump();
        await tester.tap(find.byKey(Key('sym-${q.solution[i]}')));
        await tester.pump();
      }
  }
  await tester.pump(const Duration(milliseconds: 2300));
  await tester.pumpAndSettle();
}

void bigScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Widget host(AppState s, Widget child) =>
    AppScope(state: s, child: MaterialApp(theme: buildTheme(Brightness.light), home: child));

void main() {
  testWidgets('ads: banners on menu screens only, a break ad only between rounds, bonus video only on a yes', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    final ads = FakeAds();
    s.attachMoney(ads, AdFreeNotOnSale());
    await tester.pumpWidget(host(s, const HomeScreen()));
    expect(find.byKey(const Key('banner-home')), findsOneWidget);
    await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: host(s, const PlayScreen(world: World.odd, level: 0, seed: 5))));
    expect(find.byKey(const Key('banner-home')), findsNothing);
    expect(find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('banner')), findsNothing);
    // three finished rounds, then leaving the result screen may show one break ad
    for (var i = 0; i < 3; i++) {
      s.finishRound(World.odd, 0, 0);
    }
    expect(ads.rounds, 3);
    final reward = s.finishRound(World.odd, 0, 0);
    ads.rounds = 3;
    await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: host(s, ResultScreen(world: World.odd, level: 0, reward: reward))));
    await tester.pump(const Duration(seconds: 2));
    final before = s.stickers.length;
    await tester.tap(find.byKey(const Key('bonus-video')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bonus-no')));
    await tester.pumpAndSettle();
    expect(ads.bonusPlayed, 0);
    await tester.tap(find.byKey(const Key('bonus-video')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bonus-yes')));
    await tester.pumpAndSettle();
    expect(ads.bonusPlayed, 1);
    expect(s.stickers.length, before + 1);
    expect(find.byKey(const Key('bonus-got')), findsOneWidget);
    await tester.tap(find.byKey(const Key('done-home')));
    await tester.pumpAndSettle();
    expect(ads.breakShown, 1);
  });

  testWidgets('ad-free purchase turns every banner off', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    final ads = FakeAds();
    s.attachMoney(ads, AdFreeNotOnSale(owned: true));
    await tester.pumpWidget(host(s, const HomeScreen()));
    expect(find.byKey(const Key('banner-home')), findsNothing);
  });

  testWidgets('parents see this week, the skills, and can switch on Tamil numerals and a festival', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    s.logSolved();
    s.logSolved();
    s.finishRound(World.kolam, 0, 1);
    s.finishRound(World.number, 0, 0);
    await tester.pumpWidget(host(s, const ParentsScreen()));
    final q = tester.widget<Text>(find.byKey(const Key('gate-q'))).data!;
    final nums = RegExp(r'(\d+) \+ (\d+)').firstMatch(q)!;
    await tester.enterText(find.byKey(const Key('gate-answer')), '${int.parse(nums[1]!) + int.parse(nums[2]!)}');
    await tester.tap(find.byKey(const Key('gate-open')));
    await tester.pump();
    expect(find.descendant(of: find.byKey(const Key('wk-solved')), matching: find.text('2')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('wk-rounds')), matching: find.text('2')), findsOneWidget);
    expect(find.textContaining(kSkills[World.number]!.$1), findsWidgets);
    await tester.ensureVisible(find.byKey(const Key('tamil-num')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tamil-num')));
    await tester.pump();
    expect(s.tamilNum, isTrue);
    expect(s.nf(12), '௧௨');
    s.setEnglish(true);
    expect(s.nf(12), '12');
    await tester.ensureVisible(find.byKey(const Key('fest-deepavali')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fest-deepavali')));
    await tester.pump();
    expect(s.festival, Festival.deepavali);
  });

  testWidgets('the privacy policy opens from the parents area, only after the grown-ups question', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    final opened = <Uri>[];
    openLink = (u) async {
      opened.add(u);
      return true;
    };
    await tester.pumpWidget(host(s, const ParentsScreen()));
    expect(find.byKey(const Key('privacy-link')), findsNothing);
    final q = tester.widget<Text>(find.byKey(const Key('gate-q'))).data!;
    final nums = RegExp(r'(\d+) \+ (\d+)').firstMatch(q)!;
    await tester.enterText(find.byKey(const Key('gate-answer')), '${int.parse(nums[1]!) + int.parse(nums[2]!)}');
    await tester.tap(find.byKey(const Key('gate-open')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('privacy-link')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('privacy-link')));
    await tester.pump();
    expect(opened, [Uri.parse(kPrivacyPolicyUrl)]);
  });

  testWidgets('number puzzles show Tamil numerals when switched on', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    s.setTamilNum(true);
    const seed = 31;
    final p = makeRound(World.count, 0, seed).first as CountPuzzle;
    await tester.pumpWidget(host(s, const PlayScreen(world: World.count, level: 0, seed: seed)));
    await tester.pump();
    expect(find.text(tamilDigits(p.options[p.answer])), findsOneWidget);
  });

  testWidgets('journey map marks the next world and opens its levels', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    s.finishRound(World.pattern, 0, 0);
    await tester.pumpWidget(host(s, const WorldsScreen()));
    await tester.pumpAndSettle();
    expect(currentWorld(s), World.number);
    expect(find.descendant(of: find.byKey(const Key('stop-number')), matching: find.byType(MinnuView)), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('stop-pattern')));
    await tester.tap(find.byKey(const Key('stop-pattern')));
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(find.byKey(const Key('level-pattern-1'))).onPressed, isNotNull);
    expect(tester.widget<OutlinedButton>(find.byKey(const Key('level-pattern-2'))).onPressed, isNull);
    await tester.tap(find.byKey(const Key('sheet-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('level-pattern-1')), findsNothing);
  });

  testWidgets('sticker garden: tap to place, drag to move, saved', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    s.finishRound(World.grid, 0, 0);
    final id = s.stickers.first;
    await tester.pumpWidget(host(s, const StickerScreen()));
    expect(find.byKey(Key('placed-$id')), findsNothing);
    await tester.tap(find.byKey(Key('tray-$id')));
    await tester.pump();
    expect(find.byKey(Key('placed-$id')), findsOneWidget);
    final before = s.garden[id]!;
    await tester.drag(find.byKey(Key('placed-$id')), const Offset(-40, -30));
    await tester.pump();
    expect(s.garden[id]!.$1, lessThan(before.$1));
    // a fresh state from the same storage remembers the spot
    final again = AppState(await SharedPreferences.getInstance(), clock: () => fakeNow);
    expect(again.garden[id]!.$1, closeTo(s.garden[id]!.$1, 0.001));
    await tester.tap(find.byKey(Key('tray-$id')));
    await tester.pump();
    expect(s.garden.containsKey(id), isFalse);
  });

  testWidgets('adaptive: three perfect puzzles make the rest harder, stars stay at the chosen level', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    const seed = 777;
    await tester.pumpWidget(host(s, const PlayScreen(world: World.odd, level: 0, seed: seed, adaptive: true)));
    final state = tester.state(find.byType(PlayScreen)) as dynamic;
    for (var k = 0; k < 5; k++) {
      final p = (state.puzzles as List<Puzzle>)[state.index as int];
      if (k == 3) {
        expect(state.shift, 1);
        expect(find.text(Str.harder.$1), findsOneWidget);
      }
      await solve(tester, p);
    }
    expect(find.byKey(const Key('result-stars')), findsOneWidget);
    expect(s.stars(World.odd, 0), 3);
    expect(s.stars(World.odd, 1), 0);
  });

  testWidgets('home shows Tamil first and switches to English', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    await tester.pumpWidget(MinnuApp(state: s));
    expect(find.text('மின்னு புதிர்கள்'), findsOneWidget);
    // only the chosen language shows
    expect(find.text('Minnu Puzzles'), findsNothing);
    expect(find.text(Str.tagline.$2), findsNothing);
    await tester.tap(find.text('English'));
    await tester.pump();
    expect(find.text('Minnu Puzzles'), findsOneWidget);
    expect(find.text('மின்னு புதிர்கள்'), findsNothing);
    expect(find.text(Str.tagline.$1), findsNothing);
    await tester.tap(find.byKey(const Key('play')));
    await tester.pumpAndSettle();
    expect(find.text('Patterns'), findsOneWidget);
    expect(find.text('வடிவ வரிசை'), findsNothing);
    await tester.tap(find.byKey(const Key('stop-pattern')));
    await tester.pumpAndSettle();
    // medium is locked until easy has a star
    final medium = tester.widget<OutlinedButton>(find.byKey(const Key('level-pattern-1')));
    expect(medium.onPressed, isNull);
  });

  testWidgets('a pattern round can be won and saves three stars', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    const seed = 7;
    final round = makeRound(World.pattern, 0, seed);
    await tester.pumpWidget(host(s, const PlayScreen(world: World.pattern, level: 0, seed: seed)));
    for (final p in round.cast<PatternPuzzle>()) {
      await tester.tap(find.byKey(Key('opt-${p.answer}')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('result-stars')), findsOneWidget);
    expect(s.stars(World.pattern, 0), 3);
    expect(s.unlocked(World.pattern, 1), isTrue);
    // the first finished round gives the first sticker and lights today's lamp
    expect(find.byKey(const Key('new-sticker')), findsOneWidget);
    expect(s.stickers, [0]);
    expect(s.days, ['2026-12-19']);
    expect(find.byKey(const Key('break')), findsNothing);
  });

  testWidgets("today's mix: five worlds, marks the day done", (tester) async {
    bigScreen(tester);
    final s = await freshState();
    await tester.pumpWidget(host(s, const PlayScreen(world: null, level: 0)));
    final round = makeDaily('2026-12-19', 0);
    expect(round.map((p) => p.runtimeType).toSet().length, 5);
    for (final p in round) {
      await solve(tester, p);
    }
    expect(find.byKey(const Key('result-stars')), findsOneWidget);
    expect(s.dailyDoneToday, isTrue);
    expect(s.stickers.length, 1);
    expect(find.byKey(const Key('next-level')), findsNothing);
  });

  testWidgets('three right in a row shows the combo', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    const seed = 21;
    final round = makeRound(World.odd, 0, seed);
    await tester.pumpWidget(host(s, const PlayScreen(world: World.odd, level: 0, seed: seed)));
    for (final p in round.take(3)) {
      await solve(tester, p);
    }
    expect(find.text('✨ x3'), findsOneWidget);
  });

  testWidgets('fresh: a played round is remembered, and the same seed then gives new challenges', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    const seed = 21;
    final round = makeRound(World.odd, 0, seed);
    await tester.pumpWidget(host(s, const PlayScreen(world: World.odd, level: 0, seed: seed)));
    for (final p in round) {
      await solve(tester, p);
    }
    final bucket = ChallengeHistory.bucket(World.odd, 0);
    expect(s.history.entries(bucket), round.map(challengeId).toList());
    // saved on the device: a restarted app still knows them
    final again = AppState(await SharedPreferences.getInstance(), clock: () => fakeNow);
    expect(again.history.entries(bucket), round.map(challengeId).toList());
    final next = makeRound(World.odd, 0, seed, history: again.history);
    expect(next.map(challengeId).toSet().intersection(round.map(challengeId).toSet()), isEmpty);
    // a parent's reset forgets them too
    again.resetProgress();
    expect(again.history.entries(bucket), isEmpty);
    final third = AppState(await SharedPreferences.getInstance(), clock: () => fakeNow);
    expect(third.history.entries(bucket), isEmpty);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('break reminder shows after play time and can be dismissed', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    fakeNow = fakeNow.add(const Duration(minutes: 16));
    const seed = 5;
    final round = makeRound(World.size, 0, seed);
    await tester.pumpWidget(host(s, const PlayScreen(world: World.size, level: 0, seed: seed)));
    for (final p in round) {
      await solve(tester, p);
    }
    expect(find.byKey(const Key('break')), findsOneWidget);
    await tester.tap(find.byKey(const Key('one-more')));
    await tester.pump();
    expect(find.byKey(const Key('break')), findsNothing);
    // parents can switch it off
    s.setBreakMins(0);
    fakeNow = fakeNow.add(const Duration(hours: 1));
    expect(s.finishRound(World.size, 0, 0).breakDue, isFalse);
  });

  testWidgets('sticker book shows collected stickers', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    s.finishRound(World.grid, 0, 0);
    s.finishRound(World.grid, 0, 0);
    await tester.pumpWidget(host(s, const StickerScreen(startInBook: true)));
    expect(find.text(kStickers[0].ta), findsOneWidget);
    expect(find.text(kStickers[1].ta), findsOneWidget);
    expect(find.text('?'), findsNWidgets(kStickers.length - 2));
  });

  testWidgets('a wrong answer costs a star', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    const seed = 11;
    final round = makeRound(World.number, 1, seed).cast<NumberPuzzle>();
    await tester.pumpWidget(host(s, const PlayScreen(world: World.number, level: 1, seed: seed)));
    for (var i = 0; i < round.length; i++) {
      final p = round[i];
      if (i == 0) {
        await tester.tap(find.byKey(Key('opt-${(p.answer + 1) % p.options.length}')));
        await tester.pump();
      }
      await tester.tap(find.byKey(Key('opt-${p.answer}')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }
    expect(s.stars(World.number, 1), 2);
  });

  testWidgets('maze walls block Minnu and the lamp ends the round', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    const seed = 3;
    final round = makeRound(World.maze, 0, seed).cast<MazePuzzle>();
    await tester.pumpWidget(host(s, const PlayScreen(world: World.maze, level: 0, seed: seed)));
    for (final m in round) {
      // bump the top wall first: Minnu stays put and nothing breaks
      await tester.tap(find.byKey(const Key('dir-up')));
      await tester.pump();
      for (final d in shortestPath(m)) {
        await tester.tap(find.byKey(Key('dir-${d.name}')));
        await tester.pump();
      }
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }
    expect(s.stars(World.maze, 0), 3);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('parents area stays shut until the sum is right', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    s.recordStars(World.odd, 0, 2);
    await tester.pumpWidget(host(s, ParentsScreen(random: Random(1))));
    final q = tester.widget<Text>(find.byKey(const Key('gate-q'))).data!;
    final nums = RegExp(r'(\d+) \+ (\d+)').firstMatch(q)!;
    await tester.enterText(find.byKey(const Key('gate-answer')), '1');
    await tester.tap(find.byKey(const Key('gate-open')));
    await tester.pump();
    expect(find.byKey(const Key('reset')), findsNothing);
    await tester.enterText(find.byKey(const Key('gate-answer')), '${int.parse(nums[1]!) + int.parse(nums[2]!)}');
    await tester.tap(find.byKey(const Key('gate-open')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reset')));
    await tester.pump();
    expect(s.stars(World.odd, 0), 0);
  });

  testWidgets('every new world plays at every level, including master', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    for (final w in [World.turn, World.count, World.balance, World.kolam, World.pattern, World.number]) {
      for (var lvl = 0; lvl < kLevels; lvl++) {
        final seed = 100 + lvl;
        final round = makeRound(w, lvl, seed);
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: host(s, PlayScreen(world: w, level: lvl, seed: seed))));
        for (final p in round) {
          await solve(tester, p);
        }
        expect(find.byKey(const Key('result-stars')), findsOneWidget, reason: '$w $lvl');
        expect(s.stars(w, lvl), 3, reason: '$w $lvl');
      }
    }
    expect(s.unlocked(World.turn, 3), isTrue);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('brain sprint: score climbs, time runs out, best is saved', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    const seed = 77;
    await tester.pumpWidget(host(s, const SprintScreen(seed: seed)));
    // mirror the screen: it skips challenges already given and remembers each one
    final g = Gen(seed), seen = ChallengeHistory(), used = <String>{};
    Puzzle next(int c) {
      final p = makeSprintPuzzle(c, g, history: seen, used: used);
      seen.add(worldOf(p), sprintLevel(c), challengeId(p));
      return p;
    }

    var p = next(0);
    for (var c = 0; c < 6; c++) {
      await solve(tester, p);
      p = next(c + 1);
    }
    expect(find.text('⚡ ${10 + 15 + 20 + 25 + 30 + 30}'), findsOneWidget);
    await tester.pump(const Duration(seconds: 61));
    await tester.pump();
    expect(find.byKey(const Key('sprint-result')), findsOneWidget);
    expect(s.sprintBest, 130);
    expect(find.textContaining(Str.newBest.$1), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('first visit: a guided puzzle with a hand, then the real round', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    s.resetDemos();
    const seed = 31;
    await tester.pumpWidget(host(s, const PlayScreen(world: World.balance, level: 0, seed: seed)));
    expect(find.byKey(const Key('guide-hand')), findsOneWidget);
    expect(find.text(Str.demoMsg.$1), findsOneWidget);
    final demo = makeRound(World.balance, 0, seed).first as BalancePuzzle;
    await tester.tap(find.byKey(Key('opt-${demo.answer}')));
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();
    expect(s.seenDemo(World.balance), isTrue);
    expect(find.byKey(const Key('guide-hand')), findsNothing);
    expect(find.text('1 / 5'), findsOneWidget);
    // the real round can be won and the demo did not cost stars;
    // it does not serve the guided puzzle again
    final seen = ChallengeHistory()..add(World.balance, 0, challengeId(demo));
    final round = makeRound(World.balance, 0, seed, history: seen);
    expect(round.map(challengeId), isNot(contains(challengeId(demo))));
    for (final p in round) {
      await solve(tester, p);
    }
    expect(s.stars(World.balance, 0), 3);
  });

  testWidgets('hints: 2 wrong taps fade a choice, 3 show the hand', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    const seed = 12;
    final p = makeRound(World.count, 1, seed).first as CountPuzzle;
    await tester.pumpWidget(host(s, const PlayScreen(world: World.count, level: 1, seed: seed)));
    final wrongs = [for (var i = 0; i < p.options.length; i++) if (i != p.answer) i];
    await tester.tap(find.byKey(Key('opt-${wrongs[0]}')));
    await tester.pump();
    await tester.tap(find.byKey(Key('opt-${wrongs[1]}')));
    await tester.pump();
    expect(find.text(Str.hintFade.$1), findsOneWidget);
    expect(find.byKey(const Key('guide-hand')), findsNothing);
    await tester.tap(find.byKey(Key('opt-${wrongs[2]}')));
    await tester.pump();
    expect(find.byKey(const Key('guide-hand')), findsOneWidget);
    expect(find.text(Str.hintHand.$1), findsOneWidget);
  });

  testWidgets('maze: bumping walls 3 times shows the way', (tester) async {
    bigScreen(tester);
    final s = await freshState();
    const seed = 3;
    await tester.pumpWidget(host(s, const PlayScreen(world: World.maze, level: 0, seed: seed)));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('dir-up')));
      await tester.pump();
    }
    expect(find.byKey(const Key('guide-hand')), findsOneWidget);
  });

  test('old saves with 3 levels still load', () async {
    SharedPreferences.setMockInitialValues({'stars.pattern': ['3', '2', '1']});
    final s = AppState(await SharedPreferences.getInstance());
    expect(s.stars(World.pattern, 2), 1);
    expect(s.stars(World.pattern, 3), 0);
    expect(s.unlocked(World.pattern, 3), isTrue);
  });
}

List<Dir> shortestPath(MazePuzzle m) {
  final prev = <int, (int, Dir)>{};
  final q = <int>[0];
  final seen = {0};
  var head = 0;
  while (head < q.length) {
    final c = q[head++];
    final x = c % m.n, y = c ~/ m.n;
    for (final d in Dir.values) {
      if (!m.canMove(x, y, d)) continue;
      final nc = (y + d.dy) * m.n + x + d.dx;
      if (seen.add(nc)) {
        prev[nc] = (c, d);
        q.add(nc);
      }
    }
  }
  final path = <Dir>[];
  var c = m.n * m.n - 1;
  while (c != 0) {
    final (p, d) = prev[c]!;
    path.add(d);
    c = p;
  }
  return path.reversed.toList();
}
