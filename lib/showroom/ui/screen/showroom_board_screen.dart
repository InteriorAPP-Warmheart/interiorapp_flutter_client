import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text_fit.dart';
import 'package:interiorapp_flutter_client/core/theme/app_spacing.dart';
import 'package:interiorapp_flutter_client/core/widget/app_card.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/space_project.dart';
import 'package:interiorapp_flutter_client/build/ui/space_routes.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/expanding_action_button.dart';
import 'package:interiorapp_flutter_client/core/widget/scroll_hide_chrome.dart';
import 'package:interiorapp_flutter_client/showroom/domain/entity/quick_filter_catalog.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_reference_pick.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/hot_showroom_model.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/showroom_story_model.dart';
import 'package:interiorapp_flutter_client/mypage/data/model/mypage_user_model.dart';
import 'package:interiorapp_flutter_client/mypage/presentation/provider/mypage_provider.dart';
import 'package:interiorapp_flutter_client/mypage/presentation/record_showroom_view.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/hot_showroom_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_story_provider.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/mascot/showroom_mascot.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/mascot/showroom_mascot_motion.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_comment_section.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_font_scale.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_photo_gallery.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_process_tour.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/write_body_editor.dart';
import 'package:interiorapp_flutter_client/showroom/ui/screen/showroom_story_screen.dart';
import 'package:interiorapp_flutter_client/showroom/ui/screen/showroom_member_screen.dart';
import 'package:interiorapp_flutter_client/showroom/domain/entity/showroom_member.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_space_header.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_zone_compare.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/story/showroom_story_scenes.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 스토리를 생략하지 않고, 같은 데이터를 구역별로 펼쳐 보여 준다.
class ShowroomBoardScreen extends ConsumerStatefulWidget {
  const ShowroomBoardScreen({
    super.key,
    required this.showroomId,
    this.startConsult = false,
  });

  final String showroomId;
  final bool startConsult;

  @override
  ConsumerState<ShowroomBoardScreen> createState() =>
      _ShowroomBoardScreenState();
}

class _ShowroomBoardScreenState extends ConsumerState<ShowroomBoardScreen> {
  late bool _picking = widget.startConsult;
  String? _recorded;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _rememberCurrent();
    });
  }

  void _rememberCurrent() {
    final AsyncValue<ShowroomStoryModel?> story = ref.read(
      showroomStoryProvider(widget.showroomId),
    );
    if (story.isLoading) return;
    final ShowroomStoryModel? overview =
        story.asData?.value ??
        _overviewFromList(ref.read(hotShowroomSliderVm), widget.showroomId);
    if (overview == null) return;
    final String place =
        ref
            .read(hotShowroomSliderVm)
            .where((HotShowroomModel item) => item.id == overview.id)
            .map((HotShowroomModel item) => item.city)
            .firstOrNull ??
        '';
    final String signature =
        '${overview.id}|${overview.title}|${overview.thumbnailUrl}|$place';
    if (_recorded == signature) return;
    _recorded = signature;
    recordShowroomView(
      recent: ref.read(recentContentVmProvider.notifier),
      memory: ref.read(recentShowroomProvider.notifier),
      id: overview.id,
      thumbnailUrl: overview.thumbnailUrl,
      title: overview.title,
      category: overview.themeName,
      authorName: overview.userName,
      place: place,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String showroomId = widget.showroomId;
    final AsyncValue<ShowroomStoryModel?> storyAsync = ref.watch(
      showroomStoryProvider(showroomId),
    );
    final List<HotShowroomModel> listed = ref.watch(hotShowroomSliderVm);
    ref.listen(showroomStoryProvider(showroomId), (previous, next) {
      if (next.isLoading) return;
      _rememberCurrent();
    });
    ref.listen(hotShowroomSliderVm, (previous, next) {
      final AsyncValue<ShowroomStoryModel?> story = ref.read(
        showroomStoryProvider(showroomId),
      );
      if (story.isLoading) return;
      _rememberCurrent();
    });
    final ShowroomStoryModel? overview =
        storyAsync.asData?.value ?? _overviewFromList(listed, showroomId);
    final bool canEdit = _canEditShowroom(
      ref.watch(myPageUserVmProvider),
      overview,
    );

    return PopScope(
      canPop: !_picking,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop || !_picking) return;
        setState(() => _picking = false);
      },
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: ShowroomFontScale(
              child: Scaffold(
              backgroundColor: showroomPaper,
              appBar: AppBar(
                toolbarHeight: ResponsiveSize.appBarHeight(context),
                elevation: 0,
                scrolledUnderElevation: 0,
                shadowColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                forceMaterialTransparency: true,
                notificationPredicate:
                    (ScrollNotification notification) => false,
                leading: IconButton(
                  onPressed: () {
                    if (_picking) {
                      setState(() => _picking = false);
                      return;
                    }
                    Navigator.of(context).pop();
                  },
                  // 기기에 맞는 뒤로가기 화살표를 쓴다.
                  icon: Icon(Icons.adaptive.arrow_back),
                ),
                actions: <Widget>[
                  if (canEdit)
                    IconButton(
                      tooltip: '글 수정',
                      onPressed:
                          () => context.push(
                            '/showroom-write/first-write?showroomId=$showroomId',
                          ),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                ],
              ),
              body: () {
                if (overview != null) {
                  final bool favorite =
                      listed
                          .where(
                            (HotShowroomModel item) => item.id == overview.id,
                          )
                          .map((HotShowroomModel item) => item.favoriteStatus)
                          .firstOrNull ??
                      overview.favoriteStatus;
                  return _Board(
                    story: overview,
                    picking: _picking,
                    favorite: favorite,
                    onFavorite: () {
                      ref
                          .read(hotShowroomSliderVm.notifier)
                          .toggleFavoriteByIndex(overview.id);
                    },
                    onPicking: (bool value) => setState(() => _picking = value),
                  );
                }
                if (storyAsync.hasError) {
                  return const Center(child: AppText('이야기를 불러오지 못했어요'));
                }
                return const SizedBox.shrink();
              }(),
              ),
            ),
          ),
          ShowroomMascot(
            reservedRight: canEdit ? showroomMascotActionSlot : 0,
          ),
        ],
      ),
    );
  }
}

