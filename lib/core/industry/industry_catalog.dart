/// 앱 전체가 함께 쓰는 업종 목록. 쇼룸 필터, 상담 준비, 내 공간이 모두 이 목록을 본다.
///
/// 업종 이미지는 [IndustryCategory.imageKey], [IndustryDetail.imageKey]로 고르고,
/// 실제 파일 경로는 `industry_image.dart`가 만든다.
library;

class IndustryDetail {
  const IndustryDetail({required this.id, required this.name, this.imageKey});

  final String id;
  final String name;

  /// 업종 이미지 파일 이름(확장자 뺀 것). `{대분류}_{세부}` 꼴이다. 예: `fnb_cafe`.
  /// 비어 있으면 대분류 이미지를 쓴다.
  final String? imageKey;
}

class IndustryCategory {
  const IndustryCategory({
    required this.id,
    required this.name,
    required this.details,
    this.imageKey,
  });

  final String id;
  final String name;
  final List<IndustryDetail> details;

  /// 대분류 전체와, 자기 이미지가 없는 세부업종이 쓰는 이미지 이름.
  final String? imageKey;
}

const List<IndustryCategory> industryCategories = [
  IndustryCategory(
    id: 'fnb',
    name: '식음료',
    imageKey: 'fnb_food',
    details: [
      IndustryDetail(id: 'fnb_cafe', name: '카페·베이커리·디저트', imageKey: 'fnb_cafe'),
      IndustryDetail(id: 'fnb_restaurant', name: '일반음식점', imageKey: 'fnb_food'),
      IndustryDetail(id: 'fnb_korean', name: '한식', imageKey: 'fnb_korean'),
      IndustryDetail(id: 'fnb_chinese', name: '중식', imageKey: 'fnb_chinese'),
      IndustryDetail(id: 'fnb_japanese', name: '일식', imageKey: 'fnb_japanese'),
      IndustryDetail(id: 'fnb_western', name: '양식', imageKey: 'fnb_restaurant'),
      IndustryDetail(id: 'fnb_grill', name: '고깃집·구이', imageKey: 'fnb_bbq'),
      IndustryDetail(
        id: 'fnb_fast',
        name: '치킨·피자·패스트푸드',
        imageKey: 'fnb_fastfood',
      ),
      IndustryDetail(id: 'fnb_bar', name: '주점·바·펍', imageKey: 'fnb_pub'),
      IndustryDetail(id: 'fnb_snack', name: '분식·간편식', imageKey: 'fnb_bunsik'),
      IndustryDetail(id: 'fnb_takeout', name: '테이크아웃', imageKey: 'fnb_takeout'),
      IndustryDetail(
        id: 'fnb_delivery',
        name: '배달·포장전문',
        imageKey: 'fnb_delivery',
      ),
      IndustryDetail(id: 'fnb_deli', name: '식품판매·델리', imageKey: 'fnb_deli'),
    ],
  ),
  IndustryCategory(
    id: 'beauty',
    name: '뷰티·미용',
    imageKey: 'beauty_beautyshop',
    details: [
      IndustryDetail(
        id: 'beauty_hair',
        name: '헤어샵·바버샵',
        imageKey: 'beauty_hairshop',
      ),
      IndustryDetail(
        id: 'beauty_nail',
        name: '네일샵',
        imageKey: 'beauty_nailshop',
      ),
      IndustryDetail(
        id: 'beauty_skin',
        name: '피부관리·에스테틱',
        imageKey: 'beauty_skincare',
      ),
      IndustryDetail(
        id: 'beauty_makeup',
        name: '메이크업·퍼스널컬러',
        imageKey: 'beauty_personal',
      ),
      IndustryDetail(
        id: 'beauty_lash',
        name: '속눈썹·왁싱',
        imageKey: 'beauty_eyelash',
      ),
      IndustryDetail(
        id: 'beauty_spa',
        name: '마사지·스파',
        imageKey: 'beauty_footcare',
      ),
      IndustryDetail(
        id: 'beauty_scalp',
        name: '두피관리',
        imageKey: 'beauty_haircare',
      ),
      IndustryDetail(
        id: 'beauty_complex',
        name: '뷰티복합매장',
        imageKey: 'beauty_beautyshop',
      ),
    ],
  ),
  IndustryCategory(
    id: 'medical',
    name: '의료·헬스케어',
    imageKey: 'medical_clinic',
    details: [
      IndustryDetail(
        id: 'medical_clinic',
        name: '일반의원',
        imageKey: 'medical_clinic',
      ),
      IndustryDetail(
        id: 'medical_dental',
        name: '치과',
        imageKey: 'medical_dental',
      ),
      IndustryDetail(
        id: 'medical_oriental',
        name: '한의원',
        imageKey: 'medical_oriental',
      ),
      IndustryDetail(
        id: 'medical_derma',
        name: '피부과·성형외과',
        imageKey: 'medical_derma',
      ),
      IndustryDetail(
        id: 'medical_ent',
        name: '안과·이비인후과',
        imageKey: 'medical_ent',
      ),
      IndustryDetail(
        id: 'medical_ortho',
        name: '정형외과·재활',
        imageKey: 'medical_ortho',
      ),
      IndustryDetail(
        id: 'medical_checkup',
        name: '검진센터',
        imageKey: 'medical_checkup',
      ),
      IndustryDetail(id: 'medical_vet', name: '동물병원', imageKey: 'medical_vet'),
      IndustryDetail(
        id: 'medical_pharmacy',
        name: '약국',
        imageKey: 'medical_pharmacy',
      ),
      IndustryDetail(
        id: 'medical_counsel',
        name: '상담·심리센터',
        imageKey: 'medical_counsel',
      ),
      IndustryDetail(
        id: 'medical_daycare',
        name: '주간보호센터',
        imageKey: 'medical_daycare',
      ),
    ],
  ),
  IndustryCategory(
    id: 'education',
    name: '교육·학원',
    imageKey: 'edu_complex',
    details: [
      IndustryDetail(id: 'edu_exam', name: '입시·보습', imageKey: 'edu_exam'),
      IndustryDetail(id: 'edu_language', name: '어학', imageKey: 'edu_language'),
      IndustryDetail(id: 'edu_kids', name: '유아·아동', imageKey: 'edu_kids'),
      IndustryDetail(id: 'edu_art', name: '미술·음악·예체능', imageKey: 'edu_art'),
      IndustryDetail(
        id: 'edu_coding',
        name: '컴퓨터·코딩·직업교육',
        imageKey: 'edu_coding',
      ),
      IndustryDetail(id: 'edu_study', name: '독서실·스터디카페', imageKey: 'edu_study'),
      IndustryDetail(
        id: 'edu_class',
        name: '교습소·소규모 클래스',
        imageKey: 'edu_class',
      ),
      IndustryDetail(
        id: 'edu_complex',
        name: '교육복합공간',
        imageKey: 'edu_complex',
      ),
    ],
  ),
  IndustryCategory(
    id: 'office',
    name: '사무·업무공간',
    imageKey: 'office_general',
    details: [
      IndustryDetail(
        id: 'office_general',
        name: '일반 사무실',
        imageKey: 'office_general',
      ),
      IndustryDetail(
        id: 'office_startup',
        name: '스타트업·IT 오피스',
        imageKey: 'office_startup',
      ),
      IndustryDetail(
        id: 'office_professional',
        name: '전문직 사무실',
        imageKey: 'office_professional',
      ),
      IndustryDetail(
        id: 'office_shared',
        name: '공유오피스',
        imageKey: 'office_shared',
      ),
      IndustryDetail(
        id: 'office_meeting',
        name: '회의·교육센터',
        imageKey: 'office_meeting',
      ),
      IndustryDetail(
        id: 'office_lounge',
        name: '기업라운지',
        imageKey: 'office_lounge',
      ),
      IndustryDetail(id: 'office_hq', name: '본사·지사', imageKey: 'office_hq'),
      IndustryDetail(
        id: 'office_private',
        name: '개인오피스',
        imageKey: 'office_private',
      ),
    ],
  ),
  IndustryCategory(
    id: 'retail',
    name: '판매·리테일',
    imageKey: 'retail_select',
    details: [
      IndustryDetail(
        id: 'retail_fashion',
        name: '패션·의류',
        imageKey: 'retail_fashion',
      ),
      IndustryDetail(
        id: 'retail_lifestyle',
        name: '잡화·라이프스타일',
        imageKey: 'retail_lifestyle',
      ),
      IndustryDetail(
        id: 'retail_cosmetics',
        name: '화장품',
        imageKey: 'retail_cosmetics',
      ),
      IndustryDetail(
        id: 'retail_eyewear',
        name: '안경·렌즈',
        imageKey: 'retail_eyewear',
      ),
      IndustryDetail(
        id: 'retail_electronics',
        name: '전자기기',
        imageKey: 'retail_electronics',
      ),
      IndustryDetail(
        id: 'retail_furniture',
        name: '가구·인테리어소품',
        imageKey: 'retail_furniture',
      ),
      IndustryDetail(
        id: 'retail_flower',
        name: '꽃·식물',
        imageKey: 'retail_flower',
      ),
      IndustryDetail(id: 'retail_book', name: '서점·문구', imageKey: 'retail_book'),
      IndustryDetail(
        id: 'retail_select',
        name: '편집숍',
        imageKey: 'retail_select',
      ),
      IndustryDetail(
        id: 'retail_grocery',
        name: '식품·마트·전문판매',
        imageKey: 'retail_grocery',
      ),
      IndustryDetail(
        id: 'retail_showroom',
        name: '브랜드쇼룸',
        imageKey: 'retail_showroom',
      ),
      IndustryDetail(
        id: 'retail_popup',
        name: '팝업스토어',
        imageKey: 'retail_popup',
      ),
    ],
  ),
  IndustryCategory(
    id: 'fitness',
    name: '운동·피트니스',
    imageKey: 'fitness_gym',
    details: [
      IndustryDetail(id: 'fitness_gym', name: '헬스장', imageKey: 'fitness_gym'),
      IndustryDetail(id: 'fitness_pt', name: 'PT', imageKey: 'fitness_pt'),
      IndustryDetail(
        id: 'fitness_pilates',
        name: '필라테스',
        imageKey: 'fitness_pilates',
      ),
      IndustryDetail(id: 'fitness_yoga', name: '요가', imageKey: 'fitness_yoga'),
      IndustryDetail(
        id: 'fitness_golf',
        name: '골프연습장',
        imageKey: 'fitness_golf',
      ),
      IndustryDetail(
        id: 'fitness_screen',
        name: '스크린골프',
        imageKey: 'fitness_screen',
      ),
      IndustryDetail(
        id: 'fitness_boxing',
        name: '복싱·격투기',
        imageKey: 'fitness_boxing',
      ),
      IndustryDetail(
        id: 'fitness_dance',
        name: '댄스',
        imageKey: 'fitness_dance',
      ),
      IndustryDetail(
        id: 'fitness_rehab',
        name: '재활·체형교정',
        imageKey: 'fitness_rehab',
      ),
      IndustryDetail(
        id: 'fitness_etc',
        name: '기타 운동시설',
        imageKey: 'fitness_etc',
      ),
    ],
  ),
  IndustryCategory(
    id: 'culture',
    name: '문화·취미·콘텐츠',
    imageKey: 'culture_board',
    details: [
      IndustryDetail(
        id: 'culture_photo',
        name: '사진관·스튜디오',
        imageKey: 'culture_photo',
      ),
      IndustryDetail(
        id: 'culture_video',
        name: '영상·촬영스튜디오',
        imageKey: 'culture_video',
      ),
      IndustryDetail(
        id: 'culture_workshop',
        name: '공방',
        imageKey: 'culture_workshop',
      ),
      IndustryDetail(
        id: 'culture_gallery',
        name: '갤러리·전시',
        imageKey: 'culture_gallery',
      ),
      IndustryDetail(
        id: 'culture_stage',
        name: '공연·연습실',
        imageKey: 'culture_stage',
      ),
      IndustryDetail(
        id: 'culture_karaoke',
        name: '노래연습장',
        imageKey: 'culture_karaoke',
      ),
      IndustryDetail(
        id: 'culture_pc',
        name: 'PC방·게임공간',
        imageKey: 'culture_pc',
      ),
      IndustryDetail(
        id: 'culture_board',
        name: '보드게임·취미공간',
        imageKey: 'culture_board',
      ),
      IndustryDetail(
        id: 'culture_comic',
        name: '만화카페·북카페',
        imageKey: 'culture_comic',
      ),
    ],
  ),
  IndustryCategory(
    id: 'stay',
    name: '숙박·여가',
    imageKey: 'stay_hotel',
    details: [
      IndustryDetail(id: 'stay_hotel', name: '호텔', imageKey: 'stay_hotel'),
      IndustryDetail(id: 'stay_motel', name: '모텔', imageKey: 'stay_motel'),
      IndustryDetail(id: 'stay_guest', name: '게스트하우스', imageKey: 'stay_guest'),
      IndustryDetail(id: 'stay_pension', name: '펜션', imageKey: 'stay_pension'),
      IndustryDetail(
        id: 'stay_shared',
        name: '숙박형 공유공간',
        imageKey: 'stay_shared',
      ),
      IndustryDetail(id: 'stay_party', name: '파티룸', imageKey: 'stay_party'),
      IndustryDetail(id: 'stay_kids', name: '키즈카페', imageKey: 'stay_kids'),
      IndustryDetail(id: 'stay_play', name: '실내놀이터', imageKey: 'stay_play'),
      IndustryDetail(id: 'stay_pet', name: '반려동물 카페·놀이터', imageKey: 'stay_pet'),
    ],
  ),
  IndustryCategory(
    id: 'life',
    name: '생활서비스',
    imageKey: 'life_laundry',
    details: [
      IndustryDetail(
        id: 'life_laundry',
        name: '세탁소·빨래방',
        imageKey: 'life_laundry',
      ),
      IndustryDetail(
        id: 'life_repair',
        name: '수선·리페어',
        imageKey: 'life_repair',
      ),
      IndustryDetail(
        id: 'life_carwash',
        name: '세차·디테일링',
        imageKey: 'life_carwash',
      ),
      IndustryDetail(id: 'life_auto', name: '자동차관련매장', imageKey: 'life_auto'),
      IndustryDetail(id: 'life_realty', name: '부동산', imageKey: 'life_realty'),
      IndustryDetail(id: 'life_travel', name: '여행사', imageKey: 'life_travel'),
      IndustryDetail(
        id: 'life_finance',
        name: '보험·금융상담',
        imageKey: 'life_finance',
      ),
      IndustryDetail(
        id: 'life_telecom',
        name: '통신대리점',
        imageKey: 'life_telecom',
      ),
      IndustryDetail(
        id: 'life_parcel',
        name: '택배·물류접점',
        imageKey: 'life_parcel',
      ),
      IndustryDetail(
        id: 'life_wedding',
        name: '웨딩·행사상담',
        imageKey: 'life_wedding',
      ),
    ],
  ),
  IndustryCategory(
    id: 'professional',
    name: '전문서비스·공공·복지',
    imageKey: 'pro_legal',
    details: [
      IndustryDetail(id: 'pro_legal', name: '법률·세무·회계', imageKey: 'pro_legal'),
      IndustryDetail(
        id: 'pro_design',
        name: '건축·디자인·컨설팅',
        imageKey: 'pro_design',
      ),
      IndustryDetail(
        id: 'pro_religion',
        name: '종교시설',
        imageKey: 'pro_religion',
      ),
      IndustryDetail(id: 'pro_welfare', name: '복지시설', imageKey: 'pro_welfare'),
      IndustryDetail(id: 'pro_care', name: '요양·돌봄', imageKey: 'pro_care'),
      IndustryDetail(
        id: 'pro_nonprofit',
        name: '비영리·협회',
        imageKey: 'pro_nonprofit',
      ),
      IndustryDetail(id: 'pro_public', name: '공공서비스공간', imageKey: 'pro_public'),
      IndustryDetail(
        id: 'pro_community',
        name: '커뮤니티공간',
        imageKey: 'pro_community',
      ),
    ],
  ),
  IndustryCategory(
    id: 'production',
    name: '생산·작업·특수공간',
    imageKey: 'prod_studio',
    details: [
      IndustryDetail(
        id: 'prod_manufacture',
        name: '소규모제조·공방',
        imageKey: 'prod_manufacture',
      ),
      IndustryDetail(
        id: 'prod_kitchen',
        name: '식품제조·주방',
        imageKey: 'prod_kitchen',
      ),
      IndustryDetail(id: 'prod_studio', name: '작업실', imageKey: 'prod_studio'),
      IndustryDetail(
        id: 'prod_warehouse',
        name: '창고·물류',
        imageKey: 'prod_warehouse',
      ),
      IndustryDetail(id: 'prod_lab', name: '연구실·랩', imageKey: 'prod_lab'),
      IndustryDetail(id: 'prod_repair', name: '정비·수리', imageKey: 'prod_repair'),
      IndustryDetail(
        id: 'prod_special',
        name: '기타 특수상업시설',
        imageKey: 'prod_special',
      ),
    ],
  ),
  IndustryCategory(
    id: 'mixed',
    name: '복합공간·기타',
    imageKey: 'mixed_multi',
    details: [
      IndustryDetail(id: 'mixed_multi', name: '복합업종', imageKey: 'mixed_multi'),
      IndustryDetail(
        id: 'mixed_other',
        name: '기타 상업공간',
        imageKey: 'mixed_other',
      ),
    ],
  ),
];

String? parentIndustryId(String detailId) {
  for (final IndustryCategory category in industryCategories) {
    for (final IndustryDetail detail in category.details) {
      if (detail.id == detailId) return category.id;
    }
  }
  return null;
}
