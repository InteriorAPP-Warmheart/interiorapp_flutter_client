import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/work_quote.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 금액 숫자는 자릿수가 세로로 맞도록 고정폭 숫자를 쓴다.
const List<FontFeature> moneyFigures = [FontFeature.tabularFigures()];

/// 재료비와 노무비를 구분하는 색. 밝은 바탕과 어두운 바탕에서 따로 쓴다.
Color get _materialColor => AppColors.accent;
Color get _laborColor => AppColors.primary;
const Color _materialOnDark = Color(0xFFB9C9AC);
const Color _laborOnDark = Color(0x99FFFFFF);
const Color _profitColor = Color(0xFFB08D57);
const Color _profitOnDark = Color(0xFFE2C58F);

/// 금액 한 묶음. 합계를 가장 크게 먼저 보여 주고, 아래에 재료비·노무비와 비율을 둔다.
/// [profit]이 있으면 재료비·노무비 아래에 원가 합계와 기업이윤을 더 적고, 합계는 셋을 더한 값이다.
///
/// [compact]는 목록 한 줄 안에 들어가는 작은 모양이다. 합계는 부르는 쪽이 따로 크게 적고,
/// 여기서는 비율 막대와 재료비·노무비 한 줄만 그린다.
class QuoteMoneySummary extends StatelessWidget {
  const QuoteMoneySummary({
    super.key,
    required this.material,
    required this.labor,
    required this.fontScale,
    this.onDark = false,
    this.compact = false,
    this.vatSeparate = false,
    this.totalLabel = '전체 공사비',
    this.profit,
    this.profitRate,
  });

  /// 비어 있는 칸은 null이다. 0은 금액이 0원인 칸이다.
  final int? material;
  final int? labor;
  final double fontScale;
  final bool onDark;
  final bool compact;

  /// 합계 옆에 "부가세 별도"를 붙인다. 부가세 금액은 적지 않는다.
  final bool vatSeparate;

  /// 합계 위에 적는 이름.
  final String totalLabel;

  /// 기업이윤. 원가(재료비 + 노무비)에 [profitRate]를 곱한 금액이다. 없으면 적지 않는다.
  final int? profit;
  final double? profitRate;

  /// 원가. 재료비와 노무비의 합.
  int? get cost {
    if (material == null && labor == null) return null;
    return (material ?? 0) + (labor ?? 0);
  }

