import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/strings.dart';
import 'logic/generators.dart';
import 'logic/history.dart';
import 'logic/models.dart';
import 'logic/rewards.dart';
import 'services/ad_free.dart';
import 'services/ads.dart';

/// What a finished round gave the child.
class RoundReward {
  const RoundReward({required this.stars, required this.sticker, required this.breakDue});
  final int stars;
  final Sticker? sticker;
  final bool breakDue;
}

/// Language, sound, stars, stickers, days played and the break reminder.
/// Saved on the device only (shared_preferences).
class AppState extends ChangeNotifier {
  AppState(this._prefs, {DateTime Function()? clock}) : now = clock ?? DateTime.now {
    english = _prefs.getBool('english') ?? false;
    sound = _prefs.getBool('sound') ?? true;
    for (final w in World.values) {
      final saved = _prefs.getStringList('stars.${w.name}');
      final list = saved == null ? <int>[] : saved.map((s) => int.tryParse(s) ?? 0).toList();
      while (list.length < kLevels) {
        list.add(0); // older saves had 3 levels
      }
      _stars[w] = list;
    }
    // A damaged entry is dropped, so a bad save never stops the app from opening.
    stickers = (_prefs.getStringList('stickers') ?? const <String>[]).map(int.tryParse).whereType<int>().toList();
    days = List.of(_prefs.getStringList('days') ?? const []);
    dailyDone = _prefs.getString('dailyDone') ?? '';
    breakMins = _prefs.getInt('breakMins') ?? 15;
    sprintBest = _prefs.getInt('sprintBest') ?? 0;
    readAloud = _prefs.getBool('readAloud') ?? true;
    _seen = (_prefs.getStringList('seenDemo') ?? const []).toSet();
    tamilNum = _prefs.getBool('tamilNum') ?? false;
    fest = _prefs.getString('fest') ?? 'auto';
    for (final e in _prefs.getStringList('log') ?? const <String>[]) {
      final d = DayLog.decode(e);
      if (d != null) log[d.key] = d;
    }
    for (final e in _prefs.getStringList('garden') ?? const <String>[]) {
      final p = e.split(':');
      if (p.length != 3) continue;
      final id = int.tryParse(p[0]), x = double.tryParse(p[1]), y = double.tryParse(p[2]);
      if (id != null && x != null && y != null && x.isFinite && y.isFinite) garden[id] = (x, y);
    }
    for (final b in ChallengeHistory.allBuckets) {
      final ids = _prefs.getStringList('seen.$b');
      if (ids != null) history.load(b, ids);
    }
    lastBreak = now();
  }

  /// Challenges already given, per world and level, so rounds serve fresh ones.
  final ChallengeHistory history = ChallengeHistory();

  /// Remembers that [p] was put in front of the child at [level].
  /// Saves without rebuilding the screens.
  void markShown(Puzzle p, int level) {
    final b = history.add(worldOf(p), level, challengeId(p));
    _prefs.setStringList('seen.$b', history.entries(b));
  }

  final SharedPreferences _prefs;
  final DateTime Function() now; // replaceable in tests
  late bool english;
  late bool sound;
  final Map<World, List<int>> _stars = {};
  late List<int> stickers;

  /// Ads and the remove-ads purchase. No ads until main() attaches real ones.
  Ads ads = NoAds();
  AdFree adFree = AdFreeNotOnSale();

  void attachMoney(Ads a, AdFree f) {
    ads = a;
    adFree = f;
    a.off = f.owned;
    f.addListener(() {
      a.off = f.owned;
      notifyListeners();
    });
    a.addListener(notifyListeners);
  }

  /// One extra sticker for a bonus video the child chose to watch.
  Sticker? addBonusSticker() {
    final st = nextSticker(stickers);
    if (st == null) return null;
    stickers.add(st.id);
    _prefs.setStringList('stickers', stickers.map((e) => '$e').toList());
    notifyListeners();
    return st;
  }
  late bool tamilNum;
  late String fest; // auto, off, pongal, deepavali
  final Map<String, DayLog> log = {};

  Festival? get festival => festivalFor(fest, now());
  WeekSummary get week => weekSummary(log, now());

  /// Writes a number in Tamil numerals when a parent turned that on and the game is in Tamil.
  String nf(Object v) => tamilNum && !english ? tamilDigits(v) : '$v';

  void setTamilNum(bool v) {
    tamilNum = v;
    _prefs.setBool('tamilNum', v);
    notifyListeners();
  }

  void setFest(String v) {
    fest = v;
    _prefs.setString('fest', v);
    notifyListeners();
  }

  void logSolved() => _log(solved: 1);

  void _log({int rounds = 0, int solved = 0, int mistakes = 0}) {
    final d = log.putIfAbsent(today, () => DayLog(today));
    d.rounds += rounds;
    d.solved += solved;
    d.mistakes += mistakes;
    final keys = log.keys.toList()..sort();
    for (final k in keys.take(max(0, keys.length - 60))) {
      log.remove(k); // two months is plenty
    }
    _prefs.setStringList('log', [for (final d in log.values) d.encode()]);
  }
  /// Sticker id -> where it sits in the garden, as fractions of its width and height.
  final Map<int, (double, double)> garden = {};

