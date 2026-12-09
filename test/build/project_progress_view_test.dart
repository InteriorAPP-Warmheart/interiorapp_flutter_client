import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/space_detail_screen.dart';

void main() {
  testWidgets('진행중 공간의 단계를 모두 넘겨 봐도 화면이 넘치지 않는다', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SpaceDetailScreen(projectId: 'project-seongsu-cafe'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('공정 일정'), findsOneWidget);

    // 공정 줄을 누르면 그 공정 첫날로 옮겨 간다.
    await tester.tap(find.text('도장').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    for (final String stage in <String>['상담', '현장방문', '시공·견적', '준공']) {
      await tester.tap(find.text(stage).first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: stage);
    }

    // 시공·견적 안의 계약 단계를 차례로 본다.
    await tester.tap(find.text('시공·견적').first);
    await tester.pump(const Duration(milliseconds: 300));
    for (final String phase in <String>['제안 확인', '계약 요청', '계약 완료']) {
      await tester.tap(find.text(phase).first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: phase);
    }

    // 준공 안의 작은 단계도 차례로 본다.
    await tester.tap(find.text('준공').first);
    await tester.pump(const Duration(milliseconds: 300));
    for (final String step in <String>['점검', '준공 확인', '정산']) {
      await tester.tap(find.text(step).first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: step);
    }
  });

  testWidgets('공사진행에서 다음 결제일을 보여 준다', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SpaceDetailScreen(projectId: 'project-seongsu-cafe'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // 접힌 상태에서는 다음 결제 한 줄만 보인다.
    expect(find.textContaining(' 중도금'), findsOneWidget);
    expect(find.text('D-2'), findsOneWidget);
    expect(find.text('선납금 50%'), findsNothing);

    // 누르면 전체 결제 일정이 펼쳐진다.
    await tester.tap(find.textContaining(' 중도금'));
    await tester.pumpAndSettle();
    expect(find.text('선납금 50%'), findsOneWidget);
    expect(find.text('잔금 10%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('문의 창 바깥을 누르면 창이 닫힌다', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SpaceDetailScreen(projectId: 'project-seongsu-cafe'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final Finder fab = find.byType(FloatingActionButton);

    // 창 아래 띠를 누른다. 문의 버튼 왼쪽이라 막만 있는 자리다.
    await tester.tap(fab);
    await tester.pumpAndSettle();
    expect(find.text('닫기'), findsOneWidget);
    await tester.tapAt(const Offset(40, 800));
    await tester.pumpAndSettle();
    expect(find.text('닫기'), findsNothing);

    // 위 막대도 같은 막으로 덮여 있어 눌러도 닫힌다.
    await tester.tap(fab);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(195, 28));
    await tester.pumpAndSettle();
    expect(find.text('닫기'), findsNothing);

    // 창 안을 누르면 그대로 열려 있다.
    await tester.tap(fab);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(195, 300));
    await tester.pumpAndSettle();
    expect(find.text('닫기'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
