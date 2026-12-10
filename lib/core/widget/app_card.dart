import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/theme/app_spacing.dart';

/// 앱 공통 카드 모양. 흰 바탕, 옅은 테두리, 모서리 16. 그림자는 두지 않는다.
///
/// 내용을 묶는 카드는 어느 화면에서든 이 모양을 쓴다.
BoxDecoration get appCardDecoration => BoxDecoration(
  color: AppColors.surface,
  borderRadius: const BorderRadius.all(Radius.circular(AppSpacing.cardRadius)),
  border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
);

/// [appCardDecoration]을 입힌 카드. 안쪽 여백은 기본 16이다.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.cardInset),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: appCardDecoration,
      child: Padding(padding: padding, child: child),
    );
  }
}
