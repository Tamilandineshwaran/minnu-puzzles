import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Ads pay for Minnu Puzzles, so they are set up the way Google Play's
/// Families policy asks for a children's app:
/// - every request is child-directed, never personalised, and rated G;
/// - the advertising ID is removed from the app (see AndroidManifest.xml);
/// - banners sit only on menu screens (home, journey map, stickers), one per
///   screen, never on a puzzle;
/// - a full-screen ad comes only between rounds, after the result screen,
///   at most once every [kRoundsBetweenBreakAds] finished rounds, and never in
///   the first minutes of play;
/// - a bonus video plays only when the child taps for it and says yes on a
///   second screen marked "Ad";
/// - a parent can remove every ad with one purchase (see ad_free.dart).
enum AdPlace { home, journey, stickers }

/// Google's sample ids. They show "Test Ad" and earn nothing.
/// https://developers.google.com/admob/android/test-ads
const String testAppId = 'ca-app-pub-3940256099942544~3347511713';
const String testBannerId = 'ca-app-pub-3940256099942544/6300978111';
const String testInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
const String testRewardedId = 'ca-app-pub-3940256099942544/5224354917';

/// Real ids from AdMob, passed in when the release is built:
/// flutter build appbundle --dart-define=ADMOB_BANNER_ID=ca-app-pub-.../...
///   --dart-define=ADMOB_INTERSTITIAL_ID=... --dart-define=ADMOB_REWARDED_ID=...
const String _bannerFromBuild = String.fromEnvironment('ADMOB_BANNER_ID');
const String _interstitialFromBuild = String.fromEnvironment('ADMOB_INTERSTITIAL_ID');
const String _rewardedFromBuild = String.fromEnvironment('ADMOB_REWARDED_ID');

/// Debug builds always use Google's test id. A release build with no real id
/// (blank, or still the test id) shows no ad at all, so test ads never reach
/// the store and a missing id never crashes the app.
String? adIdFor({required bool release, required String fromBuild, required String testId}) {
  if (!release) return testId;
  if (fromBuild.trim().isEmpty || fromBuild == testId) return null;
  return fromBuild;
}

String? bannerId(bool release) => adIdFor(release: release, fromBuild: _bannerFromBuild, testId: testBannerId);
String? interstitialId(bool release) => adIdFor(release: release, fromBuild: _interstitialFromBuild, testId: testInterstitialId);
String? rewardedId(bool release) => adIdFor(release: release, fromBuild: _rewardedFromBuild, testId: testRewardedId);

/// Full-screen ads come at most once every this many finished rounds.
const kRoundsBetweenBreakAds = 3;

/// No full-screen ad in the first minutes after the app opens.
const kNoBreakAdsFirst = Duration(minutes: 3);

/// True when a full-screen ad may show now, after a finished round.
bool breakAdDue({required int roundsFinished, required int lastAdAtRound, required Duration sinceLaunch}) =>
    sinceLaunch >= kNoBreakAdsFirst && roundsFinished - lastAdAtRound >= kRoundsBetweenBreakAds;

RequestConfiguration childSafeRequestConfiguration() => RequestConfiguration(
      ageRestrictedTreatment: AgeRestrictedTreatment.child,
      maxAdContentRating: MaxAdContentRating.g,
    );

/// Never personalised.
const AdRequest childSafeAdRequest = AdRequest(nonPersonalizedAds: true);

/// Everything the app shows or plays as an ad. [NoAds] in tests, before ids are
/// set, and once a parent has bought ad-free.
abstract class Ads extends ChangeNotifier {
  /// The banner for a menu screen, or null when no ad should show.
  Widget? banner(AdPlace place);

  /// Call after each finished round (not Brain Sprint's bonus, not the demo).
  void roundFinished();

  /// Shows a full-screen ad if one is due and loaded. Completes when it closes.
  Future<void> maybeShowBreakAd();

  /// True when a bonus video is loaded and the child may choose to watch it.
  bool get bonusReady;

  /// Plays the bonus video. True when it played to the end.
  Future<bool> playBonus();

  /// Turns every ad off (ad-free bought) or back on (refund).
  set off(bool v);
}

class NoAds extends Ads {
  @override
  Widget? banner(AdPlace place) => null;
  @override
  void roundFinished() {}
  @override
  Future<void> maybeShowBreakAd() async {}
  @override
  bool get bonusReady => false;
  @override
  Future<bool> playBonus() async => false;
  @override
  set off(bool v) {}
}

