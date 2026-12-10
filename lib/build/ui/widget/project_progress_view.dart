import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/core/widget/app_card.dart';
import 'package:interiorapp_flutter_client/core/widget/app_input.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/construction_plan.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/construction_progress.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/payment_schedule.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/process_schedule.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/process_schedule_provider.dart';
import 'package:interiorapp_flutter_client/build/ui/space_routes.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/site_photo_record.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/space_project.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/work_quote.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/contract_reader_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/contract_review_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/estimate_reader_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/consult_chat_panel.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/quote_money_summary.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/prep_detail_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/project_document_view.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/site_photo_library_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/site_photo_viewer_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/industry_cover.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_bottom_sheet.dart';
import 'package:interiorapp_flutter_client/core/widget/app_button.dart';
import 'package:interiorapp_flutter_client/core/widget/app_dialog.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text_fit.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_reference_pick.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/write_pickers.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/site_person_dialog.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/site_photo_record_tile.dart';
import 'package:interiorapp_flutter_client/core/widget/calendar/app_calendar.dart';
import 'package:interiorapp_flutter_client/core/widget/calendar/app_calendar_dialog.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

part 'progress/progress_shared.dart';
part 'progress/consult_stage.dart';
part 'progress/visit_stage.dart';
part 'progress/plan_stage.dart';
part 'progress/quote_stage.dart';
part 'progress/contract_stage.dart';
part 'progress/prep_stage.dart';
part 'progress/handover_stage.dart';
part 'progress/care_stage.dart';
part 'progress/build_stage.dart';
part 'progress/payment_card.dart';
part 'progress/stage_navigator.dart';

/// 상담 접수 이후의 진행. 위 단계는 화면을 넘겨 보는 자리고, 실제 위치는 따로 둔다.
class ProjectProgressView extends StatefulWidget {
  const ProjectProgressView({
    super.key,
    required this.placeName,
    required this.stage,
    this.projectId = '',
    this.record,
    this.progress,
    this.visitAppointment,
    this.constructionPlan,
    this.workQuote,
    this.handoverDone = false,
    this.coverImage,
    this.onEditCover,
    this.startDate,
    this.payments = const <PaymentRound>[],
    this.contactPhone = '',
  });

  final String placeName;
  final ProjectStage stage;

  /// 쇼룸 글쓰기로 이 공간을 넘길 때 쓴다.
  final String projectId;
  final PrepRecord? record;
  final ConstructionProgress? progress;

  /// 전화 상담에서 정한 현장 방문.
  final VisitAppointment? visitAppointment;

  /// 현장방문 이후 확정된 시공안.
  final ConstructionPlan? constructionPlan;

  /// 시공 판단과 견적, 받은 자료.
  final WorkQuote? workQuote;

  /// 준공 정산까지 끝난 공간. 사진과 기록 화면으로 연다.
  final bool handoverDone;

  /// 목록 카드와 같은 표지 사진. null이면 앱 기본 표지다.
  final String? coverImage;

  /// 계약서에 적힌 착공일. 없으면 아직 정하지 않은 것이다.
  final DateTime? startDate;

  /// 계약할 때 정한 결제 일정. 공사진행에서 다음 결제일을 보여 준다.
  final List<PaymentRound> payments;

  /// 계정에 등록된 전화번호. 담당자가 이 번호로 연락한다.
  final String contactPhone;

  /// 표지 사진 바꾸기. 있으면 맨 위 표지에 버튼을 둔다.
  final VoidCallback? onEditCover;

  @override
  State<ProjectProgressView> createState() => _ProjectProgressViewState();
}

