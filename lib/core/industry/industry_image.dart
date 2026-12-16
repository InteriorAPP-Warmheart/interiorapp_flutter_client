import 'package:interiorapp_flutter_client/core/industry/industry_catalog.dart';

/// 업종 이미지가 들어 있는 곳. 파일 이름은 `{imageKey}.webp`이고,
/// imageKey는 `{대분류}_{세부}` 꼴이다(예: `fnb_cafe`, `edu_art`).
///
/// 새 업종 이미지를 쓰려면 이 폴더에 파일을 넣고,
/// [industryCategories]에서 그 업종의 imageKey만 채우면 된다.
const String _industryImageDir = 'assets/images/app_images';

/// 이미지 이름으로 에셋 경로를 만든다.
String industryImageAsset(String imageKey) =>
    '$_industryImageDir/$imageKey.webp';

/// 저장된 업종 글에 맞는 이미지 경로. 이미지가 정해지지 않은 업종이면 null.
String? industryImageFor(String industry) {
  final String? key = industryImageKey(industry);
  return key == null ? null : industryImageAsset(key);
}

/// 표지 이미지를 고른다. 직접 고른 사진 → 업종 이미지 순서이고,
/// 둘 다 없으면 null이다. null은 `AppCoverImage`가 앱 기본 표지(로고)로 그린다.
///
/// [industries]는 앞에서부터 본다. 세부업종이 없을 때 대분류로 찾게 하려면
/// 세부업종, 대분류 순서로 넘긴다.
String? coverImageFor({String photo = '', List<String> industries = const []}) {
  if (photo.trim().isNotEmpty) return photo;
  for (final String industry in industries) {
    final String? asset = industryImageFor(industry);
    if (asset != null) return asset;
  }
  return null;
}

/// 작성 폼의 "자주 있는 업종" 칩처럼 카탈로그에 없는 짧은 이름을
/// 카탈로그의 세부업종이나 대분류 이름으로 바꾼다.
///
/// 칩 이름이 카탈로그 이름의 한 마디('카페', '미용', '학원')이면 적지 않아도 찾는다.
const Map<String, String> _industryAliases = {
  '식당': '일반음식점',
  '병원': '의료·헬스케어',
  '사무실': '사무·업무공간',
  '소매': '판매·리테일',
};

/// 저장된 업종 글에서 이미지 이름을 찾는다. 못 찾으면 null.
///
/// 순서: 세부업종 이름 → 대분류 이름 → 세부업종 이름의 한 마디(예: '카페')
/// → 대분류 이름의 한 마디(예: '미용').
/// '한식 · 보조 카페'처럼 보조 업종이 붙어 있으면 앞의 주 업종만 본다.
String? industryImageKey(String industry) {
  final String written = industry.split(' · ').first.trim();
  if (written.isEmpty) return null;
  final String primary = _industryAliases[written] ?? written;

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
  for (final IndustryCategory category in industryCategories) {
    if (category.name.split('·').contains(primary)) return category.imageKey;
  }
  return null;
}
