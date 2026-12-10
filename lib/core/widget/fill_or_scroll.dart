import 'package:flutter/widgets.dart';

/// 화면 높이를 꽉 채우는 배치. 화면이 [minHeight]보다 낮으면 그 높이로 두고 스크롤한다.
///
/// 내공간 탭처럼 스크롤 없이 한 화면에 맞춘 화면이 플립 바깥 화면, 가로 모드,
/// 큰 글자처럼 세로가 모자란 상황에서 깨지지 않게 한다. [minHeight]는 글자 배율을
/// 곱하기 전 값으로 주면, 글자가 커진 만큼 늘려서 쓴다.
class FillOrScroll extends StatelessWidget {
  const FillOrScroll({super.key, required this.minHeight, required this.child});

  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double textScale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final double need = minHeight * textScale.clamp(1.0, 1.6);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (!constraints.hasBoundedHeight || constraints.maxHeight >= need) {
          return child;
        }
        return SingleChildScrollView(
          child: SizedBox(height: need, child: child),
        );
      },
    );
  }
}
