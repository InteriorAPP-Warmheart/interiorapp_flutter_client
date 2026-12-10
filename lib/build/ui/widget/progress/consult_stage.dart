part of '../project_progress_view.dart';

/// 상담 접수 직후. 다음에 무엇이 일어나는지를 먼저 보여 주고,
/// 접수한 내용은 한 장의 표로 모아 둔다.
class _ConsultStage extends StatelessWidget {
  const _ConsultStage({
    required this.record,
    required this.fontScale,
    required this.header,
    this.contactPhone = '',
    this.passed = false,
  });

  final PrepRecord? record;
  final double fontScale;

  /// 모든 단계가 함께 쓰는 맨 위 표지와 안내 띠.
  final List<Widget> header;

  /// 상담을 지나 다음 단계로 넘어간 공간.
  final bool passed;

  /// 계정에 등록된 전화번호.
  final String contactPhone;

  @override
  Widget build(BuildContext context) {
    final PrepRecord? current = record;
    final String area = current == null ? '확인 중' : _shown(current.areaLine);
    final String budget = current == null ? '확인 중' : _briefBudget(current);
    final String period = _consultText(current?.period);
    final String startTiming = _consultText(current?.startTiming);
    final String openTiming = _consultText(current?.openTiming);
    final String address =
        current == null
            ? '확인 중'
            : _shown(
              current.detailAddress.isEmpty
                  ? current.address
                  : '${current.address} ${current.detailAddress}',
            );

    return CustomScrollView(
      physics: const _ScrollOnlyWhenNeeded(),
      slivers: [
        ...header,
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              ResponsiveSize.textInset(context).left,
              4,
              ResponsiveSize.textInset(context).right,
              24 + 72 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StageHeader(
                  badge: passed ? '상담 완료' : '접수 완료',
                  title: passed ? '상담을 마쳤어요' : '상담이 접수됐어요',
                  note: passed ? '처음 접수한 내용이에요.' : '',
                  fontScale: fontScale,
                ),
                if (!passed) ...[
                  const SizedBox(height: 16),
                  _CallNotice(
                    label: '다음 단계 · 전화 상담',
                    title: '담당자가 접수 내용을 보고\n전화로 연락드려요',
                    phone: contactPhone,
                    fontScale: fontScale,
                  ),
                ],
                const SizedBox(height: 28),
                _Section(
                  title: '접수한 공간',
                  fontScale: fontScale,
                  child: _InfoList(
                    rows: [
                      _InfoRow(
                        icon: Icons.square_foot_outlined,
                        label: '면적',
                        value: area,
                        fontScale: fontScale,
                      ),
                      _InfoRow(
                        icon: Icons.payments_outlined,
                        label: '예산',
                        value: budget,
                        fontScale: fontScale,
                        emphasize: true,
                      ),
                      _InfoRow(
                        icon: Icons.place_outlined,
                        label: '현장 주소',
                        value: address,
                        fontScale: fontScale,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _Section(
                  title: '희망 일정',
                  fontScale: fontScale,
                  child: _InfoList(
                    rows: [
                      _InfoRow(
                        icon: Icons.event_available_outlined,
                        label: '착공',
                        value: startTiming,
                        fontScale: fontScale,
                      ),
                      _InfoRow(
                        icon: Icons.flag_outlined,
                        label: '목표 개업',
                        value: openTiming,
                        fontScale: fontScale,
                      ),
                      _InfoRow(
                        icon: Icons.timelapse_outlined,
                        label: '공사 기간',
                        value: period,
                        fontScale: fontScale,
                      ),
                    ],
                    footer:
                        current == null
                            ? null
                            : _LinkRow(
                              label: '접수한 내용 전체 보기',
                              fontScale: fontScale,
                              onTap:
                                  () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder:
                                          (BuildContext context) =>
                                              SubmittedConsultScreen(
                                                record: current,
                                              ),
                                    ),
                                  ),
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 전화로 이어지는 다음 단계 안내. 이 화면에서 가장 먼저 읽혀야 한다.
/// 담당자가 어느 번호로 전화하는지 함께 적어 둔다.
class _CallNotice extends StatelessWidget {
  const _CallNotice({
    required this.label,
    required this.title,
    required this.phone,
    required this.fontScale,
  });

  final String label;
  final String title;

  /// 계정에 등록된 전화번호. 비어 있으면 등록을 안내한다.
  final String phone;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        child: Row(
          children: [
            const _RingingPhone(),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    label,
                    style: TextStyle(
                      fontSize: 13 * fontScale,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onPrimary.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 6),
                  AppText(
                    title,
                    style: TextStyle(
                      fontSize: 18 * fontScale,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppText(
                    phone.trim().isEmpty
                        ? '계정에 등록된 번호로 연락드려요. 마이페이지에서 번호를 확인해 주세요.'
                        : '계정에 등록된 번호로 연락드려요 · ${_phoneText(phone)}',
                    style: TextStyle(
                      fontSize: 14 * fontScale,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onPrimary.withValues(alpha: 0.8),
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

/// 01012345678 → 010-1234-5678. 모양을 모르면 받은 그대로 둔다.
String _phoneText(String phone) {
  final String digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 11) {
    return '${digits.substring(0, 3)}-${digits.substring(3, 7)}-${digits.substring(7)}';
  }
  if (digits.length == 10) {
    final int head = digits.startsWith('02') ? 2 : 3;
    final int mid = digits.length - head - 4;
    return '${digits.substring(0, head)}-${digits.substring(head, head + mid)}-${digits.substring(head + mid)}';
  }
  return phone.trim();
}

class _RingingPhone extends StatefulWidget {
  const _RingingPhone();

  @override
  State<_RingingPhone> createState() => _RingingPhoneState();
}

class _RingingPhoneState extends State<_RingingPhone>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const _PhoneMark(angle: 0, ring: 1);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = _controller.value;
        final double shake =
            t < 0.45 ? math.sin(t / 0.45 * math.pi * 4) * 0.22 : 0;
        final double ring = t < 0.7 ? t / 0.7 : 1;
        return _PhoneMark(angle: shake, ring: ring);
      },
    );
  }
}

class _PhoneMark extends StatelessWidget {
  const _PhoneMark({required this.angle, required this.ring});

  final double angle;
  final double ring;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: (1 - ring) * 0.4,
            child: Transform.scale(
              scale: 0.7 + ring * 0.55,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.onPrimary,
                ),
                child: const SizedBox.square(dimension: 52),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(
              dimension: 44,
              child: Transform.rotate(
                angle: angle,
                child: Icon(
                  Icons.phone_outlined,
                  color: AppColors.onPrimary,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
