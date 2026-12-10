import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/space_confirm_provider.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/process_schedule.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/original_file_sheet.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/slide_to_confirm.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_button.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text_fit.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 진행 중인 공간에서 바로 묻는 상담 창.
///
/// 고객의 문의와 담당자의 확인 요청이 한 대화에 쌓인다. 나중에 문제가 생겼을 때
/// 근거가 되도록 보낸 말과 동의한 시각은 지우지 않고 대화에 남긴다.
class ConsultChatPanel extends StatefulWidget {
  const ConsultChatPanel({super.key, required this.placeName});

  final String placeName;

  @override
  State<ConsultChatPanel> createState() => _ConsultChatPanelState();
}

class _ConsultChatPanelState extends State<ConsultChatPanel> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_ChatMessage> _messages = <_ChatMessage>[];
  final List<String> _pendingImages = <String>[];

  @override
  void initState() {
    super.initState();
    _input.addListener(() => setState(() {}));
    final DateTime now = DateTime.now();
    final DateTime yesterday = DateTime(now.year, now.month, now.day - 1);
    _messages.addAll(<_ChatMessage>[
      _ChatMessage(
        text: '창가 쪽 객석이 저녁에는 어두울 것 같아요. 조명을 창 쪽으로 옮길 수 있을까요?',
        mine: true,
        sentAt: yesterday.add(const Duration(hours: 18, minutes: 42)),
        read: true,
      ),
      _ChatMessage(
        text: '현장에서 배선을 확인하고 수정안을 정리해서 보내드릴게요.',
        mine: false,
        sentAt: yesterday.add(const Duration(hours: 19, minutes: 5)),
        read: true,
      ),
      _ChatMessage(
        text: '',
        mine: false,
        sentAt: now.subtract(const Duration(hours: 2)),
        read: true,
        kind: _ChatKind.confirm,
        confirmId: 'confirm-seongsu-light',
        title: '조명 위치 수정',
        summary: '홀 조명을 창가 쪽으로 옮겨요.',
        body: '창에 가깝게 조명을 옮겨, 낮의 창빛과 저녁 객석이 같이 보이게 해요.',
        changes: const <_ConfirmChange>[
          _ConfirmChange(label: '기존', value: '카운터 위 중앙, 기구 6개'),
          _ConfirmChange(label: '변경', value: '창가 40cm, 기구 8개'),
        ],
        prices: const <_ConfirmPrice>[
          _ConfirmPrice(name: '기구 2개 추가', amount: '86만원'),
          _ConfirmPrice(name: '배선 이설', amount: '24만원'),
          _ConfirmPrice(name: '기존 타공 마감', amount: '12만원'),
        ],
        priceTotal: '122만원',
        schedule: const <_ConfirmWhen>[
          _ConfirmWhen(
            kind: _ScheduleChangeKind.delay,
            title: '설치',
            before: '11.13',
            after: '11.14',
          ),
          _ConfirmWhen(
            kind: _ScheduleChangeKind.hold,
            title: '준공',
            before: '11.27',
          ),
        ],
        board: const <_ConfirmSpan>[
          _ConfirmSpan(title: '목공', start: '11.8', end: '11.12'),
          _ConfirmSpan(title: '전기', start: '11.10', end: '11.13'),
          _ConfirmSpan(title: '설치', start: '11.13', end: '11.15'),
          _ConfirmSpan(title: '타공', start: '11.17', end: '11.17', added: true),
          _ConfirmSpan(title: '도장', start: '11.16', end: '11.20'),
        ],
        files: const <_ConfirmFile>[
          _ConfirmFile(
            kind: _ConfirmFileKind.image,
            name: '창가 조명 위치',
            url: 'assets/images/showroom/01.jpg',
          ),
          _ConfirmFile(
            kind: _ConfirmFileKind.image,
            name: '기존 천장 조명',
            url: 'assets/images/showroom/06.jpg',
          ),
          _ConfirmFile(kind: _ConfirmFileKind.excel, name: '조명 변경 금액.xlsx'),
          _ConfirmFile(kind: _ConfirmFileKind.pdf, name: '조명 위치 수정안.pdf'),
        ],
      ),
    ]);
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final List<XFile> files;
    try {
      files = await ImagePicker().pickMultiImage(imageQuality: 85);
    } catch (_) {
      return;
    }
    if (!mounted || files.isEmpty) return;
    setState(() {
      _pendingImages.addAll(<String>[
        for (final XFile file in files) file.path,
      ]);
    });
  }

  void _send() {
    final String text = _input.text.trim();
    if (text.isEmpty && _pendingImages.isEmpty) return;
    setState(() {
      _messages.add(
        _ChatMessage(
          text: text,
          mine: true,
          sentAt: DateTime.now(),
          read: false,
          images: List<String>.from(_pendingImages),
        ),
      );
      _input.clear();
      _pendingImages.clear();
    });
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  /// 동의는 카드 상태만 바꾸지 않고, 누가 언제 동의했는지 대화에 한 줄로 남긴다.
  void _confirm(int index, DateTime at) {
    final _ChatMessage message = _messages[index];
    if (message.confirmed) return;
    setState(() {
      _messages[index] = message.copyWith(confirmed: true, confirmedAt: at);
      _messages.add(
        _ChatMessage(
          text: '',
          mine: true,
          sentAt: at,
          read: true,
          kind: _ChatKind.record,
          confirmId: message.confirmId,
          title: message.title,
        ),
      );
    });
    _scrollToEnd();
    final String confirmId = message.confirmId;
    if (confirmId.isEmpty) return;
    ProviderScope.containerOf(
      context,
    ).read(spaceConfirmProvider.notifier).confirm(confirmId);
  }

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final bool canSend =
        _input.text.trim().isNotEmpty || _pendingImages.isNotEmpty;
    final int waiting =
        _messages
            .where(
              (_ChatMessage message) =>
                  message.kind == _ChatKind.confirm && !message.confirmed,
            )
            .length;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0B1F38),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        '문의',
                        style: TextStyle(
                          fontSize: 18 * fontScale,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        '${widget.placeName} · 담당자가 이어서 답해요',
                        style: TextStyle(
                          fontSize: 13 * fontScale,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (waiting > 0) ...[
                  const SizedBox(width: 8),
                  _Tag(
                    text: '확인 대기 $waiting',
                    color: AppColors.primary,
                    fontScale: fontScale,
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.border),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
              children: _thread(fontScale),
            ),
          ),
          Divider(height: 1, color: AppColors.border),
          if (_pendingImages.isNotEmpty)
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                itemCount: _pendingImages.length,
                separatorBuilder:
                    (BuildContext context, int index) =>
                        const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) {
                  return _PendingImage(
                    path: _pendingImages[index],
                    onRemove: () {
                      setState(() => _pendingImages.removeAt(index));
                    },
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 8, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: _pickImages,
                  icon: Icon(
                    Icons.image_outlined,
                    color: AppColors.primary,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: TextStyle(
                      fontSize: 15 * fontScale,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: '궁금한 점을 적어 주세요',
                      hintStyle: TextStyle(
                        fontSize: 15 * fontScale,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: canSend ? _send : null,
                  icon: Icon(
                    Icons.send,
                    color: canSend ? AppColors.primary : AppColors.border,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _thread(double fontScale) {
    final DateTime now = DateTime.now();
    final List<Widget> children = <Widget>[_RecordNotice(fontScale: fontScale)];
    DateTime? lastDay;
    _ChatMessage? previous;
    for (var i = 0; i < _messages.length; i++) {
      final _ChatMessage message = _messages[i];
      final DateTime day = DateTime(
        message.sentAt.year,
        message.sentAt.month,
        message.sentAt.day,
      );
      final bool newDay = lastDay != day;
      if (newDay) {
        children.add(const SizedBox(height: 18));
        children.add(
          _DayDivider(label: _dayLabel(day, now), fontScale: fontScale),
        );
        children.add(const SizedBox(height: 14));
        lastDay = day;
      } else {
        final bool sameSide =
            previous != null &&
            previous.mine == message.mine &&
            previous.kind == _ChatKind.text &&
            message.kind == _ChatKind.text;
        children.add(SizedBox(height: sameSide ? 4 : 14));
      }
      final bool showSender =
          !message.mine &&
          message.kind != _ChatKind.record &&
          (newDay ||
              previous == null ||
              previous.mine ||
              previous.kind != _ChatKind.text);
      switch (message.kind) {
        case _ChatKind.confirm:
          children.add(
            _ConfirmCard(
              message: message,
              fontScale: fontScale,
              onConfirm: (DateTime at) => _confirm(i, at),
            ),
          );
        case _ChatKind.record:
          children.add(_RecordLine(message: message, fontScale: fontScale));
        case _ChatKind.text:
          children.add(
            _Bubble(
              text: message.text,
              images: message.images,
              mine: message.mine,
              sentAt: message.sentAt,
              read: message.read,
              showSender: showSender,
              fontScale: fontScale,
            ),
          );
      }
      previous = message;
    }
    return children;
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.mine,
    required this.sentAt,
    required this.read,
    this.kind = _ChatKind.text,
    this.confirmId = '',
    this.confirmed = false,
    this.confirmedAt,
    this.title = '',
    this.summary = '',
    this.body = '',
    this.changes = const <_ConfirmChange>[],
    this.prices = const <_ConfirmPrice>[],
    this.priceTotal = '',
    this.schedule = const <_ConfirmWhen>[],
    this.board = const <_ConfirmSpan>[],
    this.files = const <_ConfirmFile>[],
    this.images = const <String>[],
  });

  final String text;
  final bool mine;
  final DateTime sentAt;
  final bool read;
  final _ChatKind kind;
  final String confirmId;
  final bool confirmed;

  /// 고객이 밀어서 동의한 시각. 분쟁 때 근거가 되므로 함께 남긴다.
  final DateTime? confirmedAt;
  final String title;
  final String summary;
  final String body;
  final List<_ConfirmChange> changes;
  final List<_ConfirmPrice> prices;
  final String priceTotal;
  final List<_ConfirmWhen> schedule;
  final List<_ConfirmSpan> board;
  final List<_ConfirmFile> files;
  final List<String> images;

  _ChatMessage copyWith({bool? confirmed, DateTime? confirmedAt}) {
    return _ChatMessage(
      text: text,
      mine: mine,
      sentAt: sentAt,
      read: read,
      kind: kind,
      confirmId: confirmId,
      confirmed: confirmed ?? this.confirmed,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      title: title,
      summary: summary,
      body: body,
      changes: changes,
      prices: prices,
      priceTotal: priceTotal,
      schedule: schedule,
      board: board,
      files: files,
      images: images,
    );
  }
}

class _ConfirmChange {
  const _ConfirmChange({required this.label, required this.value});

  final String label;
  final String value;
}

class _ConfirmPrice {
  const _ConfirmPrice({required this.name, required this.amount});

  final String name;
  final String amount;
}

class _ConfirmSpan {
  const _ConfirmSpan({
    required this.title,
    required this.start,
    required this.end,
    this.added = false,
  });

  final String title;
  final String start;
  final String end;

  /// 공정표에 없던 일정. 칸마다 추가로 표시한다.
  final bool added;
}

enum _ScheduleChangeKind { delay, move, replace, swap, hold }

class _ConfirmWhen {
  const _ConfirmWhen({
    required this.kind,
    required this.title,
    required this.before,
    this.after = '',
    // 작업 이름이 바뀌거나 두 일정이 맞바뀌는 확인에서 채운다.
    // ignore: unused_element_parameter
    this.afterTitle = '',
    // ignore: unused_element_parameter
    this.pairTitle = '',
    // ignore: unused_element_parameter
    this.pairBefore = '',
    // ignore: unused_element_parameter
    this.pairAfter = '',
  });

  final _ScheduleChangeKind kind;
  final String title;
  final String before;
  final String after;

  /// 작업 자체가 바뀔 때의 이후 이름.
  final String afterTitle;
  final String pairTitle;
  final String pairBefore;
  final String pairAfter;
}

enum _ConfirmFileKind { image, excel, pdf }

class _ConfirmFile {
  const _ConfirmFile({required this.kind, required this.name, this.url = ''});

  final _ConfirmFileKind kind;
  final String name;
  final String url;
}

enum _ChatKind {
  text,
  confirm,

  /// 확인 요청에 동의한 기록. 대화 안에 남아 언제 동의했는지 보여 준다.
  record,
}

String _dayLabel(DateTime day, DateTime now) {
  final DateTime today = DateTime(now.year, now.month, now.day);
  final int diff = today.difference(day).inDays;
  final String weekday = '월화수목금토일'[day.weekday - 1];
  if (diff == 0) return '오늘';
  if (diff == 1) return '어제 · ${day.month}월 ${day.day}일';
  return '${day.month}월 ${day.day}일 $weekday요일';
}

String _clockLabel(DateTime time) {
  final int hour = time.hour;
  final String period = hour < 12 ? '오전' : '오후';
  final int shown = hour % 12 == 0 ? 12 : hour % 12;
  final String minute = time.minute.toString().padLeft(2, '0');
  return '$period $shown:$minute';
}

/// 기록에 남기는 날짜와 시각. 연도가 다르면 연도까지 쓴다.
String _stampLabel(DateTime time) {
  final DateTime now = DateTime.now();
  final String year = time.year == now.year ? '' : '${time.year}년 ';
  return '$year${time.month}월 ${time.day}일 ${_clockLabel(time)}';
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.text,
    required this.color,
    required this.fontScale,
  });

  final String text;
  final Color color;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: AppText(
          text,
          maxLines: 1,
          style: TextStyle(
            fontSize: 12 * fontScale,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// 대화 맨 위. 이 창의 모든 말과 동의가 기록으로 남는다는 것을 먼저 알린다.
class _RecordNotice extends StatelessWidget {
  const _RecordNotice({required this.fontScale});

  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline,
                size: 14 * fontScale,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: AppText(
                  '대화와 동의 내역은 지워지지 않고 기록으로 남아요',
                  style: TextStyle(
                    fontSize: 12 * fontScale,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider({required this.label, required this.fontScale});

  final String label;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: AppText(
            label,
            style: TextStyle(
              fontSize: 12 * fontScale,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }
}

class _SenderLabel extends StatelessWidget {
  const _SenderLabel({required this.fontScale});

  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 6),
      child: AppText(
        '담당자',
        style: TextStyle(
          fontSize: 12 * fontScale,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.text,
    required this.images,
    required this.mine,
    required this.sentAt,
    required this.read,
    required this.showSender,
    required this.fontScale,
  });

  final String text;
  final List<String> images;
  final bool mine;
  final DateTime sentAt;
  final bool read;
  final bool showSender;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final bool hasText = text.trim().isNotEmpty;
    // 읽음 표시는 내가 보낸 말에만 의미가 있다.
    final Widget meta = Column(
      crossAxisAlignment:
          mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (mine)
          AppText(
            read ? '읽음' : '안읽음',
            style: TextStyle(
              fontSize: 11 * fontScale,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: read ? AppColors.textSecondary : AppColors.accent,
            ),
          ),
        AppText(
          _clockLabel(sentAt),
          style: TextStyle(
            fontSize: 11 * fontScale,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
    final Widget bubble = DecoratedBox(
      decoration: BoxDecoration(
        color: mine ? AppColors.primary : AppColors.background,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(mine ? 16 : 4),
          topRight: Radius.circular(mine ? 4 : 16),
          bottomLeft: const Radius.circular(16),
          bottomRight: const Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          images.isEmpty ? 14 : 6,
          images.isEmpty ? 10 : 6,
          images.isEmpty ? 14 : 6,
          hasText ? 10 : 6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (images.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  children: [
                    for (var i = 0; i < images.length; i++) ...[
                      if (i > 0) const SizedBox(height: 4),
                      AppNetworkImage(
                        url: images[i],
                        height: images.length == 1 ? 180 : 120,
                        width: double.infinity,
                      ),
                    ],
                  ],
                ),
              ),
            if (hasText) ...[
              if (images.isNotEmpty) const SizedBox(height: 8),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: images.isEmpty ? 0 : 8,
                ),
                child: AppText(
                  text,
                  style: TextStyle(
                    fontSize: 15 * fontScale,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                    color: mine ? AppColors.onPrimary : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment:
          mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (showSender) _SenderLabel(fontScale: fontScale),
        Row(
          mainAxisAlignment:
              mine ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (mine) ...[meta, const SizedBox(width: 6)],
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: images.isEmpty ? 260 : 220,
                ),
                child: bubble,
              ),
            ),
            if (!mine) ...[const SizedBox(width: 6), meta],
          ],
        ),
      ],
    );
  }
}

/// 동의한 순간을 대화 가운데에 남기는 한 줄.
class _RecordLine extends StatelessWidget {
  const _RecordLine({required this.message, required this.fontScale});

  final _ChatMessage message;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle,
                size: 16 * fontScale,
                color: AppColors.accent,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: AppText.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '\'${message.title}\'에 동의했어요',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                      TextSpan(
                        text: '  ${_clockLabel(message.sentAt)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(fontSize: 12 * fontScale, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 확인 요청을 한눈에 보는 요약. 카드와 시트 아래 동의 문구가 함께 쓴다.
class _ConfirmFact {
  const _ConfirmFact(this.label, this.value);

  final String label;
  final String value;
}

List<_ConfirmFact> _confirmFacts(_ChatMessage message) {
  final List<_ScheduleLine> lines = _scheduleLines(
    message.board,
    message.schedule,
  );
  final int photos =
      message.files
          .where((_ConfirmFile file) => file.kind == _ConfirmFileKind.image)
          .length;
  final int docs = message.files.length - photos;
  return <_ConfirmFact>[
    if (message.priceTotal.isNotEmpty)
      _ConfirmFact('추가 금액', message.priceTotal),
    if (lines.isNotEmpty)
      _ConfirmFact(
        '일정',
        lines.map((_ScheduleLine line) => line.short).join(' · '),
      ),
    if (message.files.isNotEmpty)
      _ConfirmFact(
        '첨부',
        <String>[
          if (photos > 0) '사진 $photos',
          if (docs > 0) '문서 $docs',
        ].join(' · '),
      ),
  ];
}

class _FactRows extends StatelessWidget {
  const _FactRows({required this.facts, required this.fontScale});

  final List<_ConfirmFact> facts;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < facts.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 62 * fontScale,
                  child: AppText(
                    facts[i].label,
                    style: TextStyle(
                      fontSize: 13 * fontScale,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: AppText(
                    facts[i].value,
                    style: TextStyle(
                      fontSize: 14 * fontScale,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ConfirmCard extends StatelessWidget {
  const _ConfirmCard({
    required this.message,
    required this.fontScale,
    required this.onConfirm,
  });

  final _ChatMessage message;
  final double fontScale;
  final ValueChanged<DateTime> onConfirm;

  Future<void> _open(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (BuildContext sheetContext) {
        return _ConfirmSheet(message: message, onConfirm: onConfirm);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool confirmed = message.confirmed;
    final Color tone = confirmed ? AppColors.accent : AppColors.primary;
    final DateTime? at = message.confirmedAt;
    final List<_ConfirmFact> facts = _confirmFacts(message);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SenderLabel(fontScale: fontScale),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Material(
                  color: AppColors.surface,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: confirmed ? AppColors.border : AppColors.primary,
                      width: confirmed ? 1 : 1.2,
                    ),
                  ),
                  child: InkWell(
                    onTap: () => _open(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ColoredBox(
                          color: tone.withValues(alpha: 0.08),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
                            child: Row(
                              children: [
                                Icon(
                                  confirmed
                                      ? Icons.check_circle
                                      : Icons.edit_note,
                                  size: 17 * fontScale,
                                  color: tone,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: AppText(
                                    confirmed
                                        ? at == null
                                            ? '동의 완료'
                                            : '동의 완료 · ${_stampLabel(at)}'
                                        : '확인 요청 · 동의가 필요해요',
                                    style: TextStyle(
                                      fontSize: 12 * fontScale,
                                      fontWeight: FontWeight.w700,
                                      color: tone,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                message.title,
                                style: TextStyle(
                                  fontSize: 18 * fontScale,
                                  height: 1.3,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              AppText(
                                message.summary,
                                maxLines: AppTextFit.previewLines(context, 2),
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14 * fontScale,
                                  height: 1.45,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (facts.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                _FactRows(facts: facts, fontScale: fontScale),
                              ],
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                          child: Divider(height: 1, color: AppColors.border),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 11, 10, 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: AppText(
                                  confirmed ? '동의한 내용 보기' : '내용 확인하고 동의하기',
                                  style: TextStyle(
                                    fontSize: 14 * fontScale,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: 20 * fontScale,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            AppText(
              _clockLabel(message.sentAt),
              style: TextStyle(
                fontSize: 11 * fontScale,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ConfirmSheet extends StatefulWidget {
  const _ConfirmSheet({required this.message, required this.onConfirm});

  final _ChatMessage message;
  final ValueChanged<DateTime> onConfirm;

  @override
  State<_ConfirmSheet> createState() => _ConfirmSheetState();
}

class _ConfirmSheetState extends State<_ConfirmSheet> {
  late bool _confirmed = widget.message.confirmed;
  late DateTime? _confirmedAt = widget.message.confirmedAt;

  Future<bool> _accept() async {
    final DateTime at = DateTime.now();
    widget.onConfirm(at);
    if (!mounted) return false;
    setState(() {
      _confirmed = true;
      _confirmedAt = at;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final double height = MediaQuery.sizeOf(context).height * 0.88;
    final _ChatMessage message = widget.message;
    final List<_ScheduleLine> lines = _scheduleLines(
      message.board,
      message.schedule,
    );
    final int moved =
        lines.where((_ScheduleLine line) => line.tone != _LineTone.kept).length;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: AppColors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: height.clamp(520, 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.handle,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    children: [
                      _SheetCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _Tag(
                                  text: _confirmed ? '동의 완료' : '확인 요청',
                                  color:
                                      _confirmed
                                          ? AppColors.accent
                                          : AppColors.primary,
                                  fontScale: fontScale,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: AppText(
                                    '담당자 · ${_stampLabel(message.sentAt)}',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 12 * fontScale,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            AppText(
                              message.title,
                              style: TextStyle(
                                fontSize: 22 * fontScale,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            AppText(
                              message.body,
                              style: TextStyle(
                                fontSize: 15 * fontScale,
                                height: 1.6,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (message.changes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _SheetSection(
                          title: '무엇이 바뀌나요',
                          fontScale: fontScale,
                          child: _ChangeCompare(
                            changes: message.changes,
                            fontScale: fontScale,
                          ),
                        ),
                      ],
                      if (message.prices.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _SheetSection(
                          title: '추가 금액',
                          trailing: message.priceTotal,
                          fontScale: fontScale,
                          child: _PriceList(
                            prices: message.prices,
                            total: message.priceTotal,
                            fontScale: fontScale,
                          ),
                        ),
                      ],
                      if (message.board.isNotEmpty ||
                          message.schedule.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _SheetSection(
                          title: '공정 일정',
                          trailing: moved == 0 ? '변동 없음' : '$moved건 변경',
                          fontScale: fontScale,
                          child: _ConfirmSchedule(
                            board: message.board,
                            events: message.schedule,
                            applied: _confirmed,
                            fontScale: fontScale,
                          ),
                        ),
                      ],
                      if (message.files.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _SheetSection(
                          title: '첨부',
                          trailing: '${message.files.length}개',
                          fontScale: fontScale,
                          child: _ConfirmAttachments(
                            files: message.files,
                            fontScale: fontScale,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      14,
                      20,
                      16 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child:
                        _confirmed
                            ? _ConfirmedFooter(
                              at: _confirmedAt,
                              fontScale: fontScale,
                            )
                            : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppText(
                                  '동의하면 이 내용이 기록으로 남고, 금액과 공정표에 반영돼요.',
                                  style: TextStyle(
                                    fontSize: 13 * fontScale,
                                    height: 1.45,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SlideToConfirm(
                                  label: '밀어서 동의하기',
                                  onCompleted: _accept,
                                ),
                              ],
                            ),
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

class _ConfirmedFooter extends StatelessWidget {
  const _ConfirmedFooter({required this.at, required this.fontScale});

  final DateTime? at;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final DateTime? time = at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.check_circle,
              size: 22 * fontScale,
              color: AppColors.accent,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    '이 수정에 동의했어요',
                    style: TextStyle(
                      fontSize: 15 * fontScale,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  AppText(
                    time == null
                        ? '동의 기록이 대화에 남아 있어요'
                        : '${_stampLabel(time)} · 동의 기록이 대화에 남아요',
                    style: TextStyle(
                      fontSize: 12 * fontScale,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppButton(label: '닫기', onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}

class _SheetCard extends StatelessWidget {
  const _SheetCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

/// 시트의 한 묶음. 제목 오른쪽에 그 묶음의 결론을 먼저 보여 준다.
class _SheetSection extends StatelessWidget {
  const _SheetSection({
    required this.title,
    required this.fontScale,
    required this.child,
    this.trailing = '',
  });

  final String title;
  final String trailing;
  final double fontScale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _SheetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  title,
                  style: TextStyle(
                    fontSize: 16 * fontScale,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (trailing.isNotEmpty)
                AppText(
                  trailing,
                  style: TextStyle(
                    fontSize: 14 * fontScale,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// 기존과 변경을 위아래 상자로 나란히 두어 무엇이 바뀌는지 바로 비교한다.
class _ChangeCompare extends StatelessWidget {
  const _ChangeCompare({required this.changes, required this.fontScale});

  final List<_ConfirmChange> changes;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final int last = changes.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < changes.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Icon(
                Icons.arrow_downward,
                size: 16 * fontScale,
                color: AppColors.textSecondary,
              ),
            ),
          _changeBox(changes[i], highlight: i == last && last > 0),
        ],
      ],
    );
  }

  Widget _changeBox(_ConfirmChange change, {required bool highlight}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highlight ? AppColors.primary.withValues(alpha: 0.06) : AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? AppColors.primary.withValues(alpha: 0.2) : Colors.transparent,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              change.label,
              style: TextStyle(
                fontSize: 12 * fontScale,
                fontWeight: FontWeight.w700,
                color: highlight ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 3),
            AppText(
              change.value,
              style: TextStyle(
                fontSize: 15 * fontScale,
                height: 1.4,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                color:
                    highlight ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceList extends StatelessWidget {
  const _PriceList({
    required this.prices,
    required this.total,
    required this.fontScale,
  });

  final List<_ConfirmPrice> prices;
  final String total;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final _ConfirmPrice price in prices)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    price.name,
                    style: TextStyle(
                      fontSize: 15 * fontScale,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                AppText(
                  price.amount,
                  style: TextStyle(
                    fontSize: 15 * fontScale,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AppText(
              '합계',
              style: TextStyle(
                fontSize: 15 * fontScale,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 6),
            AppText(
              '부가세 별도',
              style: TextStyle(
                fontSize: 12 * fontScale,
                height: 1.6,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            AppText(
              total,
              style: TextStyle(
                fontSize: 18 * fontScale,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 공정표 한 줄의 변경 전·후 날짜.
class _GridRow {
  _GridRow({required this.title});

  String title;
  Color color = const Color(0xFF9AA3AE);
  final List<DateTime> before = <DateTime>[];
  final List<DateTime> after = <DateTime>[];

  bool get changed {
    for (final DateTime day in <DateTime>[...before, ...after]) {
      if (_containsDay(before, day) != _containsDay(after, day)) return true;
    }
    return false;
  }
}

enum _LineTone { later, earlier, added, removed, resized, kept }

/// 바뀐 공정 한 건을 글로 읽는 형태.
class _ScheduleLine {
  const _ScheduleLine({
    required this.title,
    required this.color,
    required this.before,
    required this.after,
    required this.tag,
    required this.tone,
  });

  final String title;
  final Color color;
  final String before;
  final String after;
  final String tag;
  final _LineTone tone;

  /// 카드 요약에 쓰는 짧은 말. 예: 설치 +1일
  String get short => '$title $tag';
}

_ScheduleLine _lineFor(_GridRow row) {
  final List<DateTime> before = _sortedDays(row.before);
  final List<DateTime> after = _sortedDays(row.after);
  String tag = '그대로';
  _LineTone tone = _LineTone.kept;
  if (!row.changed) {
    // 변동 없음.
  } else if (before.isEmpty) {
    tag = '추가';
    tone = _LineTone.added;
  } else if (after.isEmpty) {
    tag = '빠짐';
    tone = _LineTone.removed;
  } else {
    final int delta = after.first.difference(before.first).inDays;
    if (delta > 0) {
      tag = '+$delta일';
      tone = _LineTone.later;
    } else if (delta < 0) {
      tag = '$delta일';
      tone = _LineTone.earlier;
    } else {
      tag = '기간 변경';
      tone = _LineTone.resized;
    }
  }
  return _ScheduleLine(
    title: row.title,
    color: row.color,
    before: _rangeLabel(before),
    after: _rangeLabel(after),
    tag: tag,
    tone: tone,
  );
}

List<_ScheduleLine> _scheduleLines(
  List<_ConfirmSpan> board,
  List<_ConfirmWhen> events,
) {
  final List<_ScheduleLine> lines = <_ScheduleLine>[
    for (final _GridRow row in _scheduleRows(board, events))
      if (row.changed) _lineFor(row),
  ];
  for (final _ConfirmWhen event in events) {
    if (event.kind != _ScheduleChangeKind.hold) continue;
    lines.add(
      _ScheduleLine(
        title: event.title,
        color: AppColors.textSecondary,
        before: event.before,
        after: '',
        tag: '그대로',
        tone: _LineTone.kept,
      ),
    );
  }
  return lines;
}

List<DateTime> _sortedDays(List<DateTime> days) {
  return List<DateTime>.of(days)
    ..sort((DateTime a, DateTime b) => a.compareTo(b));
}

String _rangeLabel(List<DateTime> days) {
  if (days.isEmpty) return '';
  final DateTime first = days.first;
  final DateTime last = days.last;
  final String start = '${first.month}.${first.day}';
  if (_sameDay(first, last)) return start;
  final String end =
      first.month == last.month ? '${last.day}' : '${last.month}.${last.day}';
  return '$start – $end';
}

/// 공정표에 보내 온 일정과 바뀌는 일을 겹쳐 줄마다 변경 전·후 날짜를 만든다.
List<_GridRow> _scheduleRows(
  List<_ConfirmSpan> board,
  List<_ConfirmWhen> events,
) {
  final List<_GridRow> rows = <_GridRow>[];
  for (final _ConfirmSpan span in board) {
    final DateTime? start = _tryDate(span.start);
    final DateTime? end = _tryDate(span.end);
    if (start == null || end == null) continue;
    final DateTime from = start.isAfter(end) ? end : start;
    final DateTime to = _later(from, start.isAfter(end) ? start : end);
    final _GridRow row = _GridRow(title: span.title);
    final List<DateTime> days = _dates(from, to);
    if (span.added) {
      row.after.addAll(days);
    } else {
      row.before.addAll(days);
      row.after.addAll(days);
    }
    rows.add(row);
  }
  for (final _ConfirmWhen event in events) {
    switch (event.kind) {
      case _ScheduleChangeKind.hold:
        break;
      case _ScheduleChangeKind.swap:
        _shift(rows, event.title, event.before, event.after);
        _shift(rows, event.pairTitle, event.pairBefore, event.pairAfter);
      case _ScheduleChangeKind.replace:
        _shift(
          rows,
          event.afterTitle.isEmpty ? event.title : event.afterTitle,
          event.before,
          event.after,
          renameFrom: event.title,
        );
      case _ScheduleChangeKind.delay:
      case _ScheduleChangeKind.move:
        _shift(rows, event.title, event.before, event.after);
    }
  }
  final List<Color> changedColors = <Color>[
    for (var i = 1; i < processSchedulePalette.length; i++)
      processSchedulePalette[i],
    processSchedulePalette.first,
  ];
  var index = 0;
  for (final _GridRow row in rows) {
    if (!row.changed) continue;
    row.color = changedColors[index % changedColors.length];
    index++;
  }
  return rows;
}

void _shift(
  List<_GridRow> rows,
  String title,
  String beforeRaw,
  String afterRaw, {
  String renameFrom = '',
}) {
  final DateTime? before = _tryDate(beforeRaw);
  final DateTime? rawAfter = _tryDate(afterRaw);
  if (title.isEmpty || before == null || rawAfter == null) return;
  final DateTime after = _align(before, rawAfter);
  if (_sameDay(before, after)) return;
  final int delta = after.difference(before).inDays;
  _GridRow? row =
      _findRow(rows, renameFrom.isEmpty ? title : renameFrom) ??
      _findRow(rows, title);
  if (row == null) {
    row = _GridRow(title: title);
    row.after.add(after);
    rows.add(row);
    return;
  }
  if (renameFrom.isNotEmpty) row.title = title;
  final List<DateTime> previous = List<DateTime>.of(row.before);
  final List<DateTime> next =
      previous.isEmpty
          ? <DateTime>[after]
          : <DateTime>[
            for (final DateTime day in previous)
              DateTime(day.year, day.month, day.day + delta),
          ];
  row.after
    ..clear()
    ..addAll(next);
}

_GridRow? _findRow(List<_GridRow> rows, String title) {
  if (title.isEmpty) return null;
  for (final _GridRow row in rows) {
    if (row.title == title) return row;
  }
  return null;
}

List<DateTime> _dates(DateTime start, DateTime end) {
  if (end.isBefore(start)) return const <DateTime>[];
  final List<DateTime> days = <DateTime>[];
  for (
    DateTime day = start;
    !day.isAfter(end);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    days.add(day);
  }
  return days;
}

DateTime _align(DateTime anchor, DateTime day) {
  if (day.isBefore(anchor) && anchor.difference(day).inDays > 180) {
    return DateTime(day.year + 1, day.month, day.day);
  }
  return day;
}

DateTime _later(DateTime anchor, DateTime day) {
  if (!day.isBefore(anchor)) return day;
  if (anchor.month >= 11 && day.month <= 2) {
    return DateTime(day.year + 1, day.month, day.day);
  }
  return day;
}

/// '11.13' 같은 날짜. 연도가 없으니 오늘에서 가까운 해로 본다.
/// 요일이 맞아야 해서 고정 연도를 쓰지 않는다.
DateTime? _tryDate(String raw) {
  final List<String> parts = raw.split('.');
  if (parts.length < 2) return null;
  final int? month = int.tryParse(parts[0].trim());
  final int? day = int.tryParse(parts[1].trim());
  if (month == null || day == null) return null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final DateTime now = DateTime.now();
  DateTime date = DateTime(now.year, month, day);
  if (date.month != month || date.day != day) return null;
  final int gap = date.difference(DateTime(now.year, now.month)).inDays;
  if (gap > 200) date = DateTime(now.year - 1, month, day);
  if (gap < -200) date = DateTime(now.year + 1, month, day);
  return date;
}

bool _sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

bool _containsDay(List<DateTime> days, DateTime day) {
  return days.any((DateTime item) => _sameDay(item, day));
}

/// 일정 변경. 결론(마감이 그대로인지)을 먼저 말하고, 바뀐 공정마다
/// 기존·변경 두 줄에 날짜가 적힌 칸을 같은 열로 맞춰 둔다.
/// 따로 날짜 머리줄을 보지 않아도 칸 안의 날짜만 읽으면 된다.
class _ConfirmSchedule extends StatefulWidget {
  const _ConfirmSchedule({
    required this.board,
    required this.events,
    required this.applied,
    required this.fontScale,
  });

  final List<_ConfirmSpan> board;
  final List<_ConfirmWhen> events;
  final bool applied;
  final double fontScale;

  @override
  State<_ConfirmSchedule> createState() => _ConfirmScheduleState();
}

class _ConfirmScheduleState extends State<_ConfirmSchedule> {
  bool _showQuiet = false;

  @override
  Widget build(BuildContext context) {
    final double fontScale = widget.fontScale;
    final List<_GridRow> rows = _scheduleRows(widget.board, widget.events);
    final List<_GridRow> changed =
        rows.where((_GridRow row) => row.changed).toList();
    final List<_GridRow> quiet =
        rows.where((_GridRow row) => !row.changed).toList();
    final List<_ConfirmWhen> holds =
        widget.events
            .where(
              (_ConfirmWhen event) => event.kind == _ScheduleChangeKind.hold,
            )
            .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ScheduleVerdict(
          rows: rows,
          holds: holds,
          changed: <_ScheduleLine>[
            for (final _GridRow row in changed) _lineFor(row),
          ],
          fontScale: fontScale,
        ),
        for (final _GridRow row in changed) ...[
          const SizedBox(height: 10),
          _ShiftCard(row: row, fontScale: fontScale),
        ],
        if (quiet.isNotEmpty) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _showQuiet = !_showQuiet),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: AppText(
                _showQuiet ? '변동 없는 공정 접기' : '변동 없는 공정 ${quiet.length}개 보기',
                style: TextStyle(
                  fontSize: 13 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          if (_showQuiet)
            for (final _GridRow row in quiet)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56 * fontScale,
                      child: AppText(
                        row.title,
                        style: TextStyle(
                          fontSize: 14 * fontScale,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: AppText(
                        _spanLabel(_sortedDays(row.after)),
                        style: TextStyle(
                          fontSize: 14 * fontScale,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    AppText(
                      '변동 없음',
                      style: TextStyle(
                        fontSize: 12 * fontScale,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
        ],
        const SizedBox(height: 6),
        AppText(
          widget.applied ? '공정표에 반영됐어요.' : '동의하면 공정표가 이렇게 바뀌어요.',
          style: TextStyle(
            fontSize: 12 * fontScale,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

const String _weekdayNames = '월화수목금토일';

/// '11.13(금) – 15(일)'
String _spanLabel(List<DateTime> days) {
  if (days.isEmpty) return '';
  String one(DateTime day, {bool withMonth = true}) {
    final String date = withMonth ? '${day.month}.${day.day}' : '${day.day}';
    return '$date(${_weekdayNames[day.weekday - 1]})';
  }

  final DateTime first = days.first;
  final DateTime last = days.last;
  if (_sameDay(first, last)) return one(first);
  return '${one(first)} – ${one(last, withMonth: first.month != last.month)}';
}

/// 고객이 가장 먼저 궁금한 것: 끝나는 날이 바뀌는가.
class _ScheduleVerdict extends StatelessWidget {
  const _ScheduleVerdict({
    required this.rows,
    required this.holds,
    required this.changed,
    required this.fontScale,
  });

  final List<_GridRow> rows;
  final List<_ConfirmWhen> holds;
  final List<_ScheduleLine> changed;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final String headline;
    bool late = false;
    if (holds.isNotEmpty) {
      headline = holds
          .map((_ConfirmWhen hold) => '${hold.title} ${hold.before} 그대로')
          .join(' · ');
    } else {
      final List<DateTime> before = _sortedDays(<DateTime>[
        for (final _GridRow row in rows) ...row.before,
      ]);
      final List<DateTime> after = _sortedDays(<DateTime>[
        for (final _GridRow row in rows) ...row.after,
      ]);
      final int delta =
          before.isEmpty || after.isEmpty
              ? 0
              : after.last.difference(before.last).inDays;
      late = delta > 0;
      headline =
          delta == 0
              ? '공사 마감일은 그대로예요'
              : delta > 0
              ? '공사 마감이 $delta일 늦어져요'
              : '공사 마감이 ${-delta}일 당겨져요';
    }
    final Color tone = late ? AppColors.error : AppColors.accent;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                late ? Icons.error_outline : Icons.flag_outlined,
                size: 20 * fontScale,
                color: tone,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    headline,
                    style: TextStyle(
                      fontSize: 16 * fontScale,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (changed.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    AppText(
                      changed
                          .map((_ScheduleLine line) => line.short)
                          .join(' · '),
                      style: TextStyle(
                        fontSize: 14 * fontScale,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 바뀐 공정 하나. 제목 줄에 바뀐 내용을 말로, 아래 두 줄에 기존·변경 날짜를 둔다.
class _ShiftCard extends StatelessWidget {
  const _ShiftCard({required this.row, required this.fontScale});

  final _GridRow row;
  final double fontScale;

  /// 이보다 길면 칸 대신 기간 글로 보여 준다.
  static const int _maxColumns = 8;
  static const double _labelWidth = 34;
  static const double _gap = 4;

  String get _sentence {
    final _ScheduleLine line = _lineFor(row);
    final List<DateTime> before = _sortedDays(row.before);
    final List<DateTime> after = _sortedDays(row.after);
    switch (line.tone) {
      case _LineTone.later:
        final int d = after.first.difference(before.first).inDays;
        return d == 1 ? '하루 뒤로 밀려요' : '$d일 뒤로 밀려요';
      case _LineTone.earlier:
        final int d = before.first.difference(after.first).inDays;
        return d == 1 ? '하루 앞당겨져요' : '$d일 앞당겨져요';
      case _LineTone.added:
        return '새로 생겨요';
      case _LineTone.removed:
        return '일정에서 빠져요';
      case _LineTone.resized:
        return '기간이 ${before.length}일 → ${after.length}일로 바뀌어요';
      case _LineTone.kept:
        return '변동 없음';
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<DateTime> before = _sortedDays(row.before);
    final List<DateTime> after = _sortedDays(row.after);
    final List<DateTime> all = _sortedDays(<DateTime>[...before, ...after]);
    final List<DateTime> columns =
        all.isEmpty ? const <DateTime>[] : _dates(all.first, all.last);
    final bool asChips = columns.isNotEmpty && columns.length <= _maxColumns;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppText.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: row.title,
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                  const TextSpan(text: '  '),
                  TextSpan(
                    text: _sentence,
                    style: TextStyle(
                      color:
                          _lineFor(row).tone == _LineTone.removed
                              ? AppColors.error
                              : AppColors.primary,
                    ),
                  ),
                ],
              ),
              style: TextStyle(
                fontSize: 15 * fontScale,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (asChips)
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double room =
                      constraints.maxWidth - _labelWidth * fontScale;
                  final double chip = ((room - _gap * (columns.length - 1)) /
                          columns.length)
                      .clamp(34.0, 52.0);
                  return Column(
                    children: [
                      _chipLine(
                        '기존',
                        before,
                        after,
                        columns,
                        chip,
                        later: false,
                      ),
                      const SizedBox(height: 6),
                      _chipLine(
                        '변경',
                        after,
                        before,
                        columns,
                        chip,
                        later: true,
                      ),
                    ],
                  );
                },
              )
            else ...[
              _textLine('기존', before, later: false),
              const SizedBox(height: 6),
              _textLine('변경', after, later: true),
            ],
          ],
        ),
      ),
    );
  }

  Widget _label(String text, {required bool later}) {
    return SizedBox(
      width: _labelWidth * fontScale,
      child: AppText(
        text,
        style: TextStyle(
          fontSize: 12 * fontScale,
          fontWeight: FontWeight.w700,
          color: later ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
    );
  }

  /// 같은 날은 같은 열에 놓여 위아래로 비교된다.
  Widget _chipLine(
    String label,
    List<DateTime> mine,
    List<DateTime> other,
    List<DateTime> columns,
    double chip, {
    required bool later,
  }) {
    return Row(
      children: [
        _label(label, later: later),
        if (mine.isEmpty)
          AppText(
            '없음',
            style: TextStyle(
              fontSize: 13 * fontScale,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        for (var i = 0; i < columns.length && mine.isNotEmpty; i++) ...[
          if (i > 0) const SizedBox(width: _gap),
          _containsDay(mine, columns[i])
              ? _DateChip(
                day: columns[i],
                size: chip,
                later: later,
                // 한쪽에만 있는 날이 바뀐 날이다.
                moved: !_containsDay(other, columns[i]),
                fontScale: fontScale,
              )
              : SizedBox(width: chip),
        ],
      ],
    );
  }

  Widget _textLine(String label, List<DateTime> days, {required bool later}) {
    return Row(
      children: [
        _label(label, later: later),
        Expanded(
          child: AppText(
            days.isEmpty ? '없음' : '${_spanLabel(days)} · ${days.length}일',
            style: TextStyle(
              fontSize: 14 * fontScale,
              fontWeight: later ? FontWeight.w700 : FontWeight.w500,
              color: later ? AppColors.textPrimary : AppColors.textSecondary,
              decoration: later ? null : TextDecoration.lineThrough,
            ),
          ),
        ),
      ],
    );
  }
}

/// 날짜와 요일이 함께 적힌 칸.
/// 기존 줄: 회색, 빠지는 날은 줄을 긋는다. 변경 줄: 남색, 새로 잡힌 날은 꽉 채운다.
class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.day,
    required this.size,
    required this.later,
    required this.moved,
    required this.fontScale,
  });

  final DateTime day;
  final double size;
  final bool later;
  final bool moved;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final Color fill;
    final Color border;
    final Color ink;
    if (later) {
      fill = moved ? AppColors.primary : AppColors.surface;
      border = AppColors.primary;
      ink = moved ? AppColors.onPrimary : AppColors.primary;
    } else {
      fill = AppColors.surface;
      border = moved ? AppColors.textSecondary : AppColors.border;
      ink = AppColors.textSecondary;
    }
    final TextDecoration? strike =
        !later && moved ? TextDecoration.lineThrough : null;
    return Container(
      width: size,
      height: 46 * fontScale,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: later ? 1.4 : 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppText(
            day.day == 1 ? '${day.month}/1' : '${day.day}',
            style: TextStyle(
              fontSize: 15 * fontScale,
              height: 1.1,
              fontWeight: FontWeight.w700,
              color: ink,
              decoration: strike,
              decorationColor: ink,
              decorationThickness: 2,
            ),
          ),
          const SizedBox(height: 2),
          AppText(
            _weekdayNames[day.weekday - 1],
            style: TextStyle(
              fontSize: 11 * fontScale,
              height: 1.1,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingImage extends StatelessWidget {
  const _PendingImage({required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: AppNetworkImage(url: path, width: 64, height: 64),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: SizedBox(
                width: 22,
                height: 22,
                child: Icon(Icons.close, size: 14, color: AppColors.onPrimary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfirmAttachments extends StatelessWidget {
  const _ConfirmAttachments({required this.files, required this.fontScale});

  final List<_ConfirmFile> files;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final List<_ConfirmFile> images =
        files
            .where((_ConfirmFile file) => file.kind == _ConfirmFileKind.image)
            .toList();
    final List<_ConfirmFile> docs =
        files
            .where((_ConfirmFile file) => file.kind != _ConfirmFileKind.image)
            .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (images.isNotEmpty)
          SizedBox(
            // 사진 112 + 간격 6 + 파일 이름 줄. 글자가 커지면 이름 칸만큼 늘린다.
            height: math.max(
              148,
              118 +
                  MediaQuery.textScalerOf(context).scale(12 * fontScale) *
                      1.4 *
                      AppTextFit.previewLines(context),
            ),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder:
                  (BuildContext context, int index) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                final _ConfirmFile file = images[index];
                return GestureDetector(
                  onTap: () => _openConfirmImage(context, file),
                  child: SizedBox(
                    width: 148,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AppNetworkImage(
                            url: file.url,
                            width: 148,
                            height: 112,
                          ),
                        ),
                        const SizedBox(height: 6),
                        AppText(
                          file.name,
                          maxLines: AppTextFit.previewLines(context),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12 * fontScale,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        if (docs.isNotEmpty) ...[
          if (images.isNotEmpty) const SizedBox(height: 8),
          for (var i = 0; i < docs.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _ConfirmDocTile(file: docs[i], fontScale: fontScale),
          ],
        ],
      ],
    );
  }
}

class _ConfirmDocTile extends StatelessWidget {
  const _ConfirmDocTile({required this.file, required this.fontScale});

  final _ConfirmFile file;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final bool excel = file.kind == _ConfirmFileKind.excel;
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: () => showOriginalFileSheet(context, fileName: file.name),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Icon(
                excel
                    ? Icons.table_chart_outlined
                    : Icons.picture_as_pdf_outlined,
                size: 20,
                color: AppColors.accent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppText(
                  file.name,
                  style: TextStyle(
                    fontSize: 15 * fontScale,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              AppText(
                excel ? '엑셀' : 'PDF',
                style: TextStyle(
                  fontSize: 12 * fontScale,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _openConfirmImage(BuildContext context, _ConfirmFile file) {
  showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: AppNetworkImage(
                url: file.url,
                height: 280,
                width: double.infinity,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: AppText(
                file.name,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
