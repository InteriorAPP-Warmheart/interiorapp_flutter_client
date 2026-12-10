import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SliverLayoutDimensions;
import 'package:interiorapp_flutter_client/core/widget/app_empty_state.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/construction_progress.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/site_photo_record.dart';
import 'package:interiorapp_flutter_client/build/ui/screen/site_photo_viewer_screen.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_bottom_sheet.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/core/widget/calendar/app_calendar.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

void openSitePhotoLibrary(BuildContext context, List<PublicSitePhoto> photos) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => SitePhotoLibraryScreen(photos: photos),
    ),
  );
}

void openSitePhotoDay(
  BuildContext context, {
  required String dayLabel,
  required List<SitePhotoRecord> records,
  List<SitePhotoRecord> timeline = const <SitePhotoRecord>[],
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder:
          (BuildContext context) => SitePhotoDayScreen(
            dayLabel: dayLabel,
            records: records,
            timeline: timeline,
          ),
    ),
  );
}

// ─── 배치 ──────────────────────────────────────────────────────────────────
//
// 한 달이면 수백 장이 쌓인다. 날짜 묶음의 높이를 미리 계산해 두면
// 목록은 보이는 날만 그리고, 날짜 이동은 계산한 위치로 바로 뛴다.

const double _gap = 4;

/// 날짜 카드 사이 간격. 날마다 영역이 갈리도록 넉넉히 둔다.
const double _dayGap = 16;
const double _cardPad = 14;
const double _dayHeaderHeight = 56;
const double _recordHeaderHeight = 40;
const double _recordBottom = 14;
const double _dayBottom = 2;

class _PhotoLayout {
  const _PhotoLayout({
    required this.columns,
    required this.tile,
    required this.width,
    required this.fontScale,
    required this.textScaler,
    required this.baseStyle,
  });

  factory _PhotoLayout.of(BuildContext context, double width) {
    final int columns = width >= 520 ? 4 : 3;
    final double tile = (width - _gap * (columns - 1)) / columns;
    return _PhotoLayout(
      columns: columns,
      tile: tile,
      width: width,
      fontScale: ResponsiveSize.fontScale(context),
      textScaler: MediaQuery.textScalerOf(context),
      baseStyle: DefaultTextStyle.of(context).style,
    );
  }

  final int columns;
  final double tile;
  final double width;
  final double fontScale;
  final TextScaler textScaler;
  final TextStyle baseStyle;

