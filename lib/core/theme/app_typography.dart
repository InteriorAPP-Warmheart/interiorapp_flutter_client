import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';

/// 앱 글자 크기의 기준. 화면은 이 단계 안에서만 고른다.
///
/// 크기는 11, 12, 13, 14, 15, 16, 18, 20, 22, 26, 30만 쓴다. 그 사이 값은
/// 만들지 않는다. 같은 역할의 글자는 어느 화면에서든 같은 단계를 쓴다.
/// 색이나 굵기만 다를 때는 `copyWith`로 바꾼다.
abstract final class AppTypography {
  /// 쓸 수 있는 글자 크기. 새 화면을 만들 때 이 밖의 값은 쓰지 않는다.
  static const List<double> scale = <double>[
    11, 12, 13, 14, 15, 16, 18, 20, 22, 26, 30, //
  ];

  /// 견적 총액처럼 화면에서 가장 큰 숫자.
  static TextStyle display(BuildContext context) => _scaled(
    context,
    fontSize: 30,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
  );

  /// 표지 위 공간 이름, 로그인 첫 문장 같은 큰 제목.
  static TextStyle hero(BuildContext context) => _scaled(
    context,
    fontSize: 26,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
  );

  /// 화면이나 단계의 머리 문장.
  static TextStyle headline(BuildContext context) => _scaled(
    context,
    fontSize: 22,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  /// 구역, 시트, 다이얼로그의 제목.
  static TextStyle title(BuildContext context) => _scaled(
    context,
    fontSize: 18,
    height: 1.35,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  /// 카드 제목, 버튼, 입력한 글자.
  static TextStyle subtitle(BuildContext context) => _scaled(
    context,
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  /// 읽는 글. 줄 목록의 값, 안내 문장.
  static TextStyle bodyLarge(BuildContext context) =>
      _scaled(context, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500);

  /// 기본 본문.
  static TextStyle body(BuildContext context) =>
      _scaled(context, fontSize: 14, height: 1.5, fontWeight: FontWeight.w500);

  /// 항목 이름, 보조 설명.
  static TextStyle label(BuildContext context) => _scaled(
    context,
    fontSize: 13,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  /// 날짜, 개수 같은 덧붙는 정보.
  static TextStyle caption(BuildContext context) => _scaled(
    context,
    fontSize: 12,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  /// 배지, 작은 표시.
  static TextStyle micro(BuildContext context) => _scaled(
    context,
    fontSize: 11,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static TextStyle _scaled(
    BuildContext context, {
    required double fontSize,
    required double height,
    required FontWeight fontWeight,
    double letterSpacing = 0,
    Color? color,
  }) {
  color ??= AppColors.textPrimary;
    return TextStyle(
      fontSize: fontSize * ResponsiveSize.fontScale(context),
      height: height,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }
}
