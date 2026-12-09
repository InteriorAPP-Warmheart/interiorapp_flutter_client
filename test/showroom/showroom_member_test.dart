import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/hot_showroom_model.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/showroom_comment_model.dart';
import 'package:interiorapp_flutter_client/showroom/data/source/showroom_comment_api.dart';
import 'package:interiorapp_flutter_client/showroom/domain/entity/showroom_member.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/hot_showroom_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_comment_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/provider/showroom_member_provider.dart';
import 'package:interiorapp_flutter_client/showroom/presentation/vm/hot_showroom_vm.dart';
import 'package:interiorapp_flutter_client/showroom/ui/screen/showroom_member_screen.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_comment_section.dart';

HotShowroomModel _post(
  String id,
  String user, {
  required String published,
  int likes = 10,
  int comments = 2,
}) {
  return HotShowroomModel(
    id: id,
    thumbnailUrl: 'assets/images/showroom/01.jpg',
    title: '$id 제목',
    themeName: '모던',
    userName: user,
    userProfileUrl: '',
    favoriteStatus: false,
    likeCount: likes,
    commentCount: comments,
    city: '서울',
    publishedAt: DateTime.parse(published),
  );
}

final List<HotShowroomModel> _listed = <HotShowroomModel>[
  _post('old', '신짱구', published: '2026-01-01', likes: 5, comments: 1),
  _post('other', '봉미선', published: '2026-03-01'),
  _post('new', '신짱구', published: '2026-05-01', likes: 7, comments: 3),
];

class _FixedFeed extends HotShowroomVmClass {
  @override
  List<HotShowroomModel> build() => _listed;
}

class _Comments extends ShowroomCommentApi {
  _Comments(this.comments);

  final List<ShowroomCommentModel> comments;

  @override
  Future<List<ShowroomCommentModel>> fetch(String showroomId) async {
    return comments;
  }
}

