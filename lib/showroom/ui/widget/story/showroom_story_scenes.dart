import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/showroom_story_model.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/vm/showroom_write_vm.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_photo_ratio.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

Color get storyInk => AppColors.textPrimary;

/// 글 화면 배경. 카페 게시글처럼 본문은 흰 바탕이다.
Color get showroomPaper => AppColors.surface;

/// 본문. 카페 글은 먹색에 가깝고, 자간을 줄이지 않는다.
Color get showroomInk => AppColors.textPrimary;

/// 캡션, 항목 이름. 네이버 본문 보조색.
Color get showroomMuted => AppColors.textSecondary;

/// 구분선. 정보 칸에서만 쓴다.
Color get showroomFigureLine => AppColors.border;
Color get showroomChip => AppColors.fill;
Color get storyPaper => AppColors.paper;

/// 글이 올라오는 데 쓰는 진행 구간.
const double storyRiseSpan = 0.28;

/// 항목이 모두 나타난 진행률. 스크롤이 머무는 지점.
double storyItemsSettle({
  required double start,
  required double step,
  required int count,
}) {
  if (count <= 0) return 0;
  final double end = start + (count - 1) * step + storyRiseSpan;
  return end.clamp(0.0, 0.96);
}

/// 사진 위 글이 읽히도록 위와 아래를 어둡게 덮는다.
class StoryPhotoScrim extends StatelessWidget {
  const StoryPhotoScrim({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xB3000000),
            Color(0x00000000),
            Color(0x00000000),
            Color(0xF2000000),
          ],
          stops: [0.0, 0.24, 0.46, 1.0],
        ),
      ),
    );
  }
}

class StoryPhoto extends StatelessWidget {
  const StoryPhoto({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return AppNetworkImage(
      url: url,
      width: double.infinity,
      height: double.infinity,
      placeholderColor: const Color(0xFF2A2A2A),
    );
  }
}

/// 원본 비율을 유지한 채, 주어진 칸에서 가장 크게 놓는다.
({double width, double height}) storyFitFrame({
  required double maxWidth,
  required double maxHeight,
  required double aspectRatio,
}) {
  final double ratio = aspectRatio <= 0 ? 3 / 2 : aspectRatio;
  double width = maxWidth;
  double height = width / ratio;
  if (height > maxHeight && maxHeight > 0) {
    height = maxHeight;
    width = height * ratio;
  }
  return (width: width, height: height);
}

/// 검은 슬라이드 위에 사진을 자르지 않고 가장 크게 놓는다.
class StoryPhotoFrame extends StatelessWidget {
  const StoryPhotoFrame({
    super.key,
    required this.aspectUrl,
    required this.builder,
  });

