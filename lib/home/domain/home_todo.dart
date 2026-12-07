import 'package:interiorapp_flutter_client/core/widget/calendar/app_calendar_date.dart';

/// 고객이 직접 날짜에 적어 두는 할 일.
///
/// 현장에서 생기는 할 일(견적서 넘기기, 방문 참석)과 달리 고객이 쓰고,
/// 고치고, 지우고, 마쳤는지 스스로 체크한다. 현장 하나에 묶어 둘 수 있다.
class HomeTodo {
  HomeTodo({
    required this.id,
    required this.title,
    required DateTime day,
    required this.createdAt,
    this.projectId = '',
    this.done = false,
  }) : day = appCalendarDate(day);

  final String id;
  final String title;

  /// 시각 없이 날짜만 둔다.
  final DateTime day;

  /// 묶은 현장. 비어 있으면 어느 현장에도 묶이지 않은 할 일이다.
  final String projectId;
  final bool done;
  final DateTime createdAt;

  HomeTodo copyWith({
    String? title,
    DateTime? day,
    String? projectId,
    bool? done,
  }) {
    return HomeTodo(
      id: id,
      title: title ?? this.title,
      day: day ?? this.day,
      projectId: projectId ?? this.projectId,
      done: done ?? this.done,
      createdAt: createdAt,
    );
  }
}
