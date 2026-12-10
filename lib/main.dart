import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/app/router.dart';
import 'package:interiorapp_flutter_client/core/editor/quill_simulator_guard.dart';
import 'package:interiorapp_flutter_client/core/settings/app_appearance.dart';
import 'package:interiorapp_flutter_client/core/settings/app_settings.dart';
import 'package:interiorapp_flutter_client/core/theme/app_theme.dart';
import 'package:interiorapp_flutter_client/core/widget/keyboard_dismiss.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installQuillSimulatorGuard();
  // 폰은 세로로 시작한다. 큰 화면(폴드 안쪽, 태블릿)은 AppAppearance가 회전을 풀어 준다.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // 저장해 둔 화면 모드와 글자 크기를 먼저 읽어, 첫 화면부터 그대로 보여 준다.
  final AppSettings settings = await AppSettingsStore.load();
  runApp(
    ProviderScope(
      overrides: [initialAppSettingsProvider.overrideWithValue(settings)],
      child: const MainApp(),
    ),
  );
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(appSettingsProvider);

    return MaterialApp.router(
      localizationsDelegates: const [
        FlutterQuillLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ko', '')],
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.router,
      themeMode: settings.theme.themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // 색은 한 번에 바꾼다. 서서히 바꾸면 테마 색과 화면이 직접 고른 색이 어긋나 보인다.
      themeAnimationDuration: Duration.zero,
      builder: (context, child) {
        return AppAppearance(
          textSize: settings.textSize,
          child: KeyboardDismiss(child: child ?? const SizedBox.shrink()),
        );
      },
    );
  }
}
