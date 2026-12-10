import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/core/settings/app_appearance.dart';
import 'package:interiorapp_flutter_client/core/settings/app_settings.dart';
import 'package:interiorapp_flutter_client/core/theme/app_palette.dart';
import 'package:interiorapp_flutter_client/core/theme/app_theme.dart';
import 'package:interiorapp_flutter_client/mypage/ui/screen/app_settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 부모가 다시 그려도 스스로는 다시 그릴 이유가 없는 const 위젯.
class _Swatch extends StatelessWidget {
  const _Swatch();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: AppColors.surface, child: const Text('글자'));
  }
}

class _App extends ConsumerWidget {
  const _App({required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(appSettingsProvider);
    return MaterialApp(
      themeMode: settings.theme.themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeAnimationDuration: Duration.zero,
      builder:
          (context, child) =>
              AppAppearance(textSize: settings.textSize, child: child!),
      home: home,
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppColors.palette = AppPalette.light;
  });
  tearDown(() => AppColors.palette = AppPalette.light);

  testWidgets('어두운 화면을 고르면 const 위젯의 색도 바뀐다', (tester) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const _App(home: Scaffold(body: _Swatch())),
      ),
    );
    ColoredBox box() => tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(_Swatch),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(box().color, AppPalette.light.surface);

    container.read(appSettingsProvider.notifier).setTheme(AppThemeChoice.dark);
    await tester.pumpAndSettle();
    expect(box().color, AppPalette.dark.surface);
    expect(tester.takeException(), isNull);

    container.read(appSettingsProvider.notifier).setTheme(AppThemeChoice.light);
    await tester.pumpAndSettle();
    expect(box().color, AppPalette.light.surface);
  });

  testWidgets('글자 크기를 올리면 앱 글자 배율이 커지고 상한을 넘지 않는다', (tester) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const _App(home: Scaffold(body: _Swatch())),
      ),
    );
    double scale() =>
        MediaQuery.textScalerOf(tester.element(find.text('글자'))).scale(10) / 10;
    expect(scale(), closeTo(1.0, 0.001));

    container
        .read(appSettingsProvider.notifier)
        .setTextSize(AppTextSize.extraLarge);
    await tester.pumpAndSettle();
    expect(scale(), closeTo(1.3, 0.001));

    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(scale(), closeTo(AppAppearance.maxScale, 0.001));
  });

  testWidgets('설정 화면은 좁은 화면, 가장 큰 글자에서도 넘치지 않고 고른 값을 남긴다', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const _App(home: AppSettingsScreen()),
      ),
    );
    await tester.tap(find.text('아주 크게'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('어두운 화면'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(container.read(appSettingsProvider).theme, AppThemeChoice.dark);

    final AppSettings saved = await AppSettingsStore.load();
    expect(saved.theme, AppThemeChoice.dark);
    expect(saved.textSize, AppTextSize.extraLarge);
  });
}
