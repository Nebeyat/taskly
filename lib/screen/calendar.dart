import 'package:flutter/material.dart';
import 'package:taskly/screen/new_task.dart';
import 'package:taskly/theme/theme.dart';

class CalendarTab extends StatefulWidget {
  const CalendarTab({
    super.key,
    required this.tasks,
    required this.onToggleTask,
    required this.onTapTask,
    required this.onBack,
  });

  final List<TaskEntry> tasks;
  final ValueChanged<TaskEntry> onToggleTask;
  final ValueChanged<TaskEntry> onTapTask;
  final VoidCallback onBack;

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  late DateTime _selectedDate;
  late int _year;
  late int _month;

  static const _weekdaysFull = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday',
  ];
  static const _weekdaysShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _monthsFull = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _monthsShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _ethMonths = [
    'Meskerem', 'Tikimt', 'Hidar', 'Tahsas', 'Tir', 'Yekatit',
    'Megabit', 'Miyazya', 'Ginbot', 'Sene', 'Hamle', 'Nehase', 'Pagume',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _year = now.year;
    _month = now.month;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _toEthiopianLabel(DateTime d) {
    final a = (14 - d.month) ~/ 12;
    final y = d.year + 4800 - a;
    final m = d.month + 12 * a - 3;
    final jdn = d.day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
    final r = (jdn - 1723856) % 1461;
    final n = (r % 365) + 365 * (r ~/ 1460);
    final ethYear = 4 * ((jdn - 1723856) ~/ 1461) + (r ~/ 365) - (r ~/ 1460);
    final ethMonth = (n ~/ 30) + 1;
    final ethDay = (n % 30) + 1;
    return '${_ethMonths[ethMonth - 1]} $ethDay, $ethYear';
  }

  List<TaskEntry> _tasksOnDay(DateTime day) =>
      widget.tasks.where((t) => t.isScheduledOn(day)).toList();

  List<TaskEntry> _tasksInMonth(int year, int month) {
    final first = DateTime(year, month, 1);
    final last = DateTime(year, month, DateUtils.getDaysInMonth(year, month));
    return widget.tasks.where((t) {
      final s = DateTime(t.startDate.year, t.startDate.month, t.startDate.day);
      final e = DateTime(t.endDate.year, t.endDate.month, t.endDate.day);
      return !e.isBefore(first) && !s.isAfter(last);
    }).toList();
  }

  String _taskDateSpan(TaskEntry task) {
    final s = '${_monthsShort[task.startDate.month - 1]} ${task.startDate.day}';
    if (!task.hasDateRange) return s;
    final e = '${_monthsShort[task.endDate.month - 1]} ${task.endDate.day}';
    return '$s – $e';
  }

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(_year, _month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(_year, _month);
    final leadingEmpty = firstOfMonth.weekday - 1;
    final rowCount = ((leadingEmpty + daysInMonth) / 7).ceil();
    final dayTasks = _tasksOnDay(_selectedDate);
    final monthTasks = _tasksInMonth(_year, _month);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 20, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      size: 28,
                      color: AppTheme.headingNavy,
                    ),
                  ),
                  const Text(
                    'Calendar',
                    style: TextStyle(
                      color: AppTheme.headingNavy,
                      fontWeight: FontWeight.w800,
                      fontSize: 28,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() => _year--),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text(
                    '$_year',
                    style: const TextStyle(
                      color: AppTheme.headingNavy,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _year++),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 12,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final monthNumber = index + 1;
                final selected = _month == monthNumber;
                final count = _tasksInMonth(_year, monthNumber).length;
                return GestureDetector(
                  onTap: () => setState(() => _month = monthNumber),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppTheme.primaryIndigo
                          : AppTheme.primarySoftTint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        count > 0
                            ? '${_monthsShort[index]} ($count)'
                            : _monthsShort[index],
                        style: TextStyle(
                          color:
                              selected ? Colors.white : AppTheme.primaryIndigo,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceWhite,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Column(
              children: [
                Text(
                  '${_monthsFull[_month - 1]} $_year',
                  style: const TextStyle(
                    color: AppTheme.headingNavy,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final w in _weekdaysShort)
                      Expanded(
                        child: Center(
                          child: Text(
                            w,
                            style: const TextStyle(
                              color: AppTheme.mutedSlate,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                for (int r = 0; r < rowCount; r++)
                  Row(
                    children: [
                      for (int c = 0; c < 7; c++)
                        Expanded(
                          child: Builder(
                            builder: (_) {
                              final dayNum = (r * 7 + c) - leadingEmpty + 1;
                              if (dayNum < 1 || dayNum > daysInMonth) {
                                return const SizedBox(height: 58);
                              }
                              final cellDate = DateTime(_year, _month, dayNum);
                              final isSelected =
                                  _isSameDay(cellDate, _selectedDate);
                              final isToday =
                                  _isSameDay(cellDate, DateTime.now());
                              final tasksHere = _tasksOnDay(cellDate);

                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedDate = cellDate),
                                child: Container(
                                  height: 58,
                                  margin: const EdgeInsets.all(2),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 3, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppTheme.primaryIndigo
                                        : (tasksHere.isNotEmpty || isToday
                                            ? AppTheme.primarySoftTint
                                            : Colors.transparent),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '$dayNum',
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.headingNavy,
                                          fontWeight: (isSelected ||
                                                  isToday ||
                                                  tasksHere.isNotEmpty)
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      if (tasksHere.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? Colors.white
                                                    .withValues(alpha: 0.22)
                                                : AppTheme.primaryIndigo,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            tasksHere.length == 1
                                                ? tasksHere.first.title
                                                : '${tasksHere.length} tasks',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '${_weekdaysFull[_selectedDate.weekday - 1]}, ${_monthsFull[_selectedDate.month - 1]} ${_selectedDate.day}  •  ${_toEthiopianLabel(_selectedDate)}',
            style: const TextStyle(
              color: AppTheme.headingNavy,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (dayTasks.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: const Text(
                'No tasks scheduled for this day. Tap + to add one.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.mutedSlate, fontSize: 14),
              ),
            )
          else
            for (final task in dayTasks) _calendarTaskCard(task),
          if (monthTasks.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'All tasks in ${_monthsFull[_month - 1]} (${monthTasks.length})',
              style: const TextStyle(
                color: AppTheme.headingNavy,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            for (final task in monthTasks) _calendarTaskCard(task),
          ],
        ],
      ),
    );
  }

  Widget _calendarTaskCard(TaskEntry task) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => widget.onTapTask(task),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.surfaceWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => widget.onToggleTask(task),
                child: Icon(
                  task.isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: task.isCompleted
                      ? AppTheme.primaryIndigo
                      : const Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${task.number} ${task.title}',
                      style: TextStyle(
                        color: task.isCompleted
                            ? AppTheme.mutedSlate
                            : AppTheme.bodyText,
                        fontWeight: FontWeight.w600,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_taskDateSpan(task)} • ${task.category} › ${task.subcategory} • ${task.reminder}',
                      style: const TextStyle(
                        color: AppTheme.primaryIndigo,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}