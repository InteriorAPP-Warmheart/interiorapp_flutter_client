import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/construction_progress.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/site_photo_library_screen.dart';

/// 한 달 동안 하루 8장씩, 구역 넷에 공정 둘을 번갈아 올린다.
List<PublicSitePhoto> monthOfPhotos() {
  const List<String> areas = <String>['홀', '주방', '창가', '외관'];
  const List<String> trades = <String>['목공', '전기'];
  return <PublicSitePhoto>[
    for (int day = 30; day >= 1; day--)
      for (int i = 0; i < 8; i++)
        PublicSitePhoto(
          imageUrl: 'photo-$day-$i',
          area: areas[(day + i ~/ 3) % areas.length],
          trade: trades[day % trades.length],
          takenOn: '11월 $day일',
          status: i == 7 ? SitePhotoStatus.underway : SitePhotoStatus.done,
        ),
  ];
}

Future<void> pumpLibrary(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(home: SitePhotoLibraryScreen(photos: monthOfPhotos())),
  );
  await tester.pump();
}

void main() {
  testWidgets('한 달치 사진은 날짜별로 묶이고 최근 날이 먼저 나온다', (
    WidgetTester tester,
  ) async {
    await pumpLibrary(tester);
    expect(find.textContaining('240장 · 30일'), findsOneWidget);
    expect(find.textContaining('11월 30일'), findsWidgets);
    expect(find.textContaining('11월 1일'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('날짜로 이동하면 그 날 묶음이 맨 위에 온다', (WidgetTester tester) async {
    await pumpLibrary(tester);
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('11월 3일'), findsWidgets);
    expect(find.textContaining('11월 30일'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('완료만 고르면 작업 중 사진은 빠진다', (WidgetTester tester) async {
    await pumpLibrary(tester);
    await tester.tap(find.text('완료만'));
    await tester.pump();
    expect(find.textContaining('210장 · 30일'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