  /// 기록 머리 높이. 이름이 길거나 글자가 크면 줄이 늘어난 만큼 높인다.
  double headerHeight(_PhotoGroup group) {
    var room = width;
    final String? mark = _GroupBlock.underwayLabel(group);
    if (mark != null) {
      final TextPainter markPainter = TextPainter(
        text: TextSpan(
          text: mark,
          style: baseStyle.merge(_UnderwayMark.style(fontScale)),
        ),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      room -= markPainter.width + 16 + 2 + 8;
      markPainter.dispose();
    }
    final TextPainter painter = TextPainter(
      text: TextSpan(
        style: baseStyle.merge(_GroupBlock.headerStyle(fontScale)),
        children: <InlineSpan>[_GroupBlock.headerSpan(group, fontScale)],
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout(maxWidth: math.max(0, room));
    final double height = painter.height + 16;
    painter.dispose();
    return math.max(_recordHeaderHeight, height);
  }

  double gridHeight(int count) {
    final int rows = (count / columns).ceil();
    if (rows == 0) return 0;
    return rows * tile + (rows - 1) * _gap;
  }

  double groupHeight(_PhotoGroup group) {
    return headerHeight(group) + gridHeight(group.count) + _recordBottom;
  }

  double dayHeight(_PhotoDay day) {
    var height = _dayGap + _dayHeaderHeight + _dayBottom;
    for (final _PhotoGroup group in day.groups) {
      height += groupHeight(group);
    }
    return height;
  }
}

/// 사진 한 장과 그 장이 속한 기록. 뷰어를 그 장부터 열 때 쓴다.
class _PhotoRef {
  const _PhotoRef(this.record, this.index);

  final SitePhotoRecord record;
  final int index;

  PublicSitePhoto get photo => record.photos[index];
}

/// 같은 날 같은 구역·공정의 사진. 완료와 작업 중을 한 격자에 모은다.
class _PhotoGroup {
  const _PhotoGroup({required this.first, required this.photos});

  final SitePhotoRecord first;
  final List<_PhotoRef> photos;

  int get count => photos.length;

  int get underwayCount =>
      photos
          .where(
            (_PhotoRef ref) => ref.record.status == SitePhotoStatus.underway,
          )
          .length;
}

List<_PhotoGroup> _photoGroups(List<SitePhotoRecord> records) {
  final List<String> order = <String>[];
  final Map<String, List<SitePhotoRecord>> grouped =
      <String, List<SitePhotoRecord>>{};
  for (final SitePhotoRecord record in records) {
    final String key = '${record.area}\u0000${record.trade}';
    grouped
        .putIfAbsent(key, () {
          order.add(key);
          return <SitePhotoRecord>[];
        })
        .add(record);
  }
  return <_PhotoGroup>[
    for (final String key in order)
      _PhotoGroup(
        first: grouped[key]!.first,
        photos: <_PhotoRef>[
          // 완료를 앞에, 작업 중을 뒤에 둔다.
          for (final SitePhotoStatus status in SitePhotoStatus.values)
            for (final SitePhotoRecord record in grouped[key]!)
              if (record.status == status)
                for (int i = 0; i < record.count; i++) _PhotoRef(record, i),
        ],
      ),
  ];
}

/// 같은 날의 기록 묶음.
class _PhotoDay {
  _PhotoDay({required this.label, required this.records})
    : groups = _photoGroups(records);

  final String label;
  final List<SitePhotoRecord> records;
  final List<_PhotoGroup> groups;

  int get count =>
      records.fold<int>(0, (int sum, SitePhotoRecord r) => sum + r.count);
}

/// 최근 날이 앞에 온다. 같은 날 안에서는 올라온 순서를 지킨다.
List<_PhotoDay> _photoDays(List<SitePhotoRecord> records) {
  final List<String> order = <String>[];
  final Map<String, List<SitePhotoRecord>> grouped =
      <String, List<SitePhotoRecord>>{};
  for (final SitePhotoRecord record in records) {
    grouped
        .putIfAbsent(record.takenOn, () {
          order.add(record.takenOn);
          return <SitePhotoRecord>[];
        })
        .add(record);
  }
  order.sort(
    (String a, String b) =>
        sitePhotoDayOrder(b).compareTo(sitePhotoDayOrder(a)),
  );
  return <_PhotoDay>[
    for (final String label in order)
      _PhotoDay(label: label, records: grouped[label]!),
  ];
}

/// `10월 24일`에 해를 붙인다. 앞으로 한 달보다 먼 날이면 지난해로 본다.
DateTime? _dayDate(String label, DateTime now) {
  final RegExpMatch? match = RegExp(r'(\d+)\s*월\s*(\d+)\s*일').firstMatch(label);
  if (match == null) return null;
  final int month = int.parse(match.group(1)!);
  final int day = int.parse(match.group(2)!);
  final DateTime date = DateTime(now.year, month, day);
  if (date.isAfter(now.add(const Duration(days: 31)))) {
    return DateTime(now.year - 1, month, day);
  }
  return date;
}

/// 날짜 옆 작은 말. 오늘이면 '오늘', 아니면 요일.
String _daySub(String label) {
  final DateTime? date = _dayDate(label, DateTime.now());
  if (date == null) return '';
  if (appCalendarSameDay(date, DateTime.now())) return '오늘';
  return '${'월화수목금토일'[date.weekday - 1]}요일';
}

String _dayTitle(String label) {
  final DateTime? date = _dayDate(label, DateTime.now());
  if (date == null) return label;
  if (appCalendarSameDay(date, DateTime.now())) return '$label 오늘';
  return '$label ${'월화수목금토일'[date.weekday - 1]}요일';
}

// ─── 하루 ──────────────────────────────────────────────────────────────────

class SitePhotoDayScreen extends StatelessWidget {
  const SitePhotoDayScreen({
    super.key,
    required this.dayLabel,
    required this.records,
    this.timeline = const <SitePhotoRecord>[],
  });

  final String dayLabel;
  final List<SitePhotoRecord> records;
  final List<SitePhotoRecord> timeline;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final EdgeInsets inset = ResponsiveSize.textInset(context);
    final _PhotoDay day = _PhotoDay(label: dayLabel, records: records);
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context),
        backgroundColor: AppColors.surface,
        title: _TitleWithCount(
          title: _dayTitle(dayLabel),
          count: '${day.count}장',
          fontScale: fontScale,
        ),
      ),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final _PhotoLayout layout = _PhotoLayout.of(
            context,
            constraints.maxWidth - inset.left - inset.right,
          );
          return ListView(
            padding: EdgeInsets.fromLTRB(
              inset.left,
              4,
              inset.right,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              for (final _PhotoGroup group in day.groups)
                _GroupBlock(
                  group: group,
                  layout: layout,
                  fontScale: fontScale,
                  timeline: timeline.isEmpty ? records : timeline,
                ),
            ],
          );
        },
      ),
    );
  }
}

