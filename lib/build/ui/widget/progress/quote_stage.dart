part of '../project_progress_view.dart';

const List<ProjectDocument> _waitingDocuments = [
  ProjectDocument(
    kind: ProjectDocumentKind.proposal,
    title: '제안서',
    note: '평면과 공간',
  ),
  ProjectDocument(
    kind: ProjectDocumentKind.model,
    title: '3D 도면',
    note: '공간 도면',
  ),
  ProjectDocument(
    kind: ProjectDocumentKind.draft,
    title: '공사시안',
    note: '마감 시안',
  ),
];

enum _QuotePhase { estimate, requested, done }

class _QuoteStage extends StatelessWidget {
  const _QuoteStage({
    required this.plan,
    required this.quote,
    required this.fontScale,
    this.startDate,
    this.phase = _QuotePhase.estimate,
    this.showStatus = false,
    this.includeContract = false,
    this.passed = false,
    this.onSelectPhase,
    this.onOpenContract,
  });

  final ConstructionPlan? plan;
  final WorkQuote? quote;
  final double fontScale;
  final _QuotePhase phase;

  /// 계약서에 적힌 착공일.
  final DateTime? startDate;

  /// 시공·견적 본화면에서 견적, 계약요청, 계약완료를 위에 보여 준다.
  final bool showStatus;
  final ValueChanged<_QuotePhase>? onSelectPhase;

  /// 문서 보관에서 계약서를 함께 보여 준다.
  final bool includeContract;
  final VoidCallback? onOpenContract;

  /// 착공해서 다음 단계로 넘어간 공간. 착공 준비는 보여 주지 않는다.
  final bool passed;

