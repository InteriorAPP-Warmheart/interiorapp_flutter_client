import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_theme.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

enum AppButtonVariant { primary, secondary }

/// 화면 공통 버튼. 채움 버튼과 테두리 버튼 두 가지만 둔다.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final bool primary = variant == AppButtonVariant.primary;
    final Color foreground = primary ? AppColors.onPrimary : AppColors.primary;
    final Color background = primary ? AppColors.primary : AppColors.surface;

    // 글자가 커지면 버튼도 같이 커지게 높이는 최소값만 둔다.
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 52),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side:
                primary
                    ? BorderSide.none
                    // 누를 수 없을 때는 테두리도 같이 흐리게 한다.
                    : BorderSide(
                      color:
                          onPressed == null
                              ? AppColors.border
                              : AppColors.primary,
                    ),
          ),
          textStyle: TextStyle(
            fontSize: 16 * fontScale,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: AppText(label),
      ),
    );
  }
}
