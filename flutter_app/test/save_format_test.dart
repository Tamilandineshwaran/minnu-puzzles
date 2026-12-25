import 'package:flutter_test/flutter_test.dart';
import 'package:minnu_puzzles/app_state.dart';
import 'package:minnu_puzzles/logic/models.dart';
import 'package:minnu_puzzles/logic/save_format.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('a save from before versions is migrated and keeps everything', () async {
    SharedPreferences.setMockInitialValues({
      'stars.pattern': ['3', '2', '1'],
      'stickers': ['0', '4'],
      'days': ['2026-12-18'],
      'garden': ['4:0.250:0.500'],
      'english': true,
      'sprintBest': 9,
    });
    final prefs = await SharedPreferences.getInstance();
    await migrateSave(prefs);
    expect(prefs.getInt(kSaveVersionKey), kSaveVersion);
    expect(prefs.getStringList('stars.pattern'), ['3', '2', '1', '0']);
    final s = AppState(prefs);
    expect(s.stars(World.pattern, 0), 3);
    expect(s.stickers, [0, 4]);
    expect(s.days, ['2026-12-18']);
    expect(s.garden, {4: (0.25, 0.5)});
    expect(s.english, isTrue);
    expect(s.sprintBest, 9);
  });

  test('a new phone is stamped, and a save from a newer app is left alone', () async {
    SharedPreferences.setMockInitialValues({});
    var prefs = await SharedPreferences.getInstance();
    await migrateSave(prefs);
    expect(prefs.getKeys(), {kSaveVersionKey});

    SharedPreferences.setMockInitialValues({kSaveVersionKey: kSaveVersion + 1, 'stars.pattern': ['3']});
    prefs = await SharedPreferences.getInstance();
    await migrateSave(prefs);
    expect(prefs.getInt(kSaveVersionKey), kSaveVersion + 1);
    expect(prefs.getStringList('stars.pattern'), ['3']);
  });

  test('damaged stickers and garden entries are dropped, not fatal', () async {
    SharedPreferences.setMockInitialValues({
      'stickers': ['1', 'x', '2'],
      'garden': ['1:0.1:0.2', 'x:0.1:0.2', '2:y:0.2', '2:NaN:0.2', '3'],
    });
    final s = AppState(await SharedPreferences.getInstance());
    expect(s.stickers, [1, 2]);
    expect(s.garden, {1: (0.1, 0.2)});
  });
}