  @override
  Widget build(BuildContext context) {
    final WorkQuote? current = quote;
    final List<_ShownJudgment> judgments = _judgments(current, plan);
    final List<ProjectDocument> source =
        current == null || current.documents.isEmpty
            ? _waitingDocuments
            : current.documents;
    final bool contractFile = includeContract || phase == _QuotePhase.done;
    final VoidCallback? openContract = onOpenContract;
    final List<ProjectDocument> documents = [
      for (final ProjectDocument document in source)
        if (document.kind != ProjectDocumentKind.estimate &&
            document.kind != ProjectDocumentKind.contract)
          document,
      if (contractFile)
        ProjectDocument(
          kind: ProjectDocumentKind.contract,
          title: '계약서',
          note: current == null ? '아직 없어요' : '원본과 정리본',
          fileName: current == null ? '' : '${current.documentTitle} 계약서.pdf',
          ready: current != null,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showStatus) ...[
          _QuoteStatus(
            phase: phase,
            fontScale: fontScale,
            startDate: startDate,
            started: passed,
            onSelect: onSelectPhase,
          ),
          // 계약서는 아래 버튼으로 연다. 여기에는 결제 조건만 미리 보여 준다.
          if (phase == _QuotePhase.requested && openContract != null) ...[
            const SizedBox(height: 24),
            _Section(
              title: '계약 조건',
              fontScale: fontScale,
              child: _ContractTerms(fontScale: fontScale),
            ),
          ],
          if (phase == _QuotePhase.done && !passed) ...[
            const SizedBox(height: 24),
            _PrepStage(fontScale: fontScale, startDate: startDate),
          ],
          const SizedBox(height: 24),
        ] else ...[
          _StageHeader(title: '시공과 금액을 함께 봐요', fontScale: fontScale),
          const SizedBox(height: 16),
        ],
        _QuoteHero(quote: current, fontScale: fontScale),
        const SizedBox(height: 28),
        _Section(
          title: '시공 자료',
          fontScale: fontScale,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProjectDocumentList(
                documents: documents,
                fontScale: fontScale,
                // 계약서는 앱에서 정리해 둔 화면이 있다.
                summaryOf:
                    (ProjectDocument document) =>
                        document.kind == ProjectDocumentKind.contract &&
                                current != null
                            ? () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder:
                                    (BuildContext context) =>
                                        ContractReaderScreen(quote: current),
                              ),
                            )
                            : null,
                // 제안서 장 이름은 견적 묶음에 따로 들어 있다.
                captionsOf:
                    (ProjectDocument document) =>
                        document.kind == ProjectDocumentKind.proposal &&
                                current != null
                            ? [
                              for (final ProposalPage page
                                  in current.proposalPages)
                                page.title,
                            ]
                            : const <String>[],
              ),
              const SizedBox(height: 8),
              AppText(
                '공정표는 계약 후 상담을 통해 만들어져요.',
                style: TextStyle(
                  fontSize: 13 * fontScale,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (judgments.isNotEmpty) ...[
          const SizedBox(height: 28),
          _Section(
            title: '상담에서 정한 내용',
            fontScale: fontScale,
            child: _Card(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < judgments.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.border,
                      ),
                    _JudgmentRow(
                      item: judgments[i],
                      quote: current,
                      fontScale: fontScale,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuoteStatus extends StatelessWidget {
  const _QuoteStatus({
    required this.phase,
    required this.fontScale,
    this.startDate,
    this.started = false,
    this.onSelect,
  });

  final _QuotePhase phase;
  final double fontScale;

  /// 계약서에 적힌 착공일. 계약 완료 문구에 적는다.
  final DateTime? startDate;

  /// 계약 뒤 착공까지 한 공간.
  final bool started;
  final ValueChanged<_QuotePhase>? onSelect;

  static const List<String> _steps = <String>['제안 확인', '계약 요청', '계약 완료'];

  @override
  Widget build(BuildContext context) {
    final String title = switch (phase) {
      _QuotePhase.estimate => '시공 제안과 금액을 확인해 주세요',
      _QuotePhase.requested => '계약을 요청했어요',
      _QuotePhase.done => '계약이 완료되었어요',
    };
    final String note = switch (phase) {
      _QuotePhase.estimate => '확인이 끝나면 계약을 요청할 수 있어요.',
      _QuotePhase.requested => '통화 후 찾아뵙고, 계약은 만나서 진행해요.',
      // 공사는 계약서에 적힌 착공일부터 시작한다. 날짜를 분명히 적는다.
      _QuotePhase.done => _startNote(startDate, started: started),
    };
    final ValueChanged<_QuotePhase>? select = onSelect;
    return _Card(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 고객은 상태를 고를 수 없으므로 눌리지 않는 막대로 지금 위치만 알린다.
          // 개발 중에는 단계별 화면을 바로 열어 보도록 눌리는 표시줄을 둔다.
          if (kDebugMode && select != null)
            _StepRail(
              labels: _steps,
              current: phase.index,
              fontScale: fontScale,
              onSelect: (int index) => select(_QuotePhase.values[index]),
            )
          else
            _PhaseSegments(
              labels: _steps,
              current: phase.index,
              fontScale: fontScale,
            ),
          const SizedBox(height: 14),
          _StageHeader(title: title, note: note, fontScale: fontScale),
        ],
      ),
    );
  }
}

/// 작은 단계를 칸 막대와 이름으로 보여 준다. 지난 칸과 지금 칸을 채운다.
/// 계약 완료 뒤 착공일 안내. 착공일이 지났으면 그날 공사가 시작됐다고 적는다.
String _startNote(DateTime? day, {required bool started}) {
  if (day == null) return '착공일이 정해지면 그날부터 공사가 시작돼요.';
  final String date = _startDayText(day);
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  if (started || !day.isAfter(today)) return '착공일 $date부터 공사가 시작됐어요.';
  return '착공일은 $date이에요. 이날부터 공사가 시작돼요.';
}

/// "12월 15일 (월)"처럼 적는다.
String _startDayText(DateTime day) =>
    '${day.month}월 ${day.day}일 (${appCalendarWeekdays[day.weekday % 7]})';

class _PhaseSegments extends StatelessWidget {
  const _PhaseSegments({
    required this.labels,
    required this.current,
    required this.fontScale,
  });

  final List<String> labels;
  final int current;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color:
                        i < current
                            ? AppColors.primary
                            : i == current
                            ? AppColors.accent
                            : AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 6),
                AppText(
                  labels[i],
                  style: TextStyle(
                    fontSize: 12 * fontScale,
                    fontWeight:
                        i == current ? FontWeight.w700 : FontWeight.w500,
                    color:
                        i == current
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ProcessDot extends StatelessWidget {
  const _ProcessDot({required this.done, required this.current});

  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final double size = current ? 22 : 16;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color:
            current
                ? AppColors.accent
                : done
                ? AppColors.primary
                : AppColors.surface,
        shape: BoxShape.circle,
        border:
            done || current
                ? null
                : Border.all(color: AppColors.border, width: 1.5),
      ),
      child:
          done
              ? Icon(Icons.check, size: 10, color: AppColors.onPrimary)
              : current
              ? Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.onPrimary,
                  shape: BoxShape.circle,
                ),
              )
              : null,
    );
  }
}

class _ShownJudgment {
  const _ShownJudgment({
    required this.mark,
    required this.conclusion,
    required this.note,
    required this.decision,
    this.tradeName = '',
  });

  final String mark;
  final String conclusion;
  final String note;
  final PlanDecision decision;
  final String tradeName;
}

List<_ShownJudgment> _judgments(WorkQuote? quote, ConstructionPlan? plan) {
  if (quote != null && quote.judgments.isNotEmpty) {
    return [
      for (final QuoteJudgment item in quote.judgments)
        _ShownJudgment(
          mark: item.effect.mark,
          conclusion: item.conclusion,
          note: item.tradeName,
          tradeName: item.tradeName,
          decision: PlanDecision(
            conclusion: item.conclusion,
            customerNote: item.customerNote,
            staffNote: item.staffNote,
          ),
        ),
    ];
  }
  if (plan == null) return const <_ShownJudgment>[];
  return [
    for (final PlanDecision item in plan.scope)
      _ShownJudgment(
        mark: '포함',
        conclusion: item.conclusion,
        note: '',
        decision: item,
      ),
    for (final PlanDecision item in plan.excluded)
      _ShownJudgment(
        mark: '제외',
        conclusion: item.conclusion,
        note: '',
        decision: item,
      ),
    for (final PlanDecision item in plan.constraints)
      _ShownJudgment(
        mark: '조건',
        conclusion: item.conclusion,
        note: '',
        decision: item,
      ),
  ];
}

class _QuoteHero extends StatelessWidget {
  const _QuoteHero({required this.quote, required this.fontScale});

  final WorkQuote? quote;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final WorkQuote? current = quote;
    if (current == null) {
      return DecoratedBox(
        decoration: _card,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: _WaitingAmount(fontScale: fontScale),
        ),
      );
    }
    return Material(
      color: AppColors.brand,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => _openEstimate(context, current),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: _ReadyAmount(
            quote: current,
            sheet: current.sheet,
            fontScale: fontScale,
          ),
        ),
      ),
    );
  }
}

