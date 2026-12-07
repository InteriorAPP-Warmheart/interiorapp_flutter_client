import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/mypage/data/model/saved_content_model.dart';
import 'package:interiorapp_flutter_client/mypage/presentation/provider/mypage_provider.dart';
import 'package:interiorapp_flutter_client/mypage/presentation/vm/mypage_vm.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/hot_showroom_model.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/hot_showroom_provider.dart';

class HotShowroomVmClass extends Notifier<List<HotShowroomModel>> {
  @override
  List<HotShowroomModel> build() {
    // 자동 초기 로드 (한 번만). build에서는 초기값을 직접 반환해야 합니다.
    Future.microtask(() async {
      if (state.isNotEmpty) return;
      final List<HotShowroomModel> list =
          await ref.read(hotShowroomUseCaseProvider).getHotShowroom();
      if (state.isNotEmpty) return;
      final List<SavedContentModel> saved =
          await ref.read(savedContentUseCaseProvider).getSavedContents();
      if (state.isNotEmpty) return;
      final Set<String> savedIds =
          saved.map((SavedContentModel e) => e.id).toSet();
      state = <HotShowroomModel>[
        for (final HotShowroomModel item in list)
          savedIds.contains(item.id)
              ? item.copyWith(favoriteStatus: true)
              : item,
      ];
    });
    return <HotShowroomModel>[];
  }

  Future<void> getHotShowroom() async {
    state = await ref.read(hotShowroomUseCaseProvider).getHotShowroom();
  }

  void applyEditedShowroom({
    required String id,
    required String title,
    required String thumbnailUrl,
    required String themeName,
  }) {
    if (id.isEmpty) return;
    state = <HotShowroomModel>[
      for (final HotShowroomModel item in state)
        if (item.id != id)
          item
        else
          item.copyWith(
            title: title.trim().isEmpty ? item.title : title.trim(),
            thumbnailUrl:
                thumbnailUrl.trim().isEmpty
                    ? item.thumbnailUrl
                    : thumbnailUrl.trim(),
            themeName:
                themeName.trim().isEmpty ? item.themeName : themeName.trim(),
          ),
    ];
  }

  void removeShowroom(String id) {
    if (id.isEmpty) return;
    state = <HotShowroomModel>[
      for (final HotShowroomModel item in state)
        if (item.id != id) item,
    ];
  }

  void addShowroom(HotShowroomModel showroom) {
    state = <HotShowroomModel>[
      showroom,
      for (final HotShowroomModel item in state)
        if (item.id != showroom.id) item,
    ];
  }

  Future<void> toggleFavoriteByIndex(String id) async {
    if (id.isEmpty) return;
    // 낙관적 업데이트
    final prevList = state;
    final optimistic = [
      for (final it in prevList)
        it.id == id ? it.copyWith(favoriteStatus: !it.favoriteStatus) : it,
    ];
    state = optimistic;
    try {
      final data = await ref
          .read(hotShowroomUseCaseProvider)
          .updateFavoriteStatus(id);
      // 서버 결과를 기존 스냅샷(prevList)을 기준으로 반영하여 중간 리프레시로 인한 되돌림 방지
      state = [for (final it in prevList) it.id == id ? data : it];
      if (data.id != id) return;
      final SavedContentVm saved = ref.read(savedContentVmProvider.notifier);
      if (data.favoriteStatus) {
        await saved.saveShowroom(
          id: data.id,
          thumbnailUrl: data.thumbnailUrl,
          title: data.title,
          category: data.themeName,
          authorName: data.userName,
          place: data.city,
        );
      } else {
        await saved.remove(data.id);
      }
    } catch (_) {
      state = prevList;
    }
  }
}

class HotShowroomIndex extends Notifier<int> {
  @override
  int build() => 0;
  void changeIndex(int value) => state = value;
}
