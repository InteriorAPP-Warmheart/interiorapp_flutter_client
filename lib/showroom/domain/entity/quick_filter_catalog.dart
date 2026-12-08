import 'package:interiorapp_flutter_client/core/industry/industry_catalog.dart';
import 'package:interiorapp_flutter_client/showroom/domain/entity/filter_entity.dart';

/// 쇼룸 탐색의 1차 빠른 필터.
const String industryFilterLabel = '업종';
const String areaFilterLabel = '면적';
const String budgetFilterLabel = '예산';
const String styleFilterLabel = '스타일·분위기';

const List<String> quickFilterLabels = [
  industryFilterLabel,
  areaFilterLabel,
  budgetFilterLabel,
  styleFilterLabel,
];

/// 좁은 칸에 넣는 짧은 이름. 시트 제목과 선택값은 전체 이름을 쓴다.
const Map<String, String> quickFilterShortLabels = {
  industryFilterLabel: '업종',
  areaFilterLabel: '면적',
  budgetFilterLabel: '예산',
  styleFilterLabel: '스타일',
};

/// 대분류와 세부업종을 나눠 담는 내부 키.
const String industryDetailCategoryKey = '업종_세부';
const String budgetRangeCategoryKey = '예산_구간';
const String styleMoodCategoryKey = '스타일_분위기';

/// 고객에게는 숨기고, 스타일 카드와 사례를 연결하는 내부 태그.
abstract final class AtmosphereTags {
  static const bright = 'brightness:bright';
  static const mid = 'brightness:mid';
  static const dark = 'brightness:dark';

  static const warm = 'temperature:warm';
  static const neutralTemperature = 'temperature:neutral';
  static const cool = 'temperature:cool';

  static const achromatic = 'color:achromatic';
  static const neutralColor = 'color:neutral';
  static const woodTone = 'color:wood';
  static const accent = 'color:accent';
  static const colorful = 'color:colorful';

  static const smooth = 'texture:smooth';
  static const natural = 'texture:natural';
  static const wood = 'texture:wood';
  static const stone = 'texture:stone';
  static const metal = 'texture:metal';
  static const rough = 'texture:rough';

  static const tidy = 'impression:tidy';
  static const comfortable = 'impression:comfortable';
  static const luxury = 'impression:luxury';
  static const character = 'impression:character';
  static const urban = 'impression:urban';
  static const classic = 'impression:classic';

  static const simple = 'density:simple';
  static const balanced = 'density:balanced';
  static const detailed = 'density:detailed';
}

class NumericRangeOption {
  const NumericRangeOption({
    required this.id,
    required this.label,
    required this.minInclusive,
    this.maxExclusive,
  });

  final String id;
  final String label;
  final double minInclusive;
  final double? maxExclusive;

  bool contains(double value) {
    if (value < minInclusive) return false;
    final double? max = maxExclusive;
    if (max == null) return true;
    return value < max;
  }
}

class StyleMoodCard {
  const StyleMoodCard({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.gradientStart,
    required this.gradientEnd,
    required this.tags,
  });

  final String id;
  final String title;
  final String subtitle;
  final int gradientStart;
  final int gradientEnd;

  /// 카드 하나에 사례를 고정하지 않고, 이 태그 조합으로 사례를 찾는다.
  final List<String> tags;
}

const List<NumericRangeOption> areaRangeOptions = [
  NumericRangeOption(
    id: 'area_under_10',
    label: '10평 미만',
    minInclusive: 0,
    maxExclusive: 10,
  ),
  NumericRangeOption(
    id: 'area_10_20',
    label: '10~20평',
    minInclusive: 10,
    maxExclusive: 20,
  ),
  NumericRangeOption(
    id: 'area_20_30',
    label: '20~30평',
    minInclusive: 20,
    maxExclusive: 30,
  ),
  NumericRangeOption(
    id: 'area_30_50',
    label: '30~50평',
    minInclusive: 30,
    maxExclusive: 50,
  ),
  NumericRangeOption(
    id: 'area_50_100',
    label: '50~100평',
    minInclusive: 50,
    maxExclusive: 100,
  ),
  NumericRangeOption(id: 'area_over_100', label: '100평 이상', minInclusive: 100),
];

