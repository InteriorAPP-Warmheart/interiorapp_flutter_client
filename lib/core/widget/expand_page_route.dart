import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';

/// 카드를 누르면 그 카드 자리에서 화면이 커지며 열린다. 닫을 때는 카드 자리로 돌아간다.
///
/// 사진 잇기: 카드의 사진을 [ExpandSource]로, 새 화면 맨 위 사진을 [ExpandTarget]으로
/// 감싸 두면, 카드 사진이 그대로 미끄러져 새 화면의 사진 자리에 앉는다.
/// 같은 사진이 두 장 겹쳐 보이는 일이 없다. 표시가 없으면 카드 전체를 사진 자리로 보고,
/// 새 화면에 자리가 없으면 사진은 위쪽에 붙어 커지다가 걷힌다.
///
/// 성능: 닫히는 동안에는 화면을 한 장의 그림으로 찍어 그 그림만 줄인다.
/// 긴 글과 사진이 많은 화면을 매 프레임 다른 크기로 다시 그리지 않는다.
/// 열리는 동안에는 내용이 아직 바뀌므로 진짜 화면을 그대로 키운다.
///
/// [context]는 누른 카드의 context여야 카드 자리를 찾는다. 못 찾으면 흐려지며 열린다.
/// iOS에서는 왼쪽 가장자리를 밀어 닫을 수 있다. 미는 만큼 카드 자리로 줄어든다.
/// 기기에서 동작 줄이기를 켜 두면 커지지 않고 흐려지며 열린다.
void openExpandedPage(
  BuildContext context,
  WidgetBuilder page, {
  Widget? cover,
  Color? background,
  double radius = 16,
}) {
  background ??= AppColors.surface;
  final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
  final bool reduceMotion =
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final Rect? source =
      reduceMotion ? null : _rectInNavigator(context, navigator);
  final Rect? photo =
      source == null ? null : _sourcePhotoRect(context, navigator);
  navigator.push<void>(
    _ExpandRoute(
      source: source,
      sourcePhoto: photo ?? source,
      page: page,
      cover: cover,
      background: background,
      radius: radius,
    ),
  );
}

/// 카드 안에서 새 화면의 사진으로 이어질 사진. 카드의 사진을 감싼다.
class ExpandSource extends StatelessWidget {
  const ExpandSource({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// 새 화면에서 카드 사진이 내려앉을 자리. 화면 맨 위 사진을 감싼다.
/// 카드 자리에서 열린 화면이 아니면 아무 일도 하지 않는다.
class ExpandTarget extends StatefulWidget {
  const ExpandTarget({super.key, required this.child});

  final Widget child;

  @override
  State<ExpandTarget> createState() => _ExpandTargetState();
}

class _ExpandTargetState extends State<ExpandTarget> {
  _ExpandLink? _link;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final _ExpandLink? link = _ExpandScope.maybeOf(context);
    if (link == _link) return;
    if (_link?.measure == _measure) _link?.measure = null;
    _link = link;
    if (link != null && link.measure == null) link.measure = _measure;
  }

  @override
  void dispose() {
    if (_link?.measure == _measure) _link?.measure = null;
    super.dispose();
  }

  /// 새 화면 안에서 이 사진이 놓인 자리(전환 전 크기 기준).
  void _measure() {
    final _ExpandLink? link = _link;
    if (link == null || !mounted || link.measure != _measure) return;
    final RenderObject? box = context.findRenderObject();
    final RenderObject? page = link.pageKey.currentContext?.findRenderObject();
    if (box is! RenderBox || page is! RenderBox) return;
    if (!box.attached || !page.attached || !box.hasSize) return;
    final Rect rect = MatrixUtils.transformRect(
      box.getTransformTo(page),
      Offset.zero & box.size,
    );
    if (rect.isEmpty || !rect.isFinite) return;
    link.target.value = rect;
  }

  @override
  Widget build(BuildContext context) {
    final _ExpandLink? link = _link;
    if (link == null) return widget.child;
    if (link.measure == _measure) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    }
    return widget.child;
  }
}

/// 전환과 새 화면 사이의 연락. 새 화면 안에서 사진이 놓인 자리.
class _ExpandLink {
  final GlobalKey pageKey = GlobalKey(debugLabel: 'expand-page');
  final ValueNotifier<Rect?> target = ValueNotifier<Rect?>(null);
  VoidCallback? measure;

