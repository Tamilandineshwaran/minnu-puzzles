import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart' show MaxAdContentRating, AgeRestrictedTreatment;
import 'package:minnu_puzzles/services/ad_free.dart';
import 'package:minnu_puzzles/services/ads.dart';

void main() {
  test('debug uses test ids; a release with no real id shows no ads', () {
    expect(adIdFor(release: false, fromBuild: '', testId: testBannerId), testBannerId);
    expect(adIdFor(release: true, fromBuild: '', testId: testBannerId), isNull);
    expect(adIdFor(release: true, fromBuild: '  ', testId: testBannerId), isNull);
    expect(adIdFor(release: true, fromBuild: testBannerId, testId: testBannerId), isNull);
    expect(adIdFor(release: true, fromBuild: 'ca-app-pub-1/2', testId: testBannerId), 'ca-app-pub-1/2');
  });

  test('full-screen ads: never in the first minutes, at most every 3 rounds', () {
    const early = Duration(minutes: 1), later = Duration(minutes: 10);
    expect(breakAdDue(roundsFinished: 3, lastAdAtRound: 0, sinceLaunch: early), isFalse);
    expect(breakAdDue(roundsFinished: 2, lastAdAtRound: 0, sinceLaunch: later), isFalse);
    expect(breakAdDue(roundsFinished: 3, lastAdAtRound: 0, sinceLaunch: later), isTrue);
    expect(breakAdDue(roundsFinished: 5, lastAdAtRound: 3, sinceLaunch: later), isFalse);
    expect(breakAdDue(roundsFinished: 6, lastAdAtRound: 3, sinceLaunch: later), isTrue);
  });

  test('every ad request is child-directed, rated G and not personalised', () {
    final c = childSafeRequestConfiguration();
    expect(c.maxAdContentRating, MaxAdContentRating.g);
    expect(c.ageRestrictedTreatment, AgeRestrictedTreatment.child);
    expect(childSafeAdRequest.nonPersonalizedAds, isTrue);
  });

  testWidgets('the banner frame says Ad', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AdFrame(child: SizedBox(width: 320, height: 50)))));
    expect(find.text('Ad · விளம்பரம்'), findsOneWidget);
  });

  test('no ads and nothing on sale by default', () {
    final a = NoAds();
    expect(a.banner(AdPlace.home), isNull);
    expect(a.bonusReady, isFalse);
    expect(AdFreeNotOnSale().state, StoreState.unavailable);
  });
}