/// 스토리 없이 목록 카드만 있는 쇼룸. 사진과 기본 정보만 펼친다.
ShowroomStoryModel? _overviewFromList(
  List<HotShowroomModel> listed,
  String showroomId,
) {
  for (final HotShowroomModel item in listed) {
    if (item.id != showroomId) continue;
    return ShowroomStoryModel(
      id: item.id,
      title: item.title,
      themeName: item.themeName,
      thumbnailUrl: item.thumbnailUrl,
      userName: item.userName,
      userProfileUrl: item.userProfileUrl,
      likeCount: item.likeCount,
      favoriteStatus: item.favoriteStatus,
    );
  }
  return null;
}

bool _canEditShowroom(MyPageUserModel? user, ShowroomStoryModel? story) {
  if (user == null || story == null) return false;
  final String authorId = story.authorUserId.trim();
  if (authorId.isNotEmpty && authorId == user.id.trim()) return true;
  final String name = user.name.trim();
  return name.isNotEmpty && name == story.userName.trim();
}

class _Board extends StatelessWidget {
  const _Board({
    required this.story,
    required this.picking,
    required this.favorite,
    required this.onFavorite,
    required this.onPicking,
  });

  final ShowroomStoryModel story;
  final bool picking;
  final bool favorite;
  final VoidCallback onFavorite;
  final ValueChanged<bool> onPicking;