  void dispose() => target.dispose();
}

/// 카드 사진이 날아가는 동안 새 화면의 사진 자리를 가리는 덮개.
@visibleForTesting
const Key expandPhotoMaskKey = Key('expand-photo-mask');

class _ExpandScope extends InheritedWidget {
  const _ExpandScope({required this.link, required super.child});

  final _ExpandLink link;

  static _ExpandLink? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ExpandScope>()?.link;

  @override
  bool updateShouldNotify(_ExpandScope oldWidget) => link != oldWidget.link;
}

Rect? _rectInNavigator(BuildContext context, NavigatorState navigator) {
  final RenderObject? object = context.findRenderObject();
  return _boxRectInNavigator(object, navigator);
}

Rect? _boxRectInNavigator(RenderObject? object, NavigatorState navigator) {
  final RenderObject? hostObject = navigator.context.findRenderObject();
  if (object is! RenderBox || hostObject is! RenderBox) return null;
  if (!object.attached || !hostObject.attached) return null;
  if (!object.hasSize || !hostObject.hasSize) return null;
  final Rect rect = MatrixUtils.transformRect(
    object.getTransformTo(hostObject),
    Offset.zero & object.size,
  );
  if (rect.isEmpty || !rect.isFinite) return null;
  return rect;
}

/// 카드 안의 [ExpandSource] 자리. 없으면 null.
Rect? _sourcePhotoRect(BuildContext card, NavigatorState navigator) {
  Element? found;
  void visit(Element element) {
    if (found != null) return;
    if (element.widget is ExpandSource) {
      found = element;
      return;
    }
    element.visitChildren(visit);
  }

  (card as Element).visitChildren(visit);
  final Element? photo = found;
  if (photo == null) return null;
  return _boxRectInNavigator(photo.findRenderObject(), navigator);
}

/// 여는 곡선. Material 3 컨테이너 전환과 같은 곡선으로, 천천히 출발해
/// 가운데서 속도를 내고 길게 감속하며 내려앉는다.
const Curve _openCurve = Curves.easeInOutCubicEmphasized;

/// 닫는 곡선. 여는 곡선을 뒤집으면 카드 크기 근처에서 오래 머물러(전체의 70%)
/// 줄어든 화면이 어중간하게 떠 있는다. 꼬리가 짧은 대칭 곡선을 쓴다.
const Curve _closeCurve = Curves.easeInOutCubic;

/// 밀어서 닫을 때 이 속도(초당 화면 폭) 이상으로 튕기면 손을 떼도 닫힌다.
const double _flingVelocity = 0.8;

/// 손을 뗀 위치가 이보다 덜 열려 있으면 닫는다.
const double _dismissBelow = 0.72;

/// 사진이 새 화면의 사진 자리에 다 도착하는 진행도. 그 뒤로는 자리에 붙어 함께 커진다.
const double _photoArrive = 0.7;

class _ExpandRoute extends PageRoute<void> {
  _ExpandRoute({
    required this.source,
    required this.sourcePhoto,
    required this.page,
    required this.cover,
    required this.background,
    required this.radius,
  });

  final Rect? source;
  final Rect? sourcePhoto;
  final WidgetBuilder page;
  final Widget? cover;
  final Color background;
  final double radius;
  final _ExpandLink _link = _ExpandLink();

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  /// 다 열리면 뒤 목록을 가린다. 커지거나 줄어드는 동안에는 프레임워크가
  /// 알아서 뒤 화면을 보이게 두므로 값을 직접 바꾸지 않는다.
  ///
  /// 전환 상태에 따라 이 값을 바꾸면 프레임워크가 먼저 읽어 가서 뒤 화면이
  /// 끝까지 숨겨지지 않고, 가려진 채로 계속 그려지며 접근성 트리에도 남는다.
  @override
  bool get opaque => true;

