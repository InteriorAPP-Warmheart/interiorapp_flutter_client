import 'package:interiorapp_flutter_client/showroom/data/model/showroom_story_model.dart';

abstract class ShowroomStoryRepository {
  Future<ShowroomStoryModel?> getStory(String id);

  Future<List<ShowroomStoryModel>> getMyStories(String authorUserId);

  Future<void> saveStory(ShowroomStoryModel story);

  Future<void> deleteStory(String id);
}
