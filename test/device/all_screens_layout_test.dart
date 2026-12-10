import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/app/router.dart';
import 'package:interiorapp_flutter_client/core/settings/app_appearance.dart';
import 'package:interiorapp_flutter_client/core/settings/app_settings.dart';
import 'package:interiorapp_flutter_client/core/theme/app_palette.dart';
import 'package:interiorapp_flutter_client/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 앱의 모든 화면을 실제 경로로 열어, 좁은 폰부터 폴드·태블릿까지,
/// 가장 큰 글자와 키보드가 올라온 상태에서 넘치거나 오류가 나지 않는지 본다.
///
/// 화면 크기만 흉내 낸다. 실제 기기의 회전, 접기, 키보드 동작은 따로 확인해야 한다.
class _Device {
  const _Device(this.name, this.size);

  final String name;
  final Size size;
}

const List<_Device> _devices = <_Device>[
  _Device('small-phone', Size(360, 740)),
  _Device('fold-cover', Size(344, 882)),
  _Device('fold-inner', Size(750, 832)),
  _Device('fold-inner-land', Size(832, 750)),
  _Device('tablet-land', Size(1280, 800)),
];

const List<String> _paths = <String>[
  '/',
  '/signin',
  '/signup',
  '/build',
  '/build/prep',
  '/build/prep/record',
  '/build/prep/trade',
  '/build/prep/trade/create',
  '/build/prep/consult',
  '/build/prep/create',
  '/build/schedule',
  '/build/project-seongsu-cafe',
  '/my/profile',
  '/my/settings',
  '/my/history',
  '/notifications',
  '/home/intro',
  '/board',
  '/showroom/showroom-warmheart',
  '/showroom-member?name=%EA%B9%80%EC%84%9C%EC%97%B0',
  '/my-showroom',
  '/showroom-write',
  '/showroom-write/first-write',
  '/search',
  '/search/result?q=%EC%B9%B4%ED%8E%98',
];

/// 키보드가 화면 아래 이만큼을 가린다고 본다.
const double _keyboardShare = 0.42;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));
  tearDown(() => AppColors.palette = AppPalette.light);

  for (final _Device device in _devices) {
    for (final bool keyboard in <bool>[false, true]) {
      for (final String path in _paths) {
        final String name =
            '${device.name}${keyboard ? ' +keyboard' : ''} x1.6 $path';
        testWidgets(name, (WidgetTester tester) async {
          tester.view.physicalSize = device.size;
          tester.view.devicePixelRatio = 1;
          if (keyboard) {
            tester.view.viewInsets = FakeViewPadding(
              bottom: device.size.height * _keyboardShare,
            );
          }
          // 기기 글자 1.3 × 앱 '아주 크게' 1.3. 앱 상한 1.6에 걸리는 가장 큰 글자다.
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final List<String> issues = <String>[];
          final previous = FlutterError.onError;
          FlutterError.onError = (FlutterErrorDetails details) {
            final List<String> lines = details.toString().split('\n');
            final String head = lines.firstWhere(
              (String l) => l.contains('overflowed'),
              orElse: () => details.exceptionAsString().split('\n').first,
            );
            final String where = lines.firstWhere(
              (String l) => l.contains('/lib/') && !l.contains('/test/'),
              orElse: () => '',
            );
            // 테스트 환경은 인터넷 사진을 받지 못한다. 실제 앱에서는 생기지 않는 오류다.
            if (details.exceptionAsString().contains('HTTP request failed')) {
              return;
            }
            issues.add(
              '${head.trim()} @ ${where.trim().replaceAll(RegExp(r'file:///.*?/lib/'), 'lib/')}',
            );
          };

          try {
            AppRouter.router.go(path);
            await tester.pumpWidget(
              ProviderScope(
                child: MaterialApp.router(
                  routerConfig: AppRouter.router,
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: ThemeMode.dark,
                  builder:
                      (BuildContext context, Widget? child) => AppAppearance(
                        textSize: AppTextSize.extraLarge,
                        child: child!,
                      ),
                ),
              ),
            );
            for (int i = 0; i < 6; i++) {
              await tester.pump(const Duration(milliseconds: 250));
            }

            final Object? error = tester.takeException();
            if (error != null) {
              issues.add('exception: ${error.toString().split('\n').first}');
            }
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 3));
            tester.takeException();
          } finally {
            FlutterError.onError = previous;
          }
          final List<String> unique = issues.toSet().toList();
          for (final String issue in unique) {
            // ignore: avoid_print
            print('@@ $name | $issue');
          }
          expect(unique, isEmpty);
        });
      }
    }
  }
}