  @override
  Widget build(BuildContext context) {
    final String likes =
        story.likeCount > 999 ? '999+' : story.likeCount.toString();
    final ShowroomSituation? situation = story.situation;
    final List<(String, String)> facts =
        <(String, String)>[
          if (situation != null) ...<(String, String)>[
            ('업종', situation.industry),
            ('평수', situation.area),
            ('예산', situation.budget),
            ('기간', situation.period),
          ],
        ].where(((String, String) fact) => fact.$2.trim().isNotEmpty).toList();
    final ShowroomCost? cost = story.cost;
    final List<String> bodyUrls =
        story.blocks.isNotEmpty
            ? showroomReadingImageUrls(story.blocks)
            : <String>[
              for (final ShowroomBeforeAfter item
                  in story.comparisons) ...<String>[
                if (item.beforeUrl.trim().isNotEmpty) item.beforeUrl.trim(),
                if (item.afterUrl.trim().isNotEmpty) item.afterUrl.trim(),
              ],
              for (final ShowroomProcessFrame frame in story.process)
                if (frame.imageUrl.trim().isNotEmpty) frame.imageUrl.trim(),
            ];
    final List<String> gallery = showroomGalleryWithCover(
      bodyUrls,
      story.thumbnailUrl,
    );
    final int coverShift = gallery.length - bodyUrls.length;
    void openGallery(int index) {
      openShowroomPhotoGallery(context, urls: gallery, initialIndex: index);
    }

    return _BoardScaffold(
      story: story,
      picking: picking,
      onPicking: onPicking,
      builder: (ValueChanged<bool> onChrome) => ShowroomBoardWithComments(
        onChromeVisibilityChanged: onChrome,
        showroomId: story.id,
        authorName: story.userName,
        likes: likes,
        favorite: favorite,
        onFavorite: onFavorite,
        headerSlivers: (int commentCount, VoidCallback _) {
          return <Widget>[
            showroomThumbnailBar(
              context,
              imageUrl: story.thumbnailUrl,
              style: story.themeName,
              title: story.title,
              authorName: story.userName,
              authorPhotoUrl: story.userProfileUrl,
              likes: likes,
              commentCount: commentCount,
              sheetColor: showroomPaper,
              onOpenHighlight: (BuildContext photoContext) {
                openShowroomHighlight(photoContext, showroomId: story.id);
              },
              onAuthorTap:
                  () => openShowroomMember(
                    context,
                    ShowroomMember(
                      name: story.userName,
                      photoUrl: story.userProfileUrl,
                    ),
                  ),
            ),
          ];
        },
        leading: [
          if (facts.isNotEmpty || showroomHasCostDetail(cost)) ...[
            story.blocks.isEmpty
                ? const _SectionTitle('이 공간')
                : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                  child: AppText(
                    '이 공간',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      color: showroomMuted,
                    ),
                  ),
                ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ShowroomFactCard(
                facts: facts,
                cost: showroomHasCostDetail(cost) ? cost : null,
              ),
            ),
          ],
          if (story.blocks.isNotEmpty) ...[
            const SizedBox(height: 24),
            ShowroomBodyView(
              blocks: story.blocks,
              onOpenImage: (int index) => openGallery(index + coverShift),
            ),
          ],
          if (story.blocks.isEmpty && story.comparisons.isNotEmpty) ...[
            const _SectionTitle('시공 전후'),
            _BoardComparisons(
              comparisons: story.comparisons,
              onOpen: (int index) => openGallery(index + coverShift),
            ),
          ],
          if (story.blocks.isEmpty && story.process.isNotEmpty) ...[
            const _SectionTitle('현장 기록'),
            ShowroomProcessTour(
              frames: story.process,
              wrapPhoto: (int index, ShowroomProcessFrame frame, Widget photo) {
                final String trade = frame.trade.trim();
                final String caption = frame.caption.trim();
                final String url = frame.imageUrl.trim();
                var seen = 0;
                for (final ShowroomBeforeAfter item in story.comparisons) {
                  if (item.beforeUrl.trim().isNotEmpty) seen += 1;
                  if (item.afterUrl.trim().isNotEmpty) seen += 1;
                }
                for (var i = 0; i < index; i++) {
                  if (story.process[i].imageUrl.trim().isNotEmpty) seen += 1;
                }
                final Widget referable = ShowroomReferablePhoto(
                  id: 'process-$index',
                  label:
                      caption.isEmpty
                          ? (trade.isEmpty ? '현장 기록 ${index + 1}' : trade)
                          : caption,
                  imageUrl: frame.imageUrl,
                  child: photo,
                );
                if (url.isEmpty) return referable;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => openGallery(seen + coverShift),
                  child: referable,
                );
              },
            ),
          ],
          if (story.blocks.isEmpty && story.guide.isNotEmpty) ...[
            const _SectionTitle('알고 가면'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _Surface(child: _GuideBlock(lines: story.guide)),
            ),
          ],
        ],
      ),
    );
  }
}

class _BoardScaffold extends StatefulWidget {
  const _BoardScaffold({
    required this.story,
    required this.picking,
    required this.onPicking,
    required this.builder,
  });

  final ShowroomStoryModel story;
  final bool picking;
  final ValueChanged<bool> onPicking;

  /// 본문. 스크롤로 아래 막대를 숨길 때 받은 함수를 불러 상담 버튼도 같이 숨긴다.
  final Widget Function(ValueChanged<bool> onChromeVisibilityChanged) builder;

  @override
  State<_BoardScaffold> createState() => _BoardScaffoldState();
}

