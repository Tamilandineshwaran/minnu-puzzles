import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';
import 'logic/save_format.dart';
import 'services/ad_free.dart';
import 'services/ads.dart';
import 'services/updates.dart';
import 'ui/home_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await migrateSave(prefs);
  final state = AppState(prefs);
  // Ads on Android only. A release build with no AdMob ids shows none.
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final banner = bannerId(kReleaseMode);
  AdMobAds? ads;
  if (android && banner != null) {
    ads = AdMobAds(bannerUnit: banner, interstitialUnit: interstitialId(kReleaseMode), rewardedUnit: rewardedId(kReleaseMode));
    final adFree = PlayAdFree(prefs);
    state.attachMoney(ads, adFree);
    unawaited(adFree.init());
  }
  runApp(MinnuApp(state: state, observers: [if (ads != null) StartAdsOnFirstVisit(ads)]));
  // Google Play's forced update for important releases (see services/updates.dart).
  ForcedUpdates.instance.start();
}

class MinnuApp extends StatelessWidget {
  const MinnuApp({super.key, required this.state, this.observers = const []});
  final AppState state;
  final List<NavigatorObserver> observers;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Minnu Puzzles',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        navigatorObservers: observers,
        home: const HomeScreen(),
      ),
    );
  }
}
