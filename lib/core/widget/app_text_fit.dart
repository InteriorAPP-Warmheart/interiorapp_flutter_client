import 'package:flutter/widgets.dart';

/// 글이 칸에 다 들어가지 않을 때의 규칙. 글의 종류마다 하나로 정해 둔다.
///
/// 1. 판단에 쓰는 정보(금액, 날짜, 주소, 할 일, 공정, 안내 문장, 서류 제목)는
///    자르지 않는다. `maxLines`와 `overflow`를 두지 않고, 칸 높이를 고정하지 않는다.
/// 2. 이름(공간, 업체, 작성자, 글 제목)은 [nameLines]줄까지 보이고 넘치면 자른다.
///    누르면 상세 화면에서 전체가 보이는 자리에서만 쓴다. 상세 화면에서는 자르지 않는다.
/// 3. 미리보기(알림·채팅 요약, 배너 본문, 캡션, 최근 검색어)는 [previewLines]줄로 자른다.
///    원래 일부만 보여 주는 자리이고, 누르면 전문이 나온다.
/// 4. 버튼, 탭, 칩, 표 칸처럼 크기가 정해진 자리의 짧은 라벨은 자르지 않고
///    [FitLabel]로 칸에 맞게 줄인다. 그래도 작아지면 문구를 짧게 고친다.
///
/// 애매하면 1로 둔다. 자르지 않으면 칸이 길어질 뿐이지만, 잘못 자르면 잘못 읽힌다.
abstract final class AppTextFit {
  /// 글자 크기를 '크게' 이상으로 키운 상태인지. 기기 설정과 앱 설정을 함께 본다.
  static bool isLarge(BuildContext context) {
    return MediaQuery.textScalerOf(context).scale(10) / 10 > 1.1;
  }

  /// 목록의 이름. 큰 글자에서는 같은 이름이 더 많은 줄을 차지하므로 한 줄 더 준다.
  static int nameLines(BuildContext context) => isLarge(context) ? 3 : 2;

  /// 미리보기. [base]줄, 큰 글자에서는 한 줄 더.
  static int previewLines(BuildContext context, [int base = 1]) {
    return isLarge(context) ? base + 1 : base;
  }
}

/// 크기가 정해진 칸 안의 짧은 라벨. 칸에 안 들어가면 자르지 않고 통째로 줄인다.
class FitLabel extends StatelessWidget {
  const FitLabel({
    super.key,
    required this.child,
    this.alignment = Alignment.centerLeft,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child);
  }
}
