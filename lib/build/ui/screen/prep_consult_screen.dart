import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/core/widget/app_card.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/space_project.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/build_provider.dart';
import 'package:interiorapp_flutter_client/build/ui/space_routes.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_button.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 상담이 접수된 직후. 내 공간이 만들어지고, 지금 상태만 보여 준다.
class PrepConsultScreen extends ConsumerStatefulWidget {
  const PrepConsultScreen({super.key, required this.record});

  final PrepRecord record;

  @override
  ConsumerState<PrepConsultScreen> createState() => _PrepConsultScreenState();
}

class _PrepConsultScreenState extends ConsumerState<PrepConsultScreen> {
  SpaceProject? _project;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _project = ref.read(spaceBoardProvider).receiveConsult(widget.record);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding = ResponsiveSize.textInset(context);
    final double subGap = ResponsiveSize.subGap(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context), title: AppText(widget.record.placeName)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(padding.left, subGap, padding.right, subGap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 큰 글자, 낮은 화면, 키보드가 올라온 상태에서도 요약을 끝까지 볼 수 있게 스크롤한다.
              Expanded(
                child: SingleChildScrollView(
                  child: ConsultReceivedBody(record: widget.record),
                ),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: '내 공간 보기',
                onPressed: _project == null
                    ? null
                    : () => context.pushReplacement(SpaceRoutes.detail(_project!.id)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ConsultReceivedBody extends StatelessWidget {
  const ConsultReceivedBody({super.key, required this.record});

  final PrepRecord record;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final double sectionGap = ResponsiveSize.sectionGap(context);
    final String address = record.detailAddress.isEmpty
        ? record.address
        : '${record.address} ${record.detailAddress}';
    final String work = record.workScope == PrepLabels.partialWork && record.workPlace.isNotEmpty
        ? '${record.workScope} · ${record.workPlace}'
        : record.workScope;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          '상담이 접수됐어요',
          style: TextStyle(fontSize: 26 * fontScale, fontWeight: FontWeight.w700, height: 1.25),
        ),
        const SizedBox(height: 8),
        AppText(
          record.placeName,
          style: TextStyle(fontSize: 16 * fontScale, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: sectionGap),
        _SummaryCard(
          fontScale: fontScale,
          rows: [
            _SummaryRow('업종', _filled(record.industryLine)),
            _SummaryRow('주소', _filled(address)),
            _SummaryRow('면적', _filled(record.areaLine)),
            _SummaryRow('공사 형태', _filled(work)),
            _SummaryRow('예산', _filled(record.budgetLine)),
            _SummaryRow('일정', _filled(record.period)),
            if (record.startTiming.trim().isNotEmpty) _SummaryRow('착공', record.startTiming.trim()),
            if (record.openTiming.trim().isNotEmpty) _SummaryRow('오픈', record.openTiming.trim()),
          ],
        ),
        SizedBox(height: sectionGap),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.textPrimary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                '다음',
                style: TextStyle(fontSize: 12 * fontScale, fontWeight: FontWeight.w700, color: AppColors.surface),
              ),
              const SizedBox(height: 6),
              AppText(
                '담당자가 내용을 확인하고 전화로 연락해요',
                style: TextStyle(
                  fontSize: 16 * fontScale,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                  color: AppColors.surface,
                ),
              ),
              const SizedBox(height: 6),
              AppText(
                '견적과 방문 일정은 아직 정하지 않아요.',
                style: TextStyle(fontSize: 13 * fontScale, height: 1.4, color: AppColors.surface),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _filled(String value) => value.trim().isEmpty ? '미입력' : value.trim();

class _SummaryRow {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.fontScale, required this.rows});

  final double fontScale;
  final List<_SummaryRow> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      decoration: appCardDecoration,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 72,
                    child: AppText(
                      rows[i].label,
                      style: TextStyle(fontSize: 13 * fontScale, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Expanded(
                    child: AppText(
                      rows[i].value,
                      style: TextStyle(fontSize: 15 * fontScale, height: 1.4, fontWeight: FontWeight.w600),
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
