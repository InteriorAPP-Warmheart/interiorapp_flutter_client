import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/payment_schedule.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/space_project.dart';
import 'package:interiorapp_flutter_client/core/widget/calendar/app_calendar_date.dart';
import 'package:interiorapp_flutter_client/home/data/model/home_todo_model.dart';
import 'package:interiorapp_flutter_client/home/domain/home_agenda.dart';
import 'package:interiorapp_flutter_client/home/domain/home_todo.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_agenda_provider.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_task_check_provider.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_todo_provider.dart';
import 'package:interiorapp_flutter_client/home/ui/widget/home_folder.dart';
import 'package:shared_preferences/shared_preferences.dart';

final DateTime _now = DateTime(2026, 12, 7, 9);

HomeTodo _todo(String id, DateTime day, {bool done = false}) {
  return HomeTodo(
    id: id,
    title: '할 일 $id',
    day: day,
    createdAt: _now,
    done: done,
  );
}

HomeAgenda _agenda(List<HomeTodo> todos) {
  return homeAgenda(
    projects: const [],
    progressOf: (_) => null,
    schedule: const [],
    todos: todos,
    now: _now,
  );
}

/// 현장 데이터 없이 내 할 일만으로 짠 일정. 네트워크 사진을 부르지 않는다.
final _todosOnly = homeAgendaProvider.overrideWith((Ref ref) {
  return homeAgenda(
    projects: const [],
    progressOf: (_) => null,
    schedule: const [],
    todos: ref.watch(homeTodoProvider),
    now: DateTime.now(),
  );
});

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('일정에 들어가는 내 할 일', () {
    test('그날의 내 할 일은 할 일 묶음에서 현장 할 일보다 앞에 온다', () {
      final HomeAgenda agenda = _agenda(<HomeTodo>[
        _todo('a', _now),
        _todo('b', _now.add(const Duration(days: 2))),
      ]);
      final HomeCollection today = agenda.collectionsOn(agenda.today).last;
      expect(today.kind, HomeCollectionKind.task);
      expect(today.pieces.single.todoId, 'a');
      expect(today.pieces.single.open, HomePieceOpen.todo);
      expect(agenda.countOn(agenda.days[2]), 1);
    });

    test('지난날 못 마친 할 일은 오늘로 넘어오고, 마친 것과 나흘 뒤 것은 빠진다', () {
      final HomeAgenda agenda = _agenda(<HomeTodo>[
        _todo('late', DateTime(2026, 12, 5)),
        _todo('old-done', DateTime(2026, 12, 5), done: true),
        _todo('far', DateTime(2026, 12, 20)),
      ]);
      final List<HomePiece> pieces = agenda.pieces;
      expect(pieces.map((HomePiece p) => p.todoId), <String>['late']);
      expect(appCalendarSameDay(pieces.single.day, agenda.today), isTrue);
      expect(pieces.single.note, '12월 5일부터 남음');
    });

    test('넘어온 할 일은 그날 할 일보다 앞에 온다', () {
      final HomeAgenda agenda = _agenda(<HomeTodo>[
        _todo('today', _now),
        _todo('late', DateTime(2026, 12, 6)),
      ]);
      expect(agenda.pieces.map((HomePiece p) => p.todoId), <String>[
        'late',
        'today',
      ]);
    });

    test('마친 내 할 일은 체크된 것으로 본다', () {
      final HomeAgenda agenda = _agenda(<HomeTodo>[
        _todo('a', _now, done: true),
      ]);
      expect(homeTaskDone(agenda.pieces.single, <String>{}), isTrue);
    });
  });

  test('저장 모양은 되읽히고, 망가진 항목은 건너뛴다', () {
    final HomeTodo todo = _todo('a', _now).copyWith(projectId: 'p1');
    final List<HomeTodo> read = HomeTodoModel.listFromJson(<Object?>[
      HomeTodoModel.toJson(todo),
      <String, Object?>{'id': 'broken'},
      'nope',
    ]);
    expect(read, hasLength(1));
    expect(read.single.id, 'a');
    expect(read.single.projectId, 'p1');
    expect(appCalendarSameDay(read.single.day, _now), isTrue);
  });

  test('적고 체크한 할 일은 기기에 남아 다시 열어도 그대로다', () async {
    final ProviderContainer first = ProviderContainer();
    first.read(homeTodoProvider);
    first.read(homeTaskCheckProvider);
    await _flush();
    final HomeTodo added = first
        .read(homeTodoProvider.notifier)
        .add(title: '  타일 고르기 ', day: _now);
    first.read(homeTodoProvider.notifier).toggle(added.id);
    first.read(homeTaskCheckProvider.notifier).toggle('doc-p1');
    await _flush();
    first.dispose();

    final ProviderContainer second = ProviderContainer();
    addTearDown(second.dispose);
    second.read(homeTodoProvider);
    second.read(homeTaskCheckProvider);
    await _flush();
    await _flush();
    final HomeTodo restored = second.read(homeTodoProvider).single;
    expect(restored.title, '타일 고르기');
    expect(restored.done, isTrue);
    expect(second.read(homeTaskCheckProvider), <String>{'doc-p1'});
  });

  testWidgets('펼친 할 일에서 적고, 체크하고, 고치고, 지운다', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final DateTime today = appCalendarDate(DateTime.now());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [_todosOnly],
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () {
                      showHomeFolder(
                        context: context,
                        kind: HomeCollectionKind.task,
                        day: today,
                        dayLabel: '오늘',
                      );
                    },
                    child: const Text('열기'),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    expect(find.text('이날 적어 둔 할 일이 없어요'), findsOneWidget);

    // 적기
    await tester.tap(find.text('추가'));
    await tester.pumpAndSettle();
    expect(find.text('할 일 적기'), findsWidgets);
    await tester.enterText(find.byType(TextField), '타일 색 알려 주기');
    await tester.pump();
    await tester.tap(find.text('적어 두기'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('내 할 일 1건'), findsOneWidget);
    expect(find.text('타일 색 알려 주기'), findsOneWidget);
    expect(find.text('직접 적은 할 일'), findsOneWidget);

    // 체크
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    expect(find.text('1 / 1 마침'), findsOneWidget);

    // 고치기: 날짜를 내일로 옮기면 오늘 묶음에서 빠진다
    await tester.tap(find.text('타일 색 알려 주기'));
    await tester.pumpAndSettle();
    expect(find.text('할 일 고치기'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '타일 색 정하기');
    await tester.tap(find.text('내일'));
    await tester.pump();
    await tester.tap(find.text('고치기'));
    await tester.pumpAndSettle();
    expect(find.text('이날 적어 둔 할 일이 없어요'), findsOneWidget);

    // 다시 오늘로 적고 지우기
    await tester.tap(find.text('할 일 적기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '자재 사진 보내기');
    await tester.pump();
    await tester.tap(find.text('적어 두기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('자재 사진 보내기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('지우기'));
    await tester.pumpAndSettle();
    expect(find.text('자재 사진 보내기'), findsNothing);
    expect(find.text('이날 적어 둔 할 일이 없어요'), findsOneWidget);
  });

  test('계약 때 정한 결제일이 그날의 내 할 일에 들어간다', () {
    final HomeAgenda agenda = homeAgenda(
      projects: <SpaceProject>[
        SpaceProject(
          id: 'p1',
          placeName: '성수동 카페',
          statusLabel: '공사 진행중',
          nextAction: '',
          phase: SpacePhase.construction,
          imageUrl: '',
          completed: false,
          payments: <PaymentRound>[
            PaymentRound(
              name: '선납금',
              percent: 50,
              dueDate: DateTime(2026, 11, 26),
              paid: true,
            ),
            PaymentRound(
              name: '중도금',
              percent: 40,
              dueDate: DateTime(2026, 12, 9),
            ),
            PaymentRound(
              name: '잔금',
              percent: 10,
              dueDate: DateTime(2026, 12, 23),
            ),
          ],
        ),
      ],
      progressOf: (_) => null,
      schedule: const [],
      now: _now,
    );

    final List<HomePiece> pays = <HomePiece>[
      for (final HomePiece piece in agenda.pieces)
        if (piece.id.startsWith('pay-')) piece,
    ];
    expect(pays, hasLength(1));
    expect(pays.single.title, '중도금 결제일');
    expect(pays.single.day, DateTime(2026, 12, 9));
    expect(pays.single.kind, HomeCollectionKind.task);
    expect(pays.single.note, '공사비의 40%');
    // 공정 칸에는 결제일이 들어가지 않는다.
    expect(
      agenda.pieces.where(
        (HomePiece piece) => piece.kind == HomeCollectionKind.trade,
      ),
      isEmpty,
    );
  });
}
