/// The version of the save on the phone, and how older saves are brought up to
/// date. Raise [kSaveVersion] and add a step to [migrateSave] whenever a saved
/// key changes its meaning or shape.
library;

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

const kSaveVersion = 1;
const kSaveVersionKey = 'saveVersion';

/// Brings an older save up to [kSaveVersion]. A save with no version is from
/// before versions were kept (0). A save from a newer app is left alone.
Future<void> migrateSave(SharedPreferences prefs) async {
  final from = prefs.getInt(kSaveVersionKey) ?? 0;
  if (from >= kSaveVersion) return;
  if (from < 1) await _padStars(prefs);
  // Last, so a step that was cut short runs again at the next start.
  await prefs.setInt(kSaveVersionKey, kSaveVersion);
}

/// 0 -> 1: the first saves had 3 levels per world.
Future<void> _padStars(SharedPreferences prefs) async {
  for (final w in World.values) {
    final saved = prefs.getStringList('stars.${w.name}');
    if (saved == null || saved.length >= kLevels) continue;
    await prefs.setStringList('stars.${w.name}', [...saved, for (var i = saved.length; i < kLevels; i++) '0']);
  }
}
