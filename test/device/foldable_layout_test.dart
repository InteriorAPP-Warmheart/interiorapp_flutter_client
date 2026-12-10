import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/app/shell/tab_provider.dart';
import 'package:interiorapp_flutter_client/app/shell/app_tab_bar.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/construction_progress.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/build_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/prep_hub_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/site_photo_library_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/space_detail_screen.dart';
import 'package:interiorapp_flutter_client/core/settings/app_appearance.dart';
import 'package:interiorapp_flutter_client/core/settings/app_settings.dart';
import 'package:interiorapp_flutter_client/core/theme/app_palette.dart';
import 'package:interiorapp_flutter_client/core/theme/app_theme.dart';
import 'package:interiorapp_flutter_client/core/widget/adaptive_frame.dart';
import 'package:interiorapp_flutter_client/mypage/ui/screen/app_settings_screen.dart';

/// 폴더블과 큰 화면 대응을 확인한다. 기기마다 앱이 받는 화면 크기(dp, 대략값)와
/// 접힘 정보를 그대로 주고, 주요 화면이 넘치거나 오류를 내지 않는지 본다.
/// 실제 기기 확인을 대신하지는 않는다. 크기와 배치만 본다.
class Device {
  const Device(
    this.name,
    this.size, [
    this.features = const <DisplayFeature>[],
  ]);
  final String name;
  final Size size;
  final List<DisplayFeature> features;
}

final List<Device> devices = <Device>[
  const Device('fold-cover', Size(344, 882)),
  const Device('fold-inner', Size(750, 832)),
  const Device('fold-inner-land', Size(832, 750)),
  const Device('fold-book', Size(750, 832), <DisplayFeature>[
    DisplayFeature(
      bounds: Rect.fromLTWH(375, 0, 0, 832),
      type: DisplayFeatureType.fold,
      state: DisplayFeatureState.postureHalfOpened,
    ),
  ]),
  const Device('flip-inner', Size(412, 1004)),
  const Device('flip-table', Size(412, 1004), <DisplayFeature>[
    DisplayFeature(
      bounds: Rect.fromLTWH(0, 502, 412, 0),
      type: DisplayFeatureType.fold,
      state: DisplayFeatureState.postureHalfOpened,
    ),
  ]),
  const Device('flip-cover', Size(360, 376)),
  const Device('duo-span', Size(1114, 720), <DisplayFeature>[
    DisplayFeature(
      bounds: Rect.fromLTWH(540, 0, 34, 720),
      type: DisplayFeatureType.hinge,
      state: DisplayFeatureState.postureFlat,
    ),
  ]),
  const Device('tablet-land', Size(1280, 800)),
];

List<PublicSitePhoto> photos() => <PublicSitePhoto>[
  for (int day = 10; day >= 1; day--)
    for (int i = 0; i < 6; i++)
      PublicSitePhoto(
        imageUrl: 'photo-$day-$i',
        area: '홀',
        trade: '목공',
        takenOn: '11월 $day일',
        status: SitePhotoStatus.done,
      ),
];

final Map<String, Widget Function()> screens = <String, Widget Function()>{
  'tab0-home': () => const AppTabBar(),
  'tab1-showroom': () => const AppTabBar(),
  'tab2-myspace': () => const AppTabBar(),
  'tab3-mypage': () => const AppTabBar(),
  'build': () => const BuildScreen(),
  'prep-hub': () => const PrepHubScreen(),
  'space-detail':
      () => const SpaceDetailScreen(projectId: 'project-seongsu-cafe'),
  'photos': () => SitePhotoLibraryScreen(photos: photos()),
  'settings': () => const AppSettingsScreen(),
};

