import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/showroom/data/model/showroom_story_model.dart';
import 'package:interiorapp_flutter_client/showroom/data/source/showroom_story_api.dart';

void main() {
  group('ShowroomStoryApi', () {
    late ShowroomStoryApi api;
    late ShowroomStoryModel testStory;

    setUp(() {
      api = ShowroomStoryApi();
      testStory = const ShowroomStoryModel(
        id: 'my-showroom-api-test',
        title: '테스트 쇼룸',
        themeName: '',
        thumbnailUrl: '',
        userName: '테스트 사용자',
        authorUserId: 'user-001',
        userProfileUrl: '',
        likeCount: 0,
        favoriteStatus: false,
      );
    });

    tearDown(() async {
      await api.deleteStory(testStory.id);
    });

    test(
      'returns only the current author’s stories and deletes a story',
      () async {
        await api.saveStory(testStory);

        final List<ShowroomStoryModel> stories = await api.getMyStories(
          'user-001',
        );

        expect(
          stories.map((ShowroomStoryModel story) => story.id),
          contains(testStory.id),
        );
        expect(await api.getMyStories('unknown-user'), isEmpty);

        await api.deleteStory(testStory.id);

        expect(await api.getStory(testStory.id), isNull);
        expect(
          (await api.getMyStories(
            'user-001',
          )).map((ShowroomStoryModel story) => story.id),
          isNot(contains(testStory.id)),
        );
      },
    );
  });
}
