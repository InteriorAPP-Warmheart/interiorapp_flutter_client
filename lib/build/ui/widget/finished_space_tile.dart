import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/space_project.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/space_cover_editor.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_cover_image.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text_fit.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';
import 'package:interiorapp_flutter_client/core/widget/press_scale.dart';

/// 마친 공간. 가로 줄에 들어가는 낮은 카드다.
class FinishedSpaceTile extends StatelessWidget {
  const FinishedSpaceTile({
    super.key,
    required this.project,
    required this.onTap,
  });

  final SpaceProject project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);

    return PressScale(
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppCoverImage(url: spaceCoverAsset(project)),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x000B1F38),
                        Color(0x000B1F38),
                        Color(0xCC0B1F38),
                      ],
                      stops: [0.45, 0.62, 1],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 20, 12, 10),
                    child: AppText(
                      project.placeName,
                      maxLines: AppTextFit.nameLines(context),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14 * fontScale,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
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
