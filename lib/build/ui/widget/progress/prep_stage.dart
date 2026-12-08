part of '../project_progress_view.dart';

/// 계약 뒤 착공까지 남은 준비.
class _PrepStage extends StatelessWidget {
  const _PrepStage({required this.fontScale, this.startDate});

  final double fontScale;

  /// 계약서에 적힌 착공일. 없으면 미정.
  final DateTime? startDate;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: '착공 준비',
      fontScale: fontScale,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InfoList(
            rows: [
              _InfoRow(
                icon: Icons.inventory_2_outlined,
                label: '자재',
                value: '맞추는 중',
                fontScale: fontScale,
              ),
              _InfoRow(
                icon: Icons.format_list_numbered,
                label: '공정 순서',
                value: '정하는 중',
                fontScale: fontScale,
              ),
              _InfoRow(
                icon: Icons.event_outlined,
                label: '착공일',
                value: startDate == null ? '미정' : _startDayText(startDate!),
                fontScale: fontScale,
                emphasize: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _SignalBar(
            icon: Icons.construction_outlined,
            title: '착공하면 공사진행에서 매일 공정을 볼 수 있어요',
            note: '',
            fontScale: fontScale,
            tone: _SignalTone.quiet,
          ),
        ],
      ),
    );
  }
}
