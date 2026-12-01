import 'package:flowtask/ui/kit.dart';
import 'package:flowtask/ui/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {bool reduce = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: Scaffold(body: Center(child: SizedBox(width: 300, child: child))),
      ),
    );

double _opacity(WidgetTester t) => t
    .widget<Opacity>(find.descendant(of: find.byType(Reveal), matching: find.byType(Opacity)).first)
    .opacity;

double _barWidth(WidgetTester t) => t.getSize(find.byType(Container).last).width;

void main() {
  testWidgets('Reveal fades content in over time', (t) async {
    await t.pumpWidget(_host(const Reveal(child: Text('hello'))));
    expect(_opacity(t), 0);
    await t.pump(const Duration(milliseconds: 150));
    final mid = _opacity(t);
    expect(mid, inExclusiveRange(0, 1));
    await t.pumpAndSettle();
    expect(_opacity(t), 1);
  });

  testWidgets('Reveal is instant when the system reduces motion', (t) async {
    await t.pumpWidget(_host(const Reveal(child: Text('hello')), reduce: true));
    await t.pump();
    expect(_opacity(t), 1);
  });

  testWidgets('progress bar fills gradually to its value', (t) async {
    await t.pumpWidget(_host(const ProgressTrack(0.8)));
    await t.pump(const Duration(milliseconds: 100));
    final early = _barWidth(t);
    await t.pumpAndSettle();
    final end = _barWidth(t);
    expect(end, closeTo(240, 0.5)); // 80% of 300
    expect(early, lessThan(end));
  });

  testWidgets('progress bar is at its value at once with reduced motion', (t) async {
    await t.pumpWidget(_host(const ProgressTrack(0.5), reduce: true));
    await t.pump();
    expect(_barWidth(t), closeTo(150, 0.5));
  });

  testWidgets('CountUp counts up to its value', (t) async {
    await t.pumpWidget(_host(const CountUp(48, TextStyle())));
    await t.pump(const Duration(milliseconds: 100));
    final early = int.parse(t.widget<Text>(find.byType(Text)).data!);
    await t.pumpAndSettle();
    expect(t.widget<Text>(find.byType(Text)).data, '48');
    expect(early, lessThan(48));
  });
}
