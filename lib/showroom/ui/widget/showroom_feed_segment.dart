import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/hot_showroom_model.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/hot_showroom_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_feed_browse_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_story_provider.dart';
import 'package:interiorapp_flutter_client/showroom/ui/screen/showroom_board_screen.dart';
import 'package:interiorapp_flutter_client/core/widget/app_segment.dart';

/// 최신순·인기순으로 전환되는 핀터레스트 마소니리 그리드 페이지.
class ShowroomFeedSegment extends StatelessWidget {
  const ShowroomFeedSegment({super.key, required this.controller});

  final AppSegmentController controller;

  @override
  Widget build(BuildContext context) {
    return AppSegmentPages(
      controller: controller,
      children: [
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
          child: Text(
            '게시물이 없어요',
            style: const TextStyle(color: AppColors.textSecondary),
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

/// 카드 자리에서 글이 화면 크기로 커진다.
///
/// 글은 화면 크기로 한 번만 배치하고, 보이는 크기만 키운다.
void openShowroomPage(
  BuildContext context,
  WidgetBuilder page, {
  String? coverUrl,
  Color background = Colors.white,
  double radius = 16,
}) {
  final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
  final Rect? source = _cardRectInNavigator(context, navigator);
  navigator.push<void>(
    _ShowroomExpandRoute(
      source: source,
      page: page,
      coverUrl: coverUrl,
      background: background,
      radius: radius,
    ),
  );
}

Rect? _cardRectInNavigator(BuildContext context, NavigatorState navigator) {
  final RenderObject? cardObject = context.findRenderObject();
  final RenderObject? hostObject = navigator.context.findRenderObject();
  if (cardObject is! RenderBox || hostObject is! RenderBox) return null;
  final RenderBox card = cardObject;
  final RenderBox host = hostObject;
  if (!card.attached || !host.attached || !card.hasSize || !host.hasSize) {
    return null;
  }
  final Offset origin = host.localToGlobal(Offset.zero);
  return (card.localToGlobal(Offset.zero) - origin) & card.size;
}

class _MasonryCard extends StatelessWidget {
  const _MasonryCard({required this.item, required this.imageAspectRatio});

  final ShowroomMasonryEntry item;
  final double imageAspectRatio;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
                      AppNetworkImage(url: item.imageUrl),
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
                        child: Text(
                          item.title,
                          maxLines: short ? 1 : 2,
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
    const Color heart = Color(0xFFFF4D6A);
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
              Text(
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

class _ShowroomExpandRoute extends PageRoute<void> {
  _ShowroomExpandRoute({
    required this.source,
    required this.page,
    required this.coverUrl,
    required this.background,
    required this.radius,
  });

  final Rect? source;
  final WidgetBuilder page;
  final String? coverUrl;
  final Color background;
  final double radius;
  bool _settled = false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  /// 커지는 동안은 뒤 목록이 보이고, 다 열리면 목록을 가린다.
  @override
  bool get opaque => _settled;

  @override
  bool get barrierDismissible => false;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 460);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 380);

  @override
  void install() {
    super.install();
    animation!.addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) {
    final bool settled = status == AnimationStatus.completed;
    if (settled == _settled) return;
    _settled = settled;
    changedInternalState();
  }

  @override
  void dispose() {
    animation?.removeStatusListener(_onStatus);
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return page(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _ShowroomExpandTransition(
      animation: animation,
      source: source,
      coverUrl: coverUrl,
      background: background,
      radius: radius,
      child: child,
    );
  }
}

class _ShowroomExpandTransition extends StatefulWidget {
  const _ShowroomExpandTransition({
    required this.animation,
    required this.source,
    required this.coverUrl,
    required this.background,
    required this.radius,
    required this.child,
  });

  final Animation<double> animation;
  final Rect? source;
  final String? coverUrl;
  final Color background;
  final double radius;
  final Widget child;

  @override
  State<_ShowroomExpandTransition> createState() =>
      _ShowroomExpandTransitionState();
}

class _ShowroomExpandTransitionState extends State<_ShowroomExpandTransition> {
  late final CurvedAnimation _expand;
  late final CurvedAnimation _fade;

  @override
  void initState() {
    super.initState();
    _expand = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.fastOutSlowIn,
      reverseCurve: Curves.fastOutSlowIn,
    );
    _fade = CurvedAnimation(
      parent: widget.animation,
      curve: const Interval(0.18, 0.62, curve: Curves.easeOut),
      reverseCurve: const Interval(0.0, 0.45, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _expand.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Rect? source = widget.source;
    if (source == null) {
      return FadeTransition(opacity: _expand, child: widget.child);
    }
    return _GrowingPage(
      expand: _expand,
      coverFade: _fade,
      source: source,
      radius: widget.radius,
      background: widget.background,
      cover: _cover(),
      child: widget.child,
    );
  }

  Widget _cover() {
    final String url = widget.coverUrl?.trim() ?? '';
    if (url.isEmpty) {
      return ColoredBox(color: widget.background);
    }
    return AppNetworkImage(url: url);
  }
}

class _GrowingPage extends StatelessWidget {
  const _GrowingPage({
    required this.expand,
    required this.coverFade,
    required this.source,
    required this.radius,
    required this.background,
    required this.cover,
    required this.child,
  });

  final Animation<double> expand;
  final Animation<double> coverFade;
  final Rect source;
  final double radius;
  final Color background;
  final Widget cover;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size screen = constraints.biggest;
        final Rect end = Offset.zero & screen;
        return AnimatedBuilder(
          animation: expand,
          builder: (BuildContext context, Widget? page) {
            final double t = expand.value;
            final Rect rect = Rect.lerp(source, end, t)!;
            final double scale =
                screen.width <= 0
                    ? 1
                    : (rect.width / screen.width).clamp(0.05, 1.0);
            final double coverOpacity = (1 - coverFade.value).clamp(0.0, 1.0);
            return Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: Colors.black.withValues(alpha: 0.22 * t)),
                Positioned.fromRect(
                  rect: rect,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      lerpDouble(radius, 0, t)!,
                    ),
                    child: ColoredBox(
                      color: background,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          OverflowBox(
                            alignment: Alignment.topLeft,
                            minWidth: screen.width,
                            maxWidth: screen.width,
                            minHeight: screen.height,
                            maxHeight: screen.height,
                            child: Transform.scale(
                              alignment: Alignment.topLeft,
                              scale: scale,
                              child: page,
                            ),
                          ),
                          if (coverOpacity > 0.01)
                            IgnorePointer(
                              child: Opacity(
                                opacity: coverOpacity,
                                child: cover,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          child: RepaintBoundary(child: child),
        );
      },
    );
  }
}
