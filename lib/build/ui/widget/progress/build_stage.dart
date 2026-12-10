part of '../project_progress_view.dart';

/// 공사진행. 위에서부터 지금 상태 → 공정 달력 → 고른 날의 기록 순서로 읽는다.
/// 같은 내용은 한 곳에만 둔다.
class _BuildBody extends ConsumerStatefulWidget {
  const _BuildBody({
    required this.progress,
    required this.fontScale,
    this.payments = const <PaymentRound>[],
    this.payTotal,
  });

  final ConstructionProgress progress;

  /// 계약할 때 정한 결제 일정. 비어 있으면 결제 카드를 두지 않는다.
  final List<PaymentRound> payments;

  /// 계약서의 공사비.
  final int? payTotal;
  final double fontScale;

  @override
  ConsumerState<_BuildBody> createState() => _BuildBodyState();
}

class _BuildBodyState extends ConsumerState<_BuildBody> {
  late DateTime _selected;
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    _selected = appCalendarDate(DateTime.now());
    _month = appCalendarMonth(_selected);
  }

  void _select(DateTime day) {
    setState(() {
      _selected = appCalendarDate(day);
      _month = appCalendarMonth(_selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ConstructionProgress progress = widget.progress;
    final double fontScale = widget.fontScale;
    final List<ProcessScheduleTask> tasks = ref.watch(processScheduleProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BuildStatus(progress: progress, fontScale: fontScale),
        if (widget.payments.isNotEmpty) ...[
          const SizedBox(height: 12),
          _PaymentCard(
            rounds: widget.payments,
            total: widget.payTotal,
            fontScale: fontScale,
          ),
        ],
        const SizedBox(height: 28),
        _Section(
          title: '공정 일정',
          fontScale: fontScale,
          trailing: _TextLink(
            label: '공정표 크게 보기',
            fontScale: fontScale,
            onTap: () => context.push(SpaceRoutes.schedule),
          ),
          child: _ScheduleCard(
            tasks: tasks,
            month: _month,
            selected: _selected,
            fontScale: fontScale,
            onMonthChanged: (DateTime month) => setState(() => _month = month),
            onSelect: _select,
          ),
        ),
        const SizedBox(height: 28),
        _DayRecord(
          progress: progress,
          tasks: processTasksOn(tasks, _selected),
          day: _selected,
          fontScale: fontScale,
        ),
      ],
    );
  }
}

class _TextLink extends StatelessWidget {
  const _TextLink({
    required this.label,
    required this.fontScale,
    required this.onTap,
  });

  final String label;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AppText(
          label,
          style: TextStyle(
            fontSize: 14 * fontScale,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

/// 지금 상태 한 장. 지금 공정, 다음 공정, 맡은 감리.
/// 공정 일정은 자주 바뀌므로 날짜는 적지 않는다. 날짜는 아래 공정 달력에서 본다.
class _BuildStatus extends StatelessWidget {
  const _BuildStatus({required this.progress, required this.fontScale});

  final ConstructionProgress progress;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final SiteSupervisor? supervisor = progress.supervisor;
    return _Card(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _Pill(
                      text: progress.todayMark,
                      fontScale: fontScale,
                      color: _markColor(progress.today),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                AppText(
                  progress.currentLabel,
                  style: TextStyle(
                    fontSize: 22 * fontScale,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (progress.nextTrade.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  AppText.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${progress.nextLabel}  ',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                          ),
                        ),
                        TextSpan(text: progress.nextTitle),
                        if (progress.nextSummary.isNotEmpty)
                          TextSpan(text: ' · ${progress.nextSummary}'),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: 14 * fontScale,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (supervisor != null) ...[
            Divider(height: 1, thickness: 1, color: AppColors.border),
            InkWell(
              onTap: () => showSiteSupervisorDialog(context, supervisor),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Row(
                  children: [
                    SitePersonAvatar(
                      name: supervisor.name,
                      imageUrl: supervisor.imageUrl,
                      size: 40,
                      fontScale: fontScale,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: supervisor.name),
                                TextSpan(
                                  text: '  ${supervisor.role}',
                                  style: TextStyle(
                                    fontSize: 13 * fontScale,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: 15 * fontScale,
                              height: 1.35,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (supervisor.phone.isNotEmpty)
                            AppText(
                              supervisor.phone,
                              style: TextStyle(
                                fontSize: 13 * fontScale,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _TaskState { done, underway, upcoming }

_TaskState _taskState(ProcessScheduleTask task, DateTime today) {
  final int key = processDayKey(today);
  if (task.days.isEmpty) return _TaskState.upcoming;
  final int first = task.days.reduce((int a, int b) => a < b ? a : b);
  final int last = task.days.reduce((int a, int b) => a > b ? a : b);
  if (last < key) return _TaskState.done;
  if (first <= key) return _TaskState.underway;
  return _TaskState.upcoming;
}

String _taskStateLabel(_TaskState state) {
  switch (state) {
    case _TaskState.done:
      return '완료';
    case _TaskState.underway:
      return '진행중';
    case _TaskState.upcoming:
      return '예정';
  }
}

Color _taskStateColor(_TaskState state) {
  switch (state) {
    case _TaskState.done:
      return AppColors.textSecondary;
    case _TaskState.underway:
      return AppColors.accent;
    case _TaskState.upcoming:
      return AppColors.primary;
  }
}

/// `12.3 – 12.5 · 3일`
String _taskRange(ProcessScheduleTask task) {
  if (task.days.isEmpty) return '날짜 미정';
  final List<int> keys = task.days.toList()..sort();
  final DateTime first = processDayFromKey(keys.first);
  final DateTime last = processDayFromKey(keys.last);
  final String from = '${first.month}.${first.day}';
  final String to = '${last.month}.${last.day}';
  return keys.length == 1 ? '$from · 1일' : '$from – $to · ${keys.length}일';
}

/// 공정표와 같은 띠 달력. 날짜를 누르면 아래 기록이 그 날로 바뀐다.
class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.tasks,
    required this.month,
    required this.selected,
    required this.fontScale,
    required this.onMonthChanged,
    required this.onSelect,
  });

  final List<ProcessScheduleTask> tasks;
  final DateTime month;
  final DateTime selected;
  final double fontScale;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final DateTime today = appCalendarDate(DateTime.now());
    final List<ProcessScheduleTask> ordered = <ProcessScheduleTask>[
      for (final ProcessScheduleTask task in tasks)
        if (task.days.isNotEmpty) task,
    ]..sort(
      (ProcessScheduleTask a, ProcessScheduleTask b) => a.days
          .reduce((int x, int y) => x < y ? x : y)
          .compareTo(b.days.reduce((int x, int y) => x < y ? x : y)),
    );
    final bool thisMonth = appCalendarSameMonth(month, today);
    return _Card(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 8, 4),
            child: Row(
              children: [
                IconButton(
                  onPressed:
                      () => onMonthChanged(appCalendarAddMonths(month, -1)),
                  icon: const Icon(Icons.chevron_left),
                  color: AppColors.textPrimary,
                  visualDensity: VisualDensity.compact,
                  tooltip: '이전 달',
                ),
                AppText(
                  '${month.year}년 ${month.month}월',
                  style: TextStyle(
                    fontSize: 16 * fontScale,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed:
                      () => onMonthChanged(appCalendarAddMonths(month, 1)),
                  icon: const Icon(Icons.chevron_right),
                  color: AppColors.textPrimary,
                  visualDensity: VisualDensity.compact,
                  tooltip: '다음 달',
                ),
                const Spacer(),
                if (!thisMonth || !appCalendarSameDay(selected, today))
                  _TextLink(
                    label: '오늘',
                    fontScale: fontScale,
                    onTap: () => onSelect(today),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: AppMonthCalendar(
              month: month,
              selected: selected,
              spans: processTaskSpans(tasks),
              onDayTap: onSelect,
              onSpanTap: (AppCalendarSpan span) => onSelect(span.from),
              showAdjacentDays: false,
              maxSpanLanes: 2,
            ),
          ),
          if (ordered.isNotEmpty) ...[
            Divider(height: 1, thickness: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final ProcessScheduleTask task in ordered)
                    _TaskLine(
                      task: task,
                      state: _taskState(task, today),
                      fontScale: fontScale,
                      onTap: () {
                        final List<int> keys = task.days.toList()..sort();
                        onSelect(processDayFromKey(keys.first));
                      },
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

/// 공정 한 줄. 색, 이름, 기간, 상태.
class _TaskLine extends StatelessWidget {
  const _TaskLine({
    required this.task,
    required this.state,
    required this.fontScale,
    required this.onTap,
  });

  final ProcessScheduleTask task;
  final _TaskState state;
  final double fontScale;
  final VoidCallback onTap;

  /// 이 폭보다 좁으면 기간을 이름 아래 줄로 내린다. 한 줄에 두면 이름 자리가 없어진다.
  static const double _compactWidth = 340;

  @override
  Widget build(BuildContext context) {
    final bool done = state == _TaskState.done;
    final Text label = AppText(
      processTaskLabel(task),
      style: TextStyle(
        fontSize: 15 * fontScale,
        fontWeight:
            state == _TaskState.underway ? FontWeight.w700 : FontWeight.w600,
        color: done ? AppColors.textSecondary : AppColors.textPrimary,
      ),
    );
    final Text range = AppText(
      _taskRange(task),
      style: TextStyle(
        fontSize: 13 * fontScale,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            // 글자가 커지면 같은 폭에서도 이름 자리가 좁아지므로 기준 폭도 키운다.
            final bool compact =
                constraints.maxWidth <
                MediaQuery.textScalerOf(context).scale(_compactWidth);
            return Row(
              children: [
                Container(
                  width: 4,
                  height: compact ? 36 : 18,
                  decoration: BoxDecoration(
                    color:
                        done
                    ? AppColors.tone(task.color).withValues(alpha: 0.35)
                    : AppColors.tone(task.color),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child:
                      compact
                          ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [label, const SizedBox(height: 2), range],
                          )
                          : label,
                ),
                if (!compact) range,
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: 60 * fontScale),
                  child: Align(
                    alignment: Alignment.centerRight,
                    widthFactor: 1,
                    child: _Pill(
                      text: _taskStateLabel(state),
                      fontScale: fontScale,
                      color: _taskStateColor(state),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 고른 날의 기록. 그 날 공정과 설명, 인력, 사진을 한 묶음으로 둔다.
class _DayRecord extends StatelessWidget {
  const _DayRecord({
    required this.progress,
    required this.tasks,
    required this.day,
    required this.fontScale,
  });

  final ConstructionProgress progress;
  final List<ProcessScheduleTask> tasks;
  final DateTime day;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final DateTime today = appCalendarDate(DateTime.now());
    final bool isToday = appCalendarSameDay(day, today);
    final bool future = day.isAfter(today);
    final List<SitePhotoRecord> timeline = sitePhotoRecords(
      progress.recentPhotos,
    );
    final String dayLabel = sitePhotoDayLabel(day);
    final List<SitePhotoRecord> records = <SitePhotoRecord>[
      for (final SitePhotoRecord record in timeline)
        if (record.takenOn == dayLabel) record,
    ];
    final int dayPhotoCount = records.fold<int>(
      0,
      (int sum, SitePhotoRecord record) => sum + record.count,
    );
    final List<SitePhotoRecord> shown =
        records.length <= _dayPhotoPreview
            ? records
            : records.sublist(0, _dayPhotoPreview);
    final List<SiteWorker> crew =
        isToday ? progress.crew : const <SiteWorker>[];
    final String note = isToday ? progress.todayNote : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 글자를 크게 하면 날짜와 '오늘' 표시가 한 줄에 안 들어간다. 그때는 아래로 내린다.
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            AppText(
              '${day.month}월 ${day.day}일 ${_weekdayName(day)}',
              style: TextStyle(
                fontSize: 18 * fontScale,
                height: 1.3,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: AppColors.textPrimary,
              ),
            ),
            if (isToday)
              _Pill(text: '오늘', fontScale: fontScale, color: AppColors.primary),
          ],
        ),
        const SizedBox(height: 12),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DaySubtitle(text: '공정', fontScale: fontScale),
              const SizedBox(height: 10),
              if (tasks.isEmpty)
                AppText('이 날은 예정된 공정이 없어요', style: _recordEmpty(fontScale))
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final ProcessScheduleTask task in tasks)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.tone(task.color).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: AppColors.tone(task.color),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              AppText(
                                processTaskLabel(task),
                                style: TextStyle(
                                  fontSize: 14 * fontScale,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              if (note.isNotEmpty) ...[
                const SizedBox(height: 12),
                AppText(
                  note,
                  style: TextStyle(
                    fontSize: 15 * fontScale,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Divider(height: 1, thickness: 1, color: AppColors.border),
              const SizedBox(height: 16),
              _DaySubtitle(
                text: '현장 인력',
                count: crew.isEmpty ? '' : '${crew.length}명',
                fontScale: fontScale,
              ),
              const SizedBox(height: 4),
              if (crew.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: AppText(
                    future ? '투입 인력은 그 날 알려 드려요' : '이 날의 인력 기록이 없어요',
                    style: _recordEmpty(fontScale),
                  ),
                )
              else
                for (int i = 0; i < crew.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: _WorkerCard(worker: crew[i], fontScale: fontScale),
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _DaySubtitle(
                      text: '현장 사진',
                      count: dayPhotoCount == 0 ? '' : '$dayPhotoCount장',
                      fontScale: fontScale,
                    ),
                  ),
                  if (progress.recentPhotos.isNotEmpty)
                    _TextLink(
                      label: '전체 ${progress.recentPhotos.length}장',
                      fontScale: fontScale,
                      onTap:
                          () => openSitePhotoLibrary(
                            context,
                            progress.recentPhotos,
                          ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (records.isEmpty)
                AppText(
                  future ? '공사가 진행되면 사진이 올라와요' : '이 날 올라온 사진이 없어요',
                  style: _recordEmpty(fontScale),
                )
              else ...[
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: shown.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1,
                  ),
                  itemBuilder:
                      (BuildContext context, int index) => _DayPhotoTile(
                        record: shown[index],
                        fontScale: fontScale,
                        onTap:
                            () => openSitePhotoViewer(
                              context,
                              shown[index],
                              timeline: timeline,
                            ),
                      ),
                ),
                if (records.length > shown.length) ...[
                  const SizedBox(height: 12),
                  AppButton(
                    label: '이 날 사진 모두 보기',
                    variant: AppButtonVariant.secondary,
                    onPressed:
                        () => openSitePhotoDay(
                          context,
                          dayLabel: dayLabel,
                          records: records,
                          timeline: timeline,
                        ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DaySubtitle extends StatelessWidget {
  const _DaySubtitle({
    required this.text,
    required this.fontScale,
    this.count = '',
  });

  final String text;
  final String count;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return AppText.rich(
      TextSpan(
        children: [
          TextSpan(text: text),
          if (count.isNotEmpty)
            TextSpan(
              text: '  $count',
              style: TextStyle(color: AppColors.accent),
            ),
        ],
      ),
      style: TextStyle(
        fontSize: 15 * fontScale,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

/// 사진 묶음 한 칸. 대표 사진 위에 구역, 공정, 장수, 상태를 올린다.
class _DayPhotoTile extends StatelessWidget {
  const _DayPhotoTile({
    required this.record,
    required this.fontScale,
    required this.onTap,
  });

  final SitePhotoRecord record;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.imagePlaceholder,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(url: record.cover.imageUrl),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xA6000000)],
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: SitePhotoStatusLabel(
                status: record.status,
                fontScale: fontScale,
                onPhoto: true,
              ),
            ),
            if (record.count > 1)
              Positioned(
                top: 8,
                right: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0x99000000),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    child: AppText(
                      '${record.count}장',
                      style: TextStyle(
                        fontSize: 12 * fontScale,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    record.placeLabel,
                    maxLines: AppTextFit.nameLines(context),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15 * fontScale,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                  if (record.detailLabel.isNotEmpty)
                    AppText(
                      record.detailLabel,
                      maxLines: AppTextFit.nameLines(context),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13 * fontScale,
                        height: 1.3,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xD9FFFFFF),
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

const int _dayPhotoPreview = 4;

TextStyle _recordLabel(double fontScale) {
  return TextStyle(
    fontSize: 13 * fontScale,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
  );
}

TextStyle _recordEmpty(double fontScale) {
  return TextStyle(
    fontSize: 15 * fontScale,
    height: 1.4,
    color: AppColors.textSecondary,
  );
}

class _WorkerCard extends StatelessWidget {
  const _WorkerCard({
    required this.worker,
    required this.fontScale,
    this.showPhone = false,
  });

  final SiteWorker worker;
  final double fontScale;
  final bool showPhone;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showSiteWorkerDialog(context, worker, showPhone: showPhone),
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          SitePersonAvatar(
            name: worker.name,
            imageUrl: worker.imageUrl,
            size: 44,
            fontScale: fontScale,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (worker.role.isNotEmpty)
                  AppText(
                    worker.role,
                    style: TextStyle(
                      fontSize: 12 * fontScale,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                AppText(
                  worker.name,
                  style: TextStyle(
                    fontSize: 16 * fontScale,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (worker.work.isNotEmpty)
                  AppText(
                    worker.work,
                    style: TextStyle(
                      fontSize: 13 * fontScale,
                      height: 1.35,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (showPhone && worker.phone.isNotEmpty)
                  AppText(
                    worker.phone,
                    style: TextStyle(
                      fontSize: 14 * fontScale,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.chevron_right,
            size: 20,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

const ConstructionProgress _sampleBuild = ConstructionProgress(
  currentLabel: '목공 공사 진행중',
  today: TodayWorkState.underway,
  todayTrade: '목공 공사',
  todaySummary: '벽과 천장 틀을 맞추고 있어요',
  workers: '목수 2명',
  supervisor: SiteSupervisor(
    name: '오세진',
    duty: '현장 진행, 일정, 오늘 작업',
    organization: '바론 인테리어',
    bio: '현장 일정과 마감 품질을 함께 보고 있습니다',
    phone: '010-6201-8842',
    imageUrl:
        'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&crop=faces&w=800&h=1000&q=80',
  ),
  crew: <SiteWorker>[
    SiteWorker(
      name: '한도윤',
      role: '목수',
      work: '벽과 천장 틀',
      organization: '한결목공',
      career: '14년',
      bio: '평생 노가다로 밥벌어먹고 살아왔읍니다.',
      imageUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&crop=faces&w=800&h=1000&q=80',
    ),
    SiteWorker(
      name: '서민재',
      role: '목수',
      work: '문틀과 몰딩',
      organization: '한결목공',
      career: '9년',
      bio: '안녕하세요 평생을 일해온 목수의 자부심을 다마서 좋은 결과물로 보답해드리겠읍니다.',
      imageUrl:
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&crop=faces&w=800&h=1000&q=80',
    ),
  ],
  trades: ['철거', '설비·급배수', '목공', '전기', '도장', '마감'],
  tradeIndex: 2,
  nextWhen: '내일',
  nextTrade: '전기 공사',
  nextSummary: '조명과 콘센트 배선을 시작해요',
);

TextStyle _sectionTitle(double fontScale) {
  return TextStyle(
    fontSize: 16 * fontScale,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );
}

Color _markColor(TodayWorkState today) {
  switch (today) {
    case TodayWorkState.underway:
      return AppColors.accent;
    case TodayWorkState.checking:
    case TodayWorkState.idle:
      return AppColors.textSecondary;
    case TodayWorkState.closing:
      return AppColors.primary;
  }
}
