import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/work_quote.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/project_document_view.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/quote_money_summary.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_bottom_sheet.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 한 공종의 세부 항목. 항목이 많으면 시트 안에서 내려 본다.
void showEstimateTradeSheet(BuildContext context, EstimateTrade trade) {
  final double fontScale = ResponsiveSize.fontScale(context);
  final bool empty = trade.lines.isEmpty;
  showAppBottomSheet<void>(
    context: context,
    title: trade.name,
    message: empty ? '넣은 항목이 없어요.' : null,
    size: AppBottomSheetSize.expanded,
    child:
        empty
            ? const SizedBox.shrink()
            : ListView(
              padding: EdgeInsets.zero,
              children: [
                QuoteMoneySummary(
                  material: trade.material,
                  labor: trade.labor,
                  fontScale: fontScale,
                  totalLabel: '${trade.name} 공사비',
                ),
                const SizedBox(height: 20),
                _LineTable(trade: trade, fontScale: fontScale),
              ],
            ),
  );
}

/// 견적가이드. 맨 위에 전체 금액, 그 아래 공사항목 칩, 고른 항목의 금액과 세부 항목 순서로 본다.
/// 화면 전체가 한 번에 스크롤되고, 공사항목 칩은 위에 붙어 있다.
class EstimateReaderScreen extends StatefulWidget {
  const EstimateReaderScreen({
    super.key,
    required this.quote,
    this.initialTrade = '',
  });

  final WorkQuote quote;
  final String initialTrade;

  @override
  State<EstimateReaderScreen> createState() => _EstimateReaderScreenState();
}

class _EstimateReaderScreenState extends State<EstimateReaderScreen> {
  /// 고른 공사항목. null이면 전체 요약을 본다.
  int? _index;
  final ScrollController _page = ScrollController();
  final List<GlobalKey> _chipKeys = [];

