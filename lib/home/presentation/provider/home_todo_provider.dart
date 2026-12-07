import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/home/data/source/home_todo_store.dart';
import 'package:interiorapp_flutter_client/home/domain/home_agenda.dart';
import 'package:interiorapp_flutter_client/home/domain/home_todo.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_task_check_provider.dart';

final homeTodoStoreProvider = Provider<HomeTodoStore>((Ref ref) {
  return HomeTodoStore();
});

/// 고객이 날짜에 적어 둔 할 일 목록.
///
/// 처음엔 빈 목록으로 그리고, 기기에서 읽어 오면 채운다. 읽기 전에 고친 것은
/// 읽어 온 목록과 합쳐 다시 저장한다. 바뀔 때마다 기기에 쓴다.
class HomeTodoNotifier extends Notifier<List<HomeTodo>> {
  bool _loaded = false;
  bool _dirty = false;

  @override
  List<HomeTodo> build() {
    unawaited(_load());
    return const <HomeTodo>[];
  }

  Future<void> _load() async {
    List<HomeTodo> stored;
    try {
      stored = await ref.read(homeTodoStoreProvider).readTodos();
    } catch (_) {
      stored = const <HomeTodo>[];
    }
    if (!ref.mounted) return;
    final Set<String> mine = state.map((HomeTodo todo) => todo.id).toSet();
    state = <HomeTodo>[
      for (final HomeTodo todo in stored)
        if (!mine.contains(todo.id)) todo,
      ...state,
    ];
    _loaded = true;
    if (_dirty) _save();
  }

  HomeTodo add({
    required String title,
    required DateTime day,
    String projectId = '',
  }) {
    final DateTime now = DateTime.now();
    final HomeTodo todo = HomeTodo(
      id: 'todo_${now.microsecondsSinceEpoch}',
      title: title.trim(),
      day: day,
      projectId: projectId,
      createdAt: now,
    );
    _set(<HomeTodo>[...state, todo]);
    return todo;
  }

  void edit(String id, {String? title, DateTime? day, String? projectId}) {
    _set(<HomeTodo>[
      for (final HomeTodo todo in state)
        if (todo.id == id)
          todo.copyWith(title: title?.trim(), day: day, projectId: projectId)
        else
          todo,
    ]);
  }

  void toggle(String id) {
    _set(<HomeTodo>[
      for (final HomeTodo todo in state)
        if (todo.id == id) todo.copyWith(done: !todo.done) else todo,
    ]);
  }

  /// 지운 할 일을 돌려준다. 되살릴 때 [restore]에 넘긴다.
  HomeTodo? remove(String id) {
    HomeTodo? removed;
    final List<HomeTodo> next = <HomeTodo>[];
    for (final HomeTodo todo in state) {
      if (todo.id == id) {
        removed = todo;
      } else {
        next.add(todo);
      }
    }
    if (removed != null) _set(next);
    return removed;
  }

  void restore(HomeTodo todo) {
    if (state.any((HomeTodo e) => e.id == todo.id)) return;
    _set(<HomeTodo>[...state, todo]);
  }

  void _set(List<HomeTodo> next) {
    state = next;
    _dirty = true;
    if (_loaded) _save();
  }

  void _save() {
    unawaited(
      ref
          .read(homeTodoStoreProvider)
          .writeTodos(state)
          .catchError((Object _) {}),
    );
  }
}

final homeTodoProvider = NotifierProvider<HomeTodoNotifier, List<HomeTodo>>(
  HomeTodoNotifier.new,
);

/// 내 할 일이든 현장 할 일이든 체크를 뒤집는다.
/// 서버가 마쳤다고 알린 현장 할 일은 바꾸지 않는다.
void toggleHomeTask(WidgetRef ref, HomePiece piece) {
  final String? todoId = piece.todoId;
  if (todoId != null) {
    ref.read(homeTodoProvider.notifier).toggle(todoId);
    return;
  }
  if (piece.settled) return;
  ref.read(homeTaskCheckProvider.notifier).toggle(piece.id);
}
