import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/hot_showroom_model.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/hot_showroom_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_story_provider.dart';

/// 프로필에 보여 줄, 그 사람이 쓴 쇼룸. 최근 글이 위로 온다.
final showroomMemberPostsProvider =
    Provider.family<List<HotShowroomModel>, String>((ref, name) {
      final Set<String> deleted = ref.watch(deletedShowroomIdsProvider);
      return showroomPostsBy(ref.watch(hotShowroomSliderVm), name)
          .where((HotShowroomModel item) => !deleted.contains(item.id))
          .toList(growable: false);
    });

List<HotShowroomModel> showroomPostsBy(
  List<HotShowroomModel> listed,
  String name,
) {
  final String key = name.trim();
  if (key.isEmpty) return const <HotShowroomModel>[];
  final List<HotShowroomModel> posts =
      listed
          .where((HotShowroomModel item) => item.userName.trim() == key)
          .toList();
  posts.sort(
    (HotShowroomModel a, HotShowroomModel b) =>
        b.publishedAt.compareTo(a.publishedAt),
  );
  return posts;
}