  @override
  bool get barrierDismissible => false;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 480);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 340);

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  // ─── 밀어서 닫기 ───

  bool get _canSwipeBack {
    if (source == null) return false;
    if (defaultTargetPlatform != TargetPlatform.iOS) return false;
    final NavigatorState? nav = navigator;
    if (nav == null || nav.userGestureInProgress) return false;
    if (!isCurrent || !isActive) return false;
    if (popDisposition == RoutePopDisposition.doNotPop) return false;
    return animation?.status == AnimationStatus.completed;
  }

  void _swipeStart() => navigator?.didStartUserGesture();

  void _swipeUpdate(double fraction) {
    final AnimationController? c = controller;
    if (c == null) return;
    c.value = (c.value - fraction).clamp(0.0, 1.0);
  }

  void _swipeEnd(double velocity) {
    final AnimationController? c = controller;
    final NavigatorState? nav = navigator;
    if (c == null || nav == null) return;

    final bool close =
        velocity.abs() >= _flingVelocity
            ? velocity > 0
            : c.value < _dismissBelow;

    if (close) {
      final double left = c.value;
      nav.pop();
      if (c.isAnimating) {
        c.animateBack(
          0,
          duration: Duration(
            milliseconds: (320 * left).round().clamp(140, 320),
          ),
          curve: Curves.easeOutCubic,
        );
      }
    } else {
      final double left = 1 - c.value;
      c.animateTo(
        1,
        duration: Duration(milliseconds: (300 * left).round().clamp(120, 300)),
        curve: Curves.easeOutCubic,
      );
    }

    // 손을 뗀 뒤 남은 움직임이 끝날 때까지 곡선 없이(손가락 위치 그대로) 이어 간다.
    if (c.isAnimating) {
      late final AnimationStatusListener done;
      done = (AnimationStatus status) {
        if (status.isAnimating) return;
        nav.didStopUserGesture();
        c.removeStatusListener(done);
      };
      c.addStatusListener(done);
    } else {
      nav.didStopUserGesture();
    }
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _ExpandScope(link: _link, child: page(context));
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final Widget transition = _ExpandTransition(
      animation: animation,
      gesture: navigator!.userGestureInProgressNotifier,
      link: _link,
      source: source,
      sourcePhoto: sourcePhoto,
      cover: cover,
      background: background,
      radius: radius,
      child: child,
    );
    if (source == null || defaultTargetPlatform != TargetPlatform.iOS) {
      return transition;
    }
    return _EdgeSwipeBack(route: this, child: transition);
  }
}

class _ExpandTransition extends StatefulWidget {
  const _ExpandTransition({
    required this.animation,
    required this.gesture,
    required this.link,
    required this.source,
    required this.sourcePhoto,
    required this.cover,
    required this.background,
    required this.radius,
    required this.child,
  });

  final Animation<double> animation;
  final ValueListenable<bool> gesture;
  final _ExpandLink link;
  final Rect? source;
  final Rect? sourcePhoto;
  final Widget? cover;
  final Color background;
  final double radius;
  final Widget child;

  @override
  State<_ExpandTransition> createState() => _ExpandTransitionState();
}

class _ExpandTransitionState extends State<_ExpandTransition> {
  late CurvedAnimation _curved;
  final SnapshotController _snapshot = SnapshotController();

  @override
  void initState() {
    super.initState();
    _attach(widget.animation);
  }

  @override
  void didUpdateWidget(_ExpandTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation ||
        oldWidget.gesture != widget.gesture) {
      oldWidget.animation.removeStatusListener(_status);
      oldWidget.gesture.removeListener(_update);
      _curved.dispose();
      _attach(widget.animation);
    }
  }

  void _attach(Animation<double> animation) {
    _curved = CurvedAnimation(
      parent: animation,
      curve: _openCurve,
      reverseCurve: _closeCurve,
    );
    animation.addStatusListener(_status);
    widget.gesture.addListener(_update);
    _status(animation.status);
  }

  void _detach(Animation<double> animation) {
    animation.removeStatusListener(_status);
    widget.gesture.removeListener(_update);
    _curved.dispose();
  }

  @override
  void dispose() {
    _detach(widget.animation);
    _snapshot.dispose();
    super.dispose();
  }

  void _status(AnimationStatus status) {
    // 닫기 시작할 때 사진 자리를 다시 잰다(그새 스크롤했을 수 있다).
    if (status == AnimationStatus.reverse) widget.link.measure?.call();
    _update();
  }

  /// 닫히는 동안(밀어서 닫는 중 포함)만 화면을 한 장의 그림으로 찍어 줄인다.
  /// 이때는 화면이 다 완성돼 있어 한 번 찍은 그림으로 충분하다.
  /// 열리는 동안에는 사진이 들어오고 내용이 바뀌므로 진짜 화면을 그대로 쓴다.
  /// (찍은 그림은 다시 찍지 않으므로, 열 때 쓰면 처음 모습에 멈춰 사진이 깜빡인다.)
  void _update() {
    final bool closing =
        widget.animation.status == AnimationStatus.reverse ||
        widget.gesture.value;
    _snapshot.allowSnapshotting = widget.source != null && closing;
  }

  @override
  Widget build(BuildContext context) {
    final Rect? source = widget.source;
    if (source == null) {
      return FadeTransition(opacity: _curved, child: widget.child);
    }
    return _GrowingPage(
      raw: widget.animation,
      curved: _curved,
      gesture: widget.gesture,
      target: widget.link.target,
      snapshot: _snapshot,
      pageKey: widget.link.pageKey,
      source: source,
      sourcePhoto: widget.sourcePhoto ?? source,
      radius: widget.radius,
      background: widget.background,
      cover: widget.cover ?? ColoredBox(color: widget.background),
      child: widget.child,
    );
  }
}

