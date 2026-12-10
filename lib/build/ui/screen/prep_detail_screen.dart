import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/core/widget/app_card.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/space_project.dart';
import 'package:interiorapp_flutter_client/build/domain/prep_survey.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/build_provider.dart';
import 'package:interiorapp_flutter_client/build/ui/space_routes.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/prep_detail_parts.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_button.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/core/widget/app_dialog.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text_fit.dart';
import 'package:interiorapp_flutter_client/showroom/ui/widget/showroom_reference_pick.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 저장해 둔 상담준비 한 건. 허브에서 열고, 작성 직후에도 같은 화면을 쓴다.
class PrepDetailScreen extends ConsumerWidget {
  const PrepDetailScreen({super.key, required this.record});

  final PrepRecord? record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final PrepRecord? passed = record;
    // 수정 후 돌아오면 넘겨받은 값이 아니라 저장된 최신 값을 보여 줘야 한다.
    final PrepRecord? current =
        passed == null
            ? null
            : ref
                    .watch(spaceBoardProvider)
                    .consults
                    .where((PrepRecord item) => item.id == passed.id)
                    .firstOrNull ??
                passed;

    if (current == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context), title: const AppText('상담 준비')),
        body: Center(
          child: AppText(
            '상담 준비를 찾을 수 없어요',
            style: TextStyle(
              fontSize: 16 * fontScale,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      );
    }

    Future<void> delete() async {
      final bool confirmed = await confirmDetailDelete(
        context,
        title: '이 상담 준비를 삭제할까요?',
        message: '삭제하면 적어 둔 내용을 다시 볼 수 없어요.',
      );
      if (!confirmed || !context.mounted) return;
      ref.read(spaceBoardProvider).deleteConsult(current.id);
      context.pop();
    }

    return _PrepDetailScaffold(
      record: current,
      onEdit:
          (int step) =>
              context.push(SpaceRoutes.prepEdit(step), extra: current),
      onDelete: delete,
    );
  }
}

class _PrepDetailScaffold extends StatelessWidget {
  const _PrepDetailScaffold({
    required this.record,
    required this.onEdit,
    required this.onDelete,
  });

  final PrepRecord record;
  final ValueChanged<int> onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding = ResponsiveSize.textInset(context);
    final double subGap = ResponsiveSize.subGap(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context),
        title: const AppText('상담 준비'),
        actions: [DetailDeleteAction(onPressed: onDelete)],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            padding.left,
            subGap,
            padding.right,
            subGap,
          ),
          child: PrepDetailView(record: record, onEdit: onEdit),
        ),
      ),
    );
  }
}

/// 접수가 끝난 상담. 고친 내용이 아니라, 신청할 때 남긴 내용을 보여 준다.
class SubmittedConsultScreen extends StatelessWidget {
  const SubmittedConsultScreen({super.key, required this.record});

  final PrepRecord record;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context), title: const AppText('접수한 내용')),
      body: PrepDetailView(record: record, onEdit: (_) {}, submitted: true),
    );
  }
}

/// 사진, 현장, 조건, 마감 순서로 읽는다. 상담 신청 버튼은 아래에 고정한다.
class PrepDetailView extends ConsumerWidget {
  const PrepDetailView({
    super.key,
    required this.record,
    required this.onEdit,
    this.submitted = false,
  });

  final PrepRecord record;
  final ValueChanged<int> onEdit;

  /// 접수 이후에는 수정과 다시 신청을 열지 않는다.
  final bool submitted;

