import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/work_quote.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/build_provider.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/estimate_reader_screen.dart';
import 'package:interiorapp_flutter_client/build/ui/space_routes.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/home/domain/home_agenda.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_agenda_provider.dart';
import 'package:interiorapp_flutter_client/home/ui/widget/home_folder.dart';

/// 광고 아래. 날짜에 맞춰 현장의 공정과 내가 할 일.
class HomeSpaceDashboard extends StatelessWidget {
  const HomeSpaceDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final EdgeInsets inset = ResponsiveSize.textInset(context);

    return Padding(padding: inset, child: const _DutyBoard());
  }
}

class _DutyBoard extends ConsumerStatefulWidget {
  const _DutyBoard();

  @override
  ConsumerState<_DutyBoard> createState() => _DutyBoardState();
}

class _DutyBoardState extends ConsumerState<_DutyBoard> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final HomeAgenda agenda = ref.watch(homeAgendaProvider);
    final int index = _index.clamp(0, agenda.days.length - 1);
    final DateTime day = agenda.days[index];
    final List<HomeCollection> collections = agenda.collectionsOn(day);
    final double fontScale = ResponsiveSize.fontScale(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: <Widget>[
            for (var i = 0; i < agenda.days.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 4),
              _DayTab(
                label: homeAgendaDayLabel(agenda.days[i], agenda.today),
                count: agenda.countOn(agenda.days[i]),
                selected: i == index,
                fontScale: fontScale,
                onTap: () => setState(() => _index = i),
              ),
            ],
          ],
        ),
        SizedBox(height: ResponsiveSize.subGap(context)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (var i = 0; i < collections.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: HomeFolderCard(
                  collection: collections[i],
                  fontScale: fontScale,
                  onTap:
                      () => _openCollection(
                        collections[i],
                        day: day,
                        dayLabel: homeAgendaDayLabel(day, agenda.today),
                      ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// 묶음을 펼친다. 현장 건을 누르면 그 화면으로 간다.
  Future<void> _openCollection(
    HomeCollection collection, {
    required DateTime day,
    required String dayLabel,
  }) async {
    // 공정은 건이 있어야 열고, 내 할 일은 비어 있어도 열어 새로 적는다.
    if (collection.pieces.isEmpty &&
        collection.kind != HomeCollectionKind.task) {
      return;
    }
    final HomePiece? picked = await showHomeFolder(
      context: context,
      kind: collection.kind,
      day: day,
      dayLabel: dayLabel,
    );
    if (picked == null || !mounted) return;
    _go(picked);
  }

  void _go(HomePiece piece) {
    if (piece.projectId.isEmpty) return;
    if (piece.open == HomePieceOpen.estimate) {
      final WorkQuote? quote =
          ref.read(spaceBoardProvider).find(piece.projectId)?.workQuote;
      if (quote != null) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder:
                (BuildContext context) => EstimateReaderScreen(quote: quote),
          ),
        );
        return;
      }
    }
    context.push(SpaceRoutes.detail(piece.projectId));
  }
}

class _DayTab extends StatelessWidget {
  const _DayTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.fontScale,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = selected ? AppColors.white : AppColors.textPrimary;
    final Color countInk =
        selected ? AppColors.white.withValues(alpha: 0.78) : AppColors.accent;
    return Material(
      color: selected ? AppColors.primary : const Color(0x00000000),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: ink,
                  height: 1.1,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 13 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: countInk,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
