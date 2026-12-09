import 'package:flutter/material.dart';

/// 스크롤을 내리면 아래로 빠지고, 올리면 돌아오는 화면 위 버튼과 막대.
///
/// 쇼룸 탭의 탭바, 글쓰기 버튼과 같은 시간과 곡선을 쓴다. [distance]만큼
/// 아래로 밀어 화면 밖으로 내보내고, 숨은 동안에는 눌리지도 읽히지도 않는다.
class ScrollHideChrome extends StatelessWidget {
  const ScrollHideChrome({
    super.key,
    required this.visible,
    required this.distance,
    required this.child,
  });

  final bool visible;

  /// 숨을 때 아래로 내려가는 거리. 화면 아래 끝에서 버튼 위까지보다 크게 준다.
  final double distance;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: visible ? 0 : 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeInOutCubic,
      builder: (BuildContext context, double t, Widget? child) {
        return Transform.translate(
          offset: Offset(0, distance * t),
          child: child,
        );
      },
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: IgnorePointer(
          ignoring: !visible,
          child: ExcludeSemantics(excluding: !visible, child: child),
        ),
      ),
    );
  }
}
