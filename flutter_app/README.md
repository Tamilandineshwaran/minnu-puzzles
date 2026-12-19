# Minnu Puzzles (மின்னு புதிர்கள்)

Offline logic puzzles in Tamil and English for children aged 5 to 9, guided by
Minnu, an original firefly mascot. Working name; change it in the places marked
**CHANGE ME** below.

- `web/`: playable prototype (plain HTML + JS). Open `web/index.html` in any browser.
- `flutter_app/`: the standalone Android app (Flutter).

## What is in the game

| World | Easy (5-6) | Medium (6-7) | Hard (8-9) | Master (10+, grown-ups) |
|---|---|---|---|---|
| Patterns | AB, AAB; pick the next shape (3 choices) | ABC, ABB, AABB (4 choices) | ABCD, ABBC, ABAC; only colour or only shape changes; gap can be in the middle | 5-long units, shapes and colours shared between pieces, 5 choices |
| Numbers | count up by 1, up to 10 | +2, count down, teens; gap anywhere | +3, +4, +5, +10, -2, -5 | +6 to +15, -3 to -7, doubling |
| Odd one out | 3 + 1 from very different groups | 4 + 1 | 4 + 1 from close groups (fruit vs vegetable, land vs water animals) | 5 + 1 from close groups |
| Small to big | 3 sizes | 4 sizes | 5 sizes, sometimes big to small | 6 sizes, closer together |
| Mazes | 4 x 4 | 5 x 5 | 7 x 7 | 9 x 9 |
| Shape grid (mini sudoku) | 3 x 3 | 4 x 4 | 4 x 4 with 2 x 2 boxes | 4 x 4 boxes, 11 blanks |
| Turn it | find the same 3-dot picture | same picture turned | 5 dots, a mirror image as a trap | 6 dots, 5 choices |
| Count | how many (up to 6) | how many of one kind among look-alikes | how many more of one than another | same, up to 16 pieces with look-alikes |
| Balance | which of 2 is heavier | heaviest of 3 from 2 scales | heaviest or lightest of 4 | heaviest or lightest of 5 |

A round is 5 puzzles (3 for mazes and grids). Stars: no mistakes = 3, one or two = 2,
more = 1. The next level opens after one star. Every puzzle is generated from a seed,
so there are endless rounds, and the tests check each one has exactly one right answer.

What keeps children coming back (in a healthy way):
- Confetti and cheerful sounds on every right answer; a bigger burst and "3 in a row!" combos.
- A sticker book: one new sticker for each finished round (24 Tamil-flavoured stickers).
- Minnu's rank grows with stars, out of 108 (Little spark, Glow bug, Bright light, Shining star, Puzzle master).
- Today's puzzle mix: 5 puzzles from 5 worlds, new each day, same for everyone that day.
- Brain Sprint: as many puzzles as you can in 60 seconds. Every 4 right answers it gets one
  level harder (up to Master); right answers in a row score more; the best score is saved.
  Built for grown-ups and older children too.
- A row of 7 lamps for the days played this week. Missing a day takes nothing away.
- Each world has its own colour.
- A gentle break reminder after 15 minutes of play (parents can pick off, 10, 15 or 20 minutes).
  It only shows between rounds, never mid-puzzle. No notifications, no timers that punish.

Made for children who can't read yet:
- Minnu reads every question aloud (phone's own voice; Tamil needs the phone's Tamil voice data,
  which then works offline). A Listen button repeats it; parents can switch it off.
- The first time a child opens a world, one easy puzzle is guided: a bouncing hand shows each tap.
- Hints instead of dead ends: after 2 wrong taps one wrong choice fades away; after 3 (or 2 in
  step-by-step puzzles, or 3 maze wall bumps) the hand shows the next right tap.

Kid safety: no ads, no internet, no accounts, no data collected. Stars and language
are saved on the device only. The parents area sits behind a two-digit sum.

## Build the Android app

Needs the free Flutter SDK (3.27 or newer; tested with 3.50.3) and Android Studio's SDK tools.

```sh
cd flutter_app
flutter pub get
flutter test            # 30 tests
flutter run             # phone with USB debugging on, or an emulator
flutter build appbundle # for Play
```

CHANGE ME before the first Play upload:
- `android/app/build.gradle.kts`: `applicationId = "com.yourname.minnu_puzzles"` (and `namespace`).
  Pick your own reverse domain. Play never lets you change it after the first upload.
- App label is already `Minnu Puzzles` in `android/app/src/main/AndroidManifest.xml`.
- App icon: still Flutter's default. Replace the files in `android/app/src/main/res/mipmap-*`.
- `lib/l10n/strings.dart`: `Str.appName`, and `title:` in `lib/main.dart`, if you rename the app.
- `pubspec.yaml`: `name: minnu_puzzles` only if you want a different Dart package name.

Offline: the release manifest has no INTERNET permission (only the debug and profile
builds have it, for hot reload). Sounds are small WAV files in `assets/sounds/`, made by
`python3 tool/make_sounds.py`, so there is nothing to license.

Flutter 3.50 marks `package:flutter/material.dart` as deprecated in favour of `material_ui`.
It still works; the code keeps material.dart so older Flutter versions can build it too.

## Code map

```
flutter_app/lib/
  main.dart            app start
  app_state.dart       language, sound, stars, stickers, days, break timer (shared_preferences)
  l10n/strings.dart    every text as a (Tamil, English) pair
  logic/               pure Dart: models, data, puzzle generators, rewards (stickers, ranks, daily mix)
  ui/                  screens, confetti, sounds, drawn art (Minnu, shapes, lamp are painted in code)
flutter_app/test/
  logic_test.dart      generator rules (one right answer for every puzzle type and level,
                       solvable mazes, unique grids, balance scales that decide)
  widget_test.dart     language, locked levels, winning rounds at all 4 levels, stars, stickers,
                       combos, today's mix, Brain Sprint, break reminder, parents gate, old saves
web/
  logic.js, app.js     same rules as the Flutter app, for the prototype
  test/logic.test.js   node --test web/test/logic.test.js
```

## Known gaps and next steps

- Voice: the web prototype reads the question aloud if the device has a Tamil or English
  voice. The Flutter app has no voice yet. Next step: record the ~40 prompts as audio
  files (best for Tamil), or add the free flutter_tts package.
- Font: uses the phone's Tamil font. To match the prototype, download Baloo Thambi 2
  (free, OFL) from Google Fonts into `assets/fonts/` and list it in `pubspec.yaml`.
- Picture items use emoji, which look slightly different on each phone.
- Play listing: choose the Families programme, target age groups "5 and under", "6-8" and "9-12", Data safety =
  no data collected, content rating questionnaire.
