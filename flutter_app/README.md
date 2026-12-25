# Minnu Puzzles (மின்னு புதிர்கள்)

Logic puzzles in Tamil and English for children aged 5 to 9, guided by
Minnu, an original bee mascot. Working name; change it in the places marked
**CHANGE ME** below.

- `web/`: playable prototype (plain HTML + JS). Open `web/index.html` in any browser.
- `flutter_app/`: the standalone Android app (Flutter).
- `store/`: Play listing text, privacy policy draft, icon and feature graphic.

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
| Kolam (symmetry) | finish a 4 x 4 dot kolam across a side-to-side line (3 choices) | top-to-bottom too; one wrong-petal trap | 6 x 6, 4 choices | 6 x 6, two wrong-petal traps |

A round is 5 puzzles (3 for mazes and grids). Stars: no mistakes = 3, one or two = 2,
more = 1. The next level opens after one star. Every puzzle is generated from a seed,
so there are endless rounds, and the tests check each one has exactly one right answer.
In the kolam world the classic trap is the half copied without flipping; the tests check it is always offered.

What keeps children coming back (in a healthy way):
- Confetti and cheerful sounds on every right answer; a bigger burst and "3 in a row!" combos.
- A sticker book: one new sticker for each finished round (24 Tamil-flavoured stickers).
- Minnu's rank grows with stars, out of 120 (Little spark, Glow bug, Bright light, Shining star, Puzzle master).
- Today's puzzle mix: 5 puzzles from 5 worlds, new each day, same for everyone that day.
- Brain Sprint: as many puzzles as you can in 60 seconds. Every 4 right answers it gets one
  level harder (up to Master); right answers in a row score more; the best score is saved.
  Built for grown-ups and older children too.
- A row of 7 lamps for the days played this week. Missing a day takes nothing away.
- Each world has its own colour, and the worlds sit on a winding journey map; Minnu waits at the next stop.
- A sticker garden: children place their stickers in a little scene and drag them around.
- Rounds adapt: two hard puzzles in a row make the rest of the round a level easier; three perfect
  ones make it a level harder. Stars always count for the level the child picked.
- Minnu floats, flutters and blinks (still when the phone asks for less motion).
- Pongal look from 13 to 17 January; parents can switch on a Deepavali look (its date moves each year).
- A gentle break reminder after 15 minutes of play (parents can pick off, 10, 15 or 20 minutes).
  It only shows between rounds, never mid-puzzle. No notifications, no timers that punish.

Made for children who can't read yet:
- Minnu reads every question aloud (phone's own voice; Tamil needs the phone's Tamil voice data,
  which then works offline). A Listen button repeats it; parents can switch it off.
- The first time a child opens a world, one easy puzzle is guided: a bouncing hand shows each tap.
- Hints instead of dead ends: after 2 wrong taps one wrong choice fades away; after 3 (or 2 in
  step-by-step puzzles, or 3 maze wall bumps) the hand shows the next right tap.

For parents (behind a two-digit sum): this week's days played, rounds and puzzles solved,
a bar for each day, the skill each world trains (symmetry, planning, counting...) with the
strongest skill and one to practise next, Tamil numerals (௧ ௨ ௩) for number puzzles, the
festival look, read-aloud, the break timer, and the remove-ads purchase.

