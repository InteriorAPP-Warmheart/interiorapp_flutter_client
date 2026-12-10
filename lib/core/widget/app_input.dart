import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/theme/app_spacing.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';

/// 입력창이 놓이는 바탕에 따라 고르는 두 가지 모양.
enum AppInputTone {
  /// 흰 카드나 시트 위. 회색으로 채우고 테두리는 두지 않는다.
  filled,

  /// 회색 화면 바탕 위. 흰색으로 채우고 옅은 테두리를 둔다.
  outlined,
}

/// 앱 공통 입력창 모양.
///
/// 어느 화면에서든 모서리, 안내 글자 색, 쓰는 중의 남색 테두리가 같다.
/// 바탕에 따라 [tone]만 고르고, 좁은 자리에서는 [fontSize]를 줄인다.
/// 안내 글자는 입력한 글자와 같은 크기로 맞춘다.
InputDecoration appInputDecoration(
  BuildContext context, {
  required String hint,
  AppInputTone tone = AppInputTone.filled,
  double fontSize = 16,
  String? suffixText,
  Widget? suffixIcon,
  String? errorText,
}) {
  final double fontScale = ResponsiveSize.fontScale(context);
  final bool outlined = tone == AppInputTone.outlined;
  final BorderRadius radius = BorderRadius.circular(AppSpacing.radius);
  OutlineInputBorder border(Color? color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: radius,
      borderSide:
          color == null
              ? BorderSide.none
              : BorderSide(color: color, width: width),
    );
  }

  final OutlineInputBorder idle = border(outlined ? AppColors.border : null);
  return InputDecoration(
    hintText: hint,
    errorText: errorText,
    suffixText: suffixText,
    suffixIcon: suffixIcon,
    suffixStyle: TextStyle(
      fontSize: fontSize * fontScale,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    hintStyle: TextStyle(
      fontSize: fontSize * fontScale,
      fontWeight: FontWeight.w500,
      color: AppColors.hint,
    ),
    filled: true,
    fillColor: outlined ? AppColors.surface : AppColors.background,
    isDense: true,
    contentPadding:
        fontSize >= 16
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: idle,
    enabledBorder: idle,
    disabledBorder: idle,
    focusedBorder: border(AppColors.primary, 1.4),
    errorBorder: border(AppColors.error),
    focusedErrorBorder: border(AppColors.error, 1.4),
  );
}
