import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/home/domain/home_agenda.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_todo_provider.dart';

/// 현장 할 일에 고객이 직접 남긴 체크. 기기에 남겨 다시 열어도 그대로다.
///
/// 서버가 일을 마쳤다고 보내면 [HomePiece.settled]가 켜지고, 그때도 같은
/// 칸이 체크된다. 고객이 쓴 할 일의 체크는 [HomeTodo.done]에 있다.
class HomeTaskCheckNotifier extends Notifier<Set<String>> {
  bool _loaded = false;
  bool _dirty = false;

  @override
  Set<String> build() {
    unawaited(_load());
    return <String>{};
  }

  Future<void> _load() async {
    Set<String> stored;
    try {
      stored = await ref.read(homeTodoStoreProvider).readChecks();
    } catch (_) {
      stored = <String>{};
    }
    if (!ref.mounted) return;
    // 읽기 전에 누른 체크가 있으면 그쪽이 최신이다.
    if (!_dirty) state = stored;
    _loaded = true;
    if (_dirty) _save();
  }

  void toggle(String id) {
    final Set<String> next = <String>{...state};
    if (!next.add(id)) next.remove(id);
    state = next;
    _dirty = true;
    if (_loaded) _save();
  }

  void _save() {
    unawaited(
      ref
          .read(homeTodoStoreProvider)
          .writeChecks(state)
          .catchError((Object _) {}),
    );
  }
}

final homeTaskCheckProvider =
    NotifierProvider<HomeTaskCheckNotifier, Set<String>>(
      HomeTaskCheckNotifier.new,
    );

bool homeTaskDone(HomePiece piece, Set<String> checked) {
  return piece.settled || piece.todoDone || checked.contains(piece.id);
}