  void placeSticker(int id, double x, double y, {bool notify = true}) {
    garden[id] = (x.clamp(0.0, 0.95), y.clamp(0.0, 0.92));
    _saveGarden();
    if (notify) notifyListeners();
  }

  void removeSticker(int id) {
    garden.remove(id);
    _saveGarden();
    notifyListeners();
  }

  void _saveGarden() => _prefs.setStringList('garden', [
        for (final e in garden.entries) '${e.key}:${e.value.$1.toStringAsFixed(3)}:${e.value.$2.toStringAsFixed(3)}',
      ]);
  late List<String> days;
  late String dailyDone;
  late int breakMins; // 0 = off
  late int sprintBest;
  late bool readAloud;
  late Set<String> _seen; // worlds whose guided first puzzle was shown

  bool seenDemo(World w) => _seen.contains(w.name);
  void markDemoSeen(World w) {
    if (_seen.add(w.name)) _prefs.setStringList('seenDemo', _seen.toList());
  }

  void markAllDemosSeen() {
    for (final w in World.values) {
      markDemoSeen(w);
    }
  }

  void resetDemos() {
    _seen.clear();
    _prefs.remove('seenDemo');
    notifyListeners();
  }

  void toggleReadAloud() {
    readAloud = !readAloud;
    _prefs.setBool('readAloud', readAloud);
    notifyListeners();
  }
  late DateTime lastBreak;

  String t(Bi s) => english ? s.$2 : s.$1;

  int stars(World w, int level) => _stars[w]![level];
  bool unlocked(World w, int level) => level == 0 || stars(w, level - 1) > 0;
  int get totalStars => _stars.values.fold(0, (a, l) => a + l.fold(0, (b, s) => b + s));
  String get today => dayKey(now());
  bool get dailyDoneToday => dailyDone == today;

  void setEnglish(bool v) {
    english = v;
    _prefs.setBool('english', v);
    notifyListeners();
  }

  void toggleSound() {
    sound = !sound;
    _prefs.setBool('sound', sound);
    notifyListeners();
  }

  void setBreakMins(int m) {
    breakMins = m;
    _prefs.setInt('breakMins', m);
    notifyListeners();
  }

  void tookBreak() {
    lastBreak = now();
    notifyListeners();
  }

  /// Records a finished Brain Sprint. Returns true for a new best score.
  (bool, RoundReward) finishSprint(int score) {
    final isBest = score > sprintBest;
    if (isBest) {
      sprintBest = score;
      _prefs.setInt('sprintBest', score);
    }
    return (isBest, _common(starsFor(0), 0));
  }

  RoundReward _common(int s, int mistakes) {
    ads.roundFinished();
    _log(rounds: 1, mistakes: mistakes);
    if (!days.contains(today)) {
      days.add(today);
      _prefs.setStringList('days', days);
    }
    final sticker = nextSticker(stickers);
    if (sticker != null) {
      stickers.add(sticker.id);
      _prefs.setStringList('stickers', stickers.map((e) => '$e').toList());
    }
    final due = breakMins > 0 && now().difference(lastBreak).inMinutes >= breakMins;
    notifyListeners();
    return RoundReward(stars: s, sticker: sticker, breakDue: due);
  }

  /// Records a finished round. world == null means today's mix.
  RoundReward finishRound(World? world, int level, int mistakes) {
    final s = starsFor(mistakes);
    if (world == null) {
      dailyDone = today;
      _prefs.setString('dailyDone', dailyDone);
    } else {
      final list = _stars[world]!;
      if (s > list[level]) {
        list[level] = s;
        _prefs.setStringList('stars.${world.name}', list.map((e) => '$e').toList());
      }
    }
    return _common(s, mistakes);
  }

  void recordStars(World w, int level, int s) {
    final list = _stars[w]!;
    if (s > list[level]) {
      list[level] = s;
      _prefs.setStringList('stars.${w.name}', list.map((e) => '$e').toList());
    }
    notifyListeners();
  }

  void resetProgress() {
    for (final w in World.values) {
      _stars[w] = List.filled(kLevels, 0);
      _prefs.remove('stars.${w.name}');
    }
    stickers = [];
    days = [];
    dailyDone = '';
    sprintBest = 0;
    garden.clear();
    log.clear();
    for (final k in ['stickers', 'days', 'dailyDone', 'sprintBest', 'garden', 'log']) {
      _prefs.remove(k);
    }
    history.clear();
    for (final b in ChallengeHistory.allBuckets) {
      _prefs.remove('seen.$b');
    }
    notifyListeners();
  }
}

/// Makes AppState reachable from any widget: AppScope.of(context).
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
