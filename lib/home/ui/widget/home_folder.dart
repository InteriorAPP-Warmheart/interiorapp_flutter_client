import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/build_provider.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_button.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:interiorapp_flutter_client/core/widget/calendar/app_calendar_date.dart';
import 'package:interiorapp_flutter_client/home/domain/home_agenda.dart';
import 'package:interiorapp_flutter_client/home/domain/home_todo.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_agenda_provider.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_task_check_provider.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_todo_provider.dart';
import 'package:interiorapp_flutter_client/home/ui/widget/home_todo_editor.dart';

// 내 공간 탭과 같은 카드 문법을 쓴다.
// 흰 바탕, 모서리 16, 0.7 테두리, 36 아이콘 칸, 14~15 굵은 제목과 12 보조 글.
const double _radius = 16;
const double _hairline = 0.7;
const double _gap = 8;
const double _cardHeight = 76;

/// 칸의 색. 공정은 현장(남색), 내 할 일은 고객 몫(세이지)으로 나눈다.
Color homeFolderInk(HomeCollectionKind kind) {
  return switch (kind) {
    HomeCollectionKind.trade => AppColors.primary,
    HomeCollectionKind.task => AppColors.accent,
  };
}

IconData homeFolderIcon(HomeCollectionKind kind) {
  return switch (kind) {
    HomeCollectionKind.trade => Icons.architecture_rounded,
    HomeCollectionKind.task => Icons.checklist_rounded,
  };
}

int _doneCount(HomeCollection collection, Set<String> checked) {
  if (collection.kind != HomeCollectionKind.task) return 0;
  return collection.pieces
      .where((HomePiece piece) => homeTaskDone(piece, checked))
      .length;
}

/// 묶음 아래 한 줄. 할 일은 남은 수, 공정은 첫 현장과 나머지 수.
String _summary(HomeCollection collection, int done) {
  if (collection.count == 0) {
    return collection.kind == HomeCollectionKind.task
        ? '눌러서 적어 두세요'
        : '이날은 비어 있어요';
  }
  if (collection.kind == HomeCollectionKind.task) {
    final int left = collection.count - done;
    return left == 0 ? '모두 마쳤어요' : '$left건 남음';
  }
  final String place = collection.pieces.first.placeName;
  final int rest = collection.count - 1;
  if (place.isEmpty) return rest > 0 ? '외 $rest건' : '현장 진행';
  return rest > 0 ? '$place 외 $rest건' : place;
}

BoxDecoration _cardLine({Color color = AppColors.surface}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(_radius),
    border: Border.all(color: AppColors.border, width: _hairline),
  );
}

/// 내 공간 탭의 `상담 전 준비` 줄과 같은 아이콘 칸.
class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, required this.ink, this.size = 36});

  final IconData icon;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, color: ink, size: size * 0.56),
      ),
    );
  }
}

// ───────────────────────────── 홈의 묶음 ─────────────────────────────

/// 홈에 놓인 묶음 한 칸. 그날의 건이 카드로 겹쳐 쌓여 있다.
///
/// 맨 앞 카드에 첫 건이 보이고, 아래로 비치는 카드 수가 남은 건을 말해 준다.
/// 누르면 [showHomeFolder]로 겹친 카드가 펼쳐진다.
class HomeFolderCard extends ConsumerWidget {
  const HomeFolderCard({
    super.key,
    required this.collection,
    required this.fontScale,
    required this.onTap,
  });

  final HomeCollection collection;
  final double fontScale;
  final VoidCallback onTap;

  /// 앞 카드 아래로 비치는 카드는 두 장까지.
  static const int maxBehind = 2;
  static const double peek = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool filled = collection.count > 0;
    // 내 할 일은 비어 있어도 열어서 새로 적을 수 있다.
    final bool active = filled || collection.kind == HomeCollectionKind.task;
    final Set<String> checked = ref.watch(homeTaskCheckProvider);
    final int done = _doneCount(collection, checked);
    final Color ink = homeFolderInk(collection.kind);
    final int behind = (collection.count - 1).clamp(0, maxBehind);
    // 할 일은 아직 남은 것을 앞에 보인다. 다 마쳤으면 첫 건을 보인다.
    final HomePiece? first =
        !filled
            ? null
            : collection.pieces.firstWhere(
              (HomePiece piece) => !homeTaskDone(piece, checked),
              orElse: () => collection.pieces.first,
            );
    final bool firstDone =
        first != null &&
        collection.kind == HomeCollectionKind.task &&
        homeTaskDone(first, checked);
    final double grow = fontScale.clamp(1.0, 1.3);
    final double front = 132 * grow;
    // 두 칸 높이가 같도록 뒤 카드 자리는 늘 잡아 둔다.
    final double height = front + peek * maxBehind;

