import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/home/ui/screen/wapll_intro_screen.dart';

void main() {
  const List<String> tabs = <String>['소개', '비용', '직영', '앱', '커뮤니티', '시작'];

  Future<void> pumpIntro(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: WapllIntroScreen()));
    await tester.pump();
  }

  Finder tab(String label) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(label));

  ScrollPosition position(WidgetTester tester) {
    return tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
  }

  Future<void> settle(WidgetTester tester) async {
    // 마스코트가 계속 떠다녀 pumpAndSettle은 끝나지 않는다.
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('맨 위에서 먼 탭을 눌러도 그 구간으로 내려간다', (WidgetTester tester) async {
    await pumpIntro(tester);
    expect(position(tester).pixels, 0);

    await tester.tap(tab('커뮤니티'));
    await settle(tester);

    expect(position(tester).pixels, greaterThan(0));
    final TextStyle? style = tester.widget<Text>(tab('커뮤니티')).style;
    expect(style?.fontWeight, FontWeight.w700);
  });

  testWidgets('탭마다 이동하면 위치가 순서대로 늘고, 다시 첫 탭으로 돌아온다', (
    WidgetTester tester,
  ) async {
    await pumpIntro(tester);
    double last = -1;
    for (final String label in tabs) {
      await tester.tap(tab(label));
      await settle(tester);
      final double now = position(tester).pixels;
      expect(now, greaterThanOrEqualTo(last), reason: label);
      last = now;
    }
    expect(last, closeTo(position(tester).maxScrollExtent, 1));

    await tester.tap(tab('소개'));
    await settle(tester);
    expect(position(tester).pixels, 0);
  });
}
