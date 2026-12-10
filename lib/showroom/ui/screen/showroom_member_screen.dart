import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text_fit.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/hot_showroom_model.dart';
import 'package:interiorapp_flutter_client/showroom/domain/entity/showroom_member.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_member_provider.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_font_scale.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

const String showroomMemberPath = '/showroom-member';

/// 댓글이나 글쓴이를 누르면 그 사람의 프로필을 연다.
void openShowroomMember(BuildContext context, ShowroomMember member) {
  final String name = member.name.trim();
  if (name.isEmpty) return;
  final String photo = member.photoUrl.trim();
  context.push(
    Uri(
      path: showroomMemberPath,
      queryParameters: <String, String>{
        'name': name,
        if (photo.isNotEmpty) 'photo': photo,
      },
    ).toString(),
  );
}

ShowroomMember showroomMemberFromQuery(Map<String, String> query) {
  return ShowroomMember(
    name: query['name'] ?? '',
    photoUrl: query['photo'] ?? '',
  );
}

/// 쇼룸 커뮤니티의 프로필. 사진, 이름, 그 사람이 쓴 쇼룸을 보여 준다.
class ShowroomMemberScreen extends ConsumerWidget {
  const ShowroomMemberScreen({super.key, required this.member});

  final ShowroomMember member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String name = member.name.trim();
    final List<HotShowroomModel> posts = ref.watch(
      showroomMemberPostsProvider(name),
    );
    final String photo =
        member.photoUrl.trim().isNotEmpty
            ? member.photoUrl.trim()
            : posts
                    .map((HotShowroomModel item) => item.userProfileUrl.trim())
                    .where((String url) => url.isNotEmpty)
                    .firstOrNull ??
                '';
    var likes = 0;
    var comments = 0;
    for (final HotShowroomModel post in posts) {
      likes += post.likeCount;
      comments += post.commentCount;
    }
    final EdgeInsets inset = ResponsiveSize.textInset(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: ResponsiveSize.appBarHeight(context),
        title: const AppText('프로필'),
      ),
      body: ShowroomFontScale(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(inset.left, 8, inset.right, 0),
              sliver: SliverToBoxAdapter(
                child: _ProfileCard(
                  name: name,
                  photoUrl: photo,
                  posts: posts.length,
                  likes: likes,
                  comments: comments,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(inset.left, 28, inset.right, 14),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    AppText(
                      '작성한 쇼룸',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    AppText(
                      '${posts.length}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (posts.isEmpty)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(inset.left, 0, inset.right, 0),
                sliver: SliverToBoxAdapter(child: _NoPosts(name: name)),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  inset.left,
                  0,
                  inset.right,
                  32 + MediaQuery.paddingOf(context).bottom,
                ),
                sliver: SliverList.separated(
                  itemCount: (posts.length + 1) ~/ 2,
                  separatorBuilder:
                      (BuildContext context, int index) =>
                          const SizedBox(height: 20),
                  itemBuilder: (BuildContext context, int row) {
                    final int left = row * 2;
                    final int right = left + 1;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _PostTile(post: posts[left])),
                        const SizedBox(width: 12),
                        Expanded(
                          child:
                              right < posts.length
                                  ? _PostTile(post: posts[right])
                                  : const SizedBox.shrink(),
                        ),
                      ],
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

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.photoUrl,
    required this.posts,
    required this.likes,
    required this.comments,
  });

  final String name;
  final String photoUrl;
  final int posts;
  final int likes;
  final int comments;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ShowroomMemberAvatar(url: photoUrl, size: 64),
                const SizedBox(width: 16),
                Expanded(
                  child: AppText(
                    name,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      height: 1.3,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Divider(height: 1, thickness: 0.7, color: AppColors.border),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _Stat(value: posts, label: '쇼룸')),
                const _StatDivider(),
                Expanded(child: _Stat(value: likes, label: '받은 좋아요')),
                const _StatDivider(),
                Expanded(child: _Stat(value: comments, label: '받은 댓글')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppText(
          _count(value),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        FitLabel(
          alignment: Alignment.center,
          child: AppText(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 0.7,
      height: 28,
      child: ColoredBox(color: AppColors.border),
    );
  }
}

class _NoPosts extends StatelessWidget {
  const _NoPosts({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
        child: Column(
          children: [
            Icon(
              Icons.home_work_outlined,
              size: 36,
              color: AppColors.textSecondary.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            AppText(
              '아직 올린 쇼룸이 없어요',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            AppText(
              '$name님이 쇼룸을 올리면 여기에 모여요',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostTile extends StatelessWidget {
  const _PostTile({required this.post});

  final HotShowroomModel post;

  @override
  Widget build(BuildContext context) {
    final String meta = <String>[
      post.themeName.trim(),
      post.city.trim(),
    ].where((String part) => part.isNotEmpty).join(' · ');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/showroom/${Uri.encodeComponent(post.id)}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 1,
              child: AppNetworkImage(url: post.thumbnailUrl),
            ),
          ),
          const SizedBox(height: 10),
          AppText(
            post.title,
            maxLines: AppTextFit.nameLines(context),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
              color: AppColors.textPrimary,
            ),
          ),
          if (meta.isNotEmpty) ...[
            const SizedBox(height: 3),
            AppText(
              meta,
              maxLines: AppTextFit.nameLines(context),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.favorite_border,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 3),
              AppText(_count(post.likeCount), style: _countStyle),
              const SizedBox(width: 10),
              Icon(
                Icons.mode_comment_outlined,
                size: 13,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 3),
              AppText(_count(post.commentCount), style: _countStyle),
            ],
          ),
        ],
      ),
    );
  }
}

TextStyle get _countStyle => TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  color: AppColors.textSecondary,
);

String _count(int value) => value > 999 ? '999+' : '$value';

/// 사진이 없으면 사람 표시를 둔 원형 프로필 사진.
class ShowroomMemberAvatar extends StatelessWidget {
  const ShowroomMemberAvatar({super.key, required this.url, this.size = 32});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final String trimmed = url.trim();
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child:
            trimmed.isEmpty
                ? ColoredBox(
                  color: AppColors.imagePlaceholder,
                  child: Icon(
                    Icons.person,
                    size: size * 0.55,
                    color: AppColors.textSecondary,
                  ),
                )
                : AppNetworkImage(url: trimmed, width: size, height: size),
      ),
    );
  }
}