/// Google AdMob with the child settings above.
class AdMobAds extends Ads {
  AdMobAds({required this.bannerUnit, this.interstitialUnit, this.rewardedUnit, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now,
        _launched = (clock ?? DateTime.now)();

  final String bannerUnit;
  final String? interstitialUnit, rewardedUnit;
  final DateTime Function() _clock;
  final DateTime _launched;
  final Completer<void> _ready = Completer<void>();
  bool _starting = false, _off = false;
  int _rounds = 0, _lastAdAt = 0;
  InterstitialAd? _break;
  RewardedAd? _bonus;
  bool _loadingBreak = false, _loadingBonus = false;

  /// Applies the child settings, then starts the SDK. Called the first time
  /// the child opens something from the home screen, so no ad shows at launch.
  Future<void> start() async {
    if (_starting || _off) return;
    _starting = true;
    try {
      await MobileAds.instance.updateRequestConfiguration(childSafeRequestConfiguration());
      await MobileAds.instance.initialize();
      _ready.complete();
      _loadBreak();
      _loadBonus();
    } catch (e) {
      debugPrint('Ads could not start: $e');
    }
  }

  @override
  set off(bool v) {
    if (_off == v) return;
    _off = v;
    if (v) {
      _break?.dispose();
      _bonus?.dispose();
      _break = null;
      _bonus = null;
    } else {
      start();
    }
    notifyListeners();
  }

  @override
  Widget? banner(AdPlace place) => _off ? null : _Banner(key: ValueKey('ad-${place.name}'), unit: bannerUnit, ready: _ready.future);

  @override
  void roundFinished() => _rounds++;

  void _loadBreak() {
    final unit = interstitialUnit;
    if (unit == null || _off || _break != null || _loadingBreak) return;
    _loadingBreak = true;
    InterstitialAd.load(
      adUnitId: unit,
      request: childSafeAdRequest,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingBreak = false;
          _break = ad;
        },
        onAdFailedToLoad: (e) {
          _loadingBreak = false;
          debugPrint('Break ad did not load: $e');
        },
      ),
    );
  }

  @override
  Future<void> maybeShowBreakAd() async {
    final ad = _break;
    if (_off || ad == null) return;
    if (!breakAdDue(roundsFinished: _rounds, lastAdAtRound: _lastAdAt, sinceLaunch: _clock().difference(_launched))) return;
    _break = null;
    _lastAdAt = _rounds;
    final done = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!done.isCompleted) done.complete();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        if (!done.isCompleted) done.complete();
      },
    );
    await ad.show();
    await done.future;
    _loadBreak();
  }

  void _loadBonus() {
    final unit = rewardedUnit;
    if (unit == null || _off || _bonus != null || _loadingBonus) return;
    _loadingBonus = true;
    RewardedAd.load(
      adUnitId: unit,
      request: childSafeAdRequest,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingBonus = false;
          _bonus = ad;
          notifyListeners();
        },
        onAdFailedToLoad: (e) {
          _loadingBonus = false;
          debugPrint('Bonus video did not load: $e');
        },
      ),
    );
  }

  @override
  bool get bonusReady => !_off && _bonus != null;

  @override
  Future<bool> playBonus() async {
    final ad = _bonus;
    if (ad == null) return false;
    _bonus = null;
    notifyListeners();
    final done = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!done.isCompleted) done.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        if (!done.isCompleted) done.complete(false);
      },
    );
    await ad.show(onUserEarnedReward: (_, __) => earned = true);
    final result = await done.future;
    _loadBonus();
    return result;
  }
}

/// Starts ads the first time a screen opens on top of the home screen.
class StartAdsOnFirstVisit extends NavigatorObserver {
  StartAdsOnFirstVisit(this.ads);
  final AdMobAds ads;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) ads.start();
  }
}

class _Banner extends StatefulWidget {
  const _Banner({super.key, required this.unit, required this.ready});
  final String unit;
  final Future<void> ready;
  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    widget.ready.then((_) {
      if (!mounted) return;
      final ad = BannerAd(
        adUnitId: widget.unit,
        size: AdSize.banner,
        request: childSafeAdRequest,
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, e) {
            ad.dispose();
            if (mounted) setState(() => _ad = null);
          },
        ),
      );
      _ad = ad;
      ad.load();
    });
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    final showing = ad != null && _loaded;
    // The space is kept before the ad arrives, so nothing jumps under a finger.
    return AdFrame(
      labelled: showing,
      child: SizedBox(
        width: AdSize.banner.width.toDouble(),
        height: AdSize.banner.height.toDouble(),
        child: showing ? AdWidget(ad: ad) : null,
      ),
    );
  }
}

/// Keeps a banner apart from the game: a line above it, a gap a child's
/// buttons can't reach into, and an "Ad" label.
class AdFrame extends StatelessWidget {
  const AdFrame({super.key, required this.child, this.labelled = true});
  final Widget child;
  final bool labelled;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      key: const Key('ad-frame'),
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border(top: BorderSide(color: theme.dividerColor, width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Opacity(opacity: labelled ? 1 : 0, child: Text('Ad · விளம்பரம்', style: theme.textTheme.labelSmall)),
            const SizedBox(height: 4),
            Center(child: child),
          ]),
        ),
      ),
    );
  }
}