class _GrowingPage extends StatelessWidget {
  const _GrowingPage({
    required this.raw,
    required this.curved,
    required this.gesture,
    required this.target,
    required this.snapshot,
    required this.pageKey,
    required this.source,
    required this.sourcePhoto,
    required this.radius,
    required this.background,
    required this.cover,
    required this.child,
  });

  /// 손가락으로 밀 때는 곡선 없이 손 위치를 그대로 따른다.
  final Animation<double> raw;
  final Animation<double> curved;
  final ValueListenable<bool> gesture;
  final ValueListenable<Rect?> target;
  final SnapshotController snapshot;
  final GlobalKey pageKey;
  final Rect source;
  final Rect sourcePhoto;
  final double radius;
  final Color background;
  final Widget cover;
  final Widget child;

  // 잔상 없이 바꾸려면 서로 다른 글자 두 벌이 동시에 비치면 안 된다.
  // 그래서 겹쳐서 바꾸지 않고 차례로 바꾼다(모두 상자 크기 진행도 기준).
  //   1) 상자(바탕색 + 사진)가 카드 위에 나타난다. 카드 글자는 바탕색으로 사라지고
  //      사진은 같은 자리라 그대로 보인다. 이때 새 화면 내용은 아직 안 보인다.
  //   2) 그 다음 새 화면 내용이 바탕색 위에 나타난다.
  // 닫을 때는 반대 순서다.
  static const Interval _boxIn = Interval(0.0, 0.10, curve: Curves.easeOut);
  static const Interval _pageIn = Interval(0.12, 0.55, curve: Curves.easeOut);

  // 사진 자리가 있을 때: 자리에 도착한 뒤 겹친 채로 걷힌다(같은 자리라 티가 안 난다).
  static const Interval _photoMove = Interval(
    0.0,
    _photoArrive,
    curve: Curves.linear,
  );
  static const Interval _photoOut = Interval(0.8, 1.0, curve: Curves.easeIn);

  // 사진 자리가 없을 때: 카드 비율로 위쪽에 붙어 커지다가 걷힌다.
  static const Interval _coverOut = Interval(0.2, 0.6, curve: Curves.easeInOut);

  @override
  Widget build(BuildContext context) {
    final double coverAspect =
        sourcePhoto.width <= 0 ? 1 : sourcePhoto.height / sourcePhoto.width;
    final Widget snapshotPage = SnapshotWidget(
      controller: snapshot,
      mode: SnapshotMode.normal,
      child: RepaintBoundary(child: KeyedSubtree(key: pageKey, child: child)),
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size screen = constraints.biggest;
        final Rect end = Offset.zero & screen;
        return AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[
            raw,
            curved,
            gesture,
            target,
          ]),
          builder: (BuildContext context, Widget? page) {
            final double t = gesture.value ? raw.value : curved.value;
            final double time = raw.value;
            final Rect rect = Rect.lerp(source, end, t)!;
            final double scale =
                screen.width <= 0
                    ? 1
                    : (rect.width / screen.width).clamp(0.05, 1.0);
            final double pageOpacity = _pageIn.transform(t);

            // 사진이 있을 자리(이 프레임의 화면 크기 기준, 둥근 상자 안 좌표).
            final Rect? landing = target.value;
            final Rect photo;
            final double photoOpacity;
            // 사진이 날아오는 동안 새 화면의 사진 자리를 가릴 칸. 도착하면 걷는다.
            Rect? mask;
            if (landing != null) {
              final Rect inPage = Rect.fromLTWH(
                landing.left * scale,
                landing.top * scale,
                landing.width * scale,
                landing.height * scale,
              );
              final double move = _photoMove.transform(t);
              photo =
                  Rect.lerp(sourcePhoto.shift(-rect.topLeft), inPage, move)!;
              photoOpacity = 1 - _photoOut.transform(t);
              if (move < 1) mask = inPage;
            } else {
              final double top = sourcePhoto.top - source.top;
              final Rect fromTop = Rect.fromLTWH(
                0,
                lerpDouble(top, 0, t)!,
                rect.width,
                math.min(rect.height, rect.width * coverAspect),
              );
              photo = fromTop;
              photoOpacity = 1 - _coverOut.transform(time);
            }

            // 상자 전체에 투명도를 걸면 매 프레임 상자를 통째로 따로 그렸다가 합쳐야 한다
            // (고해상도 안드로이드 기기에서 프레임당 5~14ms). 조각마다 따로 건다.
            final double box = _boxIn.transform(t);

            return Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.24 * t),
                  ),
                ),
                Positioned.fromRect(
                  rect: rect,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      lerpDouble(radius, 0, t)!,
                    ),
                    child: CustomPaint(
                      painter: _BoxPainter(
                        color: background.withValues(alpha: background.a * box),
                        // 나타나고 걷히는 동안에는 사진 자리에 바탕색을 칠하지 않는다.
                        // 칠하면 반투명한 바탕색이 사진 밑에서 비쳐 사진이 뿌옇게 옅어진다.
                        hole: box < 1 && photoOpacity > 0.01 ? photo : null,
                      ),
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
                              child: Opacity(opacity: pageOpacity, child: page),
                            ),
                          ),
                          if (mask != null)
                            Positioned.fromRect(
                              rect: mask,
                              child: IgnorePointer(
                                child: ColoredBox(
                                  key: expandPhotoMaskKey,
                                  // 새 화면 내용이 보일 때만 가린다.
                                  color:
                                      pageOpacity > 0
                                          ? background
                                          : const Color(0x00000000),
                                ),
                              ),
                            ),
                          if (photoOpacity > 0.01)
                            Positioned.fromRect(
                              rect: photo,
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: photoOpacity * box,
                                  child: cover,
                                ),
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
          child: snapshotPage,
        );
      },
    );
  }
}