  final String aspectUrl;
  final Widget Function(double width, double height) builder;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets view = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: const Color(0xFF111111),
      child: Padding(
        padding: EdgeInsets.fromLTRB(0, view.top + 64, 0, view.bottom + 12),
        child: ShowroomPhotoRatio(
          url: aspectUrl,
          builder: (BuildContext context, double ratio) {
            return LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final ({double width, double height}) frame = storyFitFrame(
                  maxWidth: constraints.maxWidth,
                  maxHeight: constraints.maxHeight,
                  aspectRatio: ratio,
                );
                return Align(
                  alignment: const Alignment(0, -0.12),
                  child: builder(frame.width, frame.height),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// 사진 한 장이 한 슬라이드다.
class StorySlide extends StatelessWidget {
  const StorySlide({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return StoryPhotoFrame(
      aspectUrl: url,
      builder: (double width, double height) {
        return AppNetworkImage(
          url: url,
          width: width,
          height: height,
          fit: BoxFit.cover,
          placeholderColor: const Color(0xFF2A2A2A),
        );
      },
    );
  }
}

/// 나열 안에서 시공 전후를 화면 너비로 비교한다.
class StoryCompareStrip extends StatefulWidget {
  const StoryCompareStrip({super.key, required this.beforeAfter});

  final ShowroomBeforeAfter beforeAfter;

  @override
  State<StoryCompareStrip> createState() => _StoryCompareStripState();
}

class _StoryCompareStripState extends State<StoryCompareStrip> {
  double _fraction = 0.5;

  void _drag(double delta, double width) {
    if (width <= 0) return;
    setState(() {
      _fraction = (_fraction + delta / width).clamp(0.0, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShowroomPhotoRatio(
      url: widget.beforeAfter.afterUrl,
      builder: (BuildContext context, double ratio) {
        return AspectRatio(
          aspectRatio: ratio <= 0 ? 3 / 2 : ratio,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double width = constraints.maxWidth;
              final double height = constraints.maxHeight;
              final double x = _fraction * width;
              return GestureDetector(
                onHorizontalDragUpdate: (DragUpdateDetails details) {
                  _drag(details.delta.dx, width);
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    StoryPhoto(url: widget.beforeAfter.afterUrl),
                    ClipRect(
                      clipper: _LeftFractionClipper(_fraction),
                      child: StoryPhoto(url: widget.beforeAfter.beforeUrl),
                    ),
                    Positioned(
                      left: x - 1.5,
                      top: 0,
                      width: 3,
                      height: height,
                      child: const ColoredBox(color: Colors.white),
                    ),
                    Positioned(
                      left: x - 18,
                      top: height / 2 - 18,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(
                          width: 36,
                          height: 36,
                          child: Icon(
                            Icons.swap_horiz,
                            size: 20,
                            color: Color(0xFF111111),
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 16,
                      right: 16,
                      bottom: 14,
                      child: Row(
                        children: [
                          AppText(
                            '시공 전',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              shadows: <Shadow>[
                                Shadow(color: Color(0xCC000000), blurRadius: 8),
                              ],
                            ),
                          ),
                          Spacer(),
                          AppText(
                            '시공 후',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              shadows: <Shadow>[
                                Shadow(color: Color(0xCC000000), blurRadius: 8),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class StoryKicker extends StatelessWidget {
  const StoryKicker(this.label, {super.key, required this.onDark});

  final String label;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final double top = MediaQuery.paddingOf(context).top + 72;
    return Padding(
      padding: EdgeInsets.fromLTRB(28, top, 28, 0),
      child: AppText(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: onDark ? const Color(0xCCFFFFFF) : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class StoryScrollCue extends StatefulWidget {
  const StoryScrollCue({super.key, required this.opacity});

  final double opacity;

  @override
  State<StoryScrollCue> createState() => _StoryScrollCueState();
}

class _StoryScrollCueState extends State<StoryScrollCue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: widget.opacity,
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, 8 * _motion.value),
            child: child,
          );
        },
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              '아래로 스크롤',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
            Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 28),
          ],
        ),
      ),
    );
  }
}

class StoryHeroScene extends StatelessWidget {
  const StoryHeroScene({
    super.key,
    required this.story,
    required this.progress,
    this.place = '',
  });

  final ShowroomStoryModel story;
  final double progress;
  final String place;

  @override
  Widget build(BuildContext context) {
    final String space =
        place.trim().isNotEmpty ? place.trim() : story.themeName.trim();
    const double hint = 1;
    final double bottom = MediaQuery.paddingOf(context).bottom + 28;

    return Stack(
      fit: StackFit.expand,
      children: [
        StoryPhoto(url: story.thumbnailUrl),
        const StoryPhotoScrim(),
        Positioned(
          left: 28,
          right: 28,
          bottom: bottom + 72,
          child: Transform.translate(
            offset: Offset(0, -10 * progress),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (space.isNotEmpty)
                  AppText(
                    space,
                    style: const TextStyle(
                      color: Color(0xE6FFFFFF),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                if (space.isNotEmpty) const SizedBox(height: 8),
                AppText(
                  story.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: bottom,
          child: const StoryScrollCue(opacity: hint),
        ),
      ],
    );
  }
}

class StorySituationScene extends StatelessWidget {
  const StorySituationScene({
    super.key,
    required this.situation,
    required this.progress,
  });

  final ShowroomSituation situation;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final List<(String, String)> facts = <(String, String)>[
      ('업종', situation.industry),
      ('평수', situation.area),
      ('예산', situation.budget),
      ('기간', situation.period),
    ];

    return ColoredBox(
      color: storyPaper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StoryKicker('이 공간', onDark: false),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < facts.length; i++)
                    _Rise(
                      progress: progress,
                      start: 0.18 + i * 0.18,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              facts[i].$1,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            AppText(
                              facts[i].$2,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.6,
                                height: 1.15,
                                color: storyInk,
                              ),
                            ),
                            if (facts[i].$1 == '예산')
                              if (CostFormattingViewModel.wonReading(
                                    facts[i].$2,
                                  )
                                  case final String reading
                                  when reading.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                AppText(
                                  reading,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StoryBeforeAfterScene extends StatefulWidget {
  const StoryBeforeAfterScene({
    super.key,
    required this.beforeAfter,
    required this.progress,
  });

  final ShowroomBeforeAfter beforeAfter;
  final double progress;

  @override
  State<StoryBeforeAfterScene> createState() => _StoryBeforeAfterSceneState();
}

class _StoryBeforeAfterSceneState extends State<StoryBeforeAfterScene> {
  double _fraction = 0.5;

  void _drag(double delta, double width) {
    if (width <= 0) return;
    setState(() {
      _fraction = (_fraction + delta / width).clamp(0.0, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StoryPhotoFrame(
      aspectUrl: widget.beforeAfter.afterUrl,
      builder: (double width, double height) {
        final double x = _fraction * width;
        return GestureDetector(
          onHorizontalDragUpdate: (DragUpdateDetails details) {
            _drag(details.delta.dx, width);
          },
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                StoryPhoto(url: widget.beforeAfter.afterUrl),
                ClipRect(
                  clipper: _LeftFractionClipper(_fraction),
                  child: StoryPhoto(url: widget.beforeAfter.beforeUrl),
                ),
                Positioned(
                  left: x - 1.5,
                  top: 0,
                  width: 3,
                  height: height,
                  child: const ColoredBox(color: Colors.white),
                ),
                Positioned(
                  left: x - 18,
                  top: height / 2 - 18,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(Icons.swap_horiz, size: 20, color: Color(0xFF111111)),
                    ),
                  ),
                ),
                const Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Row(
                    children: [
                      AppText(
                        '시공 전',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          shadows: <Shadow>[
                            Shadow(color: Color(0xCC000000), blurRadius: 8),
                          ],
                        ),
                      ),
                      Spacer(),
                      AppText(
                        '시공 후',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          shadows: <Shadow>[
                            Shadow(color: Color(0xCC000000), blurRadius: 8),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class StoryCostScene extends StatelessWidget {
  const StoryCostScene({super.key, required this.cost, required this.progress});

  final ShowroomCost cost;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final String total = cost.total.trim();
    final String reading = CostFormattingViewModel.wonReading(total);
    return ColoredBox(
      color: const Color(0xFF111111),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StoryKicker('세부 공사비', onDark: true),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (total.isNotEmpty)
                    _Rise(
                      progress: progress,
                      start: 0.08,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppText(
                              '예산',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFB5B5B5),
                              ),
                            ),
                            const SizedBox(height: 4),
                            AppText(
                              total,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.6,
                                height: 1.15,
                              ),
                            ),
                            if (reading.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              AppText(
                                reading,
                                style: const TextStyle(
                                  color: Color(0xFFB5B5B5),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  for (var i = 0; i < cost.lines.length; i++)
                    _Rise(
                      progress: progress,
                      start: 0.22 + i * 0.16,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: AppText(
                                cost.lines[i].name,
                                style: const TextStyle(
                                  color: Color(0xFFD0D0D0),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                AppText(
                                  cost.lines[i].amount,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (CostFormattingViewModel.wonReading(
                                      cost.lines[i].amount,
                                    )
                                    case final String reading
                                    when reading.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  AppText(
                                    reading,
                                    style: const TextStyle(
                                      color: Color(0xFFB5B5B5),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StoryGuideScene extends StatelessWidget {
  const StoryGuideScene({
    super.key,
    required this.lines,
    required this.progress,
  });

  final List<String> lines;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: storyPaper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StoryKicker('알고 가면', onDark: false),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < lines.length; i++)
                    _Rise(
                      progress: progress,
                      start: 0.2 + i * 0.2,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 22),
                        child: AppText(
                          lines[i],
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                            letterSpacing: -0.4,
                            color: storyInk,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeftFractionClipper extends CustomClipper<Rect> {
  const _LeftFractionClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(
      0,
      0,
      size.width * fraction.clamp(0.0, 1.0),
      size.height,
    );
  }

  @override
  bool shouldReclip(covariant _LeftFractionClipper oldClipper) {
    return oldClipper.fraction != fraction;
  }
}

class _Rise extends StatelessWidget {
  const _Rise({
    required this.progress,
    required this.start,
    required this.child,
  });

  final double progress;
  final double start;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double appear = ((progress - start) / storyRiseSpan).clamp(0.0, 1.0);
    return Opacity(
      opacity: appear,
      child: Transform.translate(
        offset: Offset(0, (1 - appear) * 16),
        child: child,
      ),
    );
  }
}