const List<NumericRangeOption> budgetRangeOptions = [
  NumericRangeOption(
    id: 'budget_under_30m',
    label: '3천만 원 미만',
    minInclusive: 0,
    maxExclusive: 30000000,
  ),
  NumericRangeOption(
    id: 'budget_30_50m',
    label: '3천만~5천만 원',
    minInclusive: 30000000,
    maxExclusive: 50000000,
  ),
  NumericRangeOption(
    id: 'budget_50_100m',
    label: '5천만~1억 원',
    minInclusive: 50000000,
    maxExclusive: 100000000,
  ),
  NumericRangeOption(
    id: 'budget_100_200m',
    label: '1억~2억 원',
    minInclusive: 100000000,
    maxExclusive: 200000000,
  ),
  NumericRangeOption(
    id: 'budget_over_200m',
    label: '2억 원 이상',
    minInclusive: 200000000,
  ),
];

const List<StyleMoodCard> styleMoodCards = [
  StyleMoodCard(
    id: 'mood_bright_tidy',
    title: '밝고 정돈된',
    subtitle: '화이트·뉴트럴 / 깔끔한 선',
    gradientStart: 0xFFF7F4EF,
    gradientEnd: 0xFFE6E0D8,
    tags: [
      AtmosphereTags.bright,
      AtmosphereTags.neutralTemperature,
      AtmosphereTags.achromatic,
      AtmosphereTags.smooth,
      AtmosphereTags.tidy,
      AtmosphereTags.simple,
    ],
  ),
  StyleMoodCard(
    id: 'mood_warm_natural',
    title: '따뜻하고 자연스러운',
    subtitle: '우드·베이지 / 자연 질감',
    gradientStart: 0xFFF3E6D4,
    gradientEnd: 0xFFC4A078,
    tags: [
      AtmosphereTags.mid,
      AtmosphereTags.warm,
      AtmosphereTags.woodTone,
      AtmosphereTags.natural,
      AtmosphereTags.wood,
      AtmosphereTags.comfortable,
    ],
  ),
  StyleMoodCard(
    id: 'mood_calm_luxury',
    title: '차분하고 고급스러운',
    subtitle: '딥톤·스톤 / 절제된 디테일',
    gradientStart: 0xFF5C574F,
    gradientEnd: 0xFF2F2C28,
    tags: [
      AtmosphereTags.dark,
      AtmosphereTags.neutralTemperature,
      AtmosphereTags.stone,
      AtmosphereTags.luxury,
      AtmosphereTags.balanced,
    ],
  ),
  StyleMoodCard(
    id: 'mood_vivid',
    title: '선명하고 개성 있는',
    subtitle: '컬러포인트 / 강한 포인트 요소',
    gradientStart: 0xFFF8E4D4,
    gradientEnd: 0xFFD4654A,
    tags: [
      AtmosphereTags.bright,
      AtmosphereTags.warm,
      AtmosphereTags.accent,
      AtmosphereTags.character,
      AtmosphereTags.detailed,
    ],
  ),
  StyleMoodCard(
    id: 'mood_urban',
    title: '묵직하고 도시적인',
    subtitle: '다크톤·메탈 / 거친 질감',
    gradientStart: 0xFF4A4A4A,
    gradientEnd: 0xFF1A1A1A,
    tags: [
      AtmosphereTags.dark,
      AtmosphereTags.cool,
      AtmosphereTags.achromatic,
      AtmosphereTags.metal,
      AtmosphereTags.rough,
      AtmosphereTags.urban,
    ],
  ),
  StyleMoodCard(
    id: 'mood_soft',
    title: '부드럽고 감성적인',
    subtitle: '밝은 우드·파스텔 / 곡선·부드러운 질감',
    gradientStart: 0xFFF8EDE8,
    gradientEnd: 0xFFE4C6C0,
    tags: [
      AtmosphereTags.bright,
      AtmosphereTags.warm,
      AtmosphereTags.woodTone,
      AtmosphereTags.comfortable,
      AtmosphereTags.balanced,
    ],
  ),
  StyleMoodCard(
    id: 'mood_practical',
    title: '깔끔하고 실용적인',
    subtitle: '중성톤 / 단순한 구성·관리 편의',
    gradientStart: 0xFFF3F3EF,
    gradientEnd: 0xFFD5D5CE,
    tags: [
      AtmosphereTags.mid,
      AtmosphereTags.neutralTemperature,
      AtmosphereTags.neutralColor,
      AtmosphereTags.smooth,
      AtmosphereTags.simple,
      AtmosphereTags.balanced,
    ],
  ),
  StyleMoodCard(
    id: 'mood_classic',
    title: '클래식하고 깊이 있는',
    subtitle: '짙은 우드·장식 / 디테일 강조',
    gradientStart: 0xFF8A6852,
    gradientEnd: 0xFF3E2A22,
    tags: [
      AtmosphereTags.mid,
      AtmosphereTags.warm,
      AtmosphereTags.woodTone,
      AtmosphereTags.wood,
      AtmosphereTags.classic,
      AtmosphereTags.detailed,
    ],
  ),
];

