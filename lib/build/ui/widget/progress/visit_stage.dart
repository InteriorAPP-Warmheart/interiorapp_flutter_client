part of '../project_progress_view.dart';

/// 현장 방문 약속. 언제, 어디서, 누가 오는지를 한 카드에 모으고
/// 현장에서 무엇을 보는지 아래에 둔다.
class _VisitStage extends StatelessWidget {
  const _VisitStage({
    required this.visit,
    required this.fontScale,
    this.contactPhone = '',
    this.passed = false,
  });

  final VisitAppointment? visit;
  final double fontScale;

  /// 계정에 등록된 전화번호. 방문 일정은 이 번호로 전화해서 정한다.
  final String contactPhone;

  /// 방문을 마치고 다음 단계로 넘어간 공간.
  final bool passed;

  @override
  Widget build(BuildContext context) {
    final VisitAppointment? appointment = visit;
    final bool done =
        passed ||
        (appointment != null && _dDayLabel(appointment.when).startsWith('D+'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StageHeader(
          badge:
              done
                  ? '방문 완료'
                  : appointment == null
                  ? '일정 조율 중'
                  : _dDayLabel(appointment.when),
          title:
              done
                  ? '현장 방문을 마쳤어요'
                  : appointment == null
                  ? '방문 일정을 정하고 있어요'
                  : '현장을 보러 갑니다',
          note: '',
          fontScale: fontScale,
        ),
        // 지금은 방문 일정을 전화로 잡는다. 누가 어느 번호로 연락하는지 알린다.
        if (appointment == null && !done) ...[
          const SizedBox(height: 16),
          _CallNotice(
            label: '다음 단계 · 방문 일정',
            title: '담당자가 전화로\n현장 방문 일정을 잡아요',
            phone: contactPhone,
            fontScale: fontScale,
          ),
        ],
        if (appointment != null) ...[
          const SizedBox(height: 16),
          _VisitCard(appointment: appointment, fontScale: fontScale),
        ],
        // 방문을 마쳤으면 확인 항목 대신 다음에 받을 것을 알린다.
        if (done) ...[
          const SizedBox(height: 16),
          _ProposalNotice(fontScale: fontScale),
        ] else ...[
          const SizedBox(height: 28),
          _Section(
            title: '현장에서 이런 걸 확인해요',
            fontScale: fontScale,
            child: _VisitChecks(fontScale: fontScale),
          ),
        ],
      ],
    );
  }
}

/// 현장 방문 뒤 제안서와 견적서를 보내는 기한(영업일).
const int _proposalBusinessDays = 5;

/// 방문을 마친 뒤 제안서·견적서가 언제 오는지 알린다.
class _ProposalNotice extends StatelessWidget {
  const _ProposalNotice({required this.fontScale});

  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.description_outlined,
              size: 18,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$_proposalBusinessDays영업일 안에 제안서와 견적서를 보내드려요',
                  style: TextStyle(
                    fontSize: 16 * fontScale,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '현장에서 확인한 내용으로 준비하고 있어요. 도착하면 알림으로 알려드릴게요.',
                  style: TextStyle(
                    fontSize: 14 * fontScale,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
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

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.appointment, required this.fontScale});

  final VisitAppointment appointment;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final DateTime day = appointment.when;
    return _Card(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Row(
              children: [
                _VisitCalendar(day: day, fontScale: fontScale),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${day.month}월 ${day.day}일 ${_weekdayName(day)}',
                        style: TextStyle(
                          fontSize: 18 * fontScale,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _koreanTime(day),
                        style: TextStyle(
                          fontSize: 16 * fontScale,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.place_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _shown(appointment.place),
                    style: TextStyle(
                      fontSize: 15 * fontScale,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          InkWell(
            onTap: () => showVisitPersonDialog(context, appointment),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  SitePersonAvatar(
                    name: appointment.visitorName,
                    imageUrl: appointment.visitorImageUrl,
                    size: 52,
                    fontScale: fontScale,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '방문하는 분',
                          style: TextStyle(
                            fontSize: 13 * fontScale,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: appointment.visitorName),
                              if (appointment.visitorRole.isNotEmpty)
                                TextSpan(
                                  text: '  ${appointment.visitorRole}',
                                  style: TextStyle(
                                    fontSize: 14 * fontScale,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17 * fontScale,
                            height: 1.35,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 달력 한 장 모양의 날짜.
class _VisitCalendar extends StatelessWidget {
  const _VisitCalendar({required this.day, required this.fontScale});

  final DateTime day;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 60,
        height: 64,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Container(
                height: 22,
                width: double.infinity,
                alignment: Alignment.center,
                color: AppColors.primary,
                child: Text(
                  '${day.month}월',
                  style: TextStyle(
                    fontSize: 12 * fontScale,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 24 * fontScale,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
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

class _VisitChecks extends StatelessWidget {
  const _VisitChecks({required this.fontScale});

  final double fontScale;

  static const List<(IconData, String, String)> _items = [
    (Icons.straighten, '현장 실측', '벽, 바닥, 천장 치수를 재요.'),
    (Icons.bolt_outlined, '전기 증설 여부', '지금 용량으로 충분한지 확인해요.'),
    (
      Icons.water_drop_outlined,
      '급배수',
      '업종에 따라 필요하다면, 물이 들어오고 빠지는 위치를 봐요.',
    ),
    (Icons.layers_clear_outlined, '철거 여부', '철거할 곳과 남길 곳을 확인해요.'),
  ];

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < _items.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _items[i].$1,
                      size: 18,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _items[i].$2,
                          style: TextStyle(
                            fontSize: 16 * fontScale,
                            height: 1.35,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _items[i].$3,
                          style: TextStyle(
                            fontSize: 14 * fontScale,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _weekdayName(DateTime day) => '${'월화수목금토일'[day.weekday - 1]}요일';

String _koreanTime(DateTime day) {
  final String minute = day.minute.toString().padLeft(2, '0');
  if (day.hour < 12) {
    final int hour = day.hour == 0 ? 12 : day.hour;
    return '오전 $hour:$minute';
  }
  final int hour = day.hour == 12 ? 12 : day.hour - 12;
  return '오후 $hour:$minute';
}

String _dDayLabel(DateTime day) {
  final DateTime today = DateTime.now();
  final int days =
      DateTime(
        day.year,
        day.month,
        day.day,
      ).difference(DateTime(today.year, today.month, today.day)).inDays;
  if (days == 0) return '오늘';
  if (days > 0) return 'D-$days';
  return 'D+${-days}';
}