class _BoardScaffoldState extends State<_BoardScaffold> {
  final ExpandingActionController _consult = ExpandingActionController();
  Map<String, ShowroomReferenceRegion> _regions =
      <String, ShowroomReferenceRegion>{};
  final Set<String> _aspects = <String>{};

  /// 상담 버튼이 보이는지. 본문을 내리면 아래 막대와 같이 숨는다.
  bool _chromeVisible = true;

  @override
  void didUpdateWidget(_BoardScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.picking && !widget.picking) {
      _regions = <String, ShowroomReferenceRegion>{};
      _aspects.clear();
      // 참고 모드를 닫으면 본문을 새로 그리므로 버튼도 다시 보인다.
      _chromeVisible = true;
    }
  }

  void _setChromeVisible(bool visible) {
    if (_chromeVisible == visible) return;
    if (!visible) _consult.close();
    setState(() => _chromeVisible = visible);
  }

  void _toggle(String id, String label, String imageUrl) {
    setState(() {
      final Map<String, ShowroomReferenceRegion> next =
          Map<String, ShowroomReferenceRegion>.from(_regions);
      if (next.containsKey(id)) {
        next.remove(id);
      } else {
        next[id] = ShowroomReferenceRegion(
          id: id,
          label: label,
          imageUrl: imageUrl,
        );
      }
      _regions = next;
    });
  }

  void _save(ShowroomReferenceRegion region) {
    setState(() {
      _regions = Map<String, ShowroomReferenceRegion>.from(_regions)
        ..[region.id] = region;
    });
  }

  void _submit() {
    final ShowroomStoryModel story = widget.story;
    final ShowroomSituation? situation = story.situation;
    final bool sameIndustry = _aspects.contains('같은 업종');
    final bool sameBudget = _aspects.contains('동일한 예산');
    final bool sameStyle = _aspects.contains('동일한 스타일');
    final int? budgetWon =
        sameBudget ? _wonFromLabel(situation?.budget ?? '') : null;
    context.push(
      SpaceRoutes.prepCreate,
      extra: PrepRecord(
        placeName: '',
        buildingType: '상가',
        address: '',
        detailAddress: '',
        area: '',
        buildingCondition: '',
        style: sameStyle ? _matchingStyle(story.themeName) : '',
        budget: budgetWon == null ? '' : _groupDigits(budgetWon.toString()),
        period: '',
        needs: '',
        floorPlanLabels: const <String>[],
        referenceImageLabels: const <String>[],
        industry: sameIndustry ? (situation?.industry ?? '') : '',
        styleRef: ShowroomStyleRef(
          showroomId: story.id,
          title: story.title,
          imageUrl: story.thumbnailUrl,
          aspects: [
            for (final String aspect in showroomReferenceAspects)
              if (_aspects.contains(aspect)) aspect,
          ],
          regions: _regions.values.toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.picking)
          ShowroomReferenceBanner(onClose: () => widget.onPicking(false)),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: ShowroomReferenceScope(
                  picking: widget.picking,
                  regions: _regions,
                  onToggle: _toggle,
                  onSave: _save,
                  child: Listener(
                    behavior: HitTestBehavior.translucent,
                    onPointerDown: (_) => _consult.close(),
                    child:
                        widget.picking
                            ? _ReferenceBoard(story: widget.story)
                            : widget.builder(_setChromeVisible),
                  ),
                ),
              ),
              if (!widget.picking)
                Positioned.fill(
                  child: ScrollHideChrome(
                    visible: _chromeVisible,
                    // 버튼 위끝까지 화면 밖으로 내보낸다.
                    distance:
                        showroomReadingDockClearance(context) + 14 + 56 + 24,
                    child: ExpandingActionButton(
                      controller: _consult,
                      icon: Icons.support_agent_outlined,
                      label: '이 스타일로 상담받기',
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      right: 20,
                      bottom: showroomReadingDockClearance(context) + 14,
                      onPressed: () => widget.onPicking(true),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (widget.picking)
          ShowroomReferenceSubmitBar(
            count: _regions.length,
            aspects: _aspects,
            onAspect: (String aspect) {
              setState(() {
                if (_aspects.contains(aspect)) {
                  _aspects.remove(aspect);
                } else {
                  _aspects.add(aspect);
                }
              });
            },
            onSubmit: _submit,
          ),
      ],
    );
  }
}

List<Widget> _referenceBody(ShowroomStoryModel story) {
  final List<ShowroomReferenceTarget> shots = showroomBlockReferencePhotos(
    story,
  );
  if (shots.isEmpty) return const <Widget>[];
  return <Widget>[
    const SizedBox(height: 22),
    const _ReferenceLabel('본문 사진'),
    for (var i = 0; i < shots.length; i++) ...<Widget>[
      if (i > 0) const SizedBox(height: 12),
      _ReferencePhoto(
        id: shots[i].id,
        label: shots[i].label,
        imageUrl: shots[i].imageUrl,
        caption: shots[i].label.startsWith('사진 ') ? '' : shots[i].label,
      ),
    ],
  ];
}

/// 참고 모드. 댓글 없이, 고를 사진과 핵심 정보만 보여 준다.
class _ReferenceBoard extends StatelessWidget {
  const _ReferenceBoard({required this.story});

  final ShowroomStoryModel story;

  @override
  Widget build(BuildContext context) {
    final ShowroomSituation? situation = story.situation;
    final List<String> facts = <String>[
      if (situation != null && situation.industry.trim().isNotEmpty)
        situation.industry.trim(),
      if (situation != null && situation.area.trim().isNotEmpty)
        situation.area.trim(),
      if (situation != null && situation.budget.trim().isNotEmpty)
        situation.budget.trim(),
      if (situation != null && situation.period.trim().isNotEmpty)
        situation.period.trim(),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        AppText(
          story.title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            height: 1.25,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        AppText(
          '${story.themeName} · ${story.userName}',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        if (facts.isNotEmpty) ...[
          const SizedBox(height: 8),
          AppText(
            facts.join(' · '),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: AppColors.textPrimary,
            ),
          ),
        ],
        const SizedBox(height: 16),
        const _ReferenceLabel('대표 사진'),
        _ReferencePhoto(
          id: 'cover',
          label: '대표 사진',
          imageUrl: story.thumbnailUrl,
        ),
        if (story.blocks.isNotEmpty)
          ..._referenceBody(story)
        else ...[
          if (story.comparisons.isNotEmpty) ...[
            const SizedBox(height: 22),
            const _ReferenceLabel('시공 전후'),
            for (var i = 0; i < story.comparisons.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _ReferencePair(pair: story.comparisons[i], index: i),
            ],
          ],
          if (story.process.isNotEmpty) ...[
            const SizedBox(height: 22),
            const _ReferenceLabel('현장 기록'),
            for (var i = 0; i < story.process.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _ReferencePhoto(
                id: 'process-$i',
                label:
                    story.process[i].caption.trim().isEmpty
                        ? '현장 기록 ${i + 1}'
                        : story.process[i].caption.trim(),
                imageUrl: story.process[i].imageUrl,
                caption: story.process[i].caption.trim(),
              ),
            ],
          ],
        ],
      ],
    );
  }
}

class _ReferenceLabel extends StatelessWidget {
  const _ReferenceLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppText(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _ReferencePhoto extends StatelessWidget {
  const _ReferencePhoto({
    required this.id,
    required this.label,
    required this.imageUrl,
    this.caption = '',
  });

  final String id;
  final String label;
  final String imageUrl;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ShowroomReferablePhoto(
            id: id,
            label: label,
            imageUrl: imageUrl,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: StoryPhoto(url: imageUrl),
            ),
          ),
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: 8),
          AppText(
            caption,
            maxLines: AppTextFit.previewLines(context, 2),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.35,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ],
    );
  }
}