Kid safety: no accounts, no data collected by the app; progress is saved on the device
(and in the phone's own Google backup, when the family has that on).
The puzzles work offline.

## Ads (the main income) and the remove-ads purchase

Set up for Google Play's Families policy (see `lib/services/ads.dart`):
- Every request is child-directed (`AgeRestrictedTreatment.child`), rated G, never personalised.
  The advertising ID permissions are removed in `AndroidManifest.xml`.
- One banner, labelled "Ad", at the bottom of the home screen, the journey map and the sticker screen.
  Never on a puzzle, the result screen or the parents area.
- A full-screen ad only when the child leaves a result screen, at most once every 3 finished
  rounds, and never in the first 3 minutes. Never during a puzzle, never at app start.
- An optional bonus video: on the result screen the child can tap "Bonus sticker (short ad)",
  then says yes on a screen titled "This is an ad". Watching it to the end gives one extra sticker.
- Ads start only when the child first opens something from the home screen.
- A one-time purchase in the parents area removes every ad (`lib/services/ad_free.dart`,
  product id `remove_ads`). A refund brings ads back. "Restore purchase" is there too.

Debug builds show Google's test ads. A release build shows no ads at all until you pass
your real ids, so test ads never reach the store and a missing id never crashes the app:

```sh
flutter build appbundle \
  -PadmobAppId=ca-app-pub-XXXX~YYYY \
  --dart-define=ADMOB_BANNER_ID=ca-app-pub-XXXX/1111 \
  --dart-define=ADMOB_INTERSTITIAL_ID=ca-app-pub-XXXX/2222 \
  --dart-define=ADMOB_REWARDED_ID=ca-app-pub-XXXX/3333
```

(`-PadmobAppId` can also come from the `ADMOB_APP_ID` environment variable; without it the
manifest uses Google's test app ID so the app always starts.)

Release builds are shrunk with R8. `android/app/proguard-rules.pro` keeps the WorkManager and
startup classes the ads SDK loads by name; without them a release build closes at launch.
After every release build, install it and open it once before uploading.

To do in your own accounts (not done here): create the AdMob app and three ad units (banner,
interstitial, rewarded) with child-directed settings; in Play Console create the one-time product
`remove_ads` (suggested Rs 199 / $3.99); answer Data safety for the AdMob SDK (it collects
device and diagnostic data for ads); and join the Families programme with Families-certified ads.

## Build the Android app

Needs the free Flutter SDK (3.27 or newer; tested with 3.50.3) and Android Studio's SDK tools.

```sh
cd flutter_app
flutter pub get
flutter test            # 69 tests
flutter run             # phone with USB debugging on, or an emulator
flutter build appbundle # for Play
```

Before the first Play upload:
- App ID is `com.dineshwaran.minnupuzzles` (in `android/app/build.gradle.kts`). Play never lets it
  change after the first upload. To publish, follow `PUBLISHING.md`.
- App label is already `Minnu Puzzles` in `android/app/src/main/AndroidManifest.xml`.
- App icon: Minnu, drawn by `python3 tool/make_icon.py` (also makes `store/icon-512.png` and
  `store/feature-graphic.png`). Run it again after changing the drawing.
- `lib/l10n/strings.dart`: `Str.appName`, and `title:` in `lib/main.dart`, if you rename the app.
- `pubspec.yaml`: `name: minnu_puzzles` only if you want a different Dart package name.

The release manifest asks for INTERNET only for ads; every puzzle works offline. Sounds are small WAV files in `assets/sounds/`, made by
`python3 tool/make_sounds.py`, so there is nothing to license.

Flutter 3.50 marks `package:flutter/material.dart` as deprecated in favour of `material_ui`.
It still works; the code keeps material.dart so older Flutter versions can build it too.

## Code map

```
flutter_app/lib/
  main.dart            app start
  app_state.dart       language, sound, stars, stickers, garden, day log, settings (shared_preferences)
  services/            ads.dart (child-safe AdMob), ad_free.dart (remove-ads purchase),
                       updates.dart (Google Play forced updates for priority 4-5 releases)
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

- Voice: both versions read questions with the phone's own voice (flutter_tts). A recorded
  Tamil voice for the ~60 prompts would sound warmer; that is the next step for voice.
- The web prototype has no ads; ads are in the Android app only.
- Font: Baloo Thambi 2 (free, SIL Open Font License) is bundled in `assets/fonts/` for Tamil and
  Latin letters, as five fixed weights made from the Google Fonts file.
- Picture emoji come from a bundled cut-down Noto Color Emoji, the same on every phone. After
  adding an emoji, run `tool/make_emoji_font.py` again.
- Play listing: choose the Families programme, target age groups "5 and under", "6-8" and "9-12",
  Data safety must list what the AdMob SDK collects, content rating questionnaire.
- Playtest with 3 to 5 children aged 5 to 9 before launch; watch where they get stuck.
