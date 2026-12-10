import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/build/ui/space_routes.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_asset_image.dart';
import 'package:interiorapp_flutter_client/core/widget/app_button.dart';
import 'package:interiorapp_flutter_client/core/widget/app_logo.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

const String _keyVisual = 'assets/images/home/wapll_home_01.webp';
const String _mascots = 'assets/mascot/showroom/wapll_mascot_assets';
const String _mascotSurprise = '$_mascots/06_surprise.webp';
const String _mascotHappy = '$_mascots/05_happy_sit_loop.webp';
const String _mascotCheer = '$_mascots/12_happy_transition.webp';
const String _spaces = 'assets/images/app_images';

/// 본문이 넓은 화면에서 퍼지지 않게 잡는 폭.
const double _pageWidth = 640;

/// 첫 배너에서 여는 와플 소개. 기획전 페이지처럼 위에서 아래로 한 장으로 읽힌다.
class WapllIntroScreen extends StatefulWidget {
  const WapllIntroScreen({super.key});

  @override
  State<WapllIntroScreen> createState() => _WapllIntroScreenState();
}

class _WapllIntroScreenState extends State<WapllIntroScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _consult() => context.push(SpaceRoutes.prepCreate);

  @override
  Widget build(BuildContext context) {
    final double s = ResponsiveSize.fontScale(context);
    final EdgeInsets inset = ResponsiveSize.textInset(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        toolbarHeight: ResponsiveSize.appBarHeight(context),
        title: const AppText('와플'),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(inset.left, 12, inset.right, 12),
            child: AppButton(label: '견적 상담하기', onPressed: _consult),
          ),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scroll,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _pageWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _KeyVisual(),
                _Lead(s: s),
                _Worry(s: s, scroll: _scroll),
                _CostPoint(s: s, scroll: _scroll),
                _DirectPoint(s: s, scroll: _scroll),
                _AppPoint(s: s, scroll: _scroll),
                _SpacePoint(s: s, scroll: _scroll),
                _Closing(s: s, scroll: _scroll),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 화면에 들어오면 한 번 아래에서 떠오른다. 움직임 줄이기를 켜면 바로 보인다.
class _Reveal extends StatefulWidget {
  const _Reveal({required this.scroll, required this.child});

  final ScrollController scroll;
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _motion,
    curve: Curves.easeOutCubic,
  );
  bool _listening = true;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    if (_listening) widget.scroll.removeListener(_check);
    _motion.dispose();
    super.dispose();
  }

  void _check() {
    if (!mounted || !_listening) return;
    final RenderObject? object = context.findRenderObject();
    if (object is! RenderBox || !object.hasSize || !object.attached) return;
    final double top = object.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.sizeOf(context).height * 0.88) return;
    _listening = false;
    widget.scroll.removeListener(_check);
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.value = 1;
    } else {
      _motion.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: AnimatedBuilder(
        animation: _curve,
        child: widget.child,
        builder: (BuildContext context, Widget? child) {
          return Transform.translate(
            offset: Offset(0, 20 * (1 - _curve.value)),
            child: child,
          );
        },
      ),
    );
  }
}

/// 한 구간. 바탕색이 화면 끝까지 닿고, 내용만 옆 여백을 둔다.
class _Band extends StatelessWidget {
  const _Band({
    required this.child,
    this.color,
    this.top = 56,
    this.bottom = 56,
  });

  final Widget child;
  final Color? color;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets inset = ResponsiveSize.textInset(context);
    return ColoredBox(
      color: color ?? AppColors.surface,
      child: Padding(
        padding: EdgeInsets.fromLTRB(inset.left, top, inset.right, bottom),
        child: child,
      ),
    );
  }
}

/// 홈 배너와 같은 그림. 눌러 들어온 배너가 그대로 이어진다.
class _KeyVisual extends StatelessWidget {
  const _KeyVisual();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double ratio = MediaQuery.devicePixelRatioOf(context);
        return AspectRatio(
          aspectRatio: 1344 / 756,
          child: AppAssetImage(
            _keyVisual,
            fit: BoxFit.cover,
            cacheWidth: (box.maxWidth * ratio).round(),
            filterQuality: FilterQuality.medium,
            semanticLabel: '투명한 견적, 정직한 시공. 이제, 와플과 함께하세요',
          ),
        );
      },
    );
  }
}

class _Lead extends StatelessWidget {
  const _Lead({required this.s});

  final double s;