void main() {
  tearDown(() => AppColors.palette = AppPalette.light);

  for (final Device device in devices) {
    for (final double scale in <double>[1.0, 1.3]) {
      for (final MapEntry<String, Widget Function()> screen
          in screens.entries) {
        testWidgets('${device.name} x$scale ${screen.key}', (tester) async {
          tester.view.physicalSize = device.size;
          tester.view.devicePixelRatio = 1;
          tester.view.displayFeatures = device.features;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final List<String> issues = <String>[];
          final old = FlutterError.onError;
          FlutterError.onError = (FlutterErrorDetails d) {
            final List<String> lines = d.toString().split('\n');
            final String head = lines.firstWhere(
              (l) =>
                  l.contains('overflowed') ||
                  l.contains('Exception') ||
                  l.contains('Error'),
              orElse: () => d.exceptionAsString(),
            );
            final String where = lines.firstWhere(
              (l) => l.contains('lib/') && !l.contains('test/'),
              orElse: () => '',
            );
            issues.add(
              '${head.trim()} @ ${where.trim().replaceAll(RegExp(r'file:///.*?/lib/'), 'lib/')}',
            );
          };
          addTearDown(() => FlutterError.onError = old);

          final ProviderContainer container = ProviderContainer();
          addTearDown(container.dispose);
          final GoRouter router = GoRouter(
            routes: <RouteBase>[
              GoRoute(
                path: '/',
                builder:
                    (context, state) => AdaptiveFrame(child: screen.value()),
              ),
            ],
          );
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp.router(
                routerConfig: router,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: ThemeMode.light,
                builder:
                    (context, child) => AppAppearance(
                      textSize: AppTextSize.standard,
                      child: child!,
                    ),
              ),
            ),
          );
          final RegExpMatch? tab = RegExp(r'^tab(\d)').firstMatch(screen.key);
          if (tab != null) {
            await tester.pump();
            container
                .read(tabProvider.notifier)
                .changeTab(int.parse(tab.group(1)!));
          }
          for (int i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 200));
          }
          final Object? e = tester.takeException();
          if (e != null)
            issues.add('exception: ${e.toString().split('\n').first}');
          for (final String issue in issues.toSet()) {
            // ignore: avoid_print
            print('@@ ${device.name} x$scale ${screen.key} | $issue');
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 2));
          expect(issues, isEmpty);
        });
      }
    }
  }

  // 폴드를 펼쳤다 접고, 다시 펼친다. 쓰던 상태가 남고 오류가 없어야 한다.
  for (final MapEntry<String, Widget Function()> screen in screens.entries) {
    testWidgets('fold-unfold ${screen.key}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(344, 882);
      addTearDown(tester.view.reset);
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      final GoRouter router = GoRouter(
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (context, state) => AdaptiveFrame(child: screen.value()),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light,
            builder:
                (context, child) => AppAppearance(
                  textSize: AppTextSize.standard,
                  child: child!,
                ),
          ),
        ),
      );
      final RegExpMatch? tab = RegExp(r'^tab(\d)').firstMatch(screen.key);
      if (tab != null) {
        await tester.pump();
        container
            .read(tabProvider.notifier)
            .changeTab(int.parse(tab.group(1)!));
      }
      await tester.pump(const Duration(milliseconds: 400));
      for (final Size size in const <Size>[
        Size(750, 832),
        Size(344, 882),
        Size(832, 750),
        Size(344, 882),
      ]) {
        tester.view.physicalSize = size;
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '$size');
      }
      if (tab != null) {
        expect(container.read(tabProvider), int.parse(tab.group(1)!));
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  }

  testWidgets('탭을 눌러 바꾼 뒤 펼쳐도 그 탭이 남는다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(344, 882);
    addTearDown(tester.view.reset);
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => const AdaptiveFrame(child: AppTabBar()),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router, theme: AppTheme.light),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('마이페이지'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(container.read(tabProvider), 3);
    await tester.tap(find.text('내공간'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(container.read(tabProvider), 2);
    tester.view.physicalSize = const Size(832, 750);
    await tester.pump(const Duration(milliseconds: 600));
    expect(container.read(tabProvider), 2);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
