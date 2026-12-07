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
            _PrepStage(fontScale: fontScale),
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
              _DocumentGrid(
                documents: documents,
                quote: current,
                fontScale: fontScale,
              ),
              const SizedBox(height: 8),
              Text(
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
                      const Divider(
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
        if (current != null && current.sheet.conditions.isNotEmpty) ...[
          const SizedBox(height: 28),
          _Section(
            title: '견적 조건',
            fontScale: fontScale,
            child: _ConditionCard(
              lines: current.sheet.conditions,
              fontScale: fontScale,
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
    this.started = false,
    this.onSelect,
  });

  final _QuotePhase phase;
  final double fontScale;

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
      _QuotePhase.done =>
        started ? '계약을 마치고 공사를 시작했어요.' : '이제 착공을 준비하고 있어요.',
    };
    final ValueChanged<_QuotePhase>? select = onSelect;
    return _Card(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepRail(
            labels: _steps,
            current: phase.index,
            fontScale: fontScale,
            onSelect:
                select == null
                    ? null
                    : (int index) => select(_QuotePhase.values[index]),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _StageHeader(title: title, note: note, fontScale: fontScale),
          ),
        ],
      ),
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
              ? const Icon(Icons.check, size: 10, color: AppColors.white)
              : current
              ? Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.white,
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
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => _openEstimate(context, current),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '공사비',
              style: TextStyle(
                fontSize: 14 * fontScale,
                fontWeight: FontWeight.w700,
                color: const Color(0xD9FFFFFF),
              ),
            ),
            const Spacer(),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0x33FFFFFF),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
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
          fontScale: fontScale,
          onDark: true,
          vatSeparate: true,
        ),
        const SizedBox(height: 14),
        const Divider(height: 1, color: Color(0x33FFFFFF)),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              '견적가이드 보기',
              style: TextStyle(
                fontSize: 14 * fontScale,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 18 * fontScale,
              color: AppColors.white,
            ),
          ],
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
        Text(
          '공사비',
          style: TextStyle(
            fontSize: 13 * fontScale,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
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

class _DocumentGrid extends StatelessWidget {
  const _DocumentGrid({
    required this.documents,
    required this.quote,
    required this.fontScale,
  });

  final List<ProjectDocument> documents;
  final WorkQuote? quote;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: documents.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        mainAxisExtent: 112 * fontScale,
      ),
      itemBuilder: (BuildContext context, int index) {
        final ProjectDocument document = documents[index];
        return _DocumentTile(
          document: document,
          fontScale: fontScale,
          noteLines: 1,
          onTap:
              document.ready && quote != null
                  ? () => _openDocument(context, quote!, document)
                  : null,
        );
      },
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({
    required this.document,
    required this.fontScale,
    required this.onTap,
    this.noteLines = 1,
  });

  final ProjectDocument document;
  final double fontScale;
  final VoidCallback? onTap;
  final int noteLines;

  @override
  Widget build(BuildContext context) {
    final bool ready = onTap != null;
    return DecoratedBox(
      decoration: _card,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _documentIcon(document.kind),
                  size: 24,
                  color: ready ? AppColors.accent : AppColors.textSecondary,
                ),
                const Spacer(),
                Text(
                  document.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16 * fontScale,
                    fontWeight: FontWeight.w700,
                    color:
                        ready ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ready ? document.note : '아직 없어요',
                  maxLines: noteLines,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13 * fontScale,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData _documentIcon(ProjectDocumentKind kind) {
  switch (kind) {
    case ProjectDocumentKind.estimate:
      return Icons.receipt_long_outlined;
    case ProjectDocumentKind.proposal:
      return Icons.menu_book_outlined;
    case ProjectDocumentKind.model:
      return Icons.view_in_ar_outlined;
    case ProjectDocumentKind.draft:
      return Icons.architecture_outlined;
    case ProjectDocumentKind.contract:
      return Icons.article_outlined;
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
                  Text(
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
                    Text(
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
              const Icon(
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

class _ConditionCard extends StatelessWidget {
  const _ConditionCard({required this.lines, required this.fontScale});

  final List<String> lines;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < lines.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 22 * fontScale,
                    child: Text(
                      '${i + 1}.',
                      style: TextStyle(
                        fontSize: 15 * fontScale,
                        height: 1.45,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      lines[i],
                      style: TextStyle(
                        fontSize: 15 * fontScale,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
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

void _openDocument(
  BuildContext context,
  WorkQuote quote,
  ProjectDocument document,
) {
  switch (document.kind) {
    case ProjectDocumentKind.estimate:
      _openEstimate(context, quote);
    case ProjectDocumentKind.proposal:
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => ProposalReaderScreen(quote: quote),
        ),
      );
    case ProjectDocumentKind.model:
    case ProjectDocumentKind.draft:
      return;
    case ProjectDocumentKind.contract:
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => ContractReaderScreen(quote: quote),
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
            child: Text(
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