ShowroomCommentModel _comment(String id, String name) {
  return ShowroomCommentModel(
    id: id,
    authorName: name,
    profileUrl: 'assets/images/showroom/02.jpg',
    body: '$name의 댓글',
    createdAt: DateTime(2026, 12, 1),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  test('프로필 글은 같은 이름의 글만 최근 순으로 모은다', () {
    final List<HotShowroomModel> posts = showroomPostsBy(_listed, ' 신짱구 ');
    expect(posts.map((HotShowroomModel p) => p.id), <String>['new', 'old']);
    expect(showroomPostsBy(_listed, ''), isEmpty);
    expect(showroomPostsBy(_listed, '김서연'), isEmpty);
  });

  test('주소 쿼리로 프로필 대상을 되살린다', () {
    final ShowroomMember member = showroomMemberFromQuery(<String, String>{
      'name': '신짱구',
      'photo': 'https://example.com/a.png',
    });
    expect(member.name, '신짱구');
    expect(member.photoUrl, 'https://example.com/a.png');
  });

  testWidgets('프로필은 이름, 합계, 작성한 쇼룸을 보여 준다', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [hotShowroomSliderVm.overrideWith(_FixedFeed.new)],
        child: const MaterialApp(
          home: ShowroomMemberScreen(member: ShowroomMember(name: '신짱구')),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('신짱구'), findsOneWidget);
    expect(find.text('12'), findsOneWidget); // 받은 좋아요 5 + 7
    expect(find.text('4'), findsOneWidget); // 받은 댓글 1 + 3
    expect(find.text('new 제목'), findsOneWidget);
    expect(find.text('old 제목'), findsOneWidget);
    expect(find.text('other 제목'), findsNothing);
    expect(
      tester.getTopLeft(find.text('new 제목')).dx,
      lessThan(tester.getTopLeft(find.text('old 제목')).dx),
    );
  });

  testWidgets('쓴 글이 없으면 빈 안내를 보여 준다', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [hotShowroomSliderVm.overrideWith(_FixedFeed.new)],
        child: const MaterialApp(
          home: ShowroomMemberScreen(member: ShowroomMember(name: '김서연')),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('아직 올린 쇼룸이 없어요'), findsOneWidget);
    expect(find.text('김서연님이 쇼룸을 올리면 여기에 모여요'), findsOneWidget);
  });

  testWidgets('댓글 작성자 이름과 사진을 누르면 그 사람의 프로필이 열린다', (tester) async {
    _phone(tester);
    final GoRouter router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder:
              (context, state) => Scaffold(
                body: ShowroomBoardWithComments(
                  showroomId: 's1',
                  authorName: '신짱구',
                  headerSlivers:
                      (int count, VoidCallback _) => const <Widget>[
                        SliverToBoxAdapter(child: SizedBox(height: 40)),
                      ],
                  leading: const <Widget>[SizedBox(height: 40)],
                ),
              ),
        ),
        GoRoute(
          path: showroomMemberPath,
          builder:
              (context, state) => ShowroomMemberScreen(
                member: showroomMemberFromQuery(state.uri.queryParameters),
              ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hotShowroomSliderVm.overrideWith(_FixedFeed.new),
          showroomCommentApiProvider.overrideWithValue(
            _Comments(<ShowroomCommentModel>[
              _comment('c1', '신짱구'),
              _comment('c2', '김서연'),
            ]),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('신짱구').first);
    await tester.pumpAndSettle();
    expect(find.text('프로필'), findsOneWidget);
    expect(find.text('new 제목'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    final Finder avatar = find.descendant(
      of: find.ancestor(of: find.text('김서연의 댓글'), matching: find.byType(Row)),
      matching: find.byType(ClipOval),
    );
    await tester.tap(avatar.first);
    await tester.pumpAndSettle();
    expect(find.text('프로필'), findsOneWidget);
    expect(find.text('김서연'), findsOneWidget);
    expect(find.text('아직 올린 쇼룸이 없어요'), findsOneWidget);
  });

  for (final bool longFirst in <bool>[true, false]) {
    testWidgets('맨 아래 버튼은 내용 끝에서 멈춘다 (긴 본문 ${longFirst ? '앞' : '뒤'})', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            showroomCommentApiProvider.overrideWithValue(
              _Comments(const <ShowroomCommentModel>[]),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ShowroomBoardWithComments(
                showroomId: 's1',
                authorName: '신짱구',
                headerSlivers:
                    (int count, VoidCallback _) => const <Widget>[
                      SliverToBoxAdapter(child: SizedBox(height: 400)),
                    ],
                leading: <Widget>[
                  if (longFirst) const SizedBox(height: 4000),
                  for (int i = 0; i < 30; i++) const SizedBox(height: 20),
                  if (!longFirst) const SizedBox(height: 4000),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
      await tester.pumpAndSettle();

      final ScrollPosition position =
          tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      expect(position.pixels, lessThanOrEqualTo(position.maxScrollExtent));
      // 마지막 내용(빈 댓글 안내)이 화면 아래 끝에 닿아 있다. 빈 화면이 아니다.
      final double last = tester.getBottomLeft(find.text('첫 댓글을 남겨 주세요')).dy;
      expect(last, closeTo(844, 1));
    });
  }

  testWidgets('글을 내리면 아래 막대가 숨고, 올리거나 끝에 닿으면 다시 보인다', (tester) async {
    _phone(tester);
    final List<bool> reported = <bool>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          showroomCommentApiProvider.overrideWithValue(
            _Comments(const <ShowroomCommentModel>[]),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: ShowroomBoardWithComments(
              showroomId: 's1',
              authorName: '신짱구',
              onChromeVisibilityChanged: reported.add,
              headerSlivers:
                  (int count, VoidCallback _) => const <Widget>[
                    SliverToBoxAdapter(child: SizedBox(height: 400)),
                  ],
              leading: const <Widget>[SizedBox(height: 4000)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    double dockTop() => tester.getTopLeft(find.text('댓글').first).dy;
    final double shown = dockTop();
    expect(shown, lessThan(844));

    // 내리면 막대가 화면 아래로 빠진다.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(dockTop(), greaterThan(844));
    expect(reported, <bool>[false]);

    // 조금 올리면 다시 올라온다.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(dockTop(), closeTo(shown, 0.5));
    expect(reported, <bool>[false, true]);

    // 다시 내려 끝에 닿으면 바로 누를 수 있게 보인다.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(dockTop(), greaterThan(844));
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -6000),
      4000,
    );
    await tester.pumpAndSettle();
    expect(dockTop(), closeTo(shown, 0.5));
  });
}
