import 'package:flutter/material.dart';
import 'package:taskly/screen/new_task.dart';
import 'package:taskly/theme/theme.dart';

class _TaskEntry {
  _TaskEntry({
    required this.title,
    required this.dueDate,
    required this.category,
    this.isCompleted = false,
  });

  final String title;
  final DateTime dueDate;
  final String category;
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

  late final List<_TaskEntry> _tasks = _seedTasks();
  final List<String> _history = ['Completed "Create splash screen"'];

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

  List<_TaskEntry> _seedTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      _TaskEntry(title: 'Create splash screen', dueDate: today, category: 'Work', isCompleted: true),
      _TaskEntry(title: 'Build login screen', dueDate: today, category: 'Work'),
      _TaskEntry(title: 'Add task form', dueDate: today.add(const Duration(days: 1)), category: 'Work'),
      _TaskEntry(title: 'Connect Fastify backend', dueDate: today.add(const Duration(days: 2)), category: 'Work'),
      _TaskEntry(title: 'Write weekly report', dueDate: today.add(const Duration(days: 4)), category: 'Work'),
    ];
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
    return _tasks;
  }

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
          dueDate: draft.dueDate,
          category: draft.category,
        ),
      );
      _history.insert(0, 'Created "${draft.title}"');
    });
  }

  @override
  Widget build(BuildContext context) {
    final signedInEmail =
        ModalRoute.of(context)?.settings.arguments as String? ??
            'taskly.user@gmail.com';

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
      floatingActionButton: _tabIndex == 0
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
          Row(
            children: [
              _filterChip('All'),
              const SizedBox(width: 10),
              _filterChip('Today'),
              const SizedBox(width: 10),
              _filterChip('Work'),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final task = items[index];
                return InkWell(
                  onTap: () {
                    setState(() {
                      task.isCompleted = !task.isCompleted;
                      _history.insert(
                        0,
                        '${task.isCompleted ? "Completed" : "Reopened"} "${task.title}"',
                      );
                    });
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Row(
                      children: [
                        Container(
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
                        const SizedBox(width: 14),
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
                                _dueLabel(task.dueDate),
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
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarTab() => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Calendar',
              style: TextStyle(
                color: AppTheme.headingNavy,
                fontWeight: FontWeight.w800,
                fontSize: 30,
              ),
            ),
            const SizedBox(height: 16),
            for (final task in _tasks)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(task.title),
                subtitle: Text(_dueLabel(task.dueDate)),
              ),
          ],
        ),
      );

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
              child: ListView.builder(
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