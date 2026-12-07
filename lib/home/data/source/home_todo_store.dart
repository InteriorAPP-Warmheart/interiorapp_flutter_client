import 'dart:convert';

import 'package:interiorapp_flutter_client/home/data/model/home_todo_model.dart';
import 'package:interiorapp_flutter_client/home/domain/home_todo.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 내 할 일과, 현장 할 일에 고객이 남긴 체크를 이 기기에 둔다.
/// 서버에 할 일 API가 붙으면 이 자리를 원격 저장소로 바꾼다.
class HomeTodoStore {
  static const String _todosKey = 'home_todos';
  static const String _checksKey = 'home_task_checks';

  Future<void> _queue = Future<void>.value();

  /// 쓰기가 겹쳐도 차례대로 저장한다.
  Future<T> _run<T>(Future<T> Function() action) {
    final Future<T> result = _queue.then((_) => action());
    _queue = result.then((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<List<HomeTodo>> readTodos() {
    return _run(() async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return HomeTodoModel.listFromJson(_decode(prefs.getString(_todosKey)));
    });
  }

  Future<void> writeTodos(List<HomeTodo> todos) {
    return _run(() async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _todosKey,
        jsonEncode(todos.map(HomeTodoModel.toJson).toList()),
      );
    });
  }

  Future<Set<String>> readChecks() {
    return _run(() async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_checksKey) ?? const <String>[]).toSet();
    });
  }

  Future<void> writeChecks(Set<String> ids) {
    return _run(() async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_checksKey, ids.toList());
    });
  }

  Object? _decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }
}
