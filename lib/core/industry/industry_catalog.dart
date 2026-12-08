/// 앱 전체가 함께 쓰는 업종 목록. 쇼룸 필터, 상담 준비, 내 공간이 모두 이 목록을 본다.
///
/// 업종 이미지는 [IndustryCategory.imageKey], [IndustryDetail.imageKey]로 고르고,
/// 실제 파일 경로는 `industry_image.dart`가 만든다.
library;

class IndustryDetail {
  const IndustryDetail({required this.id, required this.name, this.imageKey});

  final String id;
  final String name;

  /// 업종 이미지 이름. `wapll_{imageKey}.webp`를 쓴다.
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
    imageKey: 'food',
    details: [
      IndustryDetail(id: 'fnb_cafe', name: '카페·베이커리·디저트', imageKey: 'cafe'),
      IndustryDetail(id: 'fnb_restaurant', name: '일반음식점', imageKey: 'food'),
      IndustryDetail(id: 'fnb_korean', name: '한식', imageKey: 'korean'),
      IndustryDetail(id: 'fnb_chinese', name: '중식', imageKey: 'chinese'),
      IndustryDetail(id: 'fnb_japanese', name: '일식', imageKey: 'japanese'),
      IndustryDetail(id: 'fnb_western', name: '양식', imageKey: 'restorant'),
      IndustryDetail(id: 'fnb_grill', name: '고깃집·구이', imageKey: 'bbq'),
      IndustryDetail(id: 'fnb_fast', name: '치킨·피자·패스트푸드', imageKey: 'fastfood'),
      IndustryDetail(id: 'fnb_bar', name: '주점·바·펍', imageKey: 'pub'),
      IndustryDetail(id: 'fnb_snack', name: '분식·간편식', imageKey: 'bunsik'),
      IndustryDetail(id: 'fnb_takeout', name: '테이크아웃', imageKey: 'takeout'),
      IndustryDetail(id: 'fnb_delivery', name: '배달·포장전문', imageKey: 'delivery'),
      IndustryDetail(id: 'fnb_deli', name: '식품판매·델리', imageKey: 'delly'),
    ],
  ),
  IndustryCategory(
    id: 'beauty',
    name: '뷰티·미용',
    imageKey: 'beautyshop',
    details: [
      IndustryDetail(id: 'beauty_hair', name: '헤어샵·바버샵', imageKey: 'hairshop'),
      IndustryDetail(id: 'beauty_nail', name: '네일샵', imageKey: 'nailshop'),
      IndustryDetail(id: 'beauty_skin', name: '피부관리·에스테틱', imageKey: 'skincare'),
      IndustryDetail(id: 'beauty_makeup', name: '메이크업·퍼스널컬러', imageKey: 'persnal'),
      IndustryDetail(id: 'beauty_lash', name: '속눈썹·왁싱', imageKey: 'eyelash'),
      IndustryDetail(id: 'beauty_spa', name: '마사지·스파', imageKey: 'footcare'),
      IndustryDetail(id: 'beauty_scalp', name: '두피관리', imageKey: 'haircare'),
      IndustryDetail(id: 'beauty_complex', name: '뷰티복합매장', imageKey: 'beautyshop'),
    ],
  ),
  IndustryCategory(
    id: 'medical',
    name: '의료·헬스케어',
    details: [
      IndustryDetail(id: 'medical_clinic', name: '일반의원'),
      IndustryDetail(id: 'medical_dental', name: '치과'),
      IndustryDetail(id: 'medical_oriental', name: '한의원'),
      IndustryDetail(id: 'medical_derma', name: '피부과·성형외과'),
      IndustryDetail(id: 'medical_ent', name: '안과·이비인후과'),
      IndustryDetail(id: 'medical_ortho', name: '정형외과·재활'),
      IndustryDetail(id: 'medical_checkup', name: '검진센터'),
      IndustryDetail(id: 'medical_vet', name: '동물병원'),
      IndustryDetail(id: 'medical_pharmacy', name: '약국'),
      IndustryDetail(id: 'medical_counsel', name: '상담·심리센터'),
      IndustryDetail(id: 'medical_daycare', name: '주간보호센터'),
    ],
  ),
  IndustryCategory(
    id: 'education',
    name: '교육·학원',
    details: [
      IndustryDetail(id: 'edu_exam', name: '입시·보습'),
      IndustryDetail(id: 'edu_language', name: '어학'),
      IndustryDetail(id: 'edu_kids', name: '유아·아동'),
      IndustryDetail(id: 'edu_art', name: '미술·음악·예체능'),
      IndustryDetail(id: 'edu_coding', name: '컴퓨터·코딩·직업교육'),
      IndustryDetail(id: 'edu_study', name: '독서실·스터디카페'),
      IndustryDetail(id: 'edu_class', name: '교습소·소규모 클래스'),
      IndustryDetail(id: 'edu_complex', name: '교육복합공간'),
    ],
  ),
  IndustryCategory(
    id: 'office',
    name: '사무·업무공간',
    details: [
      IndustryDetail(id: 'office_general', name: '일반 사무실'),
      IndustryDetail(id: 'office_startup', name: '스타트업·IT 오피스'),
      IndustryDetail(id: 'office_professional', name: '전문직 사무실'),
      IndustryDetail(id: 'office_shared', name: '공유오피스'),
      IndustryDetail(id: 'office_meeting', name: '회의·교육센터'),
      IndustryDetail(id: 'office_lounge', name: '기업라운지'),
      IndustryDetail(id: 'office_hq', name: '본사·지사'),
      IndustryDetail(id: 'office_private', name: '개인오피스'),
    ],
  ),
  IndustryCategory(
    id: 'retail',
    name: '판매·리테일',
    details: [
      IndustryDetail(id: 'retail_fashion', name: '패션·의류'),
      IndustryDetail(id: 'retail_lifestyle', name: '잡화·라이프스타일'),
      IndustryDetail(id: 'retail_cosmetics', name: '화장품'),
      IndustryDetail(id: 'retail_eyewear', name: '안경·렌즈'),
      IndustryDetail(id: 'retail_electronics', name: '전자기기'),
      IndustryDetail(id: 'retail_furniture', name: '가구·인테리어소품'),
      IndustryDetail(id: 'retail_flower', name: '꽃·식물'),
      IndustryDetail(id: 'retail_book', name: '서점·문구'),
      IndustryDetail(id: 'retail_select', name: '편집숍'),
      IndustryDetail(id: 'retail_grocery', name: '식품·마트·전문판매'),
      IndustryDetail(id: 'retail_showroom', name: '브랜드쇼룸'),
      IndustryDetail(id: 'retail_popup', name: '팝업스토어'),
    ],
  ),
  IndustryCategory(
    id: 'fitness',
    name: '운동·피트니스',
    details: [
      IndustryDetail(id: 'fitness_gym', name: '헬스장'),
      IndustryDetail(id: 'fitness_pt', name: 'PT'),
      IndustryDetail(id: 'fitness_pilates', name: '필라테스'),
      IndustryDetail(id: 'fitness_yoga', name: '요가'),
      IndustryDetail(id: 'fitness_golf', name: '골프연습장'),
      IndustryDetail(id: 'fitness_screen', name: '스크린골프'),
      IndustryDetail(id: 'fitness_boxing', name: '복싱·격투기'),
      IndustryDetail(id: 'fitness_dance', name: '댄스'),
      IndustryDetail(id: 'fitness_rehab', name: '재활·체형교정'),
      IndustryDetail(id: 'fitness_etc', name: '기타 운동시설'),
    ],
  ),
  IndustryCategory(
    id: 'culture',
    name: '문화·취미·콘텐츠',
    details: [
      IndustryDetail(id: 'culture_photo', name: '사진관·스튜디오'),
      IndustryDetail(id: 'culture_video', name: '영상·촬영스튜디오'),
      IndustryDetail(id: 'culture_workshop', name: '공방'),
      IndustryDetail(id: 'culture_gallery', name: '갤러리·전시'),
      IndustryDetail(id: 'culture_stage', name: '공연·연습실'),
      IndustryDetail(id: 'culture_karaoke', name: '노래연습장'),
      IndustryDetail(id: 'culture_pc', name: 'PC방·게임공간'),
      IndustryDetail(id: 'culture_board', name: '보드게임·취미공간'),
      IndustryDetail(id: 'culture_comic', name: '만화카페·북카페'),
    ],
  ),
  IndustryCategory(
    id: 'stay',
    name: '숙박·여가',
    details: [
      IndustryDetail(id: 'stay_hotel', name: '호텔'),
      IndustryDetail(id: 'stay_motel', name: '모텔'),
      IndustryDetail(id: 'stay_guest', name: '게스트하우스'),
      IndustryDetail(id: 'stay_pension', name: '펜션'),
      IndustryDetail(id: 'stay_shared', name: '숙박형 공유공간'),
      IndustryDetail(id: 'stay_party', name: '파티룸'),
      IndustryDetail(id: 'stay_kids', name: '키즈카페'),
      IndustryDetail(id: 'stay_play', name: '실내놀이터'),
      IndustryDetail(id: 'stay_pet', name: '반려동물 카페·놀이터'),
    ],
  ),
  IndustryCategory(
    id: 'life',
    name: '생활서비스',
    details: [
      IndustryDetail(id: 'life_laundry', name: '세탁소·빨래방'),
      IndustryDetail(id: 'life_repair', name: '수선·리페어'),
      IndustryDetail(id: 'life_carwash', name: '세차·디테일링'),
      IndustryDetail(id: 'life_auto', name: '자동차관련매장'),
      IndustryDetail(id: 'life_realty', name: '부동산'),
      IndustryDetail(id: 'life_travel', name: '여행사'),
      IndustryDetail(id: 'life_finance', name: '보험·금융상담'),
      IndustryDetail(id: 'life_telecom', name: '통신대리점'),
      IndustryDetail(id: 'life_parcel', name: '택배·물류접점'),
      IndustryDetail(id: 'life_wedding', name: '웨딩·행사상담'),
    ],
  ),
  IndustryCategory(
    id: 'professional',
    name: '전문서비스·공공·복지',
    details: [
      IndustryDetail(id: 'pro_legal', name: '법률·세무·회계'),
      IndustryDetail(id: 'pro_design', name: '건축·디자인·컨설팅'),
      IndustryDetail(id: 'pro_religion', name: '종교시설'),
      IndustryDetail(id: 'pro_welfare', name: '복지시설'),
      IndustryDetail(id: 'pro_care', name: '요양·돌봄'),
      IndustryDetail(id: 'pro_nonprofit', name: '비영리·협회'),
      IndustryDetail(id: 'pro_public', name: '공공서비스공간'),
      IndustryDetail(id: 'pro_community', name: '커뮤니티공간'),
    ],
  ),
  IndustryCategory(
    id: 'production',
    name: '생산·작업·특수공간',
    details: [
      IndustryDetail(id: 'prod_manufacture', name: '소규모제조·공방'),
      IndustryDetail(id: 'prod_kitchen', name: '식품제조·주방'),
      IndustryDetail(id: 'prod_studio', name: '작업실'),
      IndustryDetail(id: 'prod_warehouse', name: '창고·물류'),
      IndustryDetail(id: 'prod_lab', name: '연구실·랩'),
      IndustryDetail(id: 'prod_repair', name: '정비·수리'),
      IndustryDetail(id: 'prod_special', name: '기타 특수상업시설'),
    ],
  ),
  IndustryCategory(
    id: 'mixed',
    name: '복합공간·기타',
    details: [
      IndustryDetail(id: 'mixed_multi', name: '복합업종'),
      IndustryDetail(id: 'mixed_other', name: '기타 상업공간'),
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
