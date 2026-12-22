import 'dart:math';

import 'generators.dart';
import 'history.dart';
import 'models.dart';

/// Rewards that keep children coming back in a healthy way: stickers to
/// collect, a rank that grows with stars, a daily puzzle mix and a week of
/// lamps. Nothing is ever taken away for missing a day.

class Sticker {
  const Sticker(this.id, this.emoji, this.en, this.ta);
  final int id;
  final String emoji, en, ta;
}

/// One new sticker per finished round, in this order, until all are collected.
const kStickers = <Sticker>[
  Sticker(0, '🪔', 'lamp', 'விளக்கு'), Sticker(1, '🥭', 'mango', 'மாம்பழம்'),
  Sticker(2, '🦚', 'peacock', 'மயில்'), Sticker(3, '🪷', 'lotus', 'தாமரை'),
  Sticker(4, '🪁', 'kite', 'பட்டம்'), Sticker(5, '🌴', 'palm tree', 'பனை மரம்'),
  Sticker(6, '🥥', 'coconut', 'தேங்காய்'), Sticker(7, '🌺', 'hibiscus', 'செம்பருத்தி'),
  Sticker(8, '🦜', 'parrot', 'கிளி'), Sticker(9, '🐢', 'turtle', 'ஆமை'),
  Sticker(10, '🌾', 'paddy', 'நெல்'), Sticker(11, '🐿️', 'squirrel', 'அணில்'),
  Sticker(12, '🛺', 'auto', 'ஆட்டோ'), Sticker(13, '🚂', 'train', 'தொடர்வண்டி'),
  Sticker(14, '🌊', 'wave', 'அலை'), Sticker(15, '🐬', 'dolphin', 'டால்பின்'),
  Sticker(16, '🦋', 'butterfly', 'வண்ணத்துப்பூச்சி'), Sticker(17, '🌙', 'moon', 'நிலா'),
  Sticker(18, '🌈', 'rainbow', 'வானவில்'), Sticker(19, '🎈', 'balloon', 'பலூன்'),
  Sticker(20, '🪘', 'drum', 'மேளம்'), Sticker(21, '🐓', 'rooster', 'சேவல்'),
  Sticker(22, '🐄', 'cow', 'பசு'), Sticker(23, '⭐', 'star', 'நட்சத்திரம்'),
];

Sticker? nextSticker(List<int> owned) {
  for (final s in kStickers) {
    if (!owned.contains(s.id)) return s;
  }
  return null;
}

class Rank {
  const Rank(this.min, this.en, this.ta);
  final int min;
  final String en, ta;
}

/// Minnu glows brighter as total stars grow (9 worlds x 4 levels x 3 stars = 108).
final kMaxStars = World.values.length * kLevels * 3;
const kRanks = <Rank>[
  Rank(0, 'Little spark', 'சிறு தீப்பொறி'),
  Rank(20, 'Glow bug', 'ஒளிப்பூச்சி'),
  Rank(45, 'Bright light', 'பிரகாச ஒளி'),
  Rank(70, 'Shining star', 'மின்னும் நட்சத்திரம்'),
  Rank(100, 'Puzzle master', 'புதிர் மாஸ்டர்'),
];

class RankInfo {
  const RankInfo(this.index, this.total);
  final int index, total;
  Rank get rank => kRanks[index];
  Rank? get next => index + 1 < kRanks.length ? kRanks[index + 1] : null;
  int get toNext => next == null ? 0 : next!.min - total;
  double get progress {
    final n = next;
    if (n == null) return 1;
    return (total - rank.min) / (n.min - rank.min);
  }
}

RankInfo rankFor(int total) {
  var i = 0;
  while (i + 1 < kRanks.length && total >= kRanks[i + 1].min) {
    i++;
  }
  return RankInfo(i, total);
}

const _tamilDigits = '௦௧௨௩௪௫௬௭௮௯';

/// Writes a number's digits in Tamil numerals (௧௦ for 10, place value as taught today).
String tamilDigits(Object v) => '$v'.replaceAllMapped(RegExp('[0-9]'), (m) => _tamilDigits[int.parse(m[0]!)]);

