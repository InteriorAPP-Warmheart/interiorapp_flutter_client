import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text_fit.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/build_provider.dart';
import 'package:interiorapp_flutter_client/build/ui/space_routes.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

class MyBuildProjectWidget extends ConsumerWidget {
  final bool atBottom;
  const MyBuildProjectWidget({super.key, required this.atBottom});

  /// 떠 있는 카드 높이. 화면 비율로 커지지 않게 작은 화면 기준으로 고정한다.
  static double expandedHeight(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    if (width < 360) return 72;
    if (width < 600) return 80;
    return 88;
  }

  /// 탭바 위로 띄우는 간격.
  static const double floatBottom = 20;

  /// 카드 위로 콘텐츠가 남길 간격.
  static const double overlayGap = 12;

  /// 맨 아래 '내 프로젝트 진행률' 버튼 높이. 화면 비율로 키우지 않는다.
  static const double collapsedHeight = 36;

  void _openMyProject(BuildContext context, WidgetRef ref) {
    final project = ref.read(spaceBoardProvider).ongoing.firstOrNull;
    if (project == null) return;
    context.push(SpaceRoutes.detail(project.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    double progress = 0.65; // 65%
    return !atBottom
        ? Container(
          width: MediaQuery.sizeOf(context).width * 0.9,
          constraints: BoxConstraints(minHeight: expandedHeight(context)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(12),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double w = constraints.maxWidth;
                // 글이 길면 카드가 늘어나므로 비율은 기본 높이로 잡는다.
                final double h = expandedHeight(context);

                final double horizontalGap = w * 0.04; // 4% of width
                final double verticalPad = h * 0.12; // 12% of height
                final double imageSide = h * 0.76; // 76% of height

                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalGap,
                    vertical: verticalPad,
                  ),
                  child: GestureDetector(
                    onTap: () => _openMyProject(context, ref),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: imageSide,
                          height: imageSide,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              imageSide * 0.2,
                            ),
                            child: const AppNetworkImage(
                              url: 'https://picsum.photos/seed/case6/900/600',
                            ),
                          ),
                        ),
                        SizedBox(width: horizontalGap),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title + percent
                              Row(
                                children: [
                                  Expanded(
                                    child: AppText(
                                      '뒷간 만들기 대작전',
                                      style: TextStyle(
                                        fontSize: h * 0.18,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                      maxLines: AppTextFit.nameLines(context),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SizedBox(width: w * 0.02),
                                  AppText(
                                    '${(progress * 100).toStringAsFixed(0)}%',
                                    style: TextStyle(
                                      fontSize: h * 0.18,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: h * 0.02),
                              // Progress bar
                              SizedBox(
                                height: h * 0.10,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: h * 0.10,
                                    backgroundColor: AppColors.border,
                                    valueColor: AlwaysStoppedAnimation(
                                      AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: h * 0.05),
                              // Meta row: schedule | category
                              Row(
                                children: [
                                  Flexible(
                                    child: AppText(
                                      '오늘 공사 방문 예정이에요!',
                                      style: TextStyle(
                                        fontSize: h * 0.12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 12, // 텍스트 높이와 맞춤
                                    child: VerticalDivider(
                                      width: 10, // 좌우 여백 포함
                                      thickness: 1,
                                      color: AppColors.border,
                                    ),
                                  ),
                                  Flexible(
                                    child: AppText(
                                      '욕실 리모델링',
                                      style: TextStyle(
                                        fontSize: h * 0.12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: h * 0.32,
                          color: AppColors.hint,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        )
        // 스크롤 끝까지 내릴 경우
        : Builder(
          builder: (context) {
            final double fontScale = ResponsiveSize.fontScale(context);
            final double fontSize = 13 * fontScale;
            return GestureDetector(
              onTap: () => _openMyProject(context, ref),
              child: Container(
                width: MediaQuery.sizeOf(context).width * 0.86,
                constraints: const BoxConstraints(minHeight: collapsedHeight),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: AppText(
                        '내 프로젝트 진행률 ${(progress * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 18 * fontScale,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            );
          },
        );
  }
}
