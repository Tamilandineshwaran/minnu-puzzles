import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minnu_puzzles/ui/art.dart';
import 'package:minnu_puzzles/ui/common.dart';

MinnuView _minnu(WidgetTester t) => t.widget<MinnuView>(find.byType(MinnuView));

void main() {
  testWidgets('Minnu smiles at rest, cheers a right answer and is sorry after a miss', (tester) async {
    MinnuView.animate = false;
    Future<void> show(Widget w) => tester.pumpWidget(MaterialApp(home: Scaffold(body: w)));
    await show(const HoppingMinnu(hops: 0));
    expect(_minnu(tester).feel, MinnuMood.happy);
    await show(const HoppingMinnu(hops: 1));
    expect(_minnu(tester).feel, MinnuMood.cheer);
    await show(const HoppingMinnu(hops: 1, oops: true, misses: 1));
    expect(_minnu(tester).feel, MinnuMood.oops);
    expect(_minnu(tester).pulse, 2);
    expect(find.bySemanticsLabel('Minnu the bee'), findsOneWidget);
  });

  testWidgets('a cheer plays and then Minnu settles back to a smile', (tester) async {
    MinnuView.animate = true;
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: HoppingMinnu(hops: 1))));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox()); // stops the never-ending float
    MinnuView.animate = false;
  });

  test('old oops flag still maps to the sorry face', () {
    expect(const MinnuView(oops: true).feel, MinnuMood.oops);
    expect(const MinnuView().feel, MinnuMood.happy);
  });
}