  Future<void> _requestConsult(
    BuildContext context, {
    DateTime? periodStart,
  }) async {
    final _ConsultGap? gap = _consultGap(record);
    if (gap != null) {
      final bool? goEdit = await _showDateNotice(
        context,
        title: gap.title,
        body: gap.body,
        confirmLabel: '입력하러 가기',
      );
      if (!context.mounted) return;
      if (goEdit == true) onEdit(gap.step);
      return;
    }
    final _PrepDateCheck check = _checkPrepDate(
      periodStart ?? record.periodStart,
    );
    if (check == _PrepDateCheck.past) {
      final bool? changeDate = await _showDateNotice(
        context,
        title: '날짜를 바꿔 주세요',
        body: '직접 고른 시작일이 오늘보다 앞이에요. 상담을 신청하려면 기간을 다시 정해 주세요.',
        confirmLabel: '날짜 변경',
      );
      if (!context.mounted) return;
      if (changeDate == true) onEdit(1);
      return;
    }
    if (check == _PrepDateCheck.soon) {
      final bool? proceed = await _showDateNotice(
        context,
        title: '시작일이 곧이에요',
        body: '직접 고른 시작일까지 일주일이 채 남지 않았어요. 상담 일정을 잡으면서 날짜가 바뀔 수 있어요.',
        confirmLabel: '이대로 상담 신청',
        cancelLabel: '날짜 변경',
      );
      if (!context.mounted || proceed == null) return;
      if (!proceed) {
        onEdit(1);
        return;
      }
      context.push(SpaceRoutes.prepConsult, extra: record);
      return;
    }
    final bool? confirmed = await _showDateNotice(
      context,
      title: '상담을 신청할까요?',
      body: '이 내용이 관리자에게 전달돼요. 담당자가 전화로 확인한 뒤에 상담 일자를 정해요.',
      confirmLabel: '신청하기',
      cancelLabel: '취소',
    );
    if (!context.mounted || confirmed != true) return;
    context.push(SpaceRoutes.prepConsult, extra: record);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final double sectionGap = ResponsiveSize.sectionGap(context);
    final double subGap = ResponsiveSize.subGap(context);
    final String fullAddress =
        record.detailAddress.isEmpty
            ? record.address
            : '${record.address} ${record.detailAddress}';
    VoidCallback? editAt(int step) => submitted ? null : () => onEdit(step);

    final List<Widget> sections = [
      DetailHero(
        imageUrl: prepCoverAsset(
          photo: record.coverPhoto,
          industry: record.industry,
          industryGroup: record.industryGroup,
        ),
        eyebrow: submitted ? '접수한 상담' : '상담 준비',
        title:
            record.placeName.trim().isEmpty ? '이름 없는 상담 준비' : record.placeName,
        address: fullAddress,
      ),
      SizedBox(height: sectionGap),
      _SummarySection(
        step: 1,
        title: '현장 정보',
        onEdit: editAt(0),
        children: [
          _SummaryField(
            label: '업종',
            value:
                record.industry == PrepLabels.industryUndecided
                    ? ''
                    : record.industry,
            sub: record.industryGroup,
            child:
                record.secondaryIndustries.isEmpty
                    ? null
                    : _SummaryChips(
                      label: '보조 업종',
                      items: record.secondaryIndustries,
                    ),
          ),
          _SummaryPair(
            left: _SummaryField(label: '공간', value: record.buildingType),
            right: _SummaryField(label: '연락처', value: record.contact),
          ),
          _SummaryField(
            label: '주소',
            value: record.address,
            sub: record.detailAddress,
          ),
        ],
      ),
      if (record.styleRef case final ShowroomStyleRef reference) ...[
        SizedBox(height: sectionGap),
        ShowroomStyleReferenceTile(reference: reference, fontScale: fontScale),
      ],
      SizedBox(height: sectionGap),
      _SummarySection(
        step: 2,
        title: '공사 조건',
        onEdit: editAt(1),
        lead: _SummaryBudget(record: record),
        children: [
          _SummaryPair(
            left: _SummaryField(label: '공사 형태', value: record.workScope),
            right: _SummaryField(
              label: '평수',
              value: _areaValue(record.area),
              sub:
                  _areaValue(record.area) == record.areaRange.trim()
                      ? ''
                      : record.areaRange,
            ),
          ),
          if (record.workScope == PrepLabels.partialWork)
            _SummaryField(label: '공사할 곳', value: record.workPlace),
          _SummaryPair(
            left: _SummaryField(
              label: '철거 여부',
              value: record.buildingCondition,
            ),
            right: _SummaryField(label: '원하는 스타일', value: record.style),
          ),
          _SummaryPair(
            left: _SummaryField(label: '희망 착공', value: record.startTiming),
            right: _SummaryField(label: '희망 오픈·완료', value: record.openTiming),
          ),
          _SummaryField(label: '희망 공사기간', value: record.period),
          if (record.floorPlans.isNotEmpty)
            _AttachedPhotoBlock(
              label: '평면도',
              regions: record.floorPlans,
              fontScale: fontScale,
            )
          else if (record.floorPlanLabels.any(
            (String label) => label.trim().isNotEmpty,
          ))
            _AttachmentPreview(
              label: '평면도',
              labels: record.floorPlanLabels,
              emptyLabel: '올린 평면도가 없어요',
              fontScale: fontScale,
              icon: Icons.map_outlined,
            ),
          if (record.stylePhotos.isNotEmpty)
            _AttachedPhotoBlock(
              label: '스타일 사진',
              regions: record.stylePhotos,
              fontScale: fontScale,
            )
          else if (record.referenceImageLabels.any(
            (String label) => label.trim().isNotEmpty,
          ))
            _AttachmentPreview(
              label: '스타일 사진',
              labels: record.referenceImageLabels,
              emptyLabel: '올린 참고 이미지가 없어요',
              fontScale: fontScale,
              icon: Icons.image_outlined,
            ),
          _SummaryNote(label: '상담에서 말하고 싶은 점', body: record.needs),
        ],
      ),
      SizedBox(height: sectionGap),
      _SummarySection(
        step: 3,
        title: '마감 선택',
        onEdit: editAt(2),
        emptyText: '마감은 선택 항목이에요. 비워 둬도 상담에서 함께 정해요.',
        children: [
          for (final PrepQuestion question in PrepSurvey.details)
            _SummaryFinish(
              label: question.title,
              answer: record.finishes[question.id],
            ),
        ],
      ),
      // 개발 중 날짜 안내를 눌러 보는 버튼. 출시 빌드에는 나오지 않는다.
      if (kDebugMode && !submitted) ...[
        SizedBox(height: sectionGap * 1.4),
        AppText(
          '날짜 안내 테스트',
          style: TextStyle(
            fontSize: 12 * fontScale,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _DateTestButton(
              label: '지난 날짜',
              fontScale: fontScale,
              onTap:
                  () => _requestConsult(
                    context,
                    periodStart: DateTime.now().subtract(
                      const Duration(days: 1),
                    ),
                  ),
            ),
            _DateTestButton(
              label: '일주일 이내',
              fontScale: fontScale,
              onTap:
                  () => _requestConsult(
                    context,
                    periodStart: DateTime.now().add(const Duration(days: 3)),
                  ),
            ),
            _DateTestButton(
              label: '여유 있는 날짜',
              fontScale: fontScale,
              onTap:
                  () => _requestConsult(
                    context,
                    periodStart: DateTime.now().add(const Duration(days: 30)),
                  ),
            ),
          ],
        ),
      ],
    ];

    if (submitted) {
      final EdgeInsets pagePadding = ResponsiveSize.textInset(context);
      return ListView(
        padding: EdgeInsets.fromLTRB(
          pagePadding.left,
          subGap,
          pagePadding.right,
          sectionGap + MediaQuery.paddingOf(context).bottom,
        ),
        children: sections,
      );
    }

    final SpaceProject? opened = ref
        .watch(spaceBoardProvider)
        .projectForRecord(record.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.only(bottom: sectionGap),
            children: sections,
          ),
        ),
        SizedBox(height: subGap),
        if (opened != null)
          AppButton(
            label: '내 공간에서 보기',
            onPressed: () => context.push(SpaceRoutes.detail(opened.id)),
          )
        else
          AppButton(
            label: '이 내용으로 상담 신청',
            onPressed: () => _requestConsult(context),
          ),
      ],
    );
  }
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({
    required this.label,
    required this.labels,
    required this.emptyLabel,
    required this.fontScale,
    required this.icon,
  });

  final String label;
  final List<String> labels;
  final String emptyLabel;
  final double fontScale;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppText(
              label,
              style: TextStyle(
                fontSize: 13 * fontScale,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 6),
            AppText(
              labels.isEmpty ? '없음' : '${labels.length}',
              style: TextStyle(
                fontSize: 13 * fontScale,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (labels.isEmpty)
          Container(
            width: double.infinity,
            height: 112,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: AppText(
              emptyLabel,
              style: TextStyle(
                fontSize: 13 * fontScale,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool single = labels.length == 1;
              final double tileWidth =
                  single
                      ? constraints.maxWidth
                      : (constraints.maxWidth - 8) / 2;
              return Wrap(
                spacing: 8,
                runSpacing: 12,
                children: [
                  for (final String itemLabel in labels)
                    SizedBox(
                      width: tileWidth,
                      child: _PhotoFrame(
                        label: itemLabel,
                        fontScale: fontScale,
                        icon: icon,
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _PhotoFrame extends StatelessWidget {
  const _PhotoFrame({
    required this.label,
    required this.fontScale,
    required this.icon,
  });

  final String label;
  final double fontScale;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppColors.imagePlaceholder,
            ),
            child: Icon(icon, color: AppColors.textSecondary),
          ),
        ),
        if (label.isNotEmpty) ...[
          const SizedBox(height: 6),
          AppText(
            label,
            style: TextStyle(
              fontSize: 13 * fontScale,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ],
    );
  }
}

class _AttachedPhotoBlock extends StatelessWidget {
  const _AttachedPhotoBlock({
    required this.label,
    required this.regions,
    required this.fontScale,
  });

  final String label;
  final List<ShowroomReferenceRegion> regions;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final double pad = ResponsiveSize.subGap(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              label,
              style: TextStyle(
                fontSize: 13 * fontScale,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: pad * 0.5),
            PrepPhotoStrip(regions: regions, fontScale: fontScale),
          ],
        ),
      ),
    );
  }
}

/// 조건에 올린 평면도나 스타일 사진. 화면 폭에 맞춰 한 줄에 보이는 장 수가 달라진다.
class PrepPhotoStrip extends StatelessWidget {
  const PrepPhotoStrip({
    super.key,
    required this.regions,
    required this.fontScale,
    this.onTap,
    this.onDelete,
  });

  final List<ShowroomReferenceRegion> regions;
  final double fontScale;
  final ValueChanged<ShowroomReferenceRegion>? onTap;
  final ValueChanged<ShowroomReferenceRegion>? onDelete;

  @override
  Widget build(BuildContext context) {
    final bool caption = regions.any(
      (ShowroomReferenceRegion region) => region.note.trim().isNotEmpty,
    );
    final AppWindow window = AppWindow.of(context);
    final int visible =
        window.isExpanded
            ? 6
            : window.isMedium
            ? 5
            : 4;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double gap = 8;
        final double tile =
            (constraints.maxWidth - gap * (visible - 1)) / visible;
        final double captionHeight = _ReferenceImageTile.captionHeight(
          context,
          fontScale,
        );
        final double height = tile + (caption ? captionHeight : 0);
        return SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics:
                regions.length > visible
                    ? const BouncingScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
            itemCount: regions.length,
            separatorBuilder:
                (BuildContext context, int index) => const SizedBox(width: gap),
            itemBuilder: (BuildContext context, int index) {
              final ShowroomReferenceRegion region = regions[index];
              return _ReferenceImageTile(
                region: region,
                width: tile,
                fontScale: fontScale,
                showCaption: caption,
                onTap: onTap == null ? null : () => onTap!(region),
                onDelete: onDelete == null ? null : () => onDelete!(region),
              );
            },
          ),
        );
      },
    );
  }
}