class _ReferencePair extends StatelessWidget {
  const _ReferencePair({required this.pair, required this.index});

  final ShowroomBeforeAfter pair;
  final int index;

  @override
  Widget build(BuildContext context) {
    final String zone = pair.zone.trim();
    final String beforeLabel = zone.isEmpty ? '시공 전' : '$zone 시공 전';
    final String afterLabel = zone.isEmpty ? '시공 후' : '$zone 시공 후';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (zone.isNotEmpty) ...[
          AppText(
            zone,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _ReferencePhoto(
                id: 'zone-$index-before',
                label: beforeLabel,
                imageUrl: pair.beforeUrl,
                caption: '시공 전',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ReferencePhoto(
                id: 'zone-$index-after',
                label: afterLabel,
                imageUrl: pair.afterUrl,
                caption: '시공 후',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BoardComparisons extends StatelessWidget {
  const _BoardComparisons({required this.comparisons, required this.onOpen});

  final List<ShowroomBeforeAfter> comparisons;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    var unnamed = 0;
    final List<ShowroomZone> zones = <ShowroomZone>[];
    for (final ShowroomBeforeAfter item in comparisons) {
      final String zone = item.zone.trim();
      if (zone.isEmpty) unnamed += 1;
      zones.add(
        ShowroomZone(
          label: zone.isEmpty ? '구역 $unnamed' : zone,
          beforeUrl: item.beforeUrl,
          afterUrl: item.afterUrl,
          note: item.caption,
        ),
      );
    }
    final List<int> beforeIndex = <int>[];
    final List<int> afterIndex = <int>[];
    var cursor = 0;
    for (final ShowroomBeforeAfter item in comparisons) {
      beforeIndex.add(item.beforeUrl.trim().isEmpty ? -1 : cursor++);
      afterIndex.add(item.afterUrl.trim().isEmpty ? -1 : cursor++);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShowroomZoneCompare(
          zones: zones,
          onOpen: (int zoneIndex, bool showingAfter) {
            final int before = beforeIndex[zoneIndex];
            final int after = afterIndex[zoneIndex];
            final int picked =
                showingAfter
                    ? (after >= 0 ? after : before)
                    : (before >= 0 ? before : after);
            if (picked >= 0) onOpen(picked);
          },
        ),
        ShowroomReferenceTargets(
          targets: [
            for (var i = 0; i < comparisons.length; i++) ...[
              ShowroomReferenceTarget(
                id: 'zone-$i-before',
                label:
                    comparisons[i].zone.trim().isEmpty
                        ? '시공 전'
                        : '${comparisons[i].zone.trim()} 시공 전',
                imageUrl: comparisons[i].beforeUrl,
              ),
              ShowroomReferenceTarget(
                id: 'zone-$i-after',
                label:
                    comparisons[i].zone.trim().isEmpty
                        ? '시공 후'
                        : '${comparisons[i].zone.trim()} 시공 후',
                imageUrl: comparisons[i].afterUrl,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _GuideBlock extends StatelessWidget {
  const _GuideBlock({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final List<String> filled =
        lines.where((String line) => line.trim().isNotEmpty).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < filled.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == filled.length - 1 ? 0 : 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: AppText(
                    '${i + 1}'.padLeft(2, '0'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: storyInk, width: 2),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 14),
                      child: AppText(
                        filled[i],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                          letterSpacing: -0.3,
                          color: storyInk,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 10),
      child: AppText(
        label,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: storyInk,
        ),
      ),
    );
  }
}

class _Surface extends StatelessWidget {
  const _Surface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: appCardDecoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}

String _matchingStyle(String themeName) {
  for (final StyleMoodCard card in styleMoodCards) {
    if (themeName.contains(card.title)) return card.title;
  }
  if (themeName.contains('내추럴') || themeName.contains('우드'))
    return '따뜻하고 자연스러운';
  if (themeName.contains('다크')) return '묵직하고 도시적인';
  if (themeName.contains('미니멀') ||
      themeName.contains('화이트') ||
      themeName.contains('라이트')) {
    return '밝고 정돈된';
  }
  return '';
}

int? _wonFromLabel(String raw) {
  String text = raw.replaceAll(',', '').replaceAll(' ', '').replaceAll('원', '');
  if (text.isEmpty) return null;
  var total = 0;
  final RegExpMatch? eok = RegExp(r'(\d+)억').firstMatch(text);
  if (eok != null) {
    total += int.parse(eok.group(1)!) * 100000000;
    text = text.replaceFirst(eok.group(0)!, '');
  }
  final RegExpMatch? man = RegExp(r'(\d+)만').firstMatch(text);
  if (man != null) {
    total += int.parse(man.group(1)!) * 10000;
    text = text.replaceFirst(man.group(0)!, '');
  }
  final RegExpMatch? rest = RegExp(r'(\d+)').firstMatch(text);
  if (rest != null) total += int.parse(rest.group(1)!);
  return total == 0 ? null : total;
}

String _groupDigits(String digits) {
  if (digits.isEmpty) return '';
  final StringBuffer buffer = StringBuffer();
  final int lead = digits.length % 3;
  if (lead > 0) buffer.write(digits.substring(0, lead));
  for (int index = lead; index < digits.length; index += 3) {
    if (buffer.isNotEmpty) buffer.write(',');
    buffer.write(digits.substring(index, index + 3));
  }
  return buffer.toString();
}
