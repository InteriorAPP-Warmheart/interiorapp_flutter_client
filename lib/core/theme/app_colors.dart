import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_palette.dart';

/// 앱이 쓰는 색 이름. 화면은 색 값을 직접 적지 않고 여기서 꺼내 쓴다.
///
/// 대부분의 색은 화면 모드에 따라 값이 바뀐다. 그래서 `const`가 아니다.
/// 색을 `static final`이나 최상위 `final`에 담아 두면 모드가 바뀌어도 옛 색이 남으니,
/// 쓰는 자리에서 바로 읽는다.
abstract final class AppColors {
  /// 지금 화면 모드의 색 묶음. `AppAppearance`만 바꾼다.
  static AppPalette palette = AppPalette.light;

  static bool get isDark => palette.brightness == Brightness.dark;

  static Color get primary => palette.primary;
  static Color get primaryPressed => palette.primaryPressed;

  /// 채운 버튼이나 고른 칸처럼 [primary] 바탕 위에 얹는 글자와 아이콘.
  static Color get onPrimary => palette.onPrimary;

  static Color get textPrimary => palette.textPrimary;
  static Color get textSecondary => palette.textSecondary;

  static Color get background => palette.background;
  static Color get surface => palette.surface;

  /// 옅게 깐 바탕. 칩, 눌린 칸, 접힌 상자에 쓴다.
  static Color get fill => palette.fill;

  /// 내 말풍선, 안내 띠에 까는 옅은 녹빛 바탕.
  static Color get sage => palette.sage;

  /// 쇼룸 이야기 화면의 종이 바탕.
  static Color get paper => palette.paper;

  static Color get border => palette.border;
  static Color get imagePlaceholder => palette.imagePlaceholder;

  static Color get accent => palette.accent;
  static Color get error => palette.error;

  /// 입력창의 안내 글자.
  static Color get hint => palette.hint;

  /// 바텀시트 손잡이.
  static Color get handle => palette.handle;

  /// 창이나 메뉴 뒤를 덮는 막.
  static Color get scrim => palette.scrim;

  /// 공정 색, 문서 종류 색처럼 값이 정해진 구분색을 지금 화면에 맞게 돌려준다.
  ///
  /// 어두운 화면에서 남색 같은 짙은 색은 바탕에 묻힌다. 그때만 밝게 올린다.
  static Color tone(Color color) {
    if (!isDark || color.computeLuminance() > 0.25) return color;
    return Color.lerp(color, white, 0.45)!;
  }

  /// 좋아요 하트. 찜한 상태에만 쓴다.
  static const Color like = Color(0xFFFF4D6A);

  /// 화면 전체를 덮는 브랜드 남색. 화면 모드와 상관없이 같은 색이다.
  static const Color brand = Color(0xFF0B1F38);

  /// 마스코트의 와플 주황. 소개 화면의 강조에만 쓴다. 화면 모드와 상관없이 같은 색이다.
  static const Color waffle = Color(0xFFE5811F);

  /// 사진이나 어두운 막 위에 얹는 흰색. 화면 모드와 상관없이 흰색이다.
  static const Color white = Color(0xFFFFFFFF);
}