/// 쇼룸에서 넘어온 참고 사례. 상담준비 작성과 저장 내역에서 같이 쓴다.
class ShowroomStyleReferenceTile extends StatelessWidget {
  const ShowroomStyleReferenceTile({
    super.key,
    required this.reference,
    required this.fontScale,
    this.onRegionTap,
    this.onRegionDelete,
    this.inset = false,
  });

  final ShowroomStyleRef reference;
  final double fontScale;
  final ValueChanged<ShowroomReferenceRegion>? onRegionTap;
  final ValueChanged<ShowroomReferenceRegion>? onRegionDelete;
  final bool inset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          '참고한 쇼룸',
          style: TextStyle(
            fontSize: 16 * fontScale,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: inset ? AppColors.background : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 2,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(url: reference.imageUrl),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Color(0x000B1F38),
                            Color(0x660B1F38),
                            Color(0xE60B1F38),
                          ],
                          stops: <double>[0.35, 0.62, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 12,
                      child: AppText(
                        reference.title,
                        maxLines: AppTextFit.nameLines(context),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 22 * fontScale,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          letterSpacing: -0.3,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (reference.regions.isNotEmpty ||
                  reference.aspects.isNotEmpty ||
                  reference.note.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (reference.regions.isNotEmpty) ...[
                        _ReferenceImageStrip(
                          regions: reference.regions,
                          fontScale: fontScale,
                          onTap: onRegionTap,
                          onDelete: onRegionDelete,
                        ),
                      ],
                      if (reference.aspects.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final String aspect in reference.aspects)
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.08,
                                  ),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  child: AppText(
                                    aspect,
                                    style: TextStyle(
                                      fontSize: 12 * fontScale,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      if (reference.note.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        AppText(
                          reference.note.trim(),
                          style: TextStyle(
                            fontSize: 13 * fontScale,
                            height: 1.45,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReferenceImageStrip extends StatelessWidget {
  const _ReferenceImageStrip({
    required this.regions,
    required this.fontScale,
    this.onTap,
    this.onDelete,
  });

  final List<ShowroomReferenceRegion> regions;
  final double fontScale;
  final ValueChanged<ShowroomReferenceRegion>? onTap;
  final ValueChanged<ShowroomReferenceRegion>? onDelete;

  @override
  Widget build(BuildContext context) {
    final bool caption = regions.any(
      (ShowroomReferenceRegion region) => region.note.trim().isNotEmpty,
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double gap = 8;
        final double tile = (constraints.maxWidth - gap * 3) / 4;
        final double height =
            tile +
            (caption
                ? _ReferenceImageTile.captionHeight(context, fontScale)
                : 0);
        return SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics:
                regions.length > 4
                    ? const BouncingScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
            itemCount: regions.length,
            separatorBuilder:
                (BuildContext context, int index) => const SizedBox(width: gap),
            itemBuilder: (BuildContext context, int index) {
              final ShowroomReferenceRegion region = regions[index];
              return _ReferenceImageTile(
                region: region,
                width: tile,
                fontScale: fontScale,
                showCaption: caption,
                onTap: onTap == null ? null : () => onTap!(region),
                onDelete: onDelete == null ? null : () => onDelete!(region),
              );
            },
          ),
        );
      },
    );
  }
}

class _ReferenceImageTile extends StatelessWidget {
  const _ReferenceImageTile({
    required this.region,
    required this.width,
    required this.fontScale,
    required this.showCaption,
    this.onTap,
    this.onDelete,
  });

  final ShowroomReferenceRegion region;
  final double width;
  final double fontScale;
  final bool showCaption;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  /// 사진 아래 설명 칸 높이. 글자 크기와 줄 수에 따라 늘어난다.
  static double captionHeight(BuildContext context, double fontScale) {
    final double line = MediaQuery.textScalerOf(context).scale(11 * fontScale);
    return 4 + line * 1.3 * AppTextFit.previewLines(context, 2) + 2;
  }

  @override
  Widget build(BuildContext context) {
    final String detail = region.note.trim();
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: width,
            height: width,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: ShowroomReferenceMarkView(
                          imageUrl: region.imageUrl,
                          crop: region.crop,
                          marks: region.marks,
                        ),
                      ),
                    ),
                  ),
                ),
                if (onDelete != null)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: onDelete,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: Icon(
                            Icons.close,
                            size: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (showCaption) ...[
            const SizedBox(height: 4),
            AppText(
              detail,
              maxLines: AppTextFit.previewLines(context, 2),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11 * fontScale,
                height: 1.3,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DateTestButton extends StatelessWidget {
  const _DateTestButton({
    required this.label,
    required this.fontScale,
    required this.onTap,
  });

  final String label;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: BorderSide(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
      ),
      child: AppText(
        label,
        style: TextStyle(fontSize: 13 * fontScale, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// 숫자만 적힌 평수에 단위를 붙인다. 비어 있으면 빈 값.
String _areaValue(String area) {
  final String value = area.trim();
  if (value.isEmpty || value == PrepLabels.areaUnknown) return value;
  if (value.endsWith('평') || value.endsWith('㎡')) return value;
  return '$value평';
}

/// 요약 카드에 들어가는 한 칸. 비어 있으면 카드가 숨기고 아래에 이름만 모은다.
mixin _SummaryItem on Widget {
  /// 비어 있는 항목 이름. 모두 채워졌으면 빈 목록.
  List<String> get missing;

  /// 통째로 비어 있어 그리지 않아도 되는지.
  bool get blank;
}

/// 작성 폼의 단계와 같은 번호와 이름으로 묶는다.
/// 빈 항목은 줄마다 "아직 없어요"를 늘어놓지 않고 맨 아래 한 줄로 모은다.
class _SummarySection extends StatelessWidget {
  const _SummarySection({
    required this.step,
    required this.title,
    required this.children,
    this.onEdit,
    this.lead,
    this.emptyText,
  });

  final int step;
  final String title;
  final List<Widget> children;
  final VoidCallback? onEdit;

  /// 카드 맨 위에 크게 두는 값. 예산처럼 먼저 읽혀야 하는 것.
  final Widget? lead;

  /// 있으면 빈 항목 이름을 나열하지 않고, 다 비었을 때 이 문구만 둔다.
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final List<Widget> all = [if (lead case final Widget top) top, ...children];
    final List<Widget> shown = [
      for (final Widget child in all)
        if (child is! _SummaryItem || !child.blank) child,
    ];
    final List<String> missing = [
      for (final Widget child in all)
        if (child is _SummaryItem) ...child.missing,
    ];
    final String? quiet =
        shown.isEmpty ? (emptyText ?? '아직 적은 내용이 없어요. 상담에서 함께 정해요.') : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 36,
          child: Row(
            children: [
              const SizedBox(width: 2),
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: AppText(
                  '$step',
                  style: TextStyle(
                    fontSize: 12 * fontScale,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  title,
                  style: TextStyle(
                    fontSize: 18 * fontScale,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (onEdit != null)
                TextButton(
                  onPressed: onEdit,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 36),
                    textStyle: TextStyle(
                      fontSize: 14 * fontScale,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const AppText('수정'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // 맨 아래 회색 안내 줄이 둥근 모서리 밖으로 나가지 않게 자른다.
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: appCardDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < shown.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 0.7,
                    indent: 16,
                    endIndent: 16,
                    color: AppColors.border,
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: shown[i],
                ),
              ],
              if (quiet != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  child: AppText(
                    quiet,
                    style: TextStyle(
                      fontSize: 14 * fontScale,
                      height: 1.45,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else if (emptyText == null && missing.isNotEmpty)
                _MissingNote(names: missing),
            ],
          ),
        ),
      ],
    );
  }
}

/// 비워 둔 항목 이름을 한 줄로 모은다.
class _MissingNote extends StatelessWidget {
  const _MissingNote({required this.names});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    return ColoredBox(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 15 * fontScale,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppText.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: '상담에서 정해요 · '),
                    TextSpan(
                      text: names.join(', '),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: 13 * fontScale,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 이름 아래에 값을 둔다. 값이 길어도 자르지 않고 줄을 바꾼다.
class _SummaryField extends StatelessWidget with _SummaryItem {
  const _SummaryField({
    required this.label,
    required this.value,
    this.sub = '',
    this.child,
  });

  final String label;
  final String value;

  /// 값 아래 작은 보조 설명. 구간, 상세주소 같은 것.
  final String sub;
  final Widget? child;

  @override
  bool get blank => value.trim().isEmpty && child == null;

  @override
  List<String> get missing => value.trim().isEmpty ? [label] : const [];

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final Widget? extra = child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SummaryLabel(label),
        const SizedBox(height: 4),
        AppText(
          value.trim().isEmpty ? '-' : value.trim(),
          style: TextStyle(
            fontSize: 16 * fontScale,
            height: 1.4,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: AppColors.textPrimary,
          ),
        ),
        if (sub.trim().isNotEmpty) ...[
          const SizedBox(height: 2),
          AppText(
            sub.trim(),
            style: TextStyle(
              fontSize: 14 * fontScale,
              height: 1.4,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        if (extra != null) ...[const SizedBox(height: 12), extra],
      ],
    );
  }
}

class _SummaryLabel extends StatelessWidget {
  const _SummaryLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppText(
      text,
      style: TextStyle(
        fontSize: 13 * ResponsiveSize.fontScale(context),
        height: 1.3,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
    );
  }
}

/// 짧은 값 두 개를 나란히. 한쪽이 비면 남은 쪽만 둔다.
class _SummaryPair extends StatelessWidget with _SummaryItem {
  const _SummaryPair({required this.left, required this.right});

  final _SummaryField left;
  final _SummaryField right;

  @override
  bool get blank => left.blank && right.blank;

  @override
  List<String> get missing => [...left.missing, ...right.missing];

  @override
  Widget build(BuildContext context) {
    if (left.blank) return right;
    if (right.blank) return left;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 16),
        Expanded(child: right),
      ],
    );
  }
}

/// 여러 개 고른 값. 작은 이름 아래 칩으로 늘어놓는다.
class _SummaryChips extends StatelessWidget {
  const _SummaryChips({required this.items, this.label = ''});

  final String label;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          _SummaryLabel(label),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final String item in items)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: AppText(
                    item,
                    style: TextStyle(
                      fontSize: 14 * fontScale,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// 예산은 크게. 금액과 구간을 한 줄에 붙이지 않고 나눠 적는다.
class _SummaryBudget extends StatelessWidget with _SummaryItem {
  const _SummaryBudget({required this.record});

  final PrepRecord record;

  String get _amount => record.budget.trim();
  String get _range => record.budgetRange.trim();

  @override
  bool get blank => _amount.isEmpty && _range.isEmpty;

  @override
  List<String> get missing => blank ? const ['예산'] : const [];

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final bool undecided = _amount == PrepLabels.budgetUndecided;
    final String main = _amount.isEmpty ? _range : _amount;
    final bool showRange = !undecided && _range.isNotEmpty && _range != main;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SummaryLabel('예산'),
        const SizedBox(height: 6),
        AppText(
          main,
          style: TextStyle(
            fontSize: (undecided ? 17 : 24) * fontScale,
            height: 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: undecided ? AppColors.textPrimary : AppColors.primary,
          ),
        ),
        if (showRange) ...[
          const SizedBox(height: 6),
          AppText(
            '$_range 구간',
            style: TextStyle(
              fontSize: 14 * fontScale,
              height: 1.4,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// 사용자가 직접 쓴 긴 글.
class _SummaryNote extends StatelessWidget with _SummaryItem {
  const _SummaryNote({required this.label, required this.body});

  final String label;
  final String body;

  @override
  bool get blank => body.trim().isEmpty;

  @override
  List<String> get missing => blank ? [label] : const [];

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryLabel(label),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: AppText(
              body.trim(),
              style: TextStyle(
                fontSize: 15 * fontScale,
                height: 1.55,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 마감 한 문항. 고른 것은 칩으로, 직접 적은 글은 그 아래에 둔다.
class _SummaryFinish extends StatelessWidget with _SummaryItem {
  const _SummaryFinish({required this.label, required this.answer});

  final String label;
  final PrepFinishAnswer? answer;

  @override
  bool get blank => answer?.isEmpty ?? true;

  @override
  List<String> get missing => blank ? [label] : const [];

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final PrepFinishAnswer value = answer ?? const PrepFinishAnswer();
    final String note = value.note.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          style: TextStyle(
            fontSize: 15 * fontScale,
            height: 1.35,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        if (value.choices.isNotEmpty) ...[
          const SizedBox(height: 8),
          _SummaryChips(items: value.choices),
        ],
        if (note.isNotEmpty) ...[
          const SizedBox(height: 8),
          AppText(
            note,
            style: TextStyle(
              fontSize: 14 * fontScale,
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _ConsultGap {
  const _ConsultGap({
    required this.title,
    required this.body,
    required this.step,
  });

  final String title;
  final String body;
  final int step;
}

_ConsultGap? _consultGap(PrepRecord record) {
  if (record.address.trim().isEmpty) {
    return const _ConsultGap(
      title: '현장주소가 필요해요',
      body: '정식 상담은 공사할 현장의 주소가 정해진 뒤에 시작해요.',
      step: 0,
    );
  }
  if (!record.industryReady) {
    return const _ConsultGap(
      title: '업종을 정해 주세요',
      body: '업종이 아직이면 상담으로 넘기지 않아요. 업종을 고른 뒤에 신청해 주세요.',
      step: 0,
    );
  }
  if (!record.contactReady) {
    return const _ConsultGap(
      title: '연락처가 필요해요',
      body: '담당자가 전화로 상담하려면 연락처가 필요해요.',
      step: 0,
    );
  }
  if (record.workScope.trim().isEmpty) {
    return const _ConsultGap(
      title: '공사 형태를 골라 주세요',
      body: '전체 공사인지 부분 공사인지 골라 주세요.',
      step: 1,
    );
  }
  if (record.workScope == PrepLabels.partialWork &&
      record.workPlace.trim().isEmpty) {
    return const _ConsultGap(
      title: '공사할 곳을 적어 주세요',
      body: '부분 공사라면 어디를 손볼지 적어 주세요.',
      step: 1,
    );
  }
  return null;
}

enum _PrepDateCheck { ok, past, soon }

_PrepDateCheck _checkPrepDate(DateTime? start) {
  if (start == null) return _PrepDateCheck.ok;
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime day = DateTime(start.year, start.month, start.day);
  if (day.isBefore(today)) return _PrepDateCheck.past;
  if (day.difference(today).inDays <= 7) return _PrepDateCheck.soon;
  return _PrepDateCheck.ok;
}

Future<bool?> _showDateNotice(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String? cancelLabel,
}) async {
  final bool? proceed = await showAppDialog<bool>(
    context: context,
    title: title,
    message: body,
    actions: (BuildContext dialogContext) {
      return [
        AppButton(
          label: confirmLabel,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
        if (cancelLabel != null)
          AppButton(
            label: cancelLabel,
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
      ];
    },
  );
  return proceed;
}