  @override
  Widget build(BuildContext context) {
    const List<(IconData, String)> promises = <(IconData, String)>[
      (Icons.receipt_long_outlined, '투명한 가격'),
      (Icons.handshake_outlined, '정직한 시공'),
      (Icons.savings_outlined, '합리적인 제안'),
    ];
    return _Band(
      top: 36,
      bottom: 44,
      child: Column(
        children: [
          AppText(
            'BETTER SPACE, GREATER VALUE',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11 * s,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.2,
              color: AppColors.waffle,
            ),
          ),
          const SizedBox(height: 14),
          AppText(
            '인테리어의 새로운 기준,\n와플',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28 * s,
              height: 1.32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          AppText(
            '견적부터 시공까지,\n숨기는 것 없이 보여드려요.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15 * s,
              height: 1.55,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 28),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (IconData icon, String label) in promises)
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.waffle.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 24, color: AppColors.waffle),
                      ),
                      const SizedBox(height: 10),
                      AppText(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13 * s,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Worry extends StatelessWidget {
  const _Worry({required this.s, required this.scroll});

  final double s;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    const List<String> worries = <String>[
      '이 견적, 믿어도 되는 걸까요?',
      '어디에 얼마가 드는지 모르겠어요.',
      '공사하다 보면 비용이 계속 늘어나요.',
    ];
    return _Band(
      color: AppColors.background,
      bottom: 48,
      child: _Reveal(
        scroll: scroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppText(
              '인테리어 앞에서\n이런 걱정, 해보셨죠?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22 * s,
                height: 1.38,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 28),
            for (final (int i, String worry) in worries.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              _Bubble(text: worry, right: i.isOdd, s: s),
            ],
            const SizedBox(height: 20),
            const Center(
              child: AppAssetImage(
                _mascotSurprise,
                width: 96,
                height: 96,
                cacheWidth: 288,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: 16),
            Icon(
              Icons.keyboard_double_arrow_down_rounded,
              size: 26,
              color: AppColors.waffle,
            ),
            const SizedBox(height: 12),
            AppText.rich(
              TextSpan(
                children: <InlineSpan>[
                  const TextSpan(text: '그래서 '),
                  TextSpan(
                    text: '와플',
                    style: TextStyle(color: AppColors.waffle),
                  ),
                  const TextSpan(text: '은 이렇게 합니다'),
                ],
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20 * s,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.right, required this.s});

  final String text;
  final bool right;
  final double s;

  @override
  Widget build(BuildContext context) {
    const Radius round = Radius.circular(20);
    const Radius tail = Radius.circular(6);
    return Align(
      alignment: right ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.82,
        alignment: right ? Alignment.centerRight : Alignment.centerLeft,
        child: Align(
          alignment: right ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: round,
                topRight: round,
                bottomLeft: right ? round : tail,
                bottomRight: right ? tail : round,
              ),
              border: Border.all(color: AppColors.border),
            ),
            child: AppText(
              text,
              style: TextStyle(
                fontSize: 15 * s,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 구간 머리. "POINT 01" 아래 큰 제목과 한 줄 설명이 온다.
class _PointHead extends StatelessWidget {
  const _PointHead({
    required this.number,
    required this.title,
    required this.body,
    required this.s,
  });

  final String number;
  final String title;
  final String body;
  final double s;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.waffle,
            borderRadius: BorderRadius.circular(100),
          ),
          child: AppText(
            'POINT $number',
            style: TextStyle(
              fontSize: 11 * s,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AppColors.white,
            ),
          ),
        ),
        const SizedBox(height: 16),
        AppText(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24 * s,
            height: 1.36,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        AppText(
          body,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15 * s,
            height: 1.55,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

class _CostPoint extends StatelessWidget {
  const _CostPoint({required this.s, required this.scroll});

  final double s;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    const List<(IconData, String, String)> items = <(IconData, String, String)>[
      (Icons.layers_outlined, '자재비', '공간에 들어가는 자재'),
      (Icons.engineering_outlined, '인건비', '현장에서 일하는 사람'),
      (Icons.receipt_outlined, '경비', '공사에 드는 그 밖의 비용'),
    ];
    return _Band(
      child: _Reveal(
        scroll: scroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PointHead(
              number: '01',
              title: '공사비, 항목 그대로\n보여드려요',
              body: '무엇에 얼마가 드는지 나눠서 보여드리고,\n와플의 몫도 숨기지 않아요.',
              s: s,
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.brand.withValues(alpha: 0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppText(
                        '와플 견적서',
                        style: TextStyle(
                          fontSize: 13 * s,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      for (final (int i, (IconData, String, String) item)
                          in items.indexed) ...[
                        if (i > 0) const SizedBox(height: 14),
                        _CostRow(
                          icon: item.$1,
                          label: item.$2,
                          note: item.$3,
                          s: s,
                        ),
                      ],
                      const SizedBox(height: 18),
                      const _Dashes(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: AppText(
                              '실제 공사 비용',
                              style: TextStyle(
                                fontSize: 16 * s,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          AppText(
                            '세 가지의 합',
                            style: TextStyle(
                              fontSize: 13 * s,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.waffle.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    '기업 이윤',
                                    style: TextStyle(
                                      fontSize: 15 * s,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  AppText(
                                    '공사 비용 합계에 산정',
                                    style: TextStyle(
                                      fontSize: 13 * s,
                                      height: 1.4,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            AppText(
                              '10%',
                              style: TextStyle(
                                fontSize: 32 * s,
                                height: 1.1,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                                color: AppColors.waffle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  top: -44,
                  right: 6,
                  child: AppAssetImage(
                    _mascotHappy,
                    width: 72,
                    height: 72,
                    cacheWidth: 216,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppText(
              '부가세와 별도·추가 공사는 견적에서 따로 안내합니다.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12 * s,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CostRow extends StatelessWidget {
  const _CostRow({
    required this.icon,
    required this.label,
    required this.note,
    required this.s,
  });

  final IconData icon;
  final String label;
  final String note;
  final double s;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.fill,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                label,
                style: TextStyle(
                  fontSize: 15 * s,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 1),
              AppText(
                note,
                style: TextStyle(
                  fontSize: 13 * s,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.check_circle_rounded, size: 20, color: AppColors.waffle),
      ],
    );
  }
}

/// 견적서의 점선.
class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: CustomPaint(painter: _DashPainter(AppColors.border)),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint =
        Paint()
          ..color = color
          ..strokeWidth = 1.5;
    for (double x = 0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, 0.5), Offset(x + 5, 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _DirectPoint extends StatelessWidget {
  const _DirectPoint({required this.s, required this.scroll});

  final double s;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    const List<(String, String)> rows = <(String, String)>[
      ('믿을 수 없는 견적', '항목이 보이는 견적'),
      ('전부 맡겨 둔 비용', '자재·인력을 선택'),
      ('계속 추가되는 비용', '필요한 만큼만'),
    ];
    final Color line = AppColors.border;
    final Color chosen = AppColors.waffle.withValues(alpha: 0.10);

    Widget cell(String text, {required bool ours, bool head = false}) {
      return Container(
        color: ours ? chosen : null,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
        child: Row(
          mainAxisAlignment:
              head ? MainAxisAlignment.center : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!head) ...[
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  ours ? Icons.check_circle_rounded : Icons.close_rounded,
                  size: 18,
                  color: ours ? AppColors.waffle : AppColors.hint,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: AppText(
                text,
                textAlign: head ? TextAlign.center : TextAlign.start,
                style: TextStyle(
                  fontSize: (head ? 15 : 14) * s,
                  height: 1.35,
                  fontWeight: head || ours ? FontWeight.w800 : FontWeight.w500,
                  color:
                      ours || head
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return _Band(
      color: AppColors.background,
      child: _Reveal(
        scroll: scroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PointHead(
              number: '02',
              title: '맡겨 두는 공사 말고,\n직접 고르는 공사',
              body: '와플은 직영 공사예요.\n자재도 인력도 보고 고를 수 있어요.',
              s: s,
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: line),
                ),
                child: Table(
                  defaultVerticalAlignment:
                      TableCellVerticalAlignment.intrinsicHeight,
                  border: TableBorder(
                    horizontalInside: BorderSide(color: line),
                    verticalInside: BorderSide(color: line),
                  ),
                  children: <TableRow>[
                    TableRow(
                      children: [
                        cell('도급 공사', ours: false, head: true),
                        cell('와플 직영 공사', ours: true, head: true),
                      ],
                    ),
                    for (final (String theirs, String ours) in rows)
                      TableRow(
                        children: [
                          cell(theirs, ours: false),
                          cell(ours, ours: true),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.brand,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 28,
                    color: AppColors.waffle,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          '감리가 함께해요',
                          style: TextStyle(
                            fontSize: 16 * s,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        AppText(
                          '믿을 만한 감리가 공사를 돕습니다.',
                          style: TextStyle(
                            fontSize: 13 * s,
                            height: 1.45,
                            color: AppColors.white.withValues(alpha: 0.74),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppPoint extends StatelessWidget {
  const _AppPoint({required this.s, required this.scroll});

  final double s;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    const List<(IconData, String, String)> steps = <(IconData, String, String)>[
      (Icons.chat_bubble_outline, '상담', '필요한 이야기를 앱에서 바로'),
      (Icons.receipt_long_outlined, '견적', '항목이 보이는 견적서'),
      (Icons.timeline_outlined, '진행', '현장의 흐름을 한눈에'),
      (Icons.folder_outlined, '자료', '주고받은 기록이 그대로'),
    ];
    return _Band(
      child: _Reveal(
        scroll: scroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PointHead(
              number: '03',
              title: '상담부터 현장까지,\n앱 하나로',
              body: '여기저기 연락할 필요 없이\n한곳에서 이어집니다.',
              s: s,
            ),
            for (final (int i, (IconData, String, String) step)
                in steps.indexed)
              _Step(
                number: i + 1,
                icon: step.$1,
                title: step.$2,
                note: step.$3,
                last: i == steps.length - 1,
                s: s,
              ),
          ],
        ),
      ),
    );
  }
}

/// 번호가 세로 선으로 이어지는 한 단계.
class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.icon,
    required this.title,
    required this.note,
    required this.last,
    required this.s,
  });

  final int number;
  final IconData icon;
  final String title;
  final String note;
  final bool last;
  final double s;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.waffle,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.waffle.withValues(alpha: 0.25),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            title,
                            style: TextStyle(
                              fontSize: 16 * s,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          AppText(
                            note,
                            style: TextStyle(
                              fontSize: 13 * s,
                              height: 1.45,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(icon, size: 24, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpacePoint extends StatelessWidget {
  const _SpacePoint({required this.s, required this.scroll});

  final double s;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    const List<(String, String)> spaces = <(String, String)>[
      ('wapll_cafe.webp', '카페'),
      ('wapll_bakery.webp', '베이커리'),
      ('wapll_korean.webp', '한식당'),
      ('wapll_hairshop.webp', '헤어숍'),
      ('wapll_medical_clinic.webp', '병원'),
      ('wapll_pub.webp', '주점'),
    ];
    const List<(IconData, String)> flow = <(IconData, String)>[
      (Icons.photo_outlined, '끝난 공간'),
      (Icons.grid_view_rounded, '쇼룸'),
      (Icons.person_outline, '다음 사람'),
    ];
    final EdgeInsets inset = ResponsiveSize.textInset(context);
    final double ratio = MediaQuery.devicePixelRatioOf(context);

    return ColoredBox(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 56),
        child: _Reveal(
          scroll: scroll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: inset.left),
                child: _PointHead(
                  number: '04',
                  title: '끝난 공간의 경험이\n다음 사람에게',
                  body: '완성된 공간은 쇼룸에 남아\n다음 사장님의 참고가 됩니다.',
                  s: s,
                ),
              ),
              // 옆으로 넘기는 줄은 화면 끝까지 닿는다.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: inset.left),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (int i, (String, String) space)
                        in spaces.indexed) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: AppAssetImage(
                              '$_spaces/${space.$1}',
                              width: 132,
                              height: 132,
                              cacheWidth: (132 * ratio).round(),
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.medium,
                              excludeFromSemantics: true,
                            ),
                          ),
                          const SizedBox(height: 8),
                          AppText(
                            space.$2,
                            style: TextStyle(
                              fontSize: 13 * s,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: inset.left),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      for (final (int i, (IconData, String) node)
                          in flow.indexed) ...[
                        if (i > 0)
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: AppColors.waffle,
                          ),
                        Expanded(
                          child: Column(
                            children: [
                              Icon(
                                node.$1,
                                size: 24,
                                color: AppColors.textPrimary,
                              ),
                              const SizedBox(height: 8),
                              AppText(
                                node.$2,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13 * s,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Closing extends StatelessWidget {
  const _Closing({required this.s, required this.scroll});

  final double s;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    const List<String> promises = <String>['투명한 견적', '합리적인 시공', '이어지는 경험'];
    return _Band(
      color: AppColors.brand,
      top: 52,
      bottom: 52,
      child: _Reveal(
        scroll: scroll,
        child: Column(
          children: [
            const AppAssetImage(
              _mascotCheer,
              width: 112,
              height: 112,
              cacheWidth: 336,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: 18),
            AppText(
              '더 좋은 공간을 만드는\n새로운 방법.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25 * s,
                height: 1.36,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.7,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 10),
            AppText(
              '이제 와플과 시작하세요.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15 * s,
                fontWeight: FontWeight.w500,
                color: AppColors.white.withValues(alpha: 0.74),
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final String promise in promises)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: AppColors.waffle,
                        ),
                        const SizedBox(width: 5),
                        AppText(
                          promise,
                          style: TextStyle(
                            fontSize: 13 * s,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            const AppLogo(onDark: true, height: 16),
          ],
        ),
      ),
    );
  }
}