// ─── 전체 ──────────────────────────────────────────────────────────────────

class SitePhotoLibraryScreen extends StatefulWidget {
  const SitePhotoLibraryScreen({super.key, required this.photos});

  final List<PublicSitePhoto> photos;

  @override
  State<SitePhotoLibraryScreen> createState() => _SitePhotoLibraryScreenState();
}

class _SitePhotoLibraryScreenState extends State<SitePhotoLibraryScreen> {
  final ScrollController _scroll = ScrollController();
  String? _area;
  String? _trade;
  bool _doneOnly = false;

  /// 지금 화면 맨 위에 걸친 날. 날짜 이동 버튼에 보여 준다.
  int _topDay = 0;

  /// 맨 위 날의 제목이 화면 밖으로 나가 위에 날짜를 붙여 둘 때.
  bool _stuck = false;

  // 마지막으로 그린 배치. 스크롤 위치에서 날을 찾을 때 쓴다.
  List<double> _starts = const <double>[];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_trackTopDay);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _trackTopDay() {
    if (_starts.isEmpty) return;
    final double offset = _scroll.offset + 1;
    var index = 0;
    for (int i = 0; i < _starts.length; i++) {
      if (_starts[i] <= offset) index = i;
    }
    final bool stuck =
        _scroll.offset > _starts[index] + _dayGap + _dayHeaderHeight - 8;
    if (index != _topDay || stuck != _stuck) {
      setState(() {
        _topDay = index;
        _stuck = stuck;
      });
    }
  }

  List<SitePhotoRecord> _filtered(List<SitePhotoRecord> records) {
    return <SitePhotoRecord>[
      for (final SitePhotoRecord record in records)
        if ((_area == null || record.area == _area) &&
            (_trade == null || record.trade == _trade) &&
            (!_doneOnly || record.status == SitePhotoStatus.done))
          record,
    ];
  }

  void _resetFilters() {
    setState(() {
      _area = null;
      _trade = null;
      _doneOnly = false;
    });
    _jumpTo(0);
  }

  void _jumpTo(int dayIndex) {
    if (!_scroll.hasClients) return;
    final double target = dayIndex < _starts.length ? _starts[dayIndex] : 0;
    _scroll.jumpTo(math.min(target, _scroll.position.maxScrollExtent));
    setState(() {
      _topDay = dayIndex;
      _stuck = false;
    });
  }

  Future<void> _pickOption({
    required String title,
    required List<String> options,
    required String? current,
    required ValueChanged<String?> onPicked,
  }) async {
    final String? picked = await showAppBottomSheet<String>(
      context: context,
      title: title,
      size: AppBottomSheetSize.compact,
      child: _OptionList(options: options, current: current),
    );
    if (picked == null || !mounted) return;
    onPicked(picked.isEmpty ? null : picked);
    _jumpTo(0);
  }

  Future<void> _pickDay(List<_PhotoDay> days) async {
    final DateTime now = DateTime.now();
    final Map<DateTime, int> indexOf = <DateTime, int>{};
    for (int i = 0; i < days.length; i++) {
      final DateTime? date = _dayDate(days[i].label, now);
      if (date != null) indexOf[appCalendarDate(date)] = i;
    }
    if (indexOf.isEmpty) return;
    final DateTime? current =
        _topDay < days.length ? _dayDate(days[_topDay].label, now) : null;
    final int? picked = await showAppBottomSheet<int>(
      context: context,
      title: '날짜로 이동',
      size: AppBottomSheetSize.expanded,
      child: _DayPicker(
        photoDays: indexOf,
        initial: current ?? indexOf.keys.first,
      ),
    );
    if (picked == null || !mounted) return;
    _jumpTo(picked);
  }

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final EdgeInsets inset = ResponsiveSize.textInset(context);
    final List<SitePhotoRecord> all = sitePhotoRecords(widget.photos);
    final List<String> areas =
        <String>{
          for (final SitePhotoRecord record in all)
            if (record.area.isNotEmpty) record.area,
        }.toList();
    final List<String> trades = sitePhotoTrades(all);
    final List<SitePhotoRecord> records = _filtered(all);
    final List<_PhotoDay> days = _photoDays(records);
    final int photoCount = days.fold<int>(
      0,
      (int sum, _PhotoDay day) => sum + day.count,
    );
    final bool filtered = _area != null || _trade != null || _doneOnly;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context),
        backgroundColor: AppColors.surface,
        title: _TitleWithCount(
          title: '현장 사진',
          count: '$photoCount장 · ${days.length}일',
          fontScale: fontScale,
        ),
        actions: [
          if (days.length > 1)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () => _pickDay(days),
                icon: const Icon(Icons.calendar_month_outlined, size: 18),
                label: AppText(_topDay < days.length ? days[_topDay].label : '날짜'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  textStyle: TextStyle(
                    fontSize: 14 * fontScale,
                    fontWeight: FontWeight.w700,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: SizedBox(
              height: 52,
              child: Row(
                children: [
                  Expanded(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.fromLTRB(
                        inset.left,
                        8,
                        inset.right,
                        8,
                      ),
                      children: [
                        if (areas.length > 1) ...[
                          _FilterChip(
                            label: _area ?? '구역 전체',
                            active: _area != null,
                            dropdown: true,
                            fontScale: fontScale,
                            onTap:
                                () => _pickOption(
                                  title: '구역',
                                  options: areas,
                                  current: _area,
                                  onPicked:
                                      (String? value) =>
                                          setState(() => _area = value),
                                ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        if (trades.length > 1) ...[
                          _FilterChip(
                            label: _trade ?? '공정 전체',
                            active: _trade != null,
                            dropdown: true,
                            fontScale: fontScale,
                            onTap:
                                () => _pickOption(
                                  title: '공정',
                                  options: trades,
                                  current: _trade,
                                  onPicked:
                                      (String? value) =>
                                          setState(() => _trade = value),
                                ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        _FilterChip(
                          label: '완료만',
                          active: _doneOnly,
                          fontScale: fontScale,
                          onTap: () {
                            setState(() => _doneOnly = !_doneOnly);
                            _jumpTo(0);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child:
                days.isEmpty
                    ? AppEmptyState(
                      icon: Icons.photo_library_outlined,
                      title:
                          filtered ? '조건에 맞는 사진이 없어요' : '아직 올라온 현장 사진이 없어요',
                      message:
                          filtered
                              ? '필터를 지우면 전체 사진을 볼 수 있어요.'
                              : '현장에서 사진을 올리면 여기에 모여요.',
                      actionLabel: filtered ? '필터 지우기' : null,
                      onAction: filtered ? _resetFilters : null,
                    )
                    : LayoutBuilder(
                      builder: (
                        BuildContext context,
                        BoxConstraints constraints,
                      ) {
                        final _PhotoLayout layout = _PhotoLayout.of(
                          context,
                          constraints.maxWidth -
                              inset.left -
                              inset.right -
                              _cardPad * 2,
                        );
                        final List<double> heights = <double>[
                          for (final _PhotoDay day in days)
                            layout.dayHeight(day),
                        ];
                        final List<double> starts = <double>[];
                        var at = 0.0;
                        for (final double height in heights) {
                          starts.add(at);
                          at += height;
                        }
                        _starts = starts;
                        final _PhotoDay top =
                            days[math.min(_topDay, days.length - 1)];
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: Scrollbar(
                                controller: _scroll,
                                interactive: true,
                                thickness: 6,
                                radius: const Radius.circular(3),
                                child: ListView.builder(
                                  controller: _scroll,
                                  padding: EdgeInsets.fromLTRB(
                                    inset.left,
                                    0,
                                    inset.right,
                                    24 + MediaQuery.paddingOf(context).bottom,
                                  ),
                                  itemCount: days.length,
                                  itemExtentBuilder:
                                      (int index, SliverLayoutDimensions _) =>
                                          index < heights.length
                                              ? heights[index]
                                              : null,
                                  itemBuilder:
                                      (BuildContext context, int index) =>
                                          _DayBlock(
                                            day: days[index],
                                            layout: layout,
                                            timeline: records,
                                            fontScale: fontScale,
                                          ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              child: IgnorePointer(
                                ignoring: !_stuck,
                                child: AnimatedOpacity(
                                  opacity: _stuck ? 1 : 0,
                                  duration: const Duration(milliseconds: 150),
                                  child: _StickyDay(
                                    day: top,
                                    inset: inset,
                                    fontScale: fontScale,
                                    onTap: () => _pickDay(days),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}

// ─── 묶음 ──────────────────────────────────────────────────────────────────

/// 하루 한 장의 카드. 날짜 제목과 그 날 사진을 담고, 카드 사이를 띄운다.
class _DayBlock extends StatelessWidget {
  const _DayBlock({
    required this.day,
    required this.layout,
    required this.timeline,
    required this.fontScale,
  });

  final _PhotoDay day;
  final _PhotoLayout layout;
  final List<SitePhotoRecord> timeline;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: _dayGap),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: _dayHeaderHeight - 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _cardPad),
                child: _DayHeading(day: day, fontScale: fontScale),
              ),
            ),
            Divider(height: 1, thickness: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _cardPad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final _PhotoGroup group in day.groups)
                    _GroupBlock(
                      group: group,
                      layout: layout,
                      fontScale: fontScale,
                      timeline: timeline,
                    ),
                ],
              ),
            ),
            const SizedBox(height: _dayBottom),
          ],
        ),
      ),
    );
  }
}

/// 날짜, 요일(또는 오늘), 그 날 장수.
class _DayHeading extends StatelessWidget {
  const _DayHeading({
    required this.day,
    required this.fontScale,
    this.compact = false,
  });

  final _PhotoDay day;
  final double fontScale;

  /// 위에 붙는 작은 날짜 줄.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final String sub = _daySub(day.label);
    final bool today = sub == '오늘';
    return Row(
      children: [
        AppText(
          day.label,
          style: TextStyle(
            fontSize: (compact ? 15 : 18) * fontScale,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppColors.textPrimary,
          ),
        ),
        if (sub.isNotEmpty) ...[
          const SizedBox(width: 6),
          AppText(
            sub,
            style: TextStyle(
              fontSize: (compact ? 13 : 15) * fontScale,
              fontWeight: today ? FontWeight.w700 : FontWeight.w500,
              color: today ? AppColors.accent : AppColors.textSecondary,
            ),
          ),
        ],
        const Spacer(),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: AppText(
              '${day.count}장',
              style: TextStyle(
                fontSize: 13 * fontScale,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 스크롤해서 날짜 제목이 위로 사라지면, 지금 보고 있는 날을 위에 붙여 둔다.
class _StickyDay extends StatelessWidget {
  const _StickyDay({
    required this.day,
    required this.inset,
    required this.fontScale,
    required this.onTap,
  });

  final _PhotoDay day;
  final EdgeInsets inset;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 1,
      shadowColor: const Color(0x330B1F38),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            inset.left + _cardPad,
            10,
            inset.right + _cardPad,
            10,
          ),
          child: _DayHeading(day: day, fontScale: fontScale, compact: true),
        ),
      ),
    );
  }
}

/// 같은 날 같은 구역·공정의 사진. 한 줄 제목 아래 모든 장을 격자로 깐다.
class _GroupBlock extends StatelessWidget {
  const _GroupBlock({
    required this.group,
    required this.layout,
    required this.fontScale,
    required this.timeline,
  });

  final _PhotoGroup group;
  final _PhotoLayout layout;
  final double fontScale;
  final List<SitePhotoRecord> timeline;

  /// 머리 글. 높이를 미리 재는 [_PhotoLayout.headerHeight]와 같이 쓴다.
  static InlineSpan headerSpan(_PhotoGroup group, double fontScale) {
    final SitePhotoRecord first = group.first;
    return TextSpan(
      children: [
        TextSpan(text: first.placeLabel),
        if (first.detailLabel.isNotEmpty)
          TextSpan(
            text: ' · ${first.detailLabel}',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        TextSpan(
          text: '  ${group.count}장',
          style: TextStyle(
            fontSize: 13 * fontScale,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  static TextStyle headerStyle(double fontScale) => TextStyle(
    fontSize: 15 * fontScale,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static String? underwayLabel(_PhotoGroup group) {
    final int underway = group.underwayCount;
    if (underway <= 0) return null;
    return underway == group.count
        ? SitePhotoStatus.underway.label
        : '${SitePhotoStatus.underway.label} $underway';
  }

  @override
  Widget build(BuildContext context) {
    final String? underway = underwayLabel(group);
    return SizedBox(
      height: layout.groupHeight(group),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: layout.headerHeight(group),
            child: Row(
              children: [
                Flexible(
                  child: AppText.rich(
                    headerSpan(group, fontScale),
                    style: headerStyle(fontScale),
                  ),
                ),
                if (underway != null) ...[
                  const SizedBox(width: 8),
                  _UnderwayMark(label: underway, fontScale: fontScale),
                ],
              ],
            ),
          ),
          Wrap(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (final _PhotoRef ref in group.photos)
                SizedBox.square(
                  dimension: layout.tile,
                  child: _PhotoTile(
                    url: ref.photo.imageUrl,
                    underway: ref.record.status == SitePhotoStatus.underway,
                    fontScale: fontScale,
                    onTap:
                        () => openSitePhotoViewer(
                          context,
                          ref.record,
                          timeline: timeline,
                          initialIndex: ref.index,
                        ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UnderwayMark extends StatelessWidget {
  const _UnderwayMark({required this.label, required this.fontScale});

  final String label;
  final double fontScale;

  static TextStyle style(double fontScale) => TextStyle(
    fontSize: 12 * fontScale,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: AppText(label, style: style(fontScale)),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.url,
    required this.underway,
    required this.fontScale,
    required this.onTap,
  });

  final String url;
  final bool underway;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.imagePlaceholder,
      borderRadius: BorderRadius.circular(6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(url: url),
            if (underway)
              Positioned(
                left: 6,
                bottom: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xB3000000),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: AppText(
                      SitePhotoStatus.underway.label,
                      style: TextStyle(
                        fontSize: 11 * fontScale,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── 필터 ──────────────────────────────────────────────────────────────────

class _TitleWithCount extends StatelessWidget {
  const _TitleWithCount({
    required this.title,
    required this.count,
    required this.fontScale,
  });

  final String title;
  final String count;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return AppText.rich(
      TextSpan(
        children: [
          TextSpan(text: title),
          TextSpan(
            text: '  $count',
            style: TextStyle(
              fontSize: 14 * fontScale,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.fontScale,
    required this.onTap,
    this.dropdown = false,
  });

  final String label;
  final bool active;
  final bool dropdown;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: EdgeInsets.fromLTRB(12, 0, dropdown ? 6 : 12, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: active ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                label,
                style: TextStyle(
                  fontSize: 14 * fontScale,
                  fontWeight: FontWeight.w600,
                  color: active ? AppColors.onPrimary : AppColors.textPrimary,
                ),
              ),
              if (dropdown)
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                  color: active ? AppColors.onPrimary : AppColors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 고르면 그 값을, '전체'를 고르면 빈 글자를 돌려준다.
class _OptionList extends StatelessWidget {
  const _OptionList({required this.options, required this.current});

  final List<String> options;
  final String? current;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final List<String?> values = <String?>[null, ...options];
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        for (final String? value in values)
          InkWell(
            onTap: () => Navigator.of(context).pop(value ?? ''),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: AppText(
                      value ?? '전체',
                      style: TextStyle(
                        fontSize: 16 * fontScale,
                        fontWeight:
                            value == current
                                ? FontWeight.w700
                                : FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (value == current)
                    Icon(Icons.check, size: 20, color: AppColors.primary),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// 사진이 있는 날만 고를 수 있는 달력. 고른 날의 순서를 돌려준다.
class _DayPicker extends StatefulWidget {
  const _DayPicker({required this.photoDays, required this.initial});

  final Map<DateTime, int> photoDays;
  final DateTime initial;

  @override
  State<_DayPicker> createState() => _DayPickerState();
}

class _DayPickerState extends State<_DayPicker> {
  late DateTime _month = appCalendarMonth(widget.initial);

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final List<DateTime> days = widget.photoDays.keys.toList()..sort();
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AppText(
          '사진이 있는 날을 눌러 그 날로 이동해요.',
          style: TextStyle(
            fontSize: 14 * fontScale,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              onPressed:
                  days.isEmpty || !_month.isAfter(appCalendarMonth(days.first))
                      ? null
                      : () => setState(
                        () => _month = appCalendarAddMonths(_month, -1),
                      ),
              icon: const Icon(Icons.chevron_left),
              tooltip: '이전 달',
            ),
            Expanded(
              child: AppText(
                '${_month.year}년 ${_month.month}월',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            IconButton(
              onPressed:
                  days.isEmpty || !_month.isBefore(appCalendarMonth(days.last))
                      ? null
                      : () => setState(
                        () => _month = appCalendarAddMonths(_month, 1),
                      ),
              icon: const Icon(Icons.chevron_right),
              tooltip: '다음 달',
            ),
          ],
        ),
        AppMonthCalendar(
          month: _month,
          selectedDays: widget.photoDays.keys.toSet(),
          showAdjacentDays: false,
          firstDate: days.isEmpty ? null : days.first,
          lastDate: days.isEmpty ? null : days.last,
          onDayTap: (DateTime day) {
            final int? index = widget.photoDays[appCalendarDate(day)];
            if (index != null) Navigator.of(context).pop(index);
          },
        ),
      ],
    );
  }
}
