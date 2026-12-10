import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/space_detail_screen.dart';
import 'package:interiorapp_flutter_client/core/settings/app_appearance.dart';
import 'package:interiorapp_flutter_client/core/settings/app_settings.dart';
import 'package:interiorapp_flutter_client/core/theme/app_palette.dart';
import 'package:interiorapp_flutter_client/core/theme/app_theme.dart';

void main() {
  tearDown(() => AppColors.palette = AppPalette.light);

  testWidgets('어두운 화면, 가장 큰 글자에서도 진행중 공간의 단계가 넘치지 않는다', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          themeMode: ThemeMode.dark,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          builder:
              (context, child) => AppAppearance(
                textSize: AppTextSize.extraLarge,
                child: child!,
              ),
          home: const SpaceDetailScreen(projectId: 'project-seongsu-cafe'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(AppColors.isDark, isTrue);

    for (final String stage in <String>['상담', '현장방문', '시공·견적', '준공']) {
      await tester.tap(find.text(stage).first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: stage);
    }

    await tester.tap(find.text('시공·견적').first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    for (final String phase in <String>['제안 확인', '계약 요청', '계약 완료']) {
      await tester.tap(find.text(phase).first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: phase);
    }
  });
}