  int? get total {
    final int? base = cost;
    if (base == null) return null;
    return base + (profit ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _CompactSplit(
        material: material,
        labor: labor,
        fontScale: fontScale,
        onDark: onDark,
      );
    }
    final int? whole = total;
    final int? base = cost;
    final int? margin = profit;
    final double? rate = profitRate;
    final Color labelColor =
        onDark ? const Color(0xCCFFFFFF) : AppColors.textSecondary;
    final Color totalColor = onDark ? AppColors.white : AppColors.textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppText(
              totalLabel,
              style: TextStyle(
                fontSize: 13 * fontScale,
                fontWeight: FontWeight.w700,
                color: labelColor,
              ),
            ),
            if (vatSeparate) ...[
              const SizedBox(width: 6),
              _VatTag(fontScale: fontScale, onDark: onDark),
            ],
          ],
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AppText.rich(
            TextSpan(
              children: [
                TextSpan(text: whole == null ? '—' : formatWon(whole)),
                if (whole != null)
                  TextSpan(
                    text: '원',
                    style: TextStyle(
                      fontSize: 20 * fontScale,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            softWrap: false,
            style: TextStyle(
              fontSize: 30 * fontScale,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: totalColor,
              fontFeatures: moneyFigures,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _SplitBar(
          material: material,
          labor: labor,
          profit: margin,
          onDark: onDark,
        ),
        const SizedBox(height: 12),
        // 재료비·노무비 비율은 원가 안에서의 비율이다.
        _SplitRow(
          label: '재료비',
          value: material,
          whole: base,
          color: onDark ? _materialOnDark : _materialColor,
          fontScale: fontScale,
          onDark: onDark,
        ),
        const SizedBox(height: 8),
        _SplitRow(
          label: '노무비',
          value: labor,
          whole: base,
          color: onDark ? _laborOnDark : _laborColor,
          fontScale: fontScale,
          onDark: onDark,
        ),
        if (margin != null) ...[
          const SizedBox(height: 10),
          Divider(
            height: 1,
            thickness: 1,
            color: onDark ? const Color(0x26FFFFFF) : AppColors.border,
          ),
          const SizedBox(height: 10),
          _SplitRow(
            label: '원가',
            value: base,
            whole: null,
            fontScale: fontScale,
            onDark: onDark,
          ),
          const SizedBox(height: 8),
          _SplitRow(
            label: '기업이윤',
            value: margin,
            whole: null,
            note: rate == null ? '' : '원가의 ${(rate * 100).round()}%',
            color: onDark ? _profitOnDark : _profitColor,
            fontScale: fontScale,
            onDark: onDark,
          ),
        ],
      ],
    );
  }
}

/// 금액을 "12,000원"처럼 적는다. 없으면 줄표.
String wonText(int? value) => value == null ? '—' : '${formatWon(value)}원';

class _VatTag extends StatelessWidget {
  const _VatTag({required this.fontScale, required this.onDark});

  final double fontScale;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color:
            onDark
                ? const Color(0x26FFFFFF)
                : AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        child: AppText(
          '부가세 별도',
          style: TextStyle(
            fontSize: 11 * fontScale,
            fontWeight: FontWeight.w700,
            color: onDark ? const Color(0xE6FFFFFF) : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// 재료비와 노무비 비율을 한 막대로 보여 준다.
class _SplitBar extends StatelessWidget {
  const _SplitBar({
    required this.material,
    required this.labor,
    required this.onDark,
    this.profit,
    this.height = 6,
  });

  final int? material;
  final int? labor;
  final int? profit;
  final bool onDark;
  final double height;

  @override
  Widget build(BuildContext context) {
    final int m = material ?? 0;
    final int l = labor ?? 0;
    final int p = profit ?? 0;
    final Color empty = onDark ? const Color(0x26FFFFFF) : AppColors.border;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: height,
        child:
            m + l <= 0
                ? ColoredBox(color: empty)
                : Row(
                  children: [
                    if (m > 0)
                      Expanded(
                        flex: m,
                        child: ColoredBox(
                          color: onDark ? _materialOnDark : _materialColor,
                        ),
                      ),
                    if (m > 0 && l > 0) const SizedBox(width: 2),
                    if (l > 0)
                      Expanded(
                        flex: l,
                        child: ColoredBox(
                          color: onDark ? _laborOnDark : _laborColor,
                        ),
                      ),
                    if (p > 0 && m + l > 0) const SizedBox(width: 2),
                    if (p > 0)
                      Expanded(
                        flex: p,
                        child: ColoredBox(
                          color: onDark ? _profitOnDark : _profitColor,
                        ),
                      ),
                  ],
                ),
      ),
    );
  }
}

/// 색 점, 이름, 비율, 금액 한 줄. 금액은 오른쪽 끝에 맞춘다.
class _SplitRow extends StatelessWidget {
  const _SplitRow({
    required this.label,
    required this.value,
    required this.whole,
    required this.fontScale,
    required this.onDark,
    this.color,
    this.note = '',
  });

  final String label;
  final int? value;

  /// 비율을 셀 때 나누는 값. null이면 비율을 적지 않는다.
  final int? whole;

  /// 점 색. null이면 점 자리만 비워 둔다(합계 줄).
  final Color? color;

  /// 비율 대신 적는 짧은 말. 예: "원가의 10%".
  final String note;
  final double fontScale;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final int? amount = value;
    final int? sum = whole;
    final String share =
        note.isNotEmpty
            ? note
            : amount == null || sum == null || sum <= 0
            ? ''
            : '${(amount * 100 / sum).round()}%';
    final Color? dot = color;
    final Color labelColor =
        onDark ? const Color(0xE6FFFFFF) : AppColors.textPrimary;
    final Color shareColor =
        onDark ? const Color(0x99FFFFFF) : AppColors.textSecondary;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration:
              dot == null
                  ? null
                  : BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        AppText(
          label,
          style: TextStyle(
            fontSize: 15 * fontScale,
            fontWeight: FontWeight.w600,
            color: labelColor,
          ),
        ),
        if (share.isNotEmpty) ...[
          const SizedBox(width: 6),
          AppText(
            share,
            style: TextStyle(
              fontSize: 13 * fontScale,
              fontWeight: FontWeight.w600,
              color: shareColor,
              fontFeatures: moneyFigures,
            ),
          ),
        ],
        const SizedBox(width: 12),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: AppText(
              wonText(amount),
              softWrap: false,
              style: TextStyle(
                fontSize: 16 * fontScale,
                fontWeight: FontWeight.w700,
                color: onDark ? AppColors.white : AppColors.textPrimary,
                fontFeatures: moneyFigures,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 목록 한 줄 안의 작은 모양. 비율 막대와 "재료비 x원 · 노무비 y원".
class _CompactSplit extends StatelessWidget {
  const _CompactSplit({
    required this.material,
    required this.labor,
    required this.fontScale,
    required this.onDark,
  });

  final int? material;
  final int? labor;
  final double fontScale;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final Color text =
        onDark ? const Color(0xCCFFFFFF) : AppColors.textSecondary;
    final TextStyle style = TextStyle(
      fontSize: 13 * fontScale,
      fontWeight: FontWeight.w600,
      color: text,
      fontFeatures: moneyFigures,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SplitBar(material: material, labor: labor, onDark: onDark, height: 4),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AppText.rich(
            TextSpan(
              children: [
                _dot(onDark ? _materialOnDark : _materialColor),
                TextSpan(text: ' 재료비 ${wonText(material)}'),
                const TextSpan(text: '   '),
                _dot(onDark ? _laborOnDark : _laborColor),
                TextSpan(text: ' 노무비 ${wonText(labor)}'),
              ],
            ),
            softWrap: false,
            style: style,
          ),
        ),
      ],
    );
  }

  InlineSpan _dot(Color color) => WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}