    return Semantics(
      button: active,
      label: '${collection.label} ${collection.count}건',
      child: SizedBox(
        height: height,
        child: Stack(
          children: <Widget>[
            for (int k = behind; k >= 1; k--)
              Positioned(
                left: 10.0 * k,
                right: 10.0 * k,
                top: peek * k,
                height: front,
                child: DecoratedBox(
                  decoration: _cardLine(
                    color: Color.alphaBlend(
                      AppColors.background.withValues(alpha: 0.5 * k),
                      AppColors.surface,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: front,
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(_radius),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: active ? onTap : null,
                  child: Ink(
                    decoration: _cardLine(),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            _IconTile(
                              icon: homeFolderIcon(collection.kind),
                              ink: ink,
                              size: 32,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                collection.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13 * fontScale,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '${collection.count}',
                              style: TextStyle(
                                fontSize: 20 * fontScale,
                                height: 1.0,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                                color: filled ? ink : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          first?.title ??
                              (collection.kind == HomeCollectionKind.task
                                  ? '할 일 없음'
                                  : '일정 없음'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15 * fontScale,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            decoration:
                                firstDone ? TextDecoration.lineThrough : null,
                            decorationColor: AppColors.textSecondary,
                            color:
                                first == null || firstDone
                                    ? AppColors.textSecondary
                                    : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                _summary(collection, done),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12 * fontScale,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            if (active)
                              const Icon(
                                Icons.chevron_right,
                                color: AppColors.textSecondary,
                                size: 18,
                              ),
                          ],
                        ),
                      ],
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

// ───────────────────────────── 펼친 묶음 ─────────────────────────────

/// 묶음을 펼친다. 겹쳐 있던 카드가 아래로 풀리며 한 장씩 자리를 잡는다.
/// 카드를 누르면 그 건을 돌려준다.
Future<HomePiece?> showHomeFolder({
  required BuildContext context,
  required HomeCollectionKind kind,
  required DateTime day,
  required String dayLabel,
}) {
  return showModalBottomSheet<HomePiece>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (BuildContext sheetContext) {
      return HomeFolderSheet(kind: kind, day: day, dayLabel: dayLabel);
    },
  );
}

class HomeFolderSheet extends ConsumerStatefulWidget {
  const HomeFolderSheet({
    super.key,
    required this.kind,
    required this.day,
    required this.dayLabel,
  });

  /// 어느 묶음을 펼칠지. 내용은 [homeAgendaProvider]에서 늘 새로 읽는다.
  final HomeCollectionKind kind;
  final DateTime day;
  final String dayLabel;

  @override
  ConsumerState<HomeFolderSheet> createState() => _HomeFolderSheetState();
}

class _HomeFolderSheetState extends ConsumerState<HomeFolderSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spread = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _spread.value = 1;
        return;
      }
      // 시트가 올라오는 동안 잠깐 겹쳐 둔 뒤 펼친다.
      Future<void>.delayed(const Duration(milliseconds: 120), () {
        if (mounted) _spread.forward();
      });
    });
  }

  @override
  void dispose() {
    _spread.dispose();
    super.dispose();
  }

  /// 내가 쓴 할 일은 이 자리에서 고치고, 현장 건은 시트를 닫고 그 화면으로 간다.
  void _open(HomePiece piece) {
    final String? todoId = piece.todoId;
    if (todoId == null) {
      Navigator.of(context).pop(piece);
      return;
    }
    final List<HomeTodo> todos = ref.read(homeTodoProvider);
    final int at = todos.indexWhere((HomeTodo todo) => todo.id == todoId);
    if (at < 0) return;
    showHomeTodoEditor(context, todo: todos[at], day: widget.day);
  }

  @override
  Widget build(BuildContext context) {
    final HomeCollection collection = ref
        .watch(homeAgendaProvider)
        .collectionsOn(widget.day)
        .firstWhere((HomeCollection c) => c.kind == widget.kind);
    final bool tasks = collection.kind == HomeCollectionKind.task;
    final Set<String> checked = ref.watch(homeTaskCheckProvider);
    final int done = _doneCount(collection, checked);
    final Color ink = homeFolderInk(collection.kind);
    final double fontScale = ResponsiveSize.fontScale(context);
    final double height = ResponsiveSize.modalMaxHeight(
      context,
      screenFraction: 0.72,
      minHeight: 420,
      maxHeight: 640,
    );
    final DateTime day = widget.day;
    final String weekday = appCalendarWeekdays[day.weekday % 7];
    final bool near = widget.dayLabel != weekday;
    final String date =
        '${near ? '${widget.dayLabel} · ' : ''}'
        '${day.month}월 ${day.day}일 $weekday요일';
    final board = ref.watch(spaceBoardProvider);

    return Material(
      color: AppColors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9D9D9),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: <Widget>[
                  _IconTile(icon: homeFolderIcon(collection.kind), ink: ink),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          date,
                          style: TextStyle(
                            fontSize: 12 * fontScale,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${collection.label} ${collection.count}건',
                          style: TextStyle(
                            fontSize: 18 * fontScale,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (tasks)
                    _AddButton(
                      fontScale: fontScale,
                      onTap: () => showHomeTodoEditor(context, day: day),
                    ),
                ],
              ),
            ),
            if (collection.count > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child:
                    tasks
                        ? _Progress(
                          done: done,
                          count: collection.count,
                          fontScale: fontScale,
                        )
                        : Text(
                          '시공팀이 맡아 진행해요. 눌러서 현장을 볼 수 있어요.',
                          style: TextStyle(
                            fontSize: 12 * fontScale,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
              ),
            if (collection.count == 0)
              Expanded(
                child: _EmptyTasks(
                  fontScale: fontScale,
                  onAdd: () => showHomeTodoEditor(context, day: day),
                ),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: _Spread(
                    animation: _spread,
                    itemHeight: _cardHeight * fontScale.clamp(1.0, 1.3),
                    children: <Widget>[
                      for (final HomePiece piece in collection.pieces)
                        _PieceCard(
                          piece: piece,
                          imageUrl: board.find(piece.projectId)?.imageUrl ?? '',
                          tasks: tasks,
                          done: tasks && homeTaskDone(piece, checked),
                          ink: ink,
                          fontScale: fontScale,
                          onToggle: () => toggleHomeTask(ref, piece),
                          onOpen: () => _open(piece),
                        ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                0,
                20,
                16 + MediaQuery.paddingOf(context).bottom,
              ),
              child: AppButton(
                label: '닫기',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({
    required this.done,
    required this.count,
    required this.fontScale,
  });

  final int done;
  final int count;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 4,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  const ColoredBox(color: AppColors.background),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: count == 0 ? 0 : done / count),
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, double value, _) {
                      return FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: value,
                        child: const ColoredBox(color: AppColors.accent),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$done / $count 마침',
          style: TextStyle(
            fontSize: 12 * fontScale,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// 카드를 겹친 더미에서 목록으로 펼친다.
///
/// 처음 모양은 홈의 카드 더미와 같다. 첫 카드가 맨 앞에 있고, 뒤 카드는
/// 양옆이 10씩 좁아지며 아래로 6씩 비친다. 그 자리에서 한 장씩 제 줄로 내려온다.
/// 첫 카드가 늘 위에 그려지도록 뒤 카드부터 쌓는다.
class _Spread extends StatelessWidget {
  const _Spread({
    required this.animation,
    required this.itemHeight,
    required this.children,
  });

  final Animation<double> animation;
  final double itemHeight;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final int count = children.length;
    if (count == 0) return const SizedBox.shrink();
    final double total = count * itemHeight + (count - 1) * _gap;
    return SizedBox(
      height: total,
      child: AnimatedBuilder(
        animation: animation,
        builder: (BuildContext context, Widget? _) {
          return Stack(
            children: <Widget>[for (int i = count - 1; i >= 0; i--) _place(i)],
          );
        },
      ),
    );
  }

  Widget _place(int index) {
    final int depth = index.clamp(0, HomeFolderCard.maxBehind);
    final double start = index.clamp(0, 6) * 0.06;
    final double value = Interval(
      start,
      (start + 0.64).clamp(0.0, 1.0),
      curve: Curves.easeOutCubic,
    ).transform(animation.value);
    final double from = depth * HomeFolderCard.peek;
    final double to = index * (itemHeight + _gap);
    final double inset = 10.0 * depth * (1 - value);
    return Positioned(
      left: inset,
      right: inset,
      top: from + (to - from) * value,
      height: itemHeight,
      child: Opacity(
        // 더미에서 보이지 않던 넷째 장부터는 내려오며 나타난다.
        opacity: index <= HomeFolderCard.maxBehind ? 1 : value,
        child: children[index],
      ),
    );
  }
}

/// 펼친 카드 한 장. 현장 사진, 할 일 제목, 현장 이름, 오른쪽 체크.
class _PieceCard extends StatelessWidget {
  const _PieceCard({
    required this.piece,
    required this.imageUrl,
    required this.tasks,
    required this.done,
    required this.ink,
    required this.fontScale,
    required this.onToggle,
    required this.onOpen,
  });

  final HomePiece piece;
  final String imageUrl;
  final bool tasks;
  final bool done;
  final Color ink;
  final double fontScale;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final List<String> meta = <String>[
      if (piece.placeName.isNotEmpty) piece.placeName,
      if (piece.note.isNotEmpty) piece.note,
      if (piece.open == HomePieceOpen.estimate) '견적서',
    ];
    if (meta.isEmpty && piece.mine) meta.add('직접 적은 할 일');
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(_radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Ink(
          decoration: _cardLine(),
          padding: const EdgeInsets.all(8),
          child: SizedBox.expand(
            child: Row(
              children: <Widget>[
                _Thumb(
                  imageUrl: imageUrl,
                  icon:
                      piece.mine
                          ? Icons.edit_note_rounded
                          : homeFolderIcon(piece.kind),
                  ink: ink,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        piece.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15 * fontScale,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: AppColors.textSecondary,
                          color:
                              done
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                        ),
                      ),
                      if (meta.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          meta.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12 * fontScale,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (tasks)
                  _Check(done: done, settled: piece.settled, onTap: onToggle)
                else
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: Icon(
                      Icons.chevron_right,
                      color: AppColors.textSecondary,
                      size: 18,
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

/// 현장 사진. 없으면 같은 자리의 아이콘 칸.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.imageUrl, required this.icon, required this.ink});

  final String imageUrl;
  final IconData icon;
  final Color ink;

  static const double _size = 60;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _IconTile(icon: icon, ink: ink, size: _size);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: _size,
        height: _size,
        child: AppNetworkImage(url: imageUrl, fit: BoxFit.cover),
      ),
    );
  }
}

/// 할 일 카드의 체크. 서버가 마쳤다고 알린 건은 바꿀 수 없다.
class _Check extends StatelessWidget {
  const _Check({
    required this.done,
    required this.settled,
    required this.onTap,
  });

  final bool done;
  final bool settled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: !settled,
      checked: done,
      label: '마침',
      child: InkResponse(
        onTap: settled ? null : onTap,
        radius: 24,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: done ? AppColors.accent : AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: done ? AppColors.accent : AppColors.border,
                width: 1.4,
              ),
            ),
            child: Icon(
              Icons.check_rounded,
              size: 18,
              color: done ? AppColors.white : AppColors.border,
            ),
          ),
        ),
      ),
    );
  }
}

/// 할 일 묶음 머리의 `추가` 버튼.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.fontScale, required this.onTap});

  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.add_rounded, size: 18, color: AppColors.white),
              const SizedBox(width: 2),
              Text(
                '추가',
                style: TextStyle(
                  fontSize: 14 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 이날 적어 둔 할 일이 없을 때.
class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.fontScale, required this.onAdd});

  final double fontScale;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const _IconTile(
              icon: Icons.edit_note_rounded,
              ink: AppColors.accent,
              size: 52,
            ),
            const SizedBox(height: 14),
            Text(
              '이날 적어 둔 할 일이 없어요',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15 * fontScale,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '고를 자재, 현장에 가기 전 챙길 일처럼\n잊지 말아야 할 일을 날짜에 적어 두세요.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13 * fontScale,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                '할 일 적기',
                style: TextStyle(
                  fontSize: 14 * fontScale,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
