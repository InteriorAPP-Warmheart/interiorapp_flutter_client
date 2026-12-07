import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/mypage/data/model/mypage_user_model.dart';
import 'package:interiorapp_flutter_client/mypage/presentation/provider/mypage_provider.dart';
import 'package:interiorapp_flutter_client/mypage/presentation/vm/mypage_vm.dart';
import 'package:interiorapp_flutter_client/showroom/ui/screen/my_showroom_screen.dart';

void main() {
  testWidgets(
    'my showroom story tile lays out without flex constraints errors',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [myPageUserVmProvider.overrideWith(_TestMyPageUserVm.new)],
          child: const MaterialApp(home: MyShowroomScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('동탄 웜하트사무실'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

class _TestMyPageUserVm extends MyPageUserVm {
  @override
  MyPageUserModel? build() => const MyPageUserModel(
    id: 'user-001',
    name: '홍길동',
    email: 'test@example.com',
    phone: '010-0000-0000',
    isBusinessUser: false,
  );
}