Map<String, List<FilterItem>> browseFilterItems() {
  return {
    industryFilterLabel: [
      for (final IndustryCategory category in industryCategories)
        FilterItem(id: category.id, name: category.name),
    ],
    industryDetailCategoryKey: [
      for (final IndustryCategory category in industryCategories)
        for (final IndustryDetail detail in category.details)
          FilterItem(id: detail.id, name: detail.name, parentId: category.id),
    ],
    areaFilterLabel: [
      for (final NumericRangeOption option in areaRangeOptions)
        FilterItem(id: option.id, name: option.label),
    ],
    budgetRangeCategoryKey: [
      for (final NumericRangeOption option in budgetRangeOptions)
        FilterItem(id: option.id, name: option.label),
    ],
    styleMoodCategoryKey: [
      for (final StyleMoodCard card in styleMoodCards)
        FilterItem(id: card.id, name: card.title),
    ],
  };
}

/// 세부업종이 있으면 그 업종만, 없으면 대분류 전체를 본다.
List<String> effectiveIndustryIds(Iterable<String> selectedIds) {
  final Set<String> selected = selectedIds.toSet();
  final List<String> effective = [];

  for (final IndustryCategory category in industryCategories) {
    final List<String> details = [
      for (final IndustryDetail detail in category.details)
        if (selected.contains(detail.id)) detail.id,
    ];
    if (details.isNotEmpty) {
      effective.addAll(details);
      continue;
    }
    if (selected.contains(category.id)) {
      effective.add(category.id);
    }
  }

  return effective;
}

bool matchesAnyRange(
  double value,
  Iterable<String> selectedIds,
  List<NumericRangeOption> options,
) {
  final Set<String> selected = selectedIds.toSet();
  for (final NumericRangeOption option in options) {
    if (selected.contains(option.id) && option.contains(value)) {
      return true;
    }
  }
  return false;
}

StyleMoodCard? styleMoodById(String id) {
  for (final StyleMoodCard card in styleMoodCards) {
    if (card.id == id) return card;
  }
  return null;
}

bool matchesStyleMood(
  List<String> atmosphereTags,
  Iterable<String> selectedCardIds,
) {
  for (final String cardId in selectedCardIds) {
    final StyleMoodCard? card = styleMoodById(cardId);
    if (card == null) continue;
    var overlap = 0;
    for (final String tag in card.tags) {
      if (atmosphereTags.contains(tag)) overlap++;
    }
    if (overlap >= 2) return true;
  }
  return false;
}