class _ProjectProgressViewState extends State<ProjectProgressView>
    with SingleTickerProviderStateMixin {
  late ProjectStage _stage;
  bool _quoteReviewed = false;
  bool _contractSigned = false;
  _QuotePhase? _quoteLook;
  _HandoverStep _handoverStep = _HandoverStep.inspect;
  late final AnimationController _chat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
    reverseDuration: const Duration(milliseconds: 280),
  );
  late final CurvedAnimation _chatScale = CurvedAnimation(
    parent: _chat,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  @override
  void initState() {
    super.initState();
    _stage = _quoteHome(widget.stage);
    _chat.addStatusListener((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _chatScale.dispose();
    _chat.dispose();
    super.dispose();
  }

  void _toggleChat() {
    if (_chat.status == AnimationStatus.dismissed ||
        _chat.status == AnimationStatus.reverse) {
      _chat.forward();
    } else {
      _closeChat();
    }
  }

  /// 문의 창을 닫는다. 쓰던 키보드도 같이 내린다.
  void _closeChat() {
    FocusManager.instance.primaryFocus?.unfocus();
    _chat.reverse();
  }

  /// 문의 창 뒤를 덮는 막. 화면을 가려 문의 창만 보이게 하고, 누르면 창을 닫는다.
  Widget _chatScrim() {
    return IgnorePointer(
      ignoring: _chat.isDismissed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _closeChat,
        child: FadeTransition(
          opacity: _chatScale,
          child: ColoredBox(
            color: AppColors.scrim,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmQuoteRead() async {
    final bool? read = await showAppDialog<bool>(
      context: context,
      title: '제안 내용을 확인했나요?',
      message: '확인하면 견적 요청으로 넘어가요.',
      actions: (BuildContext dialogContext) {
        return [
          AppButton(
            label: '견적 요청',
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
          AppButton(
            label: '아니요, 더 살펴볼게요',
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
        ];
      },
    );
    if (read != true || !mounted) return false;
    setState(() => _quoteReviewed = true);
    return true;
  }

  Future<void> _openContract() async {
    final WorkQuote? quote = widget.workQuote;
    if (quote == null) return;
    final bool? signed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder:
            (BuildContext context) => ContractReviewScreen(
              quote: quote,
              alreadySigned: _contractSigned,
            ),
      ),
    );
    if (signed != true || !mounted) return;
    setState(() {
      _quoteReviewed = true;
      _contractSigned = true;
      _stage = ProjectStage.quote;
      _quoteLook = null;
    });
  }

  void _openDocuments() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (BuildContext context) => _QuoteArchiveScreen(
              plan: widget.constructionPlan,
              quote: widget.workQuote,
            ),
      ),
    );
  }

  ProjectStage get _position => _quoteHome(widget.stage);

  /// 진행 막대를 누르면 전체 단계를 보고, 지난 단계나 지금 단계를 고른다.
  Future<void> _openTimeline() async {
    final int? picked = await _showStageTimeline(
      context,
      labels: _progressLabels,
      current: _progressStages.indexOf(_position),
      viewing: _progressStages.indexOf(_stage),
    );
    if (picked == null || !mounted) return;
    setState(() => _stage = _progressStages[picked]);
  }

  /// 이미 지나온 단계인지. 지난 단계는 완료한 기록으로 보여 준다.
  bool _passed(ProjectStage stage) {
    return _progressStages.indexOf(_quoteHome(stage)) <
        _progressStages.indexOf(_position);
  }

  _QuotePhase get _quotePhase {
    if (widget.stage.index >= ProjectStage.prep.index) return _QuotePhase.done;
    if (_contractSigned || widget.stage.index >= ProjectStage.contract.index) {
      return _QuotePhase.requested;
    }
    return _QuotePhase.estimate;
  }

  /// 개발 중 시공 견적, 계약요청, 계약완료 화면을 눌러 본다.
  _QuotePhase get _shownQuotePhase => _quoteLook ?? _quotePhase;

  void _selectQuotePhase(_QuotePhase phase) {
    setState(() => _quoteLook = phase);
  }

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final EdgeInsets padding = ResponsiveSize.textInset(context);
    final ConstructionProgress? progress =
        _stage == ProjectStage.build ? widget.progress ?? _sampleBuild : null;

    final bool quoteBar =
        _stage == ProjectStage.quote &&
        widget.workQuote != null &&
        _shownQuotePhase != _QuotePhase.done;
    final double barGap = (quoteBar ? 88 : 16) + 72;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final double fabLift = quoteBar ? 76 : 0;
    final double chatBottom = safeBottom + 16 + 56 + 12 + fabLift;

    final bool quoteArchive = _stage.index >= ProjectStage.build.index;
    final bool chatOpen =
        _chat.status == AnimationStatus.forward ||
        _chat.status == AnimationStatus.completed;
    // 단계와 상관없이 맨 위에 같은 표지를 둔다. 목록 카드와 같은 사진이고,
    // 진행 막대를 얹어 지금 단계를 알리고 지난 단계를 열게 한다.
    final PrepRecord? record = widget.record;
    final int currentIndex = _progressStages.indexOf(_position);
    final bool viewingPast = _passed(_stage);
    final List<Widget> header = [
      industryCoverBar(
        record == null ? '확인 중' : _shown(record.industryLine),
        imageUrl: widget.coverImage,
        onEditCover: widget.onEditCover,
        footer: _StageProgressBar(
          labels: _progressLabels,
          current: currentIndex,
          fontScale: fontScale,
          onTap: _openTimeline,
        ),
      ),
      if (viewingPast)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(padding.left, 0, padding.right, 8),
          sliver: SliverToBoxAdapter(
            child: _PastStageBanner(
              label: _progressLabels[_progressStages.indexOf(_stage)],
              fontScale: fontScale,
              onBack: () => setState(() => _stage = _position),
            ),
          ),
        ),
    ];
    final PreferredSizeWidget bar = AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context),
      title: AppText(widget.placeName),
      actions: [
        if (quoteArchive)
          TextButton(
            onPressed: _openDocuments,
            child: AppText(
              '문서',
              style: TextStyle(
                fontSize: 15 * fontScale,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
    return PopScope(
      // 문의 창이 열려 있으면 뒤로가기는 화면이 아니라 창을 닫는다.
      canPop: !chatOpen,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _closeChat();
      },
      child: _scaffold(
        context,
        bar: bar,
        header: header,
        progress: progress,
        fontScale: fontScale,
        padding: padding,
        quoteBar: quoteBar,
        barGap: barGap,
        fabLift: fabLift,
        chatBottom: chatBottom,
        chatOpen: chatOpen,
      ),
    );
  }

  Widget _scaffold(
    BuildContext context, {
    required PreferredSizeWidget bar,
    required List<Widget> header,
    required ConstructionProgress? progress,
    required double fontScale,
    required EdgeInsets padding,
    required bool quoteBar,
    required double barGap,
    required double fabLift,
    required double chatBottom,
    required bool chatOpen,
  }) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // 문의 창이 열리면 위 막대까지 같은 막으로 덮는다.
      appBar: PreferredSize(
        preferredSize: bar.preferredSize,
        child: Stack(children: [bar, Positioned.fill(child: _chatScrim())]),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: fabLift),
        child: FloatingActionButton.extended(
          heroTag: 'space-consult-chat',
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 2,
          onPressed: _toggleChat,
          // 다른 화면의 상담 버튼처럼 아이콘과 글자를 같이 둔다.
          icon: Icon(
            chatOpen ? Icons.close : Icons.chat_bubble_outline,
            size: 20,
          ),
          label: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: AppText(
              chatOpen ? '닫기' : '문의',
              key: ValueKey<String>(chatOpen ? 'close' : 'ask'),
              style: TextStyle(
                fontSize: 15 * fontScale,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 개발 중 단계별 화면을 바로 열어 보는 표시줄. 출시 빌드에는 나오지 않는다.
              if (kDebugMode)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      math.max(0, padding.left - 8),
                      4,
                      math.max(0, padding.right - 8),
                      2,
                    ),
                    child: _StepRail(
                      labels: _progressLabels,
                      current: _progressStages.indexOf(_position),
                      selected: _progressStages.indexOf(_stage),
                      fontScale: fontScale,
                      onSelect:
                          (int index) =>
                              setState(() => _stage = _progressStages[index]),
                    ),
                  ),
                ),
              Expanded(
                child:
                    _stage == ProjectStage.consult
                        ? _ConsultStage(
                          record: widget.record,
                          header: header,
                          fontScale: fontScale,
                          contactPhone: widget.contactPhone,
                          passed: _passed(ProjectStage.consult),
                        )
                        : CustomScrollView(
                          key: PageStorageKey<ProjectStage>(_stage),
                          slivers: [
                            ...header,
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                padding.left,
                                4,
                                padding.right,
                                barGap + MediaQuery.paddingOf(context).bottom,
                              ),
                              sliver: SliverList.list(
                                children: [
                                  if (_stage == ProjectStage.build &&
                                      progress != null)
                                    _BuildBody(
                                      progress: progress,
                                      payments: widget.payments,
                                      payTotal:
                                          widget.workQuote?.sheet.subtotal,
                                      fontScale: fontScale,
                                    )
                                  else
                                    _JourneyStage(
                                      stage: _stage,
                                      record: widget.record,
                                      visitAppointment: widget.visitAppointment,
                                      constructionPlan: widget.constructionPlan,
                                      workQuote: widget.workQuote,
                                      startDate: widget.startDate,
                                      contactPhone: widget.contactPhone,
                                      fontScale: fontScale,
                                      quotePhase: _shownQuotePhase,
                                      onSelectQuotePhase: _selectQuotePhase,
                                      onOpenContract: _openContract,
                                      handoverPhotos:
                                          (widget.progress ?? _sampleBuild)
                                              .recentPhotos,
                                      handoverStep: _handoverStep,
                                      onSelectHandover:
                                          (_HandoverStep step) => setState(
                                            () => _handoverStep = step,
                                          ),
                                      projectId: widget.projectId,
                                      handoverDone: widget.handoverDone,
                                      passed: _passed(_stage),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
              ),
              if (quoteBar)
                _QuoteActionBar(
                  reviewed:
                      _shownQuotePhase != _QuotePhase.estimate ||
                      _quoteReviewed,
                  signed: _shownQuotePhase == _QuotePhase.requested,
                  padding: padding,
                  onSlideDone: _confirmQuoteRead,
                  onContract: _openContract,
                ),
            ],
          ),
          Positioned.fill(child: _chatScrim()),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _chat.isDismissed,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  padding.left,
                  8,
                  padding.right,
                  chatBottom,
                ),
                child: ScaleTransition(
                  scale: _chatScale,
                  alignment: Alignment.bottomRight,
                  child: ConsultChatPanel(placeName: widget.placeName),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 위 단계 표시에 쓰는 짧은 이름. 순서는 [_progressStages]와 같다.
const List<String> _progressLabels = <String>[
  '상담',
  '현장방문',
  '시공·견적',
  '공사진행',
  '준공',
];

const List<ProjectStage> _progressStages = <ProjectStage>[
  ProjectStage.consult,
  ProjectStage.visit,
  ProjectStage.quote,
  ProjectStage.build,
  ProjectStage.handover,
];

/// 계약과 착공준비는 시공·견적 화면 안의 상태로 본다.
ProjectStage _quoteHome(ProjectStage stage) {
  if (stage == ProjectStage.contract || stage == ProjectStage.prep) {
    return ProjectStage.quote;
  }
  if (stage == ProjectStage.afterCare) return ProjectStage.handover;
  return stage;
}

class _QuoteActionBar extends StatelessWidget {
  const _QuoteActionBar({
    required this.reviewed,
    required this.signed,
    required this.padding,
    required this.onSlideDone,
    required this.onContract,
  });

  final bool reviewed;
  final bool signed;
  final EdgeInsets padding;
  final Future<bool> Function() onSlideDone;
  final VoidCallback onContract;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          padding.left,
          8,
          padding.right,
          8 + MediaQuery.paddingOf(context).bottom,
        ),
        child:
            reviewed
                ? AppButton(
                  label: signed ? '계약 내용 보기' : '계약요청',
                  onPressed: onContract,
                )
                : AppButton(
                  label: '제안내용 확인하고 견적 요청',
                  onPressed: () {
                    onSlideDone();
                  },
                ),
      ),
    );
  }
}

/// 계약 이후에 시공·견적 단계에서 보던 자료를 다시 연다.
class _QuoteArchiveScreen extends StatelessWidget {
  const _QuoteArchiveScreen({required this.plan, required this.quote});

  final ConstructionPlan? plan;
  final WorkQuote? quote;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final EdgeInsets padding = ResponsiveSize.textInset(context);
    final double subGap = ResponsiveSize.subGap(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context), title: const AppText('문서')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          padding.left,
          subGap,
          padding.right,
          subGap + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          _QuoteStage(
            plan: plan,
            quote: quote,
            fontScale: fontScale,
            includeContract: true,
          ),
        ],
      ),
    );
  }
}