  @override
  void initState() {
    super.initState();
    final List<EstimateTrade> trades = widget.quote.sheet.trades;
    final int found = trades.indexWhere(
      (EstimateTrade trade) => trade.name == widget.initialTrade,
    );
    _index = found < 0 ? null : found;
    _chipKeys.addAll(
      List<GlobalKey>.generate(trades.length + 1, (_) => GlobalKey()),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealChip());
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _select(int? index) {
    setState(() => _index = index);
    _revealChip();
  }

  /// 고른 칩이 가로 줄 가운데에 오게 한다.
  void _revealChip() {
    final int chip = (_index ?? -1) + 1;
    if (chip < 0 || chip >= _chipKeys.length) return;
    final BuildContext? target = _chipKeys[chip].currentContext;
    if (target == null || !target.mounted) return;
    Scrollable.ensureVisible(
      target,
      alignment: 0.5,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final EdgeInsets padding = ResponsiveSize.textInset(context);
    final WorkQuote quote = widget.quote;
    final EstimateSheet sheet = quote.sheet;
    final ProjectDocument? file = quote.documentOf(
      ProjectDocumentKind.estimate,
    );
    final int? index = _index;
    final EstimateTrade? trade =
        index == null || index >= sheet.trades.length
            ? null
            : sheet.trades[index];
    final double chipBand = 36 * fontScale + 20;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context),
        title: const AppText('견적가이드'),
        actions: [
          if (file != null && file.fileName.isNotEmpty)
            TextButton(
              onPressed: () => openOriginalDocument(context, file),
              child: AppText(
                '원본',
                style: TextStyle(
                  fontSize: 15 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
      body: CustomScrollView(
        controller: _page,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(padding.left, 8, padding.right, 4),
            sliver: SliverToBoxAdapter(
              child: _EstimateCover(quote: quote, fontScale: fontScale),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _ChipBand(
              height: chipBand,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.fromLTRB(
                  padding.left,
                  10,
                  padding.right,
                  10,
                ),
                itemCount: sheet.trades.length + 1,
                separatorBuilder:
                    (BuildContext context, int i) => const SizedBox(width: 6),
                itemBuilder: (BuildContext context, int i) {
                  final bool overview = i == 0;
                  return _TradeChip(
                    key: _chipKeys[i],
                    label: overview ? '전체' : sheet.trades[i - 1].name,
                    selected: overview ? index == null : index == i - 1,
                    fontScale: fontScale,
                    onTap: () => _select(overview ? null : i - 1),
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              padding.left,
              4,
              padding.right,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SliverToBoxAdapter(
              child:
                  trade == null
                      ? _TradeTotals(
                        sheet: sheet,
                        fontScale: fontScale,
                        onOpen: _select,
                      )
                      : _TradeDetail(
                        key: ValueKey<String>(trade.name),
                        trade: trade,
                        fontScale: fontScale,
                      ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 위에 붙는 공사항목 칩 줄. 높이가 정해져 있어야 붙일 수 있다.
class _ChipBand extends SliverPersistentHeaderDelegate {
  const _ChipBand({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(
            color: overlapsContent ? AppColors.border : Colors.transparent,
          ),
        ),
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(_ChipBand oldDelegate) =>
      oldDelegate.height != height || oldDelegate.child != child;
}

class _EstimateCover extends StatelessWidget {
  const _EstimateCover({required this.quote, required this.fontScale});

  final WorkQuote quote;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final EstimateSheet sheet = quote.sheet;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppText(
                    quote.documentTitle,
                    style: TextStyle(
                      fontSize: 15 * fontScale,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xE6FFFFFF),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AppText(
                  quote.statusLabel,
                  style: TextStyle(
                    fontSize: 12 * fontScale,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xB3FFFFFF),
                  ),
                ),
              ],
            ),
            if (quote.company.isNotEmpty) ...[
              const SizedBox(height: 2),
              AppText(
                quote.company,
                style: TextStyle(
                  fontSize: 13 * fontScale,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xB3FFFFFF),
                ),
              ),
            ],
            const SizedBox(height: 16),
            QuoteMoneySummary(
              material: sheet.material,
              labor: sheet.labor,
              profit: sheet.profit,
              profitRate: sheet.profitRate,
              fontScale: fontScale,
              onDark: true,
              vatSeparate: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _TradeChip extends StatelessWidget {
  const _TradeChip({
    super.key,
    required this.label,
    required this.selected,
    required this.fontScale,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: AppText(
            label,
            style: TextStyle(
              fontSize: 14 * fontScale,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.onPrimary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// 전체 요약. 공사항목마다 합계를 오른쪽에 크게 두고, 전체에서 차지하는 비율을 막대로 보인다.
class _TradeTotals extends StatelessWidget {
  const _TradeTotals({
    required this.sheet,
    required this.fontScale,
    required this.onOpen,
  });

  final EstimateSheet sheet;
  final double fontScale;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final List<EstimateTrade> trades = sheet.trades;
    // 공사항목 금액은 원가라, 비율도 원가 합계에 대해 센다.
    final int whole = sheet.cost;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ListHeading(
          left: '공사항목 ${trades.length}개',
          right: '원가',
          fontScale: fontScale,
        ),
        _WhiteCard(
          child: Column(
            children: [
              for (var i = 0; i < trades.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                _TradeTotalRow(
                  trade: trades[i],
                  whole: whole,
                  fontScale: fontScale,
                  onTap: () => onOpen(i),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        _ListHeading(left: '공사비 계산', right: '', fontScale: fontScale),
        _WhiteCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              children: [
                _SumRow(
                  label: '원가',
                  note: '재료비 + 노무비',
                  value: sheet.cost,
                  fontScale: fontScale,
                ),
                const SizedBox(height: 10),
                _SumRow(
                  label: '기업이윤',
                  note: '원가의 ${(sheet.profitRate * 100).round()}%',
                  value: sheet.profit,
                  fontScale: fontScale,
                ),
                const SizedBox(height: 12),
                Divider(height: 1, thickness: 1, color: AppColors.border),
                const SizedBox(height: 12),
                _SumRow(
                  label: '공사비',
                  note: '부가세 별도',
                  value: sheet.subtotal,
                  fontScale: fontScale,
                  strong: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        AppText(
          '공사비는 원가대로 쓰고, 회사는 원가의 ${(sheet.profitRate * 100).round()}%만 기업이윤으로 받아요.',
          style: TextStyle(
            fontSize: 12 * fontScale,
            height: 1.4,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// 공사비 계산 한 줄. 이름과 설명은 왼쪽, 금액은 오른쪽 끝.
class _SumRow extends StatelessWidget {
  const _SumRow({
    required this.label,
    required this.note,
    required this.value,
    required this.fontScale,
    this.strong = false,
  });

  final String label;
  final String note;
  final int value;
  final double fontScale;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        AppText(
          label,
          style: TextStyle(
            fontSize: (strong ? 16 : 15) * fontScale,
            fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 6),
        AppText(
          note,
          style: TextStyle(
            fontSize: 12 * fontScale,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: AppText(
              wonText(value),
              softWrap: false,
              style: TextStyle(
                fontSize: (strong ? 18 : 15) * fontScale,
                fontWeight: strong ? FontWeight.w800 : FontWeight.w700,
                color: AppColors.textPrimary,
                fontFeatures: moneyFigures,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TradeTotalRow extends StatelessWidget {
  const _TradeTotalRow({
    required this.trade,
    required this.whole,
    required this.fontScale,
    required this.onTap,
  });

  final EstimateTrade trade;
  final int whole;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool empty = trade.total == 0;
    final String share =
        empty || whole <= 0 ? '' : '${(trade.total * 100 / whole).round()}%';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      AppText(
                        trade.name,
                        style: TextStyle(
                          fontSize: 16 * fontScale,
                          fontWeight: FontWeight.w700,
                          color:
                              empty
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                        ),
                      ),
                      AppText(
                        empty ? '항목 없음' : wonText(trade.total),
                        style: TextStyle(
                          fontSize: (empty ? 14 : 17) * fontScale,
                          fontWeight: empty ? FontWeight.w600 : FontWeight.w800,
                          color:
                              empty
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                          fontFeatures: moneyFigures,
                        ),
                      ),
                    ],
                  ),
                  if (!empty) ...[
                    const SizedBox(height: 10),
                    QuoteMoneySummary(
                      material: trade.material,
                      labor: trade.labor,
                      fontScale: fontScale,
                      compact: true,
                    ),
                    if (share.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      AppText(
                        '원가의 $share',
                        style: TextStyle(
                          fontSize: 12 * fontScale,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          fontFeatures: moneyFigures,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// 공사항목 하나. 위에 그 항목의 금액, 아래에 세부 항목 표.
class _TradeDetail extends StatelessWidget {
  const _TradeDetail({super.key, required this.trade, required this.fontScale});

  final EstimateTrade trade;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    if (trade.lines.isEmpty) {
      return _WhiteCard(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: AppText(
            '이번 견적에 넣은 ${trade.name} 항목이 없어요.',
            style: TextStyle(
              fontSize: 15 * fontScale,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WhiteCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: QuoteMoneySummary(
              material: trade.material,
              labor: trade.labor,
              fontScale: fontScale,
              totalLabel: '${trade.name} 공사비',
            ),
          ),
        ),
        const SizedBox(height: 20),
        _LineTable(trade: trade, fontScale: fontScale),
      ],
    );
  }
}

/// 세부 항목 표. 이름은 왼쪽, 재료비는 오른쪽 끝에 맞춘다.
/// 노무비는 항목마다 나누지 않고 공사항목 합계로만 보여 준다.
class _LineTable extends StatelessWidget {
  const _LineTable({required this.trade, required this.fontScale});

  final EstimateTrade trade;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ListHeading(
          left: '세부 항목 ${trade.lines.length}개',
          right: '재료비',
          fontScale: fontScale,
        ),
        _WhiteCard(
          child: Column(
            children: [
              for (var i = 0; i < trade.lines.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 16,
                    endIndent: 16,
                    color: AppColors.border,
                  ),
                _EstimateLineTile(line: trade.lines[i], fontScale: fontScale),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        AppText(
          '노무비는 항목마다 나누지 않고 ${trade.name} 전체로 계산해요.',
          style: TextStyle(
            fontSize: 12 * fontScale,
            height: 1.4,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// 목록 위의 작은 머리말. 왼쪽은 목록 이름, 오른쪽은 금액 열 이름.
class _ListHeading extends StatelessWidget {
  const _ListHeading({
    required this.left,
    required this.right,
    required this.fontScale,
  });

  final String left;
  final String right;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = TextStyle(
      fontSize: 13 * fontScale,
      fontWeight: FontWeight.w700,
      color: AppColors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Row(
        children: [
          Expanded(child: AppText(left, style: style)),
          AppText(right, style: style),
        ],
      ),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      ),
    );
  }
}

class _EstimateLineTile extends StatefulWidget {
  const _EstimateLineTile({required this.line, required this.fontScale});

  final EstimateLine line;
  final double fontScale;

  @override
  State<_EstimateLineTile> createState() => _EstimateLineTileState();
}

class _EstimateLineTileState extends State<_EstimateLineTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final EstimateLine line = widget.line;
    final double fontScale = widget.fontScale;
    final bool canOpen = line.materials.isNotEmpty;
    final String meta = _lineMeta(line);
    final int? material = line.materialTotal;

    return InkWell(
      onTap: canOpen ? () => setState(() => _open = !_open) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        line.name,
                        style: TextStyle(
                          fontSize: 15 * fontScale,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (meta.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        AppText(
                          meta,
                          style: TextStyle(
                            fontSize: 13 * fontScale,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AppText(
                  material == null ? '—' : wonText(material),
                  style: TextStyle(
                    fontSize: 15 * fontScale,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color:
                        material == null
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                    fontFeatures: moneyFigures,
                  ),
                ),
              ],
            ),
            if (canOpen) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  AppText(
                    _open ? '자재 접기' : '자재 ${line.materials.length}개 보기',
                    style: TextStyle(
                      fontSize: 13 * fontScale,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                  Icon(
                    _open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    size: 18 * fontScale,
                    color: AppColors.accent,
                  ),
                ],
              ),
            ],
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child:
                  _open
                      ? _MaterialList(
                        materials: line.materials,
                        fontScale: fontScale,
                      )
                      : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

/// 항목 안의 자재. 연한 바탕에 들여 써서 항목과 구분한다.
class _MaterialList extends StatelessWidget {
  const _MaterialList({required this.materials, required this.fontScale});

  final List<EstimateMaterial> materials;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (var i = 0; i < materials.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _MaterialRow(item: materials[i], fontScale: fontScale),
          ],
        ],
      ),
    );
  }
}

class _MaterialRow extends StatelessWidget {
  const _MaterialRow({required this.item, required this.fontScale});

  final EstimateMaterial item;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final String meta = _materialMeta(item);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                item.name,
                style: TextStyle(
                  fontSize: 14 * fontScale,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (meta.isNotEmpty) ...[
                const SizedBox(height: 2),
                AppText(
                  meta,
                  style: TextStyle(
                    fontSize: 12 * fontScale,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        AppText(
          wonText(item.amount),
          style: TextStyle(
            fontSize: 14 * fontScale,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color:
                item.amount == null
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
            fontFeatures: moneyFigures,
          ),
        ),
      ],
    );
  }
}

String _lineMeta(EstimateLine line) {
  final String unit = line.unit.trim();
  return [
    if (line.spec.trim().isNotEmpty) line.spec.trim(),
    if (unit.isNotEmpty && unit != '식') unit,
    if (line.quantity.trim().isNotEmpty) line.quantity.trim(),
  ].join(' · ');
}

String _materialMeta(EstimateMaterial item) {
  final String quantity = item.quantity.trim();
  final String unit = item.unit.trim();
  final String count =
      quantity.isEmpty
          ? (unit.isEmpty || unit == '식' ? '' : unit)
          : (unit.isEmpty || unit == '식' ? quantity : '$quantity$unit');
  return [
    if (item.spec.trim().isNotEmpty) item.spec.trim(),
    if (count.isNotEmpty) count,
  ].join(' · ');
}
