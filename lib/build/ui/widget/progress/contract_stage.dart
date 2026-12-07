part of '../project_progress_view.dart';

/// 계약 요청 뒤 미리 보는 결제 조건. 계약서는 아래 버튼에서 연다.
class _ContractTerms extends StatelessWidget {
  const _ContractTerms({required this.fontScale});

  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return _InfoList(
      rows: [
        _InfoRow(
          label: '결제 요율',
          value: '선납금 50 · 중도금 40 · 잔금 10',
          fontScale: fontScale,
        ),
        _InfoRow(
          label: '결제 방식',
          value: '제3자 은행이 맡았다가 결제일에 빠져나가요',
          fontScale: fontScale,
        ),
      ],
    );
  }
}
