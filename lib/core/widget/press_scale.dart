import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// 누르고 있는 동안 카드가 살짝 눌려 들어간다. 손을 떼면 부드럽게 돌아온다.
///
/// 탭 처리는 하지 않는다. 안쪽의 GestureDetector·InkWell이 그대로 탭을 받는다.
/// 포인터만 엿보므로 스크롤·페이지 넘김과 경쟁하지 않는다.
/// 스크롤하려고 닿은 손가락에 반응하지 않도록, 잠깐 머문 뒤에 눌림을 보이고
/// 손가락이 움직이기 시작하면 바로 되돌린다.
///
/// 카드 자리에서 화면이 열리는 전환([openExpandedPage])과 함께 쓸 때는
/// 이 위젯을 카드 build의 가장 바깥에 둔다. 그래야 카드 자리를 눌림 전 크기로 잰다.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.pressedScale = 0.97});

  final Widget child;
  final double pressedScale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  static const Duration _hold = Duration(milliseconds: 60);

  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
    reverseDuration: const Duration(milliseconds: 260),
  );
  late final Animation<double> _scale = _press.drive(
    CurveTween(curve: Curves.easeOut),
  );

  Timer? _delay;
  int? _pointer;
  Offset _origin = Offset.zero;

  @override
  void dispose() {
    _delay?.cancel();
    _press.dispose();
    super.dispose();
  }

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _down(PointerDownEvent event) {
    if (_pointer != null || _reduceMotion) return;
    _pointer = event.pointer;
    _origin = event.position;
    _delay?.cancel();
    _delay = Timer(_hold, () {
      if (mounted && _pointer != null) _press.forward();
    });
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    if ((event.position - _origin).distance > kTouchSlop) _release();
  }

  void _up(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _release();
  }

  void _release() {
    _pointer = null;
    _delay?.cancel();
    _delay = null;
    if (_press.value > 0 || _press.isAnimating) _press.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      behavior: HitTestBehavior.deferToChild,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (BuildContext context, Widget? child) {
          final double s = 1 - (1 - widget.pressedScale) * _scale.value;
          return Transform.scale(scale: s, child: child);
        },
        child: widget.child,
      ),
    );
  }
}
