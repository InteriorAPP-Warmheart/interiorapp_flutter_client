part of '../project_progress_view.dart';

enum _SignalTone { strong, quiet }

class _SignalBar extends StatelessWidget {
  const _SignalBar({
    required this.icon,
    required this.title,
    required this.note,
    required this.fontScale,
    this.tone = _SignalTone.strong,
  });

  final IconData icon;
  final String title;
  final String note;
  final double fontScale;
  final _SignalTone tone;

  @override
  Widget build(BuildContext context) {
    final bool strong = tone == _SignalTone.strong;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: strong ? AppColors.primary : const Color(0xFFE7EBE4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: strong ? AppColors.white : AppColors.accent,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15 * fontScale,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: strong ? AppColors.white : AppColors.textPrimary,
                    ),
                  ),
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13 * fontScale,
                        height: 1.35,
                        color:
                            strong
                                ? const Color(0xD9FFFFFF)
                                : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const BoxDecoration _card = BoxDecoration(
  color: AppColors.surface,
  borderRadius: BorderRadius.all(Radius.circular(16)),
  border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
);

/// 내용이 화면에 다 들어가면 당겨도 움직이지 않는다. 넘칠 때만 스크롤한다.
class _ScrollOnlyWhenNeeded extends ScrollPhysics {
  const _ScrollOnlyWhenNeeded({super.parent});

  @override
  _ScrollOnlyWhenNeeded applyTo(ScrollPhysics? ancestor) {
    return _ScrollOnlyWhenNeeded(parent: buildParent(ancestor));
  }

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    if (position.maxScrollExtent <= 0) return value - position.pixels;
    return super.applyBoundaryConditions(position, value);
  }
}

String _shown(String value) {
  final String text = value.trim();
  return text.isEmpty ? '확인 중' : text;
}

String _consultText(String? value) {
  if (value == null) return '확인 중';
  final String text = value.trim();
  if (text.isEmpty) return '아직 정하지 못했어요';
  return text;
}

String _briefBudget(PrepRecord record) {
  final String amount = record.budget.trim();
  if (amount.isNotEmpty) return amount;
  return _shown(record.budgetRange);
}

// ─── 단계 화면 공통 ─────────────────────────────────────────────────────────

/// 단계 화면 맨 위. 지금 상태를 한 문장으로, 아래에 짧은 설명을 둔다.
class _StageHeader extends StatelessWidget {
  const _StageHeader({
    required this.title,
    required this.fontScale,
    this.note = '',
    this.badge = '',
  });

  final String title;
  final String note;

  /// 제목 위 작은 표시. 예: D-3, 진행중.
  final String badge;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (badge.isNotEmpty) ...[
          _Pill(text: badge, fontScale: fontScale),
          const SizedBox(height: 10),
        ],
        Text(
          title,
          style: TextStyle(
            fontSize: 22 * fontScale,
            height: 1.3,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: AppColors.textPrimary,
          ),
        ),
        if (note.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            note,
            style: TextStyle(
              fontSize: 15 * fontScale,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// 작은 상태 표시.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.fontScale,
    this.color = AppColors.accent,
  });

  final String text;
  final double fontScale;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13 * fontScale,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// 제목과 내용이 한 묶음인 구역.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.fontScale,
    required this.child,
    this.trailing,
  });

  final String title;
  final double fontScale;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: _sectionTitle(fontScale))),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

/// 흰 카드. 내용 안쪽 여백을 맞춘다.
class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// 이름과 값 한 줄. 값이 길면 두 줄까지 줄을 바꾼다.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.fontScale,
    this.icon,
    this.emphasize = false,
  });

  final IconData? icon;
  final String label;
  final String value;
  final double fontScale;
  final bool emphasize;

  /// 값이 길면 이름 아래로 내려 왼쪽부터 읽게 한다.
  bool get _stacked => value.length > 16;

  @override
  Widget build(BuildContext context) {
    final TextStyle labelStyle = TextStyle(
      fontSize: 14 * fontScale,
      height: 1.4,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    );
    final TextStyle valueStyle = TextStyle(
      fontSize: (emphasize ? 17 : 15) * fontScale,
      height: 1.4,
      fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
      color: AppColors.textPrimary,
    );
    final Widget? leading =
        icon == null
            ? null
            : Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Icon(icon, size: 20, color: AppColors.textSecondary),
            );
    if (_stacked) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != null) leading,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: labelStyle),
                  const SizedBox(height: 4),
                  Text(value, style: valueStyle),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null) leading,
          Text(label, style: labelStyle),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: valueStyle,
            ),
          ),
        ],
      ),
    );
  }
}

/// [_InfoRow]를 구분선으로 잇는다.
class _InfoList extends StatelessWidget {
  const _InfoList({required this.rows, this.footer});

  final List<Widget> rows;

  /// 맨 아래 붙는 이동 줄. 예: 접수한 내용 전체 보기.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                  rows[i],
                ],
              ],
            ),
          ),
          if (footer != null) ...[
            const Divider(height: 1, thickness: 1, color: AppColors.border),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// 카드 아래 붙는 이동 줄.
class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.label,
    required this.fontScale,
    required this.onTap,
  });

  final String label;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, size: 20, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

/// 단계 안의 작은 단계. 점과 선으로 잇고, 누르면 그 단계를 본다.
class _StepRail extends StatelessWidget {
  const _StepRail({
    required this.labels,
    required this.current,
    required this.fontScale,
    this.selected,
    this.onSelect,
  });

  final List<String> labels;

  /// 실제로 와 있는 단계.
  final int current;

  /// 지금 보고 있는 단계. 없으면 [current].
  final int? selected;
  final double fontScale;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    final int viewing = selected ?? current;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: InkWell(
              onTap: onSelect == null ? null : () => onSelect!(i),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    SizedBox(
                      height: 24,
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 2,
                              color:
                                  i == 0
                                      ? Colors.transparent
                                      : i <= current
                                      ? AppColors.primary
                                      : AppColors.border,
                            ),
                          ),
                          _ProcessDot(done: i < current, current: i == current),
                          Expanded(
                            child: Container(
                              height: 2,
                              color:
                                  i == labels.length - 1
                                      ? Colors.transparent
                                      : i < current
                                      ? AppColors.primary
                                      : AppColors.border,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13 * fontScale,
                        height: 1.2,
                        fontWeight:
                            i == viewing ? FontWeight.w700 : FontWeight.w500,
                        color:
                            i == viewing
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: i == viewing ? 20 : 0,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
