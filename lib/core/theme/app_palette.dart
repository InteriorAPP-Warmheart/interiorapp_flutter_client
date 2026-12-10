import 'package:flutter/material.dart';

/// 화면 모드에 따라 바뀌는 색 묶음. 화면은 [AppColors]를 통해서만 꺼내 쓴다.
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.textPrimary,
    required this.textSecondary,
    required this.background,
    required this.surface,
    required this.fill,
    required this.sage,
    required this.paper,
    required this.border,
    required this.imagePlaceholder,
    required this.accent,
    required this.error,
    required this.hint,
    required this.handle,
    required this.scrim,
  });

  final Brightness brightness;

  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;

  final Color textPrimary;
  final Color textSecondary;

  final Color background;
  final Color surface;
  final Color fill;

  /// 내 말풍선, 안내 띠에 까는 옅은 녹빛 바탕.
  final Color sage;

  /// 쇼룸 이야기 화면의 종이 바탕.
  final Color paper;
  final Color border;
  final Color imagePlaceholder;

  final Color accent;
  final Color error;
  final Color hint;
  final Color handle;
  final Color scrim;

  /// 밝은 화면. 남색 글자와 버튼, 흰 카드.
  static const AppPalette light = AppPalette(
    brightness: Brightness.light,
    primary: Color(0xFF0B1F38),
    primaryPressed: Color(0xFF163650),
    onPrimary: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF252E34),
    textSecondary: Color(0xFF687280),
    background: Color(0xFFF4F5F7),
    surface: Color(0xFFFFFFFF),
    fill: Color(0xFFF3F4F6),
    sage: Color(0xFFE7EBE4),
    paper: Color(0xFFF6F3EE),
    border: Color(0xFFE5E7EB),
    imagePlaceholder: Color(0xFFE8EAED),
    accent: Color(0xFF687A5E),
    error: Color(0xFFB94B45),
    hint: Color(0xFFB0B6BE),
    handle: Color(0xFFD9D9D9),
    scrim: Color(0x800B1F38),
  );

  /// 어두운 화면. 남색은 어두운 바탕에서 보이지 않아 따뜻한 아이보리로 바꾸고,
  /// 그 위 글자는 남색으로 둔다. 스플래시의 남색 바탕과 베이지 글자 조합을 뒤집은 것이다.
  /// 바탕과 글자는 눈이 부시지 않게 순검정, 순백을 피한다.
  static const AppPalette dark = AppPalette(
    brightness: Brightness.dark,
    primary: Color(0xFFE9E3D8),
    primaryPressed: Color(0xFFD5CEC1),
    onPrimary: Color(0xFF0B1F38),
    textPrimary: Color(0xFFECEEF1),
    textSecondary: Color(0xFFA3ABB5),
    background: Color(0xFF111418),
    surface: Color(0xFF1B1F25),
    fill: Color(0xFF252A31),
    sage: Color(0xFF2A3330),
    paper: Color(0xFF111418),
    border: Color(0xFF2E343C),
    imagePlaceholder: Color(0xFF262B32),
    accent: Color(0xFF9DB391),
    error: Color(0xFFEF8079),
    hint: Color(0xFF6B7480),
    handle: Color(0xFF4A515B),
    scrim: Color(0x99000000),
  );
}
