import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/build_provider.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/process_schedule_provider.dart';
import 'package:interiorapp_flutter_client/home/domain/home_agenda.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_todo_provider.dart';

/// 홈의 나흘치 공정과 할 일. 현장, 공정표, 내 할 일 중 하나만 바뀌어도 다시 짠다.
/// 홈 칸과 펼친 시트가 같은 값을 보므로, 시트를 연 채 할 일을 고쳐도 바로 맞는다.
final homeAgendaProvider = Provider<HomeAgenda>((Ref ref) {
  final board = ref.watch(spaceBoardProvider);
  return homeAgenda(
    projects: [...board.received, ...board.ongoing],
    progressOf: board.constructionFor,
    schedule: ref.watch(processScheduleProvider),
    todos: ref.watch(homeTodoProvider),
    now: DateTime.now(),
  );
});