enum Festival { pongal, deepavali }

/// Parents pick auto, off, pongal or deepavali. Auto shows Pongal from 13 to 17
/// January (Pongal is on 14 or 15 January); Deepavali moves with the moon, so
/// parents switch it on themselves.
Festival? festivalFor(String setting, DateTime d) => switch (setting) {
      'pongal' => Festival.pongal,
      'deepavali' => Festival.deepavali,
      'off' => null,
      _ => d.month == 1 && d.day >= 13 && d.day <= 17 ? Festival.pongal : null,
    };

/// The skill each world trains, for the parents' view.
const kSkills = <World, (String, String)>{
  World.pattern: ('வரிசை கண்டறிதல்', 'Spotting patterns'),
  World.number: ('எண் அறிவு', 'Number sense'),
  World.odd: ('வகைப்படுத்துதல்', 'Sorting into groups'),
  World.size: ('ஒப்பிட்டு வரிசைப்படுத்துதல்', 'Putting in order'),
  World.maze: ('முன்கூட்டியே திட்டமிடுதல்', 'Planning ahead'),
  World.grid: ('தர்க்க அறிவு', 'Logical deduction'),
  World.turn: ('இட அறிவு', 'Seeing shapes turn'),
  World.count: ('எண்ணுதல்', 'Counting'),
  World.balance: ('ஒப்பிடுதல்', 'Comparing'),
  World.kolam: ('சமச்சீர்', 'Symmetry'),
};

class DayLog {
  DayLog(this.key, {this.rounds = 0, this.solved = 0, this.mistakes = 0});
  final String key;
  int rounds, solved, mistakes;
  String encode() => '$key:$rounds:$solved:$mistakes';
  static DayLog? decode(String s) {
    final p = s.split(':');
    if (p.length != 4) return null;
    return DayLog(p[0], rounds: int.tryParse(p[1]) ?? 0, solved: int.tryParse(p[2]) ?? 0, mistakes: int.tryParse(p[3]) ?? 0);
  }
}

class WeekSummary {
  const WeekSummary(this.days);
  final List<DayLog> days; // the last 7 days, oldest first
  int get daysPlayed => days.where((d) => d.rounds > 0 || d.solved > 0).length;
  int get rounds => days.fold(0, (a, d) => a + d.rounds);
  int get solved => days.fold(0, (a, d) => a + d.solved);
}

WeekSummary weekSummary(Map<String, DayLog> log, DateTime today) => WeekSummary([
      for (var i = 6; i >= 0; i--)
        log[dayKey(DateTime(today.year, today.month, today.day - i))] ?? DayLog(dayKey(DateTime(today.year, today.month, today.day - i))),
    ]);

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

int daySeed(String key) {
  var h = 2166136261;
  for (final c in key.codeUnits) {
    h ^= c;
    h = (h * 16777619) & 0xFFFFFFFF;
  }
  return h & 0x7FFFFFFF;
}

int dailyLevel(int totalStars) => totalStars < 10 ? 0 : (totalStars < 30 ? 1 : 2);

/// Today's mix: five puzzles from five different worlds, the same all day for
/// the same memory. With a [history], challenges already given are skipped.
List<Puzzle> makeDaily(String key, int level, {ChallengeHistory? history}) {
  final g = Gen(daySeed(key));
  final worlds = (List.of(World.values)..shuffle(Random(daySeed('$key-worlds')))).take(5);
  return [
    for (final w in worlds)
      pickFresh(() => w == World.maze ? g.maze(level, size: const [4, 5, 6][level]) : g.make(w, level), w, level,
          history: history),
  ];
}

/// Lamps for the last 7 days, oldest first. Missing a day loses nothing.
List<bool> weekLamps(List<String> playedDays, DateTime today) => [
      for (var i = 6; i >= 0; i--) playedDays.contains(dayKey(DateTime(today.year, today.month, today.day - i))),
    ];
