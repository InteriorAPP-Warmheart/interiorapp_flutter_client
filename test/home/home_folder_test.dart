import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/home/domain/home_agenda.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_agenda_provider.dart';
import 'package:interiorapp_flutter_client/home/ui/widget/home_folder.dart';
import 'package:shared_preferences/shared_preferences.dart';

HomePiece _piece(
  int i,
  HomeCollectionKind kind, {
  HomePieceOpen open = HomePieceOpen.project,
}) {
  return HomePiece(
    id: '$kind-$i',
    day: DateTime(2026, 12, 7),
    projectId: 'p$i',
    placeName: '자리야 주방 $i',
    title: kind == HomeCollectionKind.trade ? '목공 $i' : '작업 공간 비우기 $i',
    note: kind == HomeCollectionKind.trade ? '' : '목공',
    kind: kind,
    open: open,
  );
}

HomeCollection _collection(HomeCollectionKind kind, int count) {
  return HomeCollection(
    kind: kind,
    label: kind == HomeCollectionKind.trade ? '공정' : '내 할 일',
    pieces: <HomePiece>[
      for (int i = 0; i < count; i++)
        _piece(
          i,
          kind,
          open: i == 0 ? HomePieceOpen.estimate : HomePieceOpen.project,
        ),
    ],
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('홈의 묶음은 건수와 상관없이 같은 높이로 넘치지 않고 그린다', (WidgetTester tester) async {
    phone(tester);
    for (final int count in <int>[0, 1, 3, 5]) {
      final List<Size> sizes = <Size>[];
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: HomeFolderCard(
                        collection: _collection(
                          HomeCollectionKind.trade,
                          count,
                        ),
                        fontScale: 1,
                        onTap: () {},
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: HomeFolderCard(
                        collection: _collection(HomeCollectionKind.task, count),
                        fontScale: 1,
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: '$count건');
      for (final Element card in find.byType(HomeFolderCard).evaluate()) {
        sizes.add(card.size!);
      }
      expect(sizes[0].height, sizes[1].height);
    }
  });

  testWidgets('펼친 묶음에서 할 일을 체크하면 진행률이 오르고, 카드를 누르면 그 건을 돌려준다', (
    WidgetTester tester,
  ) async {
    phone(tester);
    HomePiece? picked;
    final DateTime today = DateTime(2026, 12, 7);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeAgendaProvider.overrideWithValue(
            HomeAgenda(
              today: today,
              days: <DateTime>[
                for (int i = 0; i < 4; i++) today.add(Duration(days: i)),
              ],
              pieces: _collection(HomeCollectionKind.task, 3).pieces,
            ),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () async {
                      picked = await showHomeFolder(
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

    expect(tester.takeException(), isNull);
    expect(find.text('오늘 · 12월 7일 월요일'), findsOneWidget);
    expect(find.text('내 할 일 3건'), findsOneWidget);
    expect(find.text('0 / 3 마침'), findsOneWidget);
    expect(find.text('자리야 주방 0 · 목공 · 견적서'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.check_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('1 / 3 마침'), findsOneWidget);

    await tester.tap(find.text('작업 공간 비우기 1'));
    await tester.pumpAndSettle();
    expect(picked?.id, '${HomeCollectionKind.task}-1');
  });
}
