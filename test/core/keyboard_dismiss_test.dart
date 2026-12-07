import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/form_parts.dart';
import 'package:interiorapp_flutter_client/core/widget/keyboard_dismiss.dart';

void main() {
  testWidgets('포커스된 입력칸의 여백을 눌러도 키보드를 내리지 않고, 칸 밖을 누르면 내린다', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) {
          return KeyboardDismiss(child: child!);
        },
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: <Widget>[
                // 위아래 여백이 큰 앱 공통 회색 입력칸.
                FormTextInput(controller: controller, hint: '할 일'),
                const SizedBox(height: 200),
                const Text('바깥'),
              ],
            ),
          ),
        ),
      ),
    );
    final Finder field = find.byType(TextField);
    final EditableTextState editable = tester.state(find.byType(EditableText));
    bool focused() => editable.widget.focusNode.hasFocus;

    await tester.tap(field);
    await tester.pump();
    expect(focused(), isTrue);

    final Rect box = tester.getRect(field);
    final Rect line = tester.getRect(find.byType(EditableText));
    expect(box.height, greaterThan(line.height), reason: '여백이 있어야 의미가 있다');

    for (final Offset spot in <Offset>[
      Offset(box.center.dx, box.top + 4),
      Offset(box.center.dx, box.bottom - 4),
      Offset(box.left + 4, box.center.dy),
    ]) {
      await tester.tapAt(spot);
      await tester.pump();
      expect(focused(), isTrue, reason: '$spot');
    }

    tester.testTextInput.enterText('타일 고르기');
    await tester.pump();
    expect(controller.text, '타일 고르기');

    await tester.tap(find.text('바깥'));
    await tester.pump();
    expect(focused(), isFalse);
  });
}
