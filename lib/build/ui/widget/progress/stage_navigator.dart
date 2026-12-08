part of '../project_progress_view.dart';

/// 표지 위의 진행 막대. 단계 수만큼 칸을 나누고, 지금 단계 이름과 순서를 적는다.
/// 누르면 전체 단계를 세로로 보는 시트가 열린다.
class _StageProgressBar extends StatelessWidget {
  const _StageProgressBar({
    required this.labels,
    required this.current,
    required this.fontScale,
    required this.onTap,
  });

  final List<String> labels;

  /// 실제로 와 있는 단계.
  final int current;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '진행 단계 ${labels[current]}, ${labels.length}단계 중 ${current + 1}단계',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    for (var i = 0; i < labels.length; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color:
                                i <= current
                                    ? AppColors.white
                                    : const Color(0x4DFFFFFF),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                labels[current],
                style: TextStyle(
                  fontSize: 14 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${current + 1}/${labels.length}',
                style: TextStyle(
                  fontSize: 13 * fontScale,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xD9FFFFFF),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 전체 단계를 세로로 본다. 지난 단계와 지금 단계는 눌러서 열고, 다음 단계는 예정으로만 둔다.
/// 고른 단계의 순서를 돌려준다.
Future<int?> _showStageTimeline(
  BuildContext context, {
  required List<String> labels,
  required int current,
  required int viewing,
}) {
  return showAppBottomSheet<int>(
    context: context,
    title: '진행 단계',
    size: AppBottomSheetSize.medium,
    child: Builder(
      builder:
          (BuildContext sheetContext) => ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: labels.length,
            itemBuilder:
                (BuildContext context, int index) => _TimelineRow(
                  label: labels[index],
                  done: index < current,
                  current: index == current,
                  viewing: index == viewing,
                  first: index == 0,
                  last: index == labels.length - 1,
                  onTap:
                      index > current
                          ? null
                          : () => Navigator.of(sheetContext).pop(index),
                ),
          ),
    ),
  );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.done,
    required this.current,
    required this.viewing,
    required this.first,
    required this.last,
    required this.onTap,
  });

  final String label;
  final bool done;
  final bool current;
  final bool viewing;
  final bool first;
  final bool last;

  /// 다음 단계는 null이라 누를 수 없다.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final bool upcoming = !done && !current;
    final String status =
        current
            ? '진행 중'
            : done
            ? '기록 보기'
            : '예정';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: 2,
                      color:
                          first
                              ? Colors.transparent
                              : upcoming
                              ? AppColors.border
                              : AppColors.primary,
                    ),
                  ),
                  _TimelineDot(done: done, current: current),
                  Expanded(
                    child: Container(
                      width: 2,
                      color:
                          last
                              ? Colors.transparent
                              : done
                              ? AppColors.primary
                              : AppColors.border,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16 * fontScale,
                  fontWeight:
                      current || viewing ? FontWeight.w700 : FontWeight.w500,
                  color:
                      upcoming
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                ),
              ),
            ),
            if (viewing && !current) ...[
              Text(
                '보는 중',
                style: TextStyle(
                  fontSize: 13 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              status,
              style: TextStyle(
                fontSize: 13 * fontScale,
                fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                color: current ? AppColors.accent : AppColors.textSecondary,
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textSecondary,
              )
            else
              const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }
}

class _TimelineDot extends StatelessWidget {
  const _TimelineDot({required this.done, required this.current});

  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    if (done) {
      return const DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: SizedBox(
          width: 20,
          height: 20,
          child: Icon(Icons.check_rounded, size: 14, color: AppColors.white),
        ),
      );
    }
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: current ? AppColors.primary : AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: current ? AppColors.primary : AppColors.border,
          width: 2,
        ),
      ),
      child:
          current
              ? const Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(width: 6, height: 6),
                ),
              )
              : null,
    );
  }
}

/// 지난 단계를 보고 있을 때 표지 아래에 두는 띠. 한 번에 지금 단계로 돌아온다.
class _PastStageBanner extends StatelessWidget {
  const _PastStageBanner({
    required this.label,
    required this.fontScale,
    required this.onBack,
  });

  final String label;
  final double fontScale;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.history_rounded, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '지난 단계인 $label 기록을 보고 있어요',
              maxLines: 2,
              style: TextStyle(
                fontSize: 14 * fontScale,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: onBack,
            child: Text(
              '현재 단계로',
              style: TextStyle(
                fontSize: 14 * fontScale,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
