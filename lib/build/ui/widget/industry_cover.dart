import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/space_cover_editor.dart';
import 'package:interiorapp_flutter_client/core/widget/app_cover_image.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/industry/industry_image.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';
import 'package:interiorapp_flutter_client/core/widget/expand_page_route.dart';

/// 공간 상세 맨 위 표지. 카드와 같은 사진을 쓰고, 업종 이름을 얹는다.
class IndustryCover extends StatelessWidget {
  const IndustryCover({
    super.key,
    required this.industry,
    this.imageUrl,
    this.onEditCover,
    this.footer,
  });

  final String industry;

  /// 업종 이름 아래에 얹는 한 줄. 공간 상세는 진행 막대를 둔다.
  final Widget? footer;

  /// 있으면 오른쪽 아래에 "표지 바꾸기" 버튼을 둔다.
  final VoidCallback? onEditCover;

  /// 카드와 같은 표지 사진. null이면 업종 이미지, 그것도 없으면 앱 기본 표지다.
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ExpandTarget(
          child: AppCoverImage(url: imageUrl ?? industryImageFor(industry)),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0xCC0B1F38)],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 48,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          '업종',
                          style: TextStyle(
                            fontSize: 12 * fontScale,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xE6FFFFFF),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AppText(
                          industry,
                          style: TextStyle(
                            fontSize: 26 * fontScale,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onEditCover != null) ...[
                    const SizedBox(width: 12),
                    SpaceCoverEditChip(onTap: onEditCover!),
                  ],
                ],
              ),
              if (footer != null) ...[const SizedBox(height: 14), footer!],
            ],
          ),
        ),
      ],
    );
  }
}

SliverAppBar industryCoverBar(
  String industry, {
  String? imageUrl,
  VoidCallback? onEditCover,
  Widget? footer,
}) {
  return SliverAppBar(
    primary: false,
    automaticallyImplyLeading: false,
    pinned: false,
    toolbarHeight: 0,
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: AppColors.background,
    expandedHeight: footer == null ? 248 : 284,
    flexibleSpace: FlexibleSpaceBar(
      collapseMode: CollapseMode.parallax,
      background: IndustryCover(
        industry: industry,
        imageUrl: imageUrl,
        onEditCover: onEditCover,
        footer: footer,
      ),
    ),
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(24),
      child: SizedBox(
        height: 24,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
      ),
    ),
  );
}
