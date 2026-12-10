import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_button.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 보여 줄 내용이 없거나 불러오지 못했을 때의 공통 화면.
///
/// 아이콘, 한 줄 제목, 설명, 필요하면 다음 행동 버튼 하나를 가운데에 둔다.
/// 내용이 길거나 글자가 커져도 넘치지 않게 스스로 스크롤한다.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// 불러오지 못했을 때. 원인은 화면에 적지 않고, 다시 시도할 길만 준다.
  const AppEmptyState.error({
    super.key,
    this.title = '불러오지 못했어요',
    this.message = '잠시 후 다시 시도해 주세요.',
    VoidCallback? onRetry,
  }) : icon = Icons.error_outline_rounded,
       actionLabel = onRetry == null ? null : '다시 시도',
       onAction = onRetry;

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final String? message = this.message;
    final String? actionLabel = this.actionLabel;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Icon(icon, color: AppColors.primary, size: 26),
              ),
            ),
            const SizedBox(height: 14),
            AppText(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16 * fontScale,
                height: 1.35,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: AppColors.textPrimary,
              ),
            ),
            if (message != null && message.isNotEmpty) ...[
              const SizedBox(height: 6),
              AppText(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13 * fontScale,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 20),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: AppButton(label: actionLabel, onPressed: onAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
