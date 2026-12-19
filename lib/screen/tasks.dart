import 'package:flutter/material.dart';
import 'package:taskly/screen/calendar.dart';
import 'package:taskly/screen/history.dart';
import 'package:taskly/screen/new_task.dart';
import 'package:taskly/screen/setting.dart';
import 'package:taskly/theme/theme.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _tabIndex = 0;
  String _filter = 'All';
  int _nextTaskNumber = 1;

  // Starts empty for a newly signed-in user
  final List<TaskEntry> _tasks = [];
  final List<String> _history = [];

  final Map<String, List<String>> _categories = {
    'Work': ['Backend', 'Mobile', 'Meetings'],
    'Personal': ['Health', 'Shopping', 'Study'],
  };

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

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isWithinNext7Days(TaskEntry t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (int i = 0; i < 7; i++) {
      if (t.isScheduledOn(today.add(Duration(days: i)))) return true;
    }
    return false;
  }

  String _headerDate(DateTime d) =>
      '${_weekdaysFull[d.weekday - 1]}, ${_monthsFull[d.month - 1]} ${d.day}';

  String _dateLabel(TaskEntry task) {
    if (!task.hasDateRange) {
      if (_isSameDay(task.startDate, DateTime.now())) return 'Today';
      return '${_weekdaysShort[task.startDate.weekday - 1]}, ${_monthsShort[task.startDate.month - 1]} ${task.startDate.day}';
    }
    final s = '${_monthsShort[task.startDate.month - 1]} ${task.startDate.day}';
    final e = '${_monthsShort[task.endDate.month - 1]} ${task.endDate.day}';
    return '$s – $e';
  }

  List<TaskEntry> _tasksForFilter(String filter) {
    if (filter == 'All') return _tasks;
    if (filter == 'Today') {
      return _tasks.where((t) => t.isScheduledOn(DateTime.now())).toList();
    }
    if (filter == '7 days') {
      return _tasks.where(_isWithinNext7Days).toList();
    }
    return _tasks.where((t) => t.category == filter).toList();
  }

  Future<void> _openNewTask() async {
    final draft = await Navigator.of(context).push<TaskEntry>(
      MaterialPageRoute<TaskEntry>(
        builder: (_) => NewTaskScreen(
          categories: _categories,
          onAddCategory: (cat) {
            setState(() => _categories.putIfAbsent(cat, () => ['General']));
          },
          onAddSubcategory: (cat, sub) {
            setState(() {
              final list = _categories.putIfAbsent(cat, () => []);
              if (!list.contains(sub)) list.add(sub);
            });
          },
        ),
      ),
    );
    if (draft == null || !mounted) return;
    setState(() {
      draft.number = _nextTaskNumber++;
      _tasks.insert(0, draft);
      _history.insert(0, 'Created #${draft.number} "${draft.title}"');
    });
  }

  void _toggleTask(TaskEntry task) {
    setState(() {
      task.isCompleted = !task.isCompleted;
      _history.insert(
        0,
        '${task.isCompleted ? "Completed" : "Reopened"} #${task.number} "${task.title}"',
      );
    });
  }

  void _showTaskDetails(TaskEntry task) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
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
                      '#${task.number}  ${task.title}',
                      style: const TextStyle(
                        color: AppTheme.headingNavy,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      setState(() {
                        _tasks.remove(task);
                        _history.insert(
                            0, 'Deleted #${task.number} "${task.title}"');
                      });
                    },
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: AppTheme.accentRose),
                  ),
                ],
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(task.description,
                    style: const TextStyle(
                        color: AppTheme.mutedSlate, fontSize: 14)),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _infoBadge(
                    Icons.calendar_today_rounded,
                    task.hasDateRange
                        ? '${_monthsShort[task.startDate.month - 1]} ${task.startDate.day} – ${_monthsShort[task.endDate.month - 1]} ${task.endDate.day}, ${task.endDate.year}'
                        : '${_monthsShort[task.startDate.month - 1]} ${task.startDate.day}, ${task.startDate.year}',
                  ),
                  _infoBadge(Icons.folder_outlined,
                      '${task.category} › ${task.subcategory}'),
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
                    Navigator.of(ctx).pop();
                    _toggleTask(task);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryIndigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(task.isCompleted
                      ? 'Mark as incomplete'
                      : 'Mark as completed'),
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
            Text(text,
                style: const TextStyle(
                    color: AppTheme.primaryIndigo,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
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
          1 => CalendarTab(
              tasks: _tasks,
              onToggleTask: _toggleTask,
              onTapTask: _showTaskDetails,
              onBack: () => setState(() => _tabIndex = 0),
            ),
          2 => HistoryTab(
              history: _history,
              onBack: () => setState(() => _tabIndex = 0),
            ),
          _ => SettingsTab(
              signedInEmail: signedInEmail,
              categories: _categories,
              onAddCategory: (cat) {
                setState(() => _categories.putIfAbsent(cat, () => ['General']));
              },
              onAddSubcategory: (cat, sub) {
                setState(() {
                  final list = _categories.putIfAbsent(cat, () => []);
                  if (!list.contains(sub)) list.add(sub);
                });
              },
              onSignOut: () =>
                  Navigator.of(context).pushReplacementNamed('/login'),
              onBack: () => setState(() => _tabIndex = 0),
            ),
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
    final items = _tasksForFilter(_filter);
    final filterKeys = ['All', 'Today', '7 days', ..._categories.keys];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primarySoftTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${_tasks.length} total',
                  style: const TextStyle(
                    color: AppTheme.primaryIndigo,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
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
                for (final key in filterKeys) ...[
                  _filterChip(key, _tasksForFilter(key).length),
                  const SizedBox(width: 10),
                ],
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
                            child: const Icon(Icons.task_alt_rounded,
                                size: 36, color: AppTheme.primaryIndigo),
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
                                color: AppTheme.mutedSlate, fontSize: 14),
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
                                  horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) => _taskCard(items[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _taskCard(TaskEntry task) {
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _toggleTask(task),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.only(right: 12, top: 2),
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
                      ? const Icon(Icons.check_rounded,
                          size: 15, color: Colors.white)
                      : null,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              margin: const EdgeInsets.only(right: 10, top: 2),
              decoration: BoxDecoration(
                color: AppTheme.primarySoftTint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '#${task.number}',
                style: const TextStyle(
                  color: AppTheme.primaryIndigo,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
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
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        _dateLabel(task),
                        style: const TextStyle(
                            color: AppTheme.mutedSlate, fontSize: 12.5),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.primarySoftTint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${task.category} › ${task.subcategory}',
                          style: const TextStyle(
                            color: AppTheme.primaryIndigo,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (task.reminder != 'No reminder')
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.notifications_none_rounded,
                                size: 13, color: AppTheme.primaryIndigo),
                            const SizedBox(width: 3),
                            Text(
                              task.reminder,
                              style: const TextStyle(
                                color: AppTheme.primaryIndigo,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, int count) {
    final selected = _filter == label;
    return GestureDetector(
      onTap: () => setState(() => _filter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryIndigo : AppTheme.primarySoftTint,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          '$label ($count)',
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