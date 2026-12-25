import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minnu_puzzles/app_state.dart';
import 'package:minnu_puzzles/logic/models.dart';
import 'package:minnu_puzzles/ui/art.dart';
import 'package:minnu_puzzles/ui/parents_screen.dart';
import 'package:minnu_puzzles/ui/play_screen.dart';
import 'package:minnu_puzzles/ui/sfx.dart';
import 'package:minnu_puzzles/ui/voice.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter_tts');
  final installed = <String>{};
  final spoken = <String>[];

  setUp(() {
    installed
      ..clear()
      ..add('en-IN');
    spoken.clear();
    Voice.enabled = true;
    Sfx.enabled = false;
    MinnuView.animate = false;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'isLanguageAvailable') return installed.contains(call.arguments);
      if (call.method == 'speak') {
        final a = call.arguments;
        spoken.add(a is Map ? '${a['text']}' : '$a');
      }
      return 1;
    });
  });
  tearDown(() => binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

  Future<AppState> state() async {
    SharedPreferences.setMockInitialValues({});
    return AppState(await SharedPreferences.getInstance())..markAllDemosSeen();
  }

  Widget host(AppState s, Widget home) => AppScope(state: s, child: MaterialApp(home: home));

  // One test, in order: Voice remembers the language it last set.
  test('Tamil is never read by another voice, and works once installed', () async {
    expect(await Voice.say('hello', english: true, on: true), isTrue);
    expect(await Voice.say('வணக்கம்', english: false, on: true), isFalse);
    expect(await Voice.say('வணக்கம்', english: false, on: true), isFalse);
    expect(spoken, ['hello']);
    installed.add('ta-IN');
    expect(await Voice.say('வணக்கம்', english: false, on: true), isTrue);
    expect(spoken, ['hello', 'வணக்கம்']);
    expect(await Voice.say('hello', english: true, on: true), isTrue); // back to English for the next tests
  });

  testWidgets('Listen tells the child when there is no Tamil voice', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(await state(), const PlayScreen(world: World.pattern, level: 0, seed: 1)));
    await tester.pump();
    expect(find.byKey(const Key('no-voice')), findsNothing, reason: 'reading by itself stays quiet');
    await tester.tap(find.byKey(const Key('listen')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('no-voice')), findsOneWidget);
    expect(spoken, isEmpty);
  });

  for (final has in [false, true]) {
    testWidgets('parents area ${has ? 'has no note with' : 'explains'} a ${has ? 'Tamil' : 'missing Tamil'} voice', (tester) async {
      tester.view.physicalSize = const Size(1200, 3600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      if (has) installed.add('ta-IN');
      await tester.pumpWidget(host(await state(), ParentsScreen(random: Random(1))));
      final n = RegExp(r'(\d+) \+ (\d+)').firstMatch(tester.widget<Text>(find.byKey(const Key('gate-q'))).data!)!;
      await tester.enterText(find.byKey(const Key('gate-answer')), '${int.parse(n[1]!) + int.parse(n[2]!)}');
      await tester.tap(find.byKey(const Key('gate-open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('voice-missing')), has ? findsNothing : findsOneWidget);
    });
  }
}
