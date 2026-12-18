import 'package:flutter/material.dart';
import 'package:taskly/screen/new_task.dart';
import 'package:taskly/theme/theme.dart';

class _TaskEntry {
  _TaskEntry({
    required this.title,
    required this.description,
    required this.dueDate,
    required this.category,
    required this.reminder,
    required this.repeat,
    this.isCompleted = false,
  });

  final String title;
  final String description;
  final DateTime dueDate;
  final String category;
  final String reminder;
  final String repeat;
  bool isCompleted;
}

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _tabIndex = 0;
  String _filter = 'All';

  // Starts empty for a newly signed-in user
  final List<_TaskEntry> _tasks = [];
  final List<String> _history = [];

  late DateTime _selectedDate;
  late int _calendarYear;
  late int _calendarMonth;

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
    _calendarYear = now.year;
    _calendarMonth = now.month;
  }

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

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _headerDate(DateTime d) =>
      '${_weekdaysFull[d.weekday - 1]}, ${_monthsFull[d.month - 1]} ${d.day}';

  String _dueLabel(DateTime d) {
    if (_isSameDay(d, DateTime.now())) return 'Today';
    return '${_weekdaysShort[d.weekday - 1]}, ${_monthsShort[d.month - 1]} ${d.day}';
  }

  List<_TaskEntry> get _filteredTasks {
    final now = DateTime.now();
    if (_filter == 'Today') {
      return _tasks.where((t) => _isSameDay(t.dueDate, now)).toList();
    }
    if (_filter == 'Work') {
      return _tasks.where((t) => t.category.startsWith('Work')).toList();
    }
    if (_filter == 'Personal') {
      return _tasks.where((t) => t.category == 'Personal').toList();
    }
    return _tasks;
  }

  List<_TaskEntry> _tasksOnDay(DateTime day) =>
      _tasks.where((t) => _isSameDay(t.dueDate, day)).toList();

  int _taskCountInMonth(int year, int month) =>
      _tasks.where((t) => t.dueDate.year == year && t.dueDate.month == month).length;

  Future<void> _openNewTask() async {
    final draft = await Navigator.of(context).push<TaskDraft>(
      MaterialPageRoute<TaskDraft>(builder: (_) => const NewTaskScreen()),
    );
    if (draft == null || !mounted) return;
    setState(() {
      _tasks.insert(
        0,
        _TaskEntry(
          title: draft.title,
          description: draft.description,
          dueDate: draft.dueDate,
          category: draft.category,
          reminder: draft.reminder,
          repeat: draft.repeat,
        ),
      );
      _selectedDate = DateTime(
        draft.dueDate.year,
        draft.dueDate.month,
        draft.dueDate.day,
      );
      _calendarYear = draft.dueDate.year;
      _calendarMonth = draft.dueDate.month;
      _history.insert(0, 'Created "${draft.title}"');
    });
  }

  void _toggleTask(_TaskEntry task) {
    setState(() {
      task.isCompleted = !task.isCompleted;
      _history.insert(
        0,
        '${task.isCompleted ? "Completed" : "Reopened"} "${task.title}"',
      );
    });
  }

  void _showTaskDetails(_TaskEntry task) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: const TextStyle(
                        color: AppTheme.headingNavy,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      setState(() {
                        _tasks.remove(task);
                        _history.insert(0, 'Deleted "${task.title}"');
                      });
                    },
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.accentRose,
                    ),
                  ),
                ],
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  task.description,
                  style: const TextStyle(
                    color: AppTheme.mutedSlate,
                    fontSize: 14,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _infoBadge(Icons.calendar_today_rounded,
                      '${_monthsShort[task.dueDate.month - 1]} ${task.dueDate.day}, ${task.dueDate.year}'),
                  _infoBadge(Icons.folder_outlined, task.category),
                  _infoBadge(Icons.notifications_none_rounded, task.reminder),
                  _infoBadge(Icons.repeat_rounded, task.repeat),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _toggleTask(task);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryIndigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    task.isCompleted ? 'Mark as incomplete' : 'Mark as completed',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBadge(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.primarySoftTint,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppTheme.primaryIndigo),
            const SizedBox(width: 6),
            Text(
              text,
              style: const TextStyle(
                color: AppTheme.primaryIndigo,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final signedInEmail =
        ModalRoute.of(context)?.settings.arguments as String? ?? 'Not signed in';

    return Scaffold(
      backgroundColor: AppTheme.surfaceWhite,
      body: SafeArea(
        child: switch (_tabIndex) {
          0 => _buildTasksTab(),
          1 => _buildCalendarTab(),
          2 => _buildHistoryTab(),
          _ => _buildSettingsTab(signedInEmail),
        },
      ),
      floatingActionButton: (_tabIndex == 0 || _tabIndex == 1)
          ? SizedBox(
              width: 58,
              height: 58,
              child: FloatingActionButton(
                onPressed: _openNewTask,
                backgroundColor: AppTheme.primaryIndigo,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.add_rounded, size: 28),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.surfaceWhite,
          border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                _navItem('Tasks', 0),
                _navItem('Calendar', 1),
                _navItem('History', 2),
                _navItem('Settings', 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTasksTab() {
    final items = _filteredTasks;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My tasks',
            style: TextStyle(
              color: AppTheme.headingNavy,
              fontWeight: FontWeight.w800,
              fontSize: 30,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _headerDate(DateTime.now()),
            style: const TextStyle(color: AppTheme.mutedSlate, fontSize: 14),
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip('All'),
                const SizedBox(width: 10),
                _filterChip('Today'),
                const SizedBox(width: 10),
                _filterChip('Work'),
                const SizedBox(width: 10),
                _filterChip('Personal'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 48),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: AppTheme.primarySoftTint,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.task_alt_rounded,
                              size: 36,
                              color: AppTheme.primaryIndigo,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No tasks yet',
                            style: TextStyle(
                              color: AppTheme.headingNavy,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Tap + to create your first task',
                            style: TextStyle(
                              color: AppTheme.mutedSlate,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: _openNewTask,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Create task'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryIndigo,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _taskCard(items[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarTab() {
    final firstOfMonth = DateTime(_calendarYear, _calendarMonth, 1);
    final daysInMonth = DateUtils.getDaysInMonth(_calendarYear, _calendarMonth);
    final leadingEmpty = firstOfMonth.weekday - 1;
    final rowCount = ((leadingEmpty + daysInMonth) / 7).ceil();
    final dayTasks = _tasksOnDay(_selectedDate);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Calendar',
                style: TextStyle(
                  color: AppTheme.headingNavy,
                  fontWeight: FontWeight.w800,
                  fontSize: 30,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() => _calendarYear--),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text(
                    '$_calendarYear',
                    style: const TextStyle(
                      color: AppTheme.headingNavy,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _calendarYear++),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // 12-Month Selector
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 12,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final monthNumber = index + 1;
                final selected = _calendarMonth == monthNumber;
                final count = _taskCountInMonth(_calendarYear, monthNumber);
                return GestureDetector(
                  onTap: () => setState(() => _calendarMonth = monthNumber),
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
          // Month Grid
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.surfaceWhite,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Column(
              children: [
                Text(
                  '${_monthsFull[_calendarMonth - 1]} $_calendarYear',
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
                const SizedBox(height: 8),
                for (int r = 0; r < rowCount; r++)
                  Row(
                    children: [
                      for (int c = 0; c < 7; c++)
                        Expanded(
                          child: Builder(
                            builder: (_) {
                              final dayNum = (r * 7 + c) - leadingEmpty + 1;
                              if (dayNum < 1 || dayNum > daysInMonth) {
                                return const SizedBox(height: 44);
                              }
                              final cellDate = DateTime(
                                _calendarYear,
                                _calendarMonth,
                                dayNum,
                              );
                              final isSelected =
                                  _isSameDay(cellDate, _selectedDate);
                              final isToday =
                                  _isSameDay(cellDate, DateTime.now());
                              final hasTasks = _tasksOnDay(cellDate).isNotEmpty;

                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedDate = cellDate),
                                child: Container(
                                  height: 44,
                                  margin: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppTheme.primaryIndigo
                                        : (isToday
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
                                          fontWeight: (isSelected || isToday)
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Container(
                                        width: 5,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: hasTasks
                                              ? (isSelected
                                                  ? Colors.white
                                                  : AppTheme.primaryIndigo)
                                              : Colors.transparent,
                                        ),
                                      ),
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
            '${_headerDate(_selectedDate)}  •  ${_toEthiopianLabel(_selectedDate)}',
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
            for (final task in dayTasks) ...[
              _taskCard(task),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Widget _taskCard(_TaskEntry task) {
    return InkWell(
      onTap: () => _showTaskDetails(task),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _toggleTask(task),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.isCompleted
                        ? AppTheme.primaryIndigo
                        : Colors.transparent,
                    border: Border.all(
                      color: task.isCompleted
                          ? AppTheme.primaryIndigo
                          : const Color(0xFF94A3B8),
                      width: 1.6,
                    ),
                  ),
                  child: task.isCompleted
                      ? const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      color: task.isCompleted
                          ? AppTheme.mutedSlate
                          : AppTheme.bodyText,
                      fontWeight: FontWeight.w600,
                      fontSize: 15.5,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_dueLabel(task.dueDate)} • ${task.category}',
                    style: const TextStyle(
                      color: AppTheme.mutedSlate,
                      fontSize: 12.5,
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

  Widget _buildHistoryTab() => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'History',
              style: TextStyle(
                color: AppTheme.headingNavy,
                fontWeight: FontWeight.w800,
                fontSize: 30,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _history.isEmpty
                  ? const Center(
                      child: Text(
                        'No task history yet',
                        style: TextStyle(color: AppTheme.mutedSlate),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (_, i) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.history_rounded,
                          color: AppTheme.primaryIndigo,
                        ),
                        title: Text(_history[i]),
                      ),
                    ),
            ),
          ],
        ),
      );

  Widget _buildSettingsTab(String signedInEmail) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                color: AppTheme.headingNavy,
                fontWeight: FontWeight.w800,
                fontSize: 30,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Signed in Google account',
                    style: TextStyle(
                      color: AppTheme.mutedSlate,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    signedInEmail,
                    style: const TextStyle(
                      color: AppTheme.headingNavy,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed('/login'),
                child: const Text('Sign out'),
              ),
            ),
          ],
        ),
      );

  Widget _filterChip(String label) {
    final selected = _filter == label;
    return GestureDetector(
      onTap: () => setState(() => _filter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryIndigo : AppTheme.primarySoftTint,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppTheme.primaryIndigo,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _navItem(String label, int index) {
    final selected = _tabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tabIndex = index),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppTheme.primaryIndigo : AppTheme.mutedSlate,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}