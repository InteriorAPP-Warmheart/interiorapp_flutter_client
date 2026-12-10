import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text_fit.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/core/widget/expand_page_route.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/hot_showroom_model.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/hot_showroom_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_feed_browse_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_story_provider.dart';
import 'package:interiorapp_flutter_client/showroom/ui/screen/showroom_board_screen.dart';
import 'package:interiorapp_flutter_client/core/widget/app_segment.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';
import 'package:interiorapp_flutter_client/core/widget/press_scale.dart';

/// 최신순·인기순으로 전환되는 핀터레스트 마소니리 그리드 페이지.
class ShowroomFeedSegment extends StatelessWidget {
  const ShowroomFeedSegment({super.key, required this.controller});

  final AppSegmentController controller;

  @override
  Widget build(BuildContext context) {
    return AppSegmentPages(
      controller: controller,
      children: const [
        _ShowroomMasonryGrid(sort: ShowroomFeedSort.latest),
        _ShowroomMasonryGrid(sort: ShowroomFeedSort.popular),
      ],
    );
  }
}

// ─── 마소니리 그리드 ────────────────────────────────────────────────────────

class _ShowroomMasonryGrid extends ConsumerWidget {
  const _ShowroomMasonryGrid({required this.sort});

  final ShowroomFeedSort sort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool pinFavorites = ref.watch(
      showroomFeedBrowseProvider.select(
        (ShowroomFeedBrowse browse) => browse.pinFavorites,
      ),
    );
    final Set<String> deletedIds = ref.watch(deletedShowroomIdsProvider);
    final List<HotShowroomModel> source = ref
        .watch(hotShowroomSliderVm)
        .where((HotShowroomModel item) => !deletedIds.contains(item.id))
        .toList(growable: false);
    final List<HotShowroomModel> items = sortedShowroomFeed(
      source,
      sort,
      likes: (HotShowroomModel item) => item.likeCount,
      comments: (HotShowroomModel item) => item.commentCount,
      views: (HotShowroomModel item) => item.viewCount,
      publishedAt: (HotShowroomModel item) => item.publishedAt,
      pinFavorites: pinFavorites,
      favorite: (HotShowroomModel item) => item.favoriteStatus,
    );

    if (items.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: AppText(
            '게시물이 없어요',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return ShowroomMasonryGrid(
      items: [
        for (final HotShowroomModel item in items)
          ShowroomMasonryEntry(
            id: item.id,
            imageUrl: item.thumbnailUrl,
            title: item.title,
            imageRatio: item.imageRatio,
            likeCount: item.likeCount,
            favoriteStatus: item.favoriteStatus,
          ),
      ],
    );
  }
}

/// 핀터레스트 마소니리에 올릴 카드 한 장.
class ShowroomMasonryEntry {
  const ShowroomMasonryEntry({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.imageRatio,
    required this.likeCount,
    required this.favoriteStatus,
  });

  final String id;
  final String imageUrl;
  final String title;
  final double imageRatio;
  final int likeCount;
  final bool favoriteStatus;
}

/// 사진 비율대로 높이가 다른 3열 그리드.
class ShowroomMasonryGrid extends StatelessWidget {
  const ShowroomMasonryGrid({super.key, required this.items});

  final List<ShowroomMasonryEntry> items;

  static const int _columns = 2;
  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double colWidth =
            (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
        final List<List<Widget>> columns = List.generate(
          _columns,
          (_) => <Widget>[],
        );
        final List<double> heights = List.filled(_columns, 0);

        for (final ShowroomMasonryEntry item in items) {
          final double ratio = item.imageRatio <= 0 ? 0.8 : item.imageRatio;
          final double cardHeight = colWidth / ratio;
          int target = 0;
          for (int i = 1; i < _columns; i++) {
            if (heights[i] < heights[target]) target = i;
          }
          if (columns[target].isNotEmpty) {
            columns[target].add(const SizedBox(height: _gap));
            heights[target] += _gap;
          }
          columns[target].add(
            _MasonryCard(item: item, imageAspectRatio: ratio),
          );
          heights[target] += cardHeight;
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < _columns; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              SizedBox(
                width: colWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: columns[i],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ─── 마소니리 카드 ────────────────────────────────────────────────────────

/// 카드 자리에서 글이 화면 크기로 커진다. 전환은 core의 [openExpandedPage]가 맡는다.
void openShowroomPage(
  BuildContext context,
  WidgetBuilder page, {
  String? coverUrl,
  Color? background,
  double radius = 16,
}) {
  background ??= AppColors.surface;
  final String url = coverUrl?.trim() ?? '';
  openExpandedPage(
    context,
    page,
    cover: url.isEmpty ? null : AppNetworkImage(url: url),
    background: background,
    radius: radius,
  );
}

class _MasonryCard extends StatelessWidget {
  const _MasonryCard({required this.item, required this.imageAspectRatio});

  final ShowroomMasonryEntry item;
  final double imageAspectRatio;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: GestureDetector(
        onTap:
            () => openShowroomPage(
              context,
              (_) => ShowroomBoardScreen(showroomId: item.id),
              coverUrl: item.imageUrl,
            ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: imageAspectRatio,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double imageHeight = constraints.maxHeight;
                  final bool short = imageHeight < 108;
                  final double band =
                      short
                          ? (imageHeight * 0.42).clamp(30.0, 40.0)
                          : (imageHeight * 0.4).clamp(42.0, 58.0);
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ExpandSource(
                          child: AppNetworkImage(url: item.imageUrl),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: band,
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [Color(0xB3000000), Color(0x00000000)],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: AppText(
                            item.title,
                            maxLines:
                                short
                                    ? AppTextFit.previewLines(context)
                                    : AppTextFit.nameLines(context),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: short ? 10.5 : 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              height: 1.2,
                              color: Colors.white,
                              shadows: const [
                                Shadow(
                                  color: Color(0x99000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (imageHeight >= 56)
                          Positioned(
                            top: 10,
                            left: 10,
                            right: 10,
                            child: Align(
                              alignment: Alignment.topRight,
                              child: _LikeCountBadge(
                                likeCount: item.likeCount,
                                favorite: item.favoriteStatus,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String showroomCompactCount(int value) {
  if (value < 1000) return value.toString();
  if (value < 10000) {
    final String compact = (value / 1000).toStringAsFixed(1);
    final String trimmed =
        compact.endsWith('.0')
            ? compact.substring(0, compact.length - 2)
            : compact;
    return '$trimmed천';
  }
  final String compact = (value / 10000).toStringAsFixed(1);
  final String trimmed =
      compact.endsWith('.0')
          ? compact.substring(0, compact.length - 2)
          : compact;
  return '$trimmed만';
}

class _LikeCountBadge extends StatelessWidget {
  const _LikeCountBadge({required this.likeCount, required this.favorite});

  final int likeCount;
  final bool favorite;

  @override
  Widget build(BuildContext context) {
    const Color heart = AppColors.like;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x40000000),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                favorite ? Icons.favorite : Icons.favorite_border,
                size: 10,
                color: favorite ? heart : Colors.white,
              ),
              const SizedBox(width: 2),
              AppText(
                showroomCompactCount(likeCount),
                maxLines: 1,
                softWrap: false,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
