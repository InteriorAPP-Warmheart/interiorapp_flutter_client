import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
// TODO: 추천 시공 활성화 시 다시 추가
// import 'package:interiorapp_flutter_client/home/ui/widget/image_slider_widget.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/filter_showroom_model.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/filter_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_feed_browse_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_story_provider.dart';
// TODO: 폴라로이드 카드 다시 쓸 때 복구
// import 'package:interiorapp_flutter_client/showroom/ui/widget/panorama_showroom_card.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/quick_filter_bar.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/popular_showroom_card.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/post_section.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_feed_segment.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_font_scale.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_sort_toggle.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_segment.dart';

class ShowroomScreen extends ConsumerStatefulWidget {
  const ShowroomScreen({super.key, this.onChromeVisibilityChanged});

  final ValueChanged<bool>? onChromeVisibilityChanged;

  @override
  ConsumerState<ShowroomScreen> createState() => _ShowroomScreenState();
}

class _ShowroomScreenState extends ConsumerState<ShowroomScreen> {
  bool _filterPinned = false;
  bool _chromeVisible = true;
  bool _showroomActionsExpanded = false;
  ScrollDirection _scrollDirection = ScrollDirection.idle;
  final GlobalKey _scrollViewKey = GlobalKey();
  final GlobalKey _showroomControlsKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final double sectionGap = ResponsiveSize.sectionGap(context);
    final EdgeInsets screenPadding = ResponsiveSize.textInset(context);
    final hasSelectedFilters = ref.watch(hasSelectedFiltersProvider);
    final ShowroomFeedSort initialSort =
        ref.read(showroomFeedBrowseProvider).sort;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateFilterPinned();
    });

    return ShowroomFontScale(
      child: AppSegmentHost(
        length: 2,
        initialIndex: initialSort == ShowroomFeedSort.popular ? 1 : 0,
        onChanged: (int index) {
          ref
              .read(showroomFeedBrowseProvider.notifier)
              .setSort(
                index == 0 ? ShowroomFeedSort.latest : ShowroomFeedSort.popular,
              );
        },
        builder:
            (BuildContext context, AppSegmentController segment) => Scaffold(
              body: Stack(
                children: <Widget>[
                  NotificationListener<ScrollNotification>(
                    onNotification: _handleScrollNotification,
                    child: CustomScrollView(
                      key: _scrollViewKey,
                      slivers: [
                        SliverToBoxAdapter(
                          child: Container(
                            color: const Color.fromARGB(255, 233, 233, 233),
                            height: ResponsiveSize.bannerHeight(
                              context,
                              maxWidth: MediaQuery.sizeOf(context).width,
                              aspectRatio: 21 / 9,
                              minHeight: 96,
                              maxHeight: 180,
                            ),
                            width: double.infinity,
                            child: const Center(
                              child: Text(
                                '광고',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (hasSelectedFilters) ...[
                          SliverToBoxAdapter(
                            child: SizedBox(height: sectionGap),
                          ),
                          _pinnedShowroomControls(screenPadding, segment),
                          SliverToBoxAdapter(
                            child: SizedBox(height: sectionGap),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: screenPadding,
                              child: _buildFilteredShowroomList(segment),
                            ),
                          ),
                        ] else ...[
                          SliverToBoxAdapter(
                            child: SizedBox(height: sectionGap),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 28),
                              child: PostSection(
                                sectionTitle: '인기 쇼룸',
                                child: const PopularShowroomCardList(),
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: SizedBox(height: sectionGap),
                          ),
                          _pinnedShowroomControls(screenPadding, segment),
                          SliverToBoxAdapter(
                            child: SizedBox(height: sectionGap),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: screenPadding,
                              child: ShowroomFeedSegment(controller: segment),
                            ),
                          ),
                          // TODO: 추천 시공 - 데이터 준비 후 활성화
                          // SliverToBoxAdapter(child: SizedBox(height: sectionGap)),
                          // SliverToBoxAdapter(
                          //   child: PostSection(
                          //     sectionTitle: '추천 시공',
                          //     child: ImageSliderWidget().recommendBuildInfo(ref: ref),
                          //   ),
                          // ),
                        ],
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height:
                                sectionGap +
                                10 +
                                MediaQuery.paddingOf(context).bottom,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _FabScrim(
                    visible: _showroomActionsExpanded,
                    onTap:
                        () => setState(() => _showroomActionsExpanded = false),
                  ),
                ],
              ),

              floatingActionButton: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                child: AnimatedSlide(
                  offset: _chromeVisible ? Offset.zero : const Offset(0, 1.4),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeInOutCubic,
                  child: AnimatedOpacity(
                    opacity: _chromeVisible ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: ExcludeSemantics(
                      excluding: !_chromeVisible,
                      child: IgnorePointer(
                        ignoring: !_chromeVisible,
                        child: _ShowroomFabMenu(
                          expanded: _showroomActionsExpanded,
                          onToggle:
                              () => setState(
                                () =>
                                    _showroomActionsExpanded =
                                        !_showroomActionsExpanded,
                              ),
                          onMyShowroom: () {
                            setState(() => _showroomActionsExpanded = false);
                            context.push('/my-showroom');
                          },
                          onWrite: () {
                            setState(() => _showroomActionsExpanded = false);
                            context.push('/showroom-write');
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
      ),
    );
  }

  SliverPersistentHeader _pinnedShowroomControls(
    EdgeInsets screenPadding,
    AppSegmentController segment,
  ) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _PinnedShowroomControlsDelegate(
        horizontalPadding: screenPadding,
        controller: segment,
        headerKey: _showroomControlsKey,
      ),
    );
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    _updateFilterPinned();

    if (notification is UserScrollNotification) {
      _scrollDirection = notification.direction;
      if (_filterPinned) {
        if (_scrollDirection == ScrollDirection.reverse) {
          _showroomActionsExpanded = false;
          _setChromeVisible(false);
        } else if (_scrollDirection == ScrollDirection.forward) {
          _setChromeVisible(true);
        }
      }
    } else if (notification is ScrollEndNotification) {
      _scrollDirection = ScrollDirection.idle;
    }
    return false;
  }

  void _updateFilterPinned() {
    final RenderObject? headerObject =
        _showroomControlsKey.currentContext?.findRenderObject();
    final RenderObject? viewportObject =
        _scrollViewKey.currentContext?.findRenderObject();
    if (headerObject is! RenderBox ||
        viewportObject is! RenderBox ||
        !headerObject.attached ||
        !viewportObject.attached ||
        !headerObject.hasSize ||
        !viewportObject.hasSize) {
      return;
    }

    final double headerTop = headerObject.localToGlobal(Offset.zero).dy;
    final double viewportTop = viewportObject.localToGlobal(Offset.zero).dy;
    final bool pinned = headerTop <= viewportTop + 1;
    if (_filterPinned == pinned) return;
    _filterPinned = pinned;

    if (!pinned || _scrollDirection != ScrollDirection.reverse) {
      _setChromeVisible(true);
    } else {
      _setChromeVisible(false);
    }
  }

  void _setChromeVisible(bool visible) {
    if (_chromeVisible == visible) return;
    setState(() {
      _chromeVisible = visible;
      if (!visible) _showroomActionsExpanded = false;
    });
    widget.onChromeVisibilityChanged?.call(visible);
  }

  Widget _buildFilteredShowroomList(AppSegmentController segment) {
    final filteredShowrooms = ref.watch(filteredShowroomListProvider);

    final showrooms = filteredShowrooms.value ?? const [];
    if (filteredShowrooms.isLoading && showrooms.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (filteredShowrooms.hasError && showrooms.isEmpty) {
      return Center(child: Text('오류가 발생: ${filteredShowrooms.error}'));
    }

    return filteredShowrooms.when(
      skipLoadingOnReload: true,
      data: (List<FilteredShowroomModel> showrooms) {
        final Set<String> deletedIds = ref.watch(deletedShowroomIdsProvider);
        final bool pinFavorites = ref.watch(
          showroomFeedBrowseProvider.select(
            (ShowroomFeedBrowse browse) => browse.pinFavorites,
          ),
        );
        Widget page(ShowroomFeedSort sort) {
          final List<FilteredShowroomModel> visibleShowrooms = showrooms
              .where(
                (FilteredShowroomModel item) => !deletedIds.contains(item.id),
              )
              .toList(growable: false);
          final List<FilteredShowroomModel> ordered = sortedShowroomFeed(
            visibleShowrooms,
            sort,
            likes: (FilteredShowroomModel item) => item.likeCount,
            comments: (FilteredShowroomModel item) => item.commentCount,
            views: (FilteredShowroomModel item) => item.viewCount,
            publishedAt: (FilteredShowroomModel item) => item.publishedAt,
            pinFavorites: pinFavorites,
            favorite: (FilteredShowroomModel item) => item.favoriteStatus,
          );
          if (ordered.isEmpty) return _filterEmptyPostsSection();
          return ShowroomMasonryGrid(
            items: [
              for (final FilteredShowroomModel item in ordered)
                ShowroomMasonryEntry(
                  id: item.id,
                  imageUrl: item.thumbnailUrl,
                  title: item.title,
                  imageRatio: item.imageRatio,
                  likeCount: item.likeCount,
                  // commentCount: item.commentCount,
                  // viewCount: item.viewCount,
                  favoriteStatus: item.favoriteStatus,
                ),
            ],
          );
        }

        return AppSegmentPages(
          controller: segment,
          children: [
            page(ShowroomFeedSort.latest),
            page(ShowroomFeedSort.popular),
          ],
        );
      },
      loading:
          () => Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            ),
          ),
      error: (error, stack) => Center(child: Text('오류가 발생: $error')),
    );
  }

  //해당하는 검색결과가 없는 PostSection
  Widget _filterEmptyPostsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 400,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  '필터에 맞는 결과가 없어요',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 40),
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: 24),
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(filterProvider.notifier).resetFilters();
                      ref
                          .read(filteredShowroomListProvider.notifier)
                          .fetchFiltered();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.black,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      '쇼룸으로 돌아가기',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: 24),
                  child: OutlinedButton(
                    onPressed: () {
                      //홈으로 가기 라우터
                      // GoRouter.of(context).go('/추후 예정');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: BorderSide(color: Colors.white),
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      '홈으로 가기',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 메뉴가 펼쳐졌을 때 피드를 살짝 가린다. 누르면 메뉴를 닫는다.
class _FabScrim extends StatelessWidget {
  const _FabScrim({required this.visible, required this.onTap});

  final bool visible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: ColoredBox(color: AppColors.primary.withValues(alpha: 0.32)),
          ),
        ),
      ),
    );
  }
}

class _ShowroomFabMenu extends StatelessWidget {
  const _ShowroomFabMenu({
    required this.expanded,
    required this.onToggle,
    required this.onMyShowroom,
    required this.onWrite,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onMyShowroom;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        _ShowroomFabAction(
          visible: expanded,
          delay: 0.25,
          label: '마이쇼룸',
          icon: Icons.home_work_outlined,
          onPressed: onMyShowroom,
        ),
        _ShowroomFabAction(
          visible: expanded,
          delay: 0,
          label: '쇼룸 글쓰기',
          icon: Icons.edit_outlined,
          onPressed: onWrite,
        ),
        SizedBox(
          width: 56,
          height: 56,
          child: Material(
            color: expanded ? AppColors.surface : AppColors.primary,
            shape: const CircleBorder(),
            elevation: 4,
            shadowColor: AppColors.primary.withValues(alpha: 0.4),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onToggle,
              child: Tooltip(
                message: expanded ? '쇼룸 메뉴 닫기' : '쇼룸 메뉴 열기',
                child: Center(
                  child: AnimatedRotation(
                    turns: expanded ? 0.125 : 0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      Icons.add_rounded,
                      size: 28,
                      color: expanded ? AppColors.primary : AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 라벨 칩과 원형 아이콘 버튼이 짝을 이루는 메뉴 한 줄.
class _ShowroomFabAction extends StatelessWidget {
  const _ShowroomFabAction({
    required this.visible,
    required this.delay,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final bool visible;

  /// 아래 항목부터 차례로 올라오도록 0~1 사이로 늦춘다.
  final double delay;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Curve curve = Interval(delay, 1, curve: Curves.easeOutCubic);
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomRight,
      child:
          !visible
              ? const SizedBox(width: 56)
              : TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 260),
                curve: curve,
                builder:
                    (BuildContext context, double t, Widget? child) => Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, 12 * (1 - t)),
                        child: child,
                      ),
                    ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14, right: 4),
                  child: Semantics(
                    button: true,
                    label: label,
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: onPressed,
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.12,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              child: Text(
                                label,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: Material(
                              color: AppColors.primary,
                              shape: const CircleBorder(),
                              elevation: 3,
                              shadowColor: AppColors.primary.withValues(
                                alpha: 0.4,
                              ),
                              child: Icon(
                                icon,
                                size: 22,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
    );
  }
}

class _PinnedShowroomControlsDelegate extends SliverPersistentHeaderDelegate {
  const _PinnedShowroomControlsDelegate({
    required this.horizontalPadding,
    required this.controller,
    required this.headerKey,
  });

  static const double _height = 82;

  final EdgeInsets horizontalPadding;
  final AppSegmentController controller;
  final GlobalKey headerKey;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      key: headerKey,
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SizedBox.expand(
        child: Padding(
          padding: EdgeInsets.only(
            left: horizontalPadding.left,
            right: horizontalPadding.right,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const QuickFilterBar(),
              const SizedBox(height: 6),
              ShowroomSortToggle(controller: controller),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedShowroomControlsDelegate oldDelegate) {
    return horizontalPadding != oldDelegate.horizontalPadding ||
        controller != oldDelegate.controller ||
        headerKey != oldDelegate.headerKey;
  }
}
