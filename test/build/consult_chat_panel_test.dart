import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/space_confirm_provider.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/consult_chat_panel.dart';

void main() {
  testWidgets('동의하면 카드가 바뀌고 동의 기록이 대화에 남는다', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: ConsultChatPanel(placeName: '성수 카페')),
        ),
      ),
    );

    expect(find.text('확인 대기 1'), findsOneWidget);
    expect(find.text('122만원'), findsOneWidget);
    expect(find.text('설치 +1일 · 타공 추가 · 준공 그대로'), findsOneWidget);

    await tester.tap(find.text('내용 확인하고 동의하기'));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('2건 변경'),
      find.byType(ListView).last,
      const Offset(0, -200),
    );
    expect(find.text('2건 변경'), findsOneWidget);

    await tester.drag(
      find.byIcon(Icons.keyboard_double_arrow_right),
      const Offset(400, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('이 수정에 동의했어요'), findsOneWidget);
    expect(container.read(spaceConfirmProvider), isEmpty);

    await tester.tap(find.text('닫기'));
    await tester.pumpAndSettle();
    expect(find.text('확인 대기 1'), findsNothing);
    expect(find.text('동의한 내용 보기'), findsOneWidget);
    expect(find.textContaining('\'조명 위치 수정\'에 동의했어요'), findsOneWidget);
  });
}
