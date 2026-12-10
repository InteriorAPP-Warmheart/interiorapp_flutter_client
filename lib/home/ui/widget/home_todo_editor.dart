import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/space_project.dart';
import 'package:interiorapp_flutter_client/build/presentation/provider/build_provider.dart';
import 'package:interiorapp_flutter_client/build/ui/widget/form_parts.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_button.dart';
import 'package:interiorapp_flutter_client/core/widget/calendar/app_calendar_date.dart';
import 'package:interiorapp_flutter_client/core/widget/calendar/app_calendar_dialog.dart';
import 'package:interiorapp_flutter_client/home/domain/home_agenda.dart';
import 'package:interiorapp_flutter_client/home/domain/home_todo.dart';
import 'package:interiorapp_flutter_client/home/presentation/provider/home_todo_provider.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 할 일을 적거나 고친다. [todo]가 없으면 [day]에 새로 적는다.
Future<void> showHomeTodoEditor(
  BuildContext context, {
  HomeTodo? todo,
  required DateTime day,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (BuildContext context) => HomeTodoEditor(todo: todo, day: day),
  );
}

class HomeTodoEditor extends ConsumerStatefulWidget {
  const HomeTodoEditor({super.key, this.todo, required this.day});

  final HomeTodo? todo;
  final DateTime day;

  @override
  ConsumerState<HomeTodoEditor> createState() => _HomeTodoEditorState();
}

class _HomeTodoEditorState extends ConsumerState<HomeTodoEditor> {
  late final TextEditingController _title = TextEditingController(
    text: widget.todo?.title ?? '',
  );
  late DateTime _day = appCalendarDate(widget.todo?.day ?? widget.day);
  late String _projectId = widget.todo?.projectId ?? '';

  static const int _quickDays = 4;
  static const int _maxLength = 40;

  bool get _editing => widget.todo != null;
  bool get _valid => _title.text.trim().isNotEmpty;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    if (!_valid) return;
    final HomeTodoNotifier todos = ref.read(homeTodoProvider.notifier);
    final HomeTodo? todo = widget.todo;
    if (todo == null) {
      todos.add(title: _title.text, day: _day, projectId: _projectId);
    } else {
      todos.edit(todo.id, title: _title.text, day: _day, projectId: _projectId);
    }
    Navigator.of(context).pop();
  }

  void _delete() {
    final HomeTodo? todo = widget.todo;
    if (todo != null) ref.read(homeTodoProvider.notifier).remove(todo.id);
    Navigator.of(context).pop();
  }

  Future<void> _pickDay() async {
    final DateTime today = appCalendarDate(DateTime.now());
    final DateTime? picked = await showAppCalendarDialog(
      context: context,
      title: '할 일 날짜',
      initialDate: _day.isBefore(today) ? today : _day,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() => _day = appCalendarDate(picked));
  }

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final DateTime today = appCalendarDate(DateTime.now());
    final List<DateTime> quick = <DateTime>[
      for (int i = 0; i < _quickDays; i++) today.add(Duration(days: i)),
    ];
    final bool onQuick = quick.any((DateTime d) => appCalendarSameDay(d, _day));
    final String pickLabel = onQuick ? '다른 날' : '${_day.month}월 ${_day.day}일';
    final List<String> dayLabels = <String>[
      for (final DateTime d in quick) _quickLabel(d, today),
      pickLabel,
    ];
    final board = ref.watch(spaceBoardProvider);
    final List<SpaceProject> projects = <SpaceProject>[
      ...board.received,
      ...board.ongoing,
    ];
    const String noProject = '묶지 않음';
    final List<String> projectLabels = <String>[
      noProject,
      for (final SpaceProject project in projects) project.placeName,
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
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
                const SizedBox(height: 16),
                AppText(
                  _editing ? '할 일 수정' : '할 일 적기',
                  style: TextStyle(
                    fontSize: 18 * fontScale,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _title,
                  autofocus: !_editing,
                  maxLength: _maxLength,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _save(),
                  style: TextStyle(
                    fontSize: 16 * fontScale,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  cursorColor: AppColors.primary,
                  decoration: formInputDecoration(
                    context,
                    hint: '예: 타일 색 정해서 알려 주기',
                  ).copyWith(counterText: ''),
                ),
                const SizedBox(height: 20),
                _Label('날짜', fontScale: fontScale),
                const SizedBox(height: 8),
                FormChoiceChips(
                  values: dayLabels,
                  isSelected: (String label) {
                    final int at = dayLabels.indexOf(label);
                    if (at < quick.length) {
                      return appCalendarSameDay(quick[at], _day);
                    }
                    return !onQuick;
                  },
                  onTap: (String label) {
                    final int at = dayLabels.indexOf(label);
                    if (at < quick.length) {
                      setState(() => _day = quick[at]);
                    } else {
                      _pickDay();
                    }
                  },
                ),
                if (projects.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 20),
                  _Label('현장', fontScale: fontScale),
                  const SizedBox(height: 8),
                  FormChoiceChips(
                    values: projectLabels,
                    isSelected: (String label) {
                      final int at = projectLabels.indexOf(label);
                      if (at <= 0) return _projectId.isEmpty;
                      return projects[at - 1].id == _projectId;
                    },
                    onTap: (String label) {
                      final int at = projectLabels.indexOf(label);
                      setState(() {
                        _projectId = at <= 0 ? '' : projects[at - 1].id;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    if (_editing) ...<Widget>[
                      SizedBox(
                        height: 52,
                        child: TextButton(
                          onPressed: _delete,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: AppText(
                            '지우기',
                            style: TextStyle(
                              fontSize: 15 * fontScale,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: AppButton(
                        label: _editing ? '수정' : '적어 두기',
                        onPressed: _valid ? _save : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 오늘·내일은 그 말, 그 뒤는 요일과 날짜.
  String _quickLabel(DateTime day, DateTime today) {
    final String word = homeAgendaDayLabel(day, today);
    if (word == '오늘' || word == '내일') return word;
    return '$word ${day.month}/${day.day}';
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {required this.fontScale});

  final String text;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return AppText(
      text,
      style: TextStyle(
        fontSize: 13 * fontScale,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
      ),
    );
  }
}