/// 상자 바탕색. [hole]이 있으면 그 칸은 비워 두고 칠한다.
class _BoxPainter extends CustomPainter {
  const _BoxPainter({required this.color, required this.hole});

  final Color color;
  final Rect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a <= 0) return;
    final Paint paint = Paint()..color = color;
    final Rect? skip = hole;
    if (skip == null) {
      canvas.drawRect(Offset.zero & size, paint);
      return;
    }
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRect(skip.intersect(Offset.zero & size)),
      paint,
    );
  }

  @override
  bool shouldRepaint(_BoxPainter oldDelegate) =>
      color != oldDelegate.color || hole != oldDelegate.hole;
}

/// 왼쪽 가장자리를 오른쪽으로 밀면 화면이 카드 자리로 줄어들며 닫힌다(iOS).
class _EdgeSwipeBack extends StatefulWidget {
  const _EdgeSwipeBack({required this.route, required this.child});

  final _ExpandRoute route;
  final Widget child;

  @override
  State<_EdgeSwipeBack> createState() => _EdgeSwipeBackState();
}

class _EdgeSwipeBackState extends State<_EdgeSwipeBack> {
  late final HorizontalDragGestureRecognizer _drag;
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _drag =
        HorizontalDragGestureRecognizer(debugOwner: this)
          ..onStart = _start
          ..onUpdate = _update
          ..onEnd = _end
          ..onCancel = _cancel;
  }

  @override
  void dispose() {
    _drag.dispose();
    if (_active) widget.route.navigator?.didStopUserGesture();
    super.dispose();
  }

  double get _width => math.max(context.size?.width ?? 1, 1);

  void _down(PointerDownEvent event) {
    if (widget.route._canSwipeBack) _drag.addPointer(event);
  }

  void _start(DragStartDetails details) {
    _active = true;
    widget.route._swipeStart();
  }

  void _update(DragUpdateDetails details) {
    if (!_active) return;
    widget.route._swipeUpdate((details.primaryDelta ?? 0) / _width);
  }

  void _end(DragEndDetails details) {
    if (!_active) return;
    _active = false;
    widget.route._swipeEnd(details.velocity.pixelsPerSecond.dx / _width);
  }

  void _cancel() {
    if (!_active) return;
    _active = false;
    widget.route._swipeEnd(0);
  }

  @override
  Widget build(BuildContext context) {
    final double edge = math.max(20, MediaQuery.paddingOf(context).left);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        PositionedDirectional(
          start: 0,
          width: edge,
          top: 0,
          bottom: 0,
          child: Listener(
            onPointerDown: _down,
            behavior: HitTestBehavior.translucent,
          ),
        ),
      ],
    );
  }
}
