import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_typography.dart';
import 'package:interiorapp_flutter_client/core/theme/app_theme.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_button.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

enum AppBottomSheetSize { compact, medium, expanded }

/// 화면 공통 바텀시트. [AppBottomSheetSize]로 높이만 나눈다.
class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.title,
    required this.height,
    this.message,
    this.child,
  });

  final String title;
  final double height;
  final String? message;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: height,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.handle,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(title, style: AppTypography.title(context)),
                  ),
                ),
                if (message != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AppText(
                        message!,
                        style: TextStyle(
                          fontSize: 14 * fontScale,
                          height: 1.45,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child:
                        child ??
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.fill,
                            borderRadius: const BorderRadius.all(Radius.circular(12)),
                          ),
                          child: Center(
                            child: AppText(
                              '콘텐츠 영역',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: AppButton(
                    label: '닫기',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required String title,
  required AppBottomSheetSize size,
  String? message,
  Widget? child,
}) {
  final (double fraction, double minHeight, double maxHeight) = switch (size) {
    AppBottomSheetSize.compact => (0.42, 280.0, 420.0),
    AppBottomSheetSize.medium => (0.58, 360.0, 540.0),
    AppBottomSheetSize.expanded => (0.86, 460.0, 720.0),
  };
  final double height = ResponsiveSize.modalMaxHeight(
    context,
    screenFraction: fraction,
    minHeight: minHeight,
    maxHeight: maxHeight,
  );

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (BuildContext sheetContext) {
      return AppBottomSheet(
        title: title,
        message: message,
        height: height,
        child: child,
      );
    },
  );
}
