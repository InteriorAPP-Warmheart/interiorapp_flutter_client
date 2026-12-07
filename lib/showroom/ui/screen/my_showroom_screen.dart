import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/mypage/presentation/provider/mypage_provider.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/showroom_story_model.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/hot_showroom_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_story_provider.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_feed_segment.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_font_scale.dart';

class MyShowroomScreen extends ConsumerStatefulWidget {
  const MyShowroomScreen({super.key});

  @override
  ConsumerState<MyShowroomScreen> createState() => _MyShowroomScreenState();
}

class _MyShowroomScreenState extends ConsumerState<MyShowroomScreen> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(myPageUserVmProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('마이쇼룸')),
      body: ShowroomFontScale(
        child:
            user == null
                ? const Center(child: CircularProgressIndicator())
                : ref
                    .watch(myShowroomStoriesProvider(user.id))
                    .when(
                      data: (List<ShowroomStoryModel> stories) {
                        final Set<String> deletedIds = ref.watch(
                          deletedShowroomIdsProvider,
                        );
                        final List<ShowroomStoryModel> visibleStories = stories
                            .where(
                              (ShowroomStoryModel story) =>
                                  !deletedIds.contains(story.id),
                            )
                            .toList(growable: false);
                        if (visibleStories.isEmpty) return _emptyState(context);
                        return LayoutBuilder(
                          builder: (
                            BuildContext context,
                            BoxConstraints constraints,
                          ) {
                            final double inset =
                                ResponsiveSize.textInset(context).left;
                            final double cardWidth =
                                constraints.maxWidth - inset * 2;
                            return ListView.separated(
                              padding: EdgeInsets.fromLTRB(
                                inset,
                                8,
                                inset,
                                32 + MediaQuery.paddingOf(context).bottom,
                              ),
                              itemCount: visibleStories.length + 1,
                              separatorBuilder:
                                  (BuildContext context, int index) =>
                                      SizedBox(height: index == 0 ? 4 : 20),
                              itemBuilder: (BuildContext context, int index) {
                                if (index == 0) {
                                  return _MyShowroomHeader(
                                    count: visibleStories.length,
                                  );
                                }
                                final ShowroomStoryModel story =
                                    visibleStories[index - 1];
                                return SizedBox(
                                  width: cardWidth,
                                  height: cardWidth * 5 / 4,
                                  child: _MyShowroomCard(
                                    story: story,
                                    onTap:
                                        () => context.push(
                                          '/showroom/${Uri.encodeComponent(story.id)}',
                                        ),
                                    onEdit: () => _editStory(story, user.id),
                                    onDelete:
                                        () => _deleteStory(story, user.id),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                      loading:
                          () =>
                              const Center(child: CircularProgressIndicator()),
                      error:
                          (Object error, StackTrace stackTrace) => Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text('쇼룸을 불러오지 못했어요.\n$error'),
                            ),
                          ),
                    ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.home_work_outlined,
              size: 44,
              color: AppColors.textSecondary.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 14),
            const Text(
              '아직 작성한 쇼룸이 없어요',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              '공간을 소개하는 첫 쇼룸을 작성해 보세요.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => context.push('/showroom-write'),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('쇼룸 글쓰기'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editStory(ShowroomStoryModel story, String authorUserId) async {
    await context.push(
      '/showroom-write/first-write?showroomId=${Uri.encodeQueryComponent(story.id)}',
    );
    if (!mounted) return;
    ref.invalidate(myShowroomStoriesProvider(authorUserId));
  }

  Future<void> _deleteStory(
    ShowroomStoryModel story,
    String authorUserId,
  ) async {
    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder:
              (BuildContext dialogContext) => AlertDialog(
                title: const Text('쇼룸을 삭제할까요?'),
                content: Text('‘${story.title}’ 글을 삭제하면 다시 복구할 수 없어요.'),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('취소'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: const Text('삭제'),
                  ),
                ],
              ),
        ) ??
        false;
    if (!confirmed || !mounted) return;

    await ref.read(showroomStoryUseCaseProvider).deleteStory(story.id);
    if (!mounted) return;
    ref.read(deletedShowroomIdsProvider.notifier).markDeleted(story.id);
    ref.read(hotShowroomSliderVm.notifier).removeShowroom(story.id);
    ref.invalidate(showroomStoryProvider(story.id));
    ref.invalidate(myShowroomStoriesProvider(authorUserId));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('쇼룸을 삭제했어요')));
  }
}

class _MyShowroomHeader extends StatelessWidget {
  const _MyShowroomHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: <Widget>[
          const Text(
            '내가 쓴 쇼룸',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const Spacer(),
          const Text(
            '최신 작성순',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

enum _CardAction { edit, delete }

/// 쇼룸 탭 인기 카드와 같은 룩북 카드. 오른쪽 위 메뉴에서 수정·삭제한다.
class _MyShowroomCard extends StatelessWidget {
  const _MyShowroomCard({
    required this.story,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final ShowroomStoryModel story;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static const Color _soft = Color(0xE6FFFFFF);
  static const Color _muted = Color(0xCCFFFFFF);

  @override
  Widget build(BuildContext context) {
    final DateTime? createdAt = story.createdAt;
    return Material(
      color: AppColors.imagePlaceholder,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            AppNetworkImage(url: story.thumbnailUrl),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 120,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: <Color>[
                      Colors.black.withValues(alpha: 0.66),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: _CardMenu(onEdit: onEdit, onDelete: onDelete),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (story.themeName.trim().isNotEmpty) ...<Widget>[
                    Text(
                      story.themeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.2,
                        color: _soft,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    story.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      height: 1.25,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      if (createdAt != null)
                        Expanded(
                          child: Text(
                            '${_formatDate(createdAt)} 작성',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                              color: _muted,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      const Icon(Icons.favorite, size: 13, color: _muted),
                      const SizedBox(width: 3),
                      Text(
                        showroomCompactCount(story.likeCount),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.2,
                          color: _muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${date.year}.${two(date.month)}.${two(date.day)}';
  }
}

class _CardMenu extends StatelessWidget {
  const _CardMenu({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_CardAction>(
      tooltip: '쇼룸 관리',
      position: PopupMenuPosition.under,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (_CardAction action) {
        switch (action) {
          case _CardAction.edit:
            onEdit();
          case _CardAction.delete:
            onDelete();
        }
      },
      itemBuilder:
          (BuildContext context) => const <PopupMenuEntry<_CardAction>>[
            PopupMenuItem<_CardAction>(
              value: _CardAction.edit,
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                  SizedBox(width: 10),
                  Text('수정'),
                ],
              ),
            ),
            PopupMenuItem<_CardAction>(
              value: _CardAction.delete,
              child: Row(
                children: <Widget>[
                  Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                  SizedBox(width: 10),
                  Text('삭제', style: TextStyle(color: AppColors.error)),
                ],
              ),
            ),
          ],
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.32),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.more_horiz, size: 22, color: Colors.white),
      ),
    );
  }
}