class _JourneyStage extends StatelessWidget {
  const _JourneyStage({
    required this.stage,
    required this.record,
    required this.visitAppointment,
    required this.constructionPlan,
    required this.workQuote,
    required this.startDate,
    required this.contactPhone,
    required this.fontScale,
    required this.quotePhase,
    required this.onSelectQuotePhase,
    required this.onOpenContract,
    required this.handoverPhotos,
    required this.handoverStep,
    required this.onSelectHandover,
    required this.projectId,
    required this.handoverDone,
    required this.passed,
  });

  final ProjectStage stage;
  final PrepRecord? record;
  final VisitAppointment? visitAppointment;
  final ConstructionPlan? constructionPlan;
  final WorkQuote? workQuote;
  final DateTime? startDate;
  final String contactPhone;
  final double fontScale;
  final _QuotePhase quotePhase;
  final ValueChanged<_QuotePhase> onSelectQuotePhase;
  final VoidCallback onOpenContract;
  final List<PublicSitePhoto> handoverPhotos;
  final _HandoverStep handoverStep;
  final ValueChanged<_HandoverStep> onSelectHandover;
  final String projectId;
  final bool handoverDone;

  /// 이미 지나온 단계.
  final bool passed;

  @override
  Widget build(BuildContext context) {
    switch (stage) {
      case ProjectStage.consult:
        // 상담 단계는 표지와 함께 스크롤하므로 [ProjectProgressView]가 따로 그린다.
        return const SizedBox.shrink();
      case ProjectStage.visit:
        return _VisitStage(
          visit: visitAppointment,
          fontScale: fontScale,
          contactPhone: contactPhone,
          passed: passed,
        );
      case ProjectStage.quote:
      case ProjectStage.contract:
      case ProjectStage.prep:
        return _QuoteStage(
          plan: constructionPlan,
          quote: workQuote,
          startDate: startDate,
          fontScale: fontScale,
          phase: quotePhase,
          showStatus: true,
          passed: passed,
          onSelectPhase: onSelectQuotePhase,
          onOpenContract: onOpenContract,
        );
      case ProjectStage.build:
        return const SizedBox.shrink();
      case ProjectStage.handover:
      case ProjectStage.afterCare:
        return _HandoverStage(
          fontScale: fontScale,
          photos: handoverPhotos,
          quote: workQuote,
          step: handoverStep,
          onSelectStep: onSelectHandover,
          projectId: projectId,
          done: handoverDone || stage == ProjectStage.afterCare,
        );
    }
  }
}
