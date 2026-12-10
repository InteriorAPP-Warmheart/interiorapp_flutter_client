import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/space_project.dart';
import 'package:interiorapp_flutter_client/build/presentation/vm/space_board_vm.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/cover_photo_field.dart';
import 'package:interiorapp_flutter_client/core/industry/industry_image.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_bottom_sheet.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 공간 카드의 표지. 고른 사진 → 업종 이미지 순서이고, 없으면 null(앱 기본 표지)이다.
String? spaceCoverAsset(SpaceProject project) => coverImageFor(
  photo: project.imageUrl,
  industries: [project.industry, project.industryGroup],
);

enum _CoverChoice { pick, reset }

/// 표지 바꾸기. 앨범에서 고르거나, 고른 사진을 지우고 업종 이미지로 되돌린다.
Future<void> editSpaceCover(
  BuildContext context,
  SpaceBoard board,
  SpaceProject project,
) async {
  final bool hasPhoto = project.imageUrl.trim().isNotEmpty;
  final _CoverChoice? choice = await showAppBottomSheet<_CoverChoice>(
    context: context,
    title: '표지 사진 바꾸기',
    size: AppBottomSheetSize.compact,
    message: '목록에 보이는 ${project.placeName}의 사진이에요.',
    child: Builder(
      builder:
          (BuildContext sheetContext) => Column(
            children: [
              _CoverOption(
                icon: Icons.photo_library_outlined,
                label: '앨범에서 사진 고르기',
                onTap: () => Navigator.of(sheetContext).pop(_CoverChoice.pick),
              ),
              if (hasPhoto)
                _CoverOption(
                  icon: Icons.restart_alt_rounded,
                  label: '기본 이미지로 되돌리기',
                  onTap:
                      () => Navigator.of(sheetContext).pop(_CoverChoice.reset),
                ),
            ],
          ),
    ),
  );
  if (choice == null || !context.mounted) return;

  switch (choice) {
    case _CoverChoice.pick:
      final String? path = await pickCoverPhoto(context);
      if (path == null) return;
      board.updateProjectImage(project.id, path);
    case _CoverChoice.reset:
      board.updateProjectImage(project.id, '');
  }
}

/// 공간 상세 표지 위의 "표지 바꾸기" 버튼. 사진 위에서도 읽히게 어두운 반투명 바탕에 둔다.
class SpaceCoverEditChip extends StatelessWidget {
  const SpaceCoverEditChip({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    return Material(
      color: Colors.black.withValues(alpha: 0.36),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.image_outlined,
                size: 16,
                color: AppColors.white,
              ),
              const SizedBox(width: 4),
              AppText(
                '표지 바꾸기',
                style: TextStyle(
                  fontSize: 13 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverOption extends StatelessWidget {
  const _CoverOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.textPrimary),
            const SizedBox(width: 12),
            AppText(
              label,
              style: TextStyle(
                fontSize: 16 * fontScale,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
