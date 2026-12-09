part of '../project_progress_view.dart';

/// 계약할 때 정한 결제일. 공정이 아니라서 공정표에는 넣지 않는다.
/// 평소에는 다음 결제 한 줄만 보여 주고, 누르면 전체 결제 일정을 펼친다.
class _PaymentCard extends StatefulWidget {
  const _PaymentCard({
    required this.rounds,
    required this.total,
    required this.fontScale,
  });

  final List<PaymentRound> rounds;

  /// 계약서의 공사비. 견적이 없으면 금액 대신 비율만 보여 준다.
  final int? total;
  final double fontScale;

  @override
  State<_PaymentCard> createState() => _PaymentCardState();
}

class _PaymentCardState extends State<_PaymentCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final double fontScale = widget.fontScale;
    final List<PaymentRound> rounds = widget.rounds;
    final DateTime today = appCalendarDate(DateTime.now());
    final PaymentRound? next = nextPayment(rounds);
    final int? sum = widget.total;
    final List<int>? amounts = sum == null ? null : paymentAmounts(sum, rounds);
    final int nextIndex = next == null ? -1 : rounds.indexOf(next);
    final String nextAmount =
        next == null
            ? ''
            : amounts == null
            ? '공사비의 ${next.percent}%'
            : '${formatWon(amounts[nextIndex])}원';
    return _Card(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            child: InkWell(
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Row(
                  children: [
                    // 금액이 길어도 자르지 않는다. 날짜와 금액을 두 줄로 나눠 다 보여 준다.
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: next == null ? '결제 완료' : '다음 결제  ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                if (next != null)
                                  TextSpan(
                                    text:
                                        '${_payDayText(next.dueDate)} ${next.name}',
                                  ),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: 14 * fontScale,
                              height: 1.4,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (next != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              nextAmount,
                              style: TextStyle(
                                fontSize: 15 * fontScale,
                                height: 1.35,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (next != null) ...[
                      const SizedBox(width: 8),
                      _Pill(
                        text: _payCountdown(next.dueDate, today),
                        fontScale: fontScale,
                        color: _payColor(next.dueDate, today),
                      ),
                    ],
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child:
                !_open
                    ? const SizedBox(width: double.infinity)
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.border,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                          child: Column(
                            children: [
                              for (var i = 0; i < rounds.length; i++)
                                _PaymentLine(
                                  round: rounds[i],
                                  amount: amounts?[i],
                                  next: i == nextIndex,
                                  fontScale: fontScale,
                                ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Text(
                            '결제일에 은행에 맡겨 둔 금액에서 빠져나가요',
                            style: TextStyle(
                              fontSize: 12 * fontScale,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }
}

/// 결제 한 차례. 마친 것, 다음 것, 남은 것을 한 줄씩 보여 준다.
class _PaymentLine extends StatelessWidget {
  const _PaymentLine({
    required this.round,
    required this.amount,
    required this.next,
    required this.fontScale,
  });

  final PaymentRound round;
  final int? amount;
  final bool next;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final Color ink =
        round.paid ? AppColors.textSecondary : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(
            round.paid
                ? Icons.check_circle
                : next
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            size: 18,
            color:
                round.paid
                    ? AppColors.accent
                    : next
                    ? AppColors.primary
                    : AppColors.border,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${round.name} ${round.percent}%',
              style: TextStyle(
                fontSize: 14 * fontScale,
                fontWeight: next ? FontWeight.w700 : FontWeight.w500,
                color: ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            round.paid
                ? '${_payDayText(round.dueDate, weekday: false)} 완료'
                : _payDayText(round.dueDate, weekday: false),
            style: TextStyle(
              fontSize: 14 * fontScale,
              fontWeight: next ? FontWeight.w700 : FontWeight.w500,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// 결제일. 날짜를 아직 정하지 않았으면 그렇게 적는다.
String _payDayText(DateTime? day, {bool weekday = true}) {
  if (day == null) return '날짜 미정';
  final String date = '${day.month}월 ${day.day}일';
  return weekday ? '$date (${appCalendarWeekdays[day.weekday % 7]})' : date;
}

/// 결제일까지 남은 날. 날짜가 지났는데 아직이면 은행 확인을 기다리는 중이다.
String _payCountdown(DateTime? day, DateTime today) {
  if (day == null) return '예정';
  final int left = appCalendarDate(day).difference(today).inDays;
  if (left == 0) return '오늘';
  if (left < 0) return '확인중';
  return 'D-$left';
}

Color _payColor(DateTime? day, DateTime today) {
  if (day == null) return AppColors.textSecondary;
  final int left = appCalendarDate(day).difference(today).inDays;
  if (left < 0) return AppColors.textSecondary;
  return left <= 3 ? AppColors.error : AppColors.primary;
}
