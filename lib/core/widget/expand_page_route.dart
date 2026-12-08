import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// 카드를 누르면 그 카드 자리에서 화면이 커지며 열린다. 닫을 때는 카드 자리로 돌아간다.
///
/// 새 화면은 화면 크기로 한 번만 배치하고, 보이는 크기만 키운다.
/// 커지는 동안에는 [cover](보통 카드 사진)를 위에 얹었다가 서서히 걷어 낸다.
/// [context]는 누른 카드의 context여야 카드 자리를 찾는다. 못 찾으면 흐려지며 열린다.
void openExpandedPage(
  BuildContext context,
  WidgetBuilder page, {
  Widget? cover,
  Color background = Colors.white,
  double radius = 16,
}) {
  final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
  final Rect? source = _cardRectInNavigator(context, navigator);
  navigator.push<void>(
    _ExpandRoute(
      source: source,
      page: page,
      cover: cover,
      background: background,
      radius: radius,
    ),
  );
}

Rect? _cardRectInNavigator(BuildContext context, NavigatorState navigator) {
  final RenderObject? cardObject = context.findRenderObject();
  final RenderObject? hostObject = navigator.context.findRenderObject();
  if (cardObject is! RenderBox || hostObject is! RenderBox) return null;
  final RenderBox card = cardObject;
  final RenderBox host = hostObject;
  if (!card.attached || !host.attached || !card.hasSize || !host.hasSize) {
    return null;
  }
  final Offset origin = host.localToGlobal(Offset.zero);
  return (card.localToGlobal(Offset.zero) - origin) & card.size;
}

class _ExpandRoute extends PageRoute<void> {
  _ExpandRoute({
    required this.source,
    required this.page,
    required this.cover,
    required this.background,
    required this.radius,
  });

  final Rect? source;
  final WidgetBuilder page;
  final Widget? cover;
  final Color background;
  final double radius;
  bool _settled = false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  /// 커지는 동안은 뒤 목록이 보이고, 다 열리면 목록을 가린다.
  @override
  bool get opaque => _settled;

  @override
  bool get barrierDismissible => false;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 460);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 380);

  @override
  void install() {
    super.install();
    animation!.addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) {
    final bool settled = status == AnimationStatus.completed;
    if (settled == _settled) return;
    _settled = settled;
    changedInternalState();
  }

  @override
  void dispose() {
    animation?.removeStatusListener(_onStatus);
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return page(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _ExpandTransition(
      animation: animation,
      source: source,
      cover: cover,
      background: background,
      radius: radius,
      child: child,
    );
  }
}

class _ExpandTransition extends StatefulWidget {
  const _ExpandTransition({
    required this.animation,
    required this.source,
    required this.cover,
    required this.background,
    required this.radius,
    required this.child,
  });

  final Animation<double> animation;
  final Rect? source;
  final Widget? cover;
  final Color background;
  final double radius;
  final Widget child;

  @override
  State<_ExpandTransition> createState() => _ExpandTransitionState();
}

class _ExpandTransitionState extends State<_ExpandTransition> {
  late final CurvedAnimation _expand;
  late final CurvedAnimation _fade;

  @override
  void initState() {
    super.initState();
    _expand = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.fastOutSlowIn,
      reverseCurve: Curves.fastOutSlowIn,
    );
    _fade = CurvedAnimation(
      parent: widget.animation,
      curve: const Interval(0.18, 0.62, curve: Curves.easeOut),
      reverseCurve: const Interval(0.0, 0.45, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _expand.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Rect? source = widget.source;
    if (source == null) {
      return FadeTransition(opacity: _expand, child: widget.child);
    }
    return _GrowingPage(
      expand: _expand,
      coverFade: _fade,
      source: source,
      radius: widget.radius,
      background: widget.background,
      cover: _cover(),
      child: widget.child,
    );
  }

  Widget _cover() => widget.cover ?? ColoredBox(color: widget.background);
}

class _GrowingPage extends StatelessWidget {
  const _GrowingPage({
    required this.expand,
    required this.coverFade,
    required this.source,
    required this.radius,
    required this.background,
    required this.cover,
    required this.child,
  });

  final Animation<double> expand;
  final Animation<double> coverFade;
  final Rect source;
  final double radius;
  final Color background;
  final Widget cover;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size screen = constraints.biggest;
        final Rect end = Offset.zero & screen;
        return AnimatedBuilder(
          animation: expand,
          builder: (BuildContext context, Widget? page) {
            final double t = expand.value;
            final Rect rect = Rect.lerp(source, end, t)!;
            final double scale =
                screen.width <= 0
                    ? 1
                    : (rect.width / screen.width).clamp(0.05, 1.0);
            final double coverOpacity = (1 - coverFade.value).clamp(0.0, 1.0);
            return Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: Colors.black.withValues(alpha: 0.22 * t)),
                Positioned.fromRect(
                  rect: rect,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      lerpDouble(radius, 0, t)!,
                    ),
                    child: ColoredBox(
                      color: background,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          OverflowBox(
                            alignment: Alignment.topLeft,
                            minWidth: screen.width,
                            maxWidth: screen.width,
                            minHeight: screen.height,
                            maxHeight: screen.height,
                            child: Transform.scale(
                              alignment: Alignment.topLeft,
                              scale: scale,
                              child: page,
                            ),
                          ),
                          if (coverOpacity > 0.01)
                            IgnorePointer(
                              child: Opacity(
                                opacity: coverOpacity,
                                child: cover,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          child: RepaintBoundary(child: child),
        );
      },
    );
  }
}
