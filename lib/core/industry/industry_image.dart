import 'package:interiorapp_flutter_client/core/industry/industry_catalog.dart';

/// 업종 이미지가 들어 있는 곳. 파일 이름은 `wapll_{imageKey}.webp`다.
///
/// 새 업종 이미지를 쓰려면 이 폴더에 파일을 넣고,
/// [industryCategories]에서 그 업종의 imageKey만 채우면 된다.
const String _industryImageDir = 'assets/images/app_images';

/// 이미지 이름으로 에셋 경로를 만든다.
String industryImageAsset(String imageKey) =>
    '$_industryImageDir/wapll_$imageKey.webp';

/// 저장된 업종 글에 맞는 이미지 경로. 이미지가 정해지지 않은 업종이면 null.
String? industryImageFor(String industry) {
  final String? key = industryImageKey(industry);
  return key == null ? null : industryImageAsset(key);
}

/// 저장된 업종 글에서 이미지 이름을 찾는다. 못 찾으면 null.
///
/// 순서: 세부업종 이름 → 대분류 이름 → 세부업종 이름의 한 마디(예: '카페').
/// '한식 · 보조 카페'처럼 보조 업종이 붙어 있으면 앞의 주 업종만 본다.
String? industryImageKey(String industry) {
  final String primary = industry.split(' · ').first.trim();
  if (primary.isEmpty) return null;

  for (final IndustryCategory category in industryCategories) {
    for (final IndustryDetail detail in category.details) {
      if (detail.name == primary) return detail.imageKey ?? category.imageKey;
    }
  }
  for (final IndustryCategory category in industryCategories) {
    if (category.name == primary) return category.imageKey;
  }
  for (final IndustryCategory category in industryCategories) {
    for (final IndustryDetail detail in category.details) {
      if (detail.name.split('·').contains(primary)) {
        return detail.imageKey ?? category.imageKey;
      }
    }
  }
  return null;
}
