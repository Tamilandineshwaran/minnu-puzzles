/// Remembers which challenges a child has already been given, for each world
/// and level, so new rounds serve fresh ones. Kept on the device only, as short
/// fingerprints of each challenge (nothing about the child).
library;

import 'models.dart';

class ChallengeHistory {
  ChallengeHistory({this.cap = 1000, Map<String, List<String>>? buckets}) : _b = buckets ?? {};

  /// How many challenges are remembered per world and level. Pools smaller than
  /// this come back round, the longest-ago one first.
  final int cap;
  final Map<String, List<String>> _b; // oldest first

  static String bucket(World w, int level) => '${w.name}.$level';

  /// Every world and level, in a fixed order (for saving and loading).
  static Iterable<String> get allBuckets sync* {
    for (final w in World.values) {
      for (var l = 0; l < kLevels; l++) {
        yield bucket(w, l);
      }
    }
  }

  List<String> entries(String bucket) => List.unmodifiable(_b[bucket] ?? const <String>[]);

  /// -1 for a challenge never given; otherwise its place in the memory,
  /// 0 being the longest ago.
  int age(World w, int level, String id) => _b[bucket(w, level)]?.indexOf(id) ?? -1;

  bool seen(World w, int level, String id) => age(w, level, id) >= 0;

  /// Remembers [id] as just given. Returns the bucket that changed.
  String add(World w, int level, String id) {
    final k = bucket(w, level);
    final list = _b.putIfAbsent(k, () => <String>[]);
    list.remove(id);
    list.add(id);
    if (list.length > cap) list.removeRange(0, list.length - cap);
    return k;
  }

  void load(String bucket, List<String> ids) {
    final list = ids.length > cap ? ids.sublist(ids.length - cap) : List.of(ids);
    _b[bucket] = list;
  }

  void clear() => _b.clear();
}

/// A short fingerprint (FNV-1a, 8 hex digits) of a challenge key.
String fingerprint(String key) {
  var h = 2166136261;
  for (final c in key.codeUnits) {
    h ^= c;
    h = (h * 16777619) & 0xFFFFFFFF;
  }
  return h.toRadixString(16).padLeft(8, '0');
}