class _ReadyAmount extends StatelessWidget {
  const _ReadyAmount({
    required this.quote,
    required this.sheet,
    required this.fontScale,
  });

  final WorkQuote quote;
  final EstimateSheet sheet;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(
                quote.company.isEmpty ? '공사비 견적' : quote.company,
                style: TextStyle(
                  fontSize: 14 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xD9FFFFFF),
                ),
              ),
            ),
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0x33FFFFFF),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: AppText(
                  quote.statusLabel,
                  style: TextStyle(
                    fontSize: 12 * fontScale,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        QuoteMoneySummary(
          material: sheet.material,
          labor: sheet.labor,
          profit: sheet.profit,
          profitRate: sheet.profitRate,
          fontScale: fontScale,
          onDark: true,
          vatSeparate: true,
        ),
        const SizedBox(height: 18),
        // 카드 전체를 눌러도 열리지만, 들어갈 수 있다는 것을 버튼 모양으로 분명히 둔다.
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          // 높이를 고정하지 않는다. 큰 글자에서는 글자가 두 줄로 내려가며 버튼이 커진다.
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    size: 18,
                    color: AppColors.brand,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: AppText(
                      '공사항목별 견적가이드 보기',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15 * fontScale,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand,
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
  }
}

class _WaitingAmount extends StatelessWidget {
  const _WaitingAmount({required this.fontScale});

  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          '공사비',
          style: TextStyle(
            fontSize: 13 * fontScale,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        AppText(
          '견적가이드가 오면 여기에 나와요',
          style: TextStyle(
            fontSize: 18 * fontScale,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _JudgmentRow extends StatelessWidget {
  const _JudgmentRow({
    required this.item,
    required this.quote,
    required this.fontScale,
  });

  final _ShownJudgment item;
  final WorkQuote? quote;
  final double fontScale;

  Color get _markColor {
    switch (item.mark) {
      case '제외':
        return AppColors.textSecondary;
      case '조건':
        return AppColors.primary;
      default:
        return AppColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool opens =
        item.decision.customerNote.trim().isNotEmpty ||
        item.decision.staffNote.trim().isNotEmpty;
    return InkWell(
      onTap: opens ? () => _openJudgment(context, item, quote, fontScale) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: _Pill(
                text: item.mark,
                fontScale: fontScale,
                color: _markColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    item.conclusion,
                    style: TextStyle(
                      fontSize: 15 * fontScale,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (item.note.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    AppText(
                      item.note,
                      style: TextStyle(
                        fontSize: 13 * fontScale,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (opens) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

void _openEstimate(
  BuildContext context,
  WorkQuote quote, {
  String tradeName = '',
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder:
          (BuildContext context) =>
              EstimateReaderScreen(quote: quote, initialTrade: tradeName),
    ),
  );
}

void _openJudgment(
  BuildContext context,
  _ShownJudgment item,
  WorkQuote? quote,
  double fontScale,
) {
  final WorkQuote? current = quote;
  final String tradeName = item.tradeName;
  final bool linked =
      current != null &&
      tradeName.isNotEmpty &&
      current.sheet.tradeNamed(tradeName) != null;
  showAppBottomSheet<void>(
    context: context,
    title: item.conclusion,
    size: AppBottomSheetSize.expanded,
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        _PlanTalk(decision: item.decision, fontScale: fontScale),
        if (linked) ...[
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              final EstimateTrade? trade = current.sheet.tradeNamed(tradeName);
              Navigator.of(context).pop();
              if (trade == null) return;
              showEstimateTradeSheet(context, trade);
            },
            child: AppText(
              '$tradeName 금액 보기',
              style: TextStyle(
                fontSize: 15 * fontScale,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
