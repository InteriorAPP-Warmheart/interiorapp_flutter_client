import 'package:interiorapp_flutter_client/build/domain/entity/construction_progress.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/space_project.dart';

/// 내공간의 상담, 저장한 입지, 진행 현장.
abstract class SpaceRepository {
  static const int maxTrades = 2;

  List<PrepRecord> get consults;
  List<TradeCandidate> get trades;
  List<SpaceProject> get received;
  List<SpaceProject> get ongoing;
  List<SpaceProject> get finished;

  ConstructionProgress? constructionFor(String projectId);
  PrepRecord? recordFor(String projectId);
  SpaceProject? projectForRecord(String recordId);
  SpaceProject? find(String id);

  SpaceProject receiveConsult(PrepRecord record);
  void saveConsult(PrepRecord record);
  void saveTrade(TradeCandidate candidate);

  /// 공간 표지 사진을 바꾼다. 빈 문자열이면 업종 이미지로 돌아간다.
  void updateProjectImage(String projectId, String photo);

  /// 아직 접수하지 않은 상담 준비와 저장한 입지만 지운다.
  void deleteConsult(String recordId);
  void deleteTrade(String candidateId);
}
