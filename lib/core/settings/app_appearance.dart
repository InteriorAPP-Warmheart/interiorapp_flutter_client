import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:interiorapp_flutter_client/core/settings/app_settings.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/theme/app_palette.dart';

/// 화면 모드에 맞는 색과 설정에서 고른 글자 크기를 앱 전체에 입힌다.
///
/// `MaterialApp.builder` 안, 모든 화면 위에 둔다.
class AppAppearance extends StatelessWidget {
  const AppAppearance({super.key, required this.textSize, required this.child});

  final AppTextSize textSize;
  final Widget child;

  /// 기기 글자 크기는 여기까지만 받는다. 그 위에 앱 설정 배율을 곱한다.
  static const double maxSystemScale = 1.3;

  /// 기기 설정과 앱 설정을 곱한 배율의 상한. 이보다 크면 버튼과 표가 깨진다.
  static const double maxScale = 1.6;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final AppPalette palette =
        brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
    if (!identical(AppColors.palette, palette)) {
      AppColors.palette = palette;
      // 색을 고정값처럼 읽는 화면이 많다. 열려 있는 화면을 모두 다시 그려야
      // 입력하던 내용과 스크롤 위치를 잃지 않고 색만 바뀐다.
      _rebuildBelow(context as Element);
    }

    final MediaQueryData media = MediaQuery.of(context);
    _OrientationPolicy.apply(media.size);
    final double system = media.textScaler.scale(16) / 16;
    final double scale = (system.clamp(0.85, maxSystemScale) * textSize.factor)
        .clamp(0.85, maxScale);

    // 앱바가 없는 화면도 상태바 글자가 바탕과 반대색이 되게 기본값을 둔다.
    // 사진 위 화면처럼 따로 정한 곳은 그 값이 이긴다.
    final bool dark = brightness == Brightness.dark;
    final SystemUiOverlayStyle chrome = (dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: palette.background,
          systemNavigationBarIconBrightness:
              dark ? Brightness.light : Brightness.dark,
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: chrome,
      child: MediaQuery(
        data: media.copyWith(textScaler: TextScaler.linear(scale)),
        child: child,
      ),
    );
  }

  static void _rebuildBelow(Element root) {
    void visit(Element element) {
      element.markNeedsBuild();
      element.visitChildren(visit);
    }

    root.visitChildren(visit);
  }
}

/// 폰은 세로로 고정하고, 폴드 안쪽 화면과 태블릿처럼 짧은 변이 600dp 이상인 화면은 돌릴 수 있게 둔다.
///
/// Android 16부터 큰 화면에서는 세로 고정을 시스템이 무시한다. 막을 수 없으니 가로를 받아들이고,
/// 접었다 펴서 화면 크기가 바뀔 때마다 다시 정한다.
abstract final class _OrientationPolicy {
  static bool? _large;

  static void apply(Size size) {
    if (size.isEmpty) return;
    final bool large = size.shortestSide >= 600;
    if (_large == large) return;
    _large = large;
    SystemChrome.setPreferredOrientations(
      large
          ? const <DeviceOrientation>[]
          : const <DeviceOrientation>[DeviceOrientation.portraitUp],
    );
  }
}
