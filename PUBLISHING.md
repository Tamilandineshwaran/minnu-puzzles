# Putting Minnu Puzzles on Google Play (closed testing)

The code and the store kit are ready. Steps marked **(you)** need your Google account,
your signature on Google's terms, or declarations about you and the app, so only you can do them.

App ID inside the bundle: `com.dineshwaran.minnupuzzles` (same pattern as Tamil Alphabets
with Kutti). It can never change after the first upload.

## 1. Build the signed bundle on your Mac mini

You already have Flutter, Android Studio and `gh` from the Kutti app. Minnu has its own upload
key: `~/keys/minnu-upload.jks`, alias `upload`. Keep it and its password safe (a password
manager is good); Play App Signing ties every Minnu upload to this key.

```
gh repo clone Tamilandineshwaran/minnu-puzzles ~/development/minnu-puzzles   # first time only
cd ~/development/minnu-puzzles
bash tool/build_release_mac.sh --build-number 1 --keystore ~/keys/minnu-upload.jks
```

- It asks for the keystore password in Terminal, pulls the newest code, runs the 45 tests,
  builds, and puts `minnu-puzzles-build-1.aab` on your Desktop.
- **Launch check:** start an emulator first (Android Studio > Device Manager). The script then
  installs the bundle the way Play does and stops with a warning if the app closes. Don't upload
  a bundle that fails it. Its screenshot is a good first store screenshot.
- Each later upload needs a higher `--build-number` (2, 3, ...).
- AdMob ids: without them this build shows no ads, which is fine for a first closed test.
  Once you have them, `export` the four ids shown at the top of the script before running it.

## 1b. Or build it on GitHub (no Mac needed)

The "Release bundle" workflow builds the same signed bundle on GitHub, runs the tests, and
opens it on an Android emulator the way Play installs it (the check fails the run if the
app closes at launch). Private repos use your free GitHub Actions minutes; one run takes
roughly 15 to 25 minutes of them.

Once, add four repository secrets (GitHub > minnu-puzzles > Settings > Secrets and variables >
Actions > New repository secret):

| Name | Value |
| --- | --- |
| `UPLOAD_KEYSTORE_BASE64` | output of `base64 -i ~/keys/minnu-upload.jks` (macOS) |
| `UPLOAD_STORE_PASSWORD` | the keystore password |
| `UPLOAD_KEY_PASSWORD` | the key password |
| `UPLOAD_KEY_ALIAS` | `upload` |

Then: Actions > Release bundle > Run workflow (leave the version code empty for the first run,
which uses 1). When both jobs are green, download the artifact `minnu-puzzles-release-aab` and
upload the `app-release.aab` inside it to the Alpha track. An artifact called
`minnu-puzzles-UNSIGNED-aab` means the secrets are missing or misspelt.

AdMob ids, when you have them, go in as repository variables (the Variables tab next to
Secrets): `ADMOB_APP_ID`, `ADMOB_BANNER_ID`, `ADMOB_INTERSTITIAL_ID`, `ADMOB_REWARDED_ID`.

## 2. Create the app in Play Console (you)

Play Console > Create app:
- App name: `Minnu Puzzles` (or `Minnu Puzzles: Tamil Logic`)
- Default language: English (United Kingdom or India); add the Tamil listing after
- App or game: **Game**. Category later: Puzzle, or choose App + Education if you prefer
- Free
- Tick the declarations (Developer Program Policies, US export laws) yourself.

## 3. App content (Policy > App content) (you, answers drafted)

- **Privacy policy:** fill in `store/privacy_policy.md`, host it on a public page
  (dbsventures.in or a Google Site) and paste the link.
  The app links to it from the parents area (`kPrivacyPolicyUrl` in
  `flutter_app/lib/services/links.dart`); change that address if the page moves, and make
  sure the page is public before release.
- **App access:** all functionality available; reviewers' hint: "the parents' area asks a simple sum".
- **Ads:** Yes, the app contains ads.
- **Advertising ID:** No (the app removes the AD_ID permission).
- **Content rating:** IARC questionnaire: no violence, no user interaction or chat, no gambling.
- **Target audience:** 5 and under, 6-8, 9-12. Families policy applies (the app follows it).
- **Data safety:** the app itself collects nothing; declare what the Google Mobile Ads SDK
  collects, from Google's AdMob Data safety guidance.
- **Government app / financial features / health / news:** No.

## 4. Store listing (Grow > Store presence > Main store listing)

Text: `store/listing.md` (short and full description, English and Tamil).
Graphics: `store/icon-512.png`, `store/feature-graphic.png`, and at least 2 phone screenshots
(take them on the emulator or your phone).

## 5. Closed test

1. Testing > Closed testing > Create track (or use "Closed testing - Alpha").
2. Testers: an email list or Google Group. A new personal account needs **12 testers opted in
   for 14 days in a row** before you can apply for production. You can reuse the Kutti testers list.
3. Create release > upload `minnu-puzzles-build-1.aab` > Play App Signing is on by default.
4. Release name `1.0.0 (1)`, notes from `store/listing.md`. Review > **Start rollout** (you).
5. Share the opt-in link with testers.

## 6. Remove-ads product (after the first upload)

Play only lets you add products once a bundle with Google Play Billing is uploaded.
Monetize with Play > Products > One-time products > Create: product ID `remove_ads` (exactly),
name "Remove ads", price Rs 199 in India. A payments profile must exist (you have one if Kutti
sells `no_ads`). Add testers under Settings > License testing to buy it without being charged.

## 7. AdMob (you)

See the AdMob steps in README.md ("Ads"). Real ads are limited until the app is public on Play
and linked in AdMob.

## 8. Forced updates for important releases

The app asks Google Play at start-up (and whenever it comes back to the front) whether a newer
version exists. If that release has an update priority of 4 or 5, Play's full-screen
"Update now" screen appears and the child can't play until it installs. Priorities 0 to 3
never interrupt play. It only works for copies installed from Google Play and only online,
so an offline child keeps playing until the next time they're online.

Every release starts at priority 0. To force one, upload it as usual, then run
`tool/set_update_priority.py` (setup steps are at the top of that file; it needs a Google
Cloud service account with release rights on this app). Play Console's screens can't set it.
