import 'package:interiorapp_flutter_client/home/domain/home_todo.dart';

/// 기기에 남기는 [HomeTodo]의 모양.
abstract final class HomeTodoModel {
  static Map<String, Object?> toJson(HomeTodo todo) {
    return <String, Object?>{
      'id': todo.id,
      'title': todo.title,
      'day': _dayKey(todo.day),
      'projectId': todo.projectId,
      'done': todo.done,
      'createdAt': todo.createdAt.toIso8601String(),
    };
  }

  /// 읽지 못하는 항목은 건너뛴다. 저장 모양이 바뀌어도 나머지는 살린다.
  static List<HomeTodo> listFromJson(Object? raw) {
    if (raw is! List) return <HomeTodo>[];
    final List<HomeTodo> todos = <HomeTodo>[];
    for (final Object? item in raw) {
      final HomeTodo? todo = fromJson(item);
      if (todo != null) todos.add(todo);
    }
    return todos;
  }

  static HomeTodo? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? id = raw['id'];
    final Object? title = raw['title'];
    final DateTime? day = DateTime.tryParse('${raw['day']}');
    if (id is! String || id.isEmpty || title is! String || day == null) {
      return null;
    }
    final Object? projectId = raw['projectId'];
    return HomeTodo(
      id: id,
      title: title,
      day: day,
      projectId: projectId is String ? projectId : '',
      done: raw['done'] == true,
      createdAt: DateTime.tryParse('${raw['createdAt']}') ?? day,
    );
  }

  static String _dayKey(DateTime day) {
    final String month = day.month.toString().padLeft(2, '0');
    final String date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }
}
