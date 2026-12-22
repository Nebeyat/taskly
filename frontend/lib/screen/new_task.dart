import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:taskly/theme/theme.dart';

class TaskEntry {
  TaskEntry({
    this.number = 0,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.category,
    required this.subcategory,
    required this.reminder,
    required this.repeat,
    this.isCompleted = false,
  });

  int number;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String category;
  final String subcategory;
  final String reminder;
  final String repeat;
  bool isCompleted;

  DateTime get dueDate => startDate;

  bool get hasDateRange =>
      startDate.year != endDate.year ||
      startDate.month != endDate.month ||
      startDate.day != endDate.day;

  bool isScheduledOn(DateTime day) {
    final target = DateTime(day.year, day.month, day.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return !target.isBefore(start) && !target.isAfter(end);
  }
}

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({
    super.key,
    this.categories = const {
      'Work': ['Backend', 'Mobile', 'Meetings'],
      'Personal': ['Health', 'Shopping', 'Study'],
    },
    this.onAddCategory,
    this.onAddSubcategory,
  });

  final Map<String, List<String>> categories;
  final ValueChanged<String>? onAddCategory;
  final void Function(String category, String subcategory)? onAddSubcategory;

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  late Map<String, List<String>> _categories;
  bool _useDateRange = false;
  late DateTime _startDate;
  late DateTime _endDate;
  late String _category;
  late String _subcategory;
  String _reminder = '30 minutes before';
  String _repeat = 'Does not repeat';

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  void initState() {
    super.initState();
    _categories = {
      for (final entry in widget.categories.entries)
        entry.key: List<String>.from(entry.value),
    };
    if (_categories.isEmpty) _categories['Work'] = ['General'];
    _category = _categories.keys.first;
    final subs = _categories[_category] ?? [];
    _subcategory = subs.isNotEmpty ? subs.first : 'General';
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _endDate = _startDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

  Future<void> _pickSpecificDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() {
        _startDate = picked;
        _endDate = picked;
      });
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate.isBefore(_startDate) ? _startDate : _endDate,
      firstDate: _startDate,
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _endDate = picked);
    }
  }

  Future<int?> _askNumber(String title, String hint) async {
    final c = TextEditingController();
    final res = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final n = int.tryParse(c.text.trim());
              if (n != null && n > 0) Navigator.of(ctx).pop(n);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryIndigo,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    c.dispose();
    return res;
  }

  Future<String?> _askText(String title, String hint) async {
    final c = TextEditingController();
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final t = c.text.trim();
              if (t.isNotEmpty) Navigator.of(ctx).pop(t);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryIndigo,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    c.dispose();
    return res;
  }

  Future<void> _pickCategory() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Category',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.headingNavy,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop('__add_cat__'),
                    child: const Text('+ Add new'),
                  ),
                ],
              ),
            ),
            for (final cat in _categories.keys)
              ListTile(
                leading: const Icon(Icons.folder_outlined,
                    color: AppTheme.primaryIndigo),
                title: Text(cat),
                trailing: cat == _category
                    ? const Icon(Icons.check_rounded,
                        color: AppTheme.primaryIndigo)
                    : null,
                onTap: () => Navigator.of(ctx).pop(cat),
              ),
          ],
        ),
      ),
    );

    if (!mounted || selected == null) return;
    if (selected == '__add_cat__') {
      final newCat = await _askText('New Category', 'e.g. Study');
      if (newCat != null && mounted) {
        setState(() {
          _categories.putIfAbsent(newCat, () => ['General']);
          _category = newCat;
          _subcategory = _categories[newCat]!.first;
        });
        widget.onAddCategory?.call(newCat);
      }
      return;
    }

    setState(() {
      _category = selected;
      final subs = _categories[selected] ?? [];
      _subcategory = subs.isNotEmpty ? subs.first : 'General';
    });
  }

  Future<void> _pickSubcategory() async {
    final subs = _categories[_category] ?? ['General'];
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Subcategory ($_category)',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.headingNavy,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop('__add_sub__'),
                    child: const Text('+ Add new'),
                  ),
                ],
              ),
            ),
            for (final sub in subs)
              ListTile(
                leading: const Icon(Icons.subdirectory_arrow_right_rounded,
                    color: AppTheme.primaryIndigo),
                title: Text(sub),
                trailing: sub == _subcategory
                    ? const Icon(Icons.check_rounded,
                        color: AppTheme.primaryIndigo)
                    : null,
                onTap: () => Navigator.of(ctx).pop(sub),
              ),
          ],
        ),
      ),
    );

    if (!mounted || selected == null) return;
    if (selected == '__add_sub__') {
      final newSub = await _askText('New Subcategory', 'e.g. UI Design');
      if (newSub != null && mounted) {
        setState(() {
          final list = _categories.putIfAbsent(_category, () => []);
          if (!list.contains(newSub)) list.add(newSub);
          _subcategory = newSub;
        });
        widget.onAddSubcategory?.call(_category, newSub);
      }
      return;
    }

    setState(() => _subcategory = selected);
  }

  Future<void> _pickReminder() async {
    const options = [
      'No reminder',
      'At due time',
      '15 minutes before',
      '30 minutes before',
      '1 hour before',
      '1 day before',
      '7 days before',
    ];
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                'Reminder',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.headingNavy,
                ),
              ),
            ),
            for (final opt in options)
              ListTile(
                title: Text(opt),
                trailing: opt == _reminder
                    ? const Icon(Icons.check_rounded,
                        color: AppTheme.primaryIndigo)
                    : null,
                onTap: () => Navigator.of(ctx).pop(opt),
              ),
            ListTile(
              leading: const Icon(Icons.dialpad_rounded,
                  color: AppTheme.primaryIndigo),
              title: const Text('Custom (enter number of days)'),
              onTap: () => Navigator.of(ctx).pop('__days__'),
            ),
            ListTile(
              leading: const Icon(Icons.timer_outlined,
                  color: AppTheme.primaryIndigo),
              title: const Text('Custom (enter number of minutes)'),
              onTap: () => Navigator.of(ctx).pop('__mins__'),
            ),
          ],
        ),
      ),
    );

    if (!mounted || selected == null) return;
    if (selected == '__days__') {
      final n = await _askNumber('Remind how many days before?', 'e.g. 7');
      if (n != null && mounted) {
        setState(() => _reminder = '$n ${n == 1 ? 'day' : 'days'} before');
      }
      return;
    }
    if (selected == '__mins__') {
      final n = await _askNumber('Remind how many minutes before?', 'e.g. 45');
      if (n != null && mounted) {
        setState(() => _reminder = '$n minutes before');
      }
      return;
    }
    setState(() => _reminder = selected);
  }

  Future<void> _pickRepeat() async {
    const options = [
      'Does not repeat',
      'Daily',
      'Every 7 days (Weekly)',
      'Monthly',
    ];
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                'Repeat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.headingNavy,
                ),
              ),
            ),
            for (final opt in options)
              ListTile(
                title: Text(opt),
                trailing: opt == _repeat
                    ? const Icon(Icons.check_rounded,
                        color: AppTheme.primaryIndigo)
                    : null,
                onTap: () => Navigator.of(ctx).pop(opt),
              ),
            ListTile(
              leading: const Icon(Icons.dialpad_rounded,
                  color: AppTheme.primaryIndigo),
              title: const Text('Custom (repeat every N days)'),
              onTap: () => Navigator.of(ctx).pop('__custom__'),
            ),
          ],
        ),
      ),
    );

    if (!mounted || selected == null) return;
    if (selected == '__custom__') {
      final n = await _askNumber('Repeat every how many days?', 'e.g. 7');
      if (n != null && mounted) {
        setState(() => _repeat = 'Every $n ${n == 1 ? 'day' : 'days'}');
      }
      return;
    }
    setState(() => _repeat = selected);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final start = _startDate;
    final end = _useDateRange
        ? (_endDate.isBefore(start) ? start : _endDate)
        : start;

    Navigator.of(context).pop(
      TaskEntry(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        startDate: start,
        endDate: end,
        category: _category,
        subcategory: _subcategory,
        reminder: _reminder,
        repeat: _repeat,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Scaffold(
      backgroundColor: AppTheme.surfaceWhite,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.chevron_left_rounded,
                        size: 28, color: AppTheme.headingNavy),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'New task',
                    style: TextStyle(
                      color: AppTheme.headingNavy,
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Title'),
                      TextFormField(
                        controller: _titleController,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter a task title'
                            : null,
                        decoration: _inputDecoration('Add task form'),
                      ),
                      const SizedBox(height: 16),
                      _label('Description'),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: _inputDecoration('What needs to be done?'),
                      ),
                      const SizedBox(height: 16),
                      _label('Schedule'),
                      Row(
                        children: [
                          _modeChip('Specific date', !_useDateRange, () {
                            setState(() {
                              _useDateRange = false;
                              _endDate = _startDate;
                            });
                          }),
                          const SizedBox(width: 10),
                          _modeChip('Start & End date', _useDateRange, () {
                            setState(() {
                              _useDateRange = true;
                              if (_endDate.isBefore(_startDate)) {
                                _endDate = _startDate;
                              }
                            });
                          }),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (!_useDateRange) ...[
                        Row(
                          children: [
                            _quickDateChip('Today', today),
                            const SizedBox(width: 8),
                            _quickDateChip(
                                'Tomorrow', today.add(const Duration(days: 1))),
                            const SizedBox(width: 8),
                            _quickDateChip(
                                '+7 days', today.add(const Duration(days: 7))),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _pickerBox(_formatDate(_startDate), _pickSpecificDate),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Start date'),
                                  _pickerBox(
                                      _formatDate(_startDate), _pickStartDate),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('End date'),
                                  _pickerBox(
                                      _formatDate(_endDate), _pickEndDate),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => setState(() {
                            _endDate = _startDate.add(const Duration(days: 6));
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: AppTheme.primarySoftTint,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'Set 7-day range',
                              style: TextStyle(
                                color: AppTheme.primaryIndigo,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Category'),
                                _pickerBox(_category, _pickCategory),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Subcategory'),
                                _pickerBox(_subcategory, _pickSubcategory),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _label('Reminder'),
                      _pickerBox(_reminder, _pickReminder),
                      const SizedBox(height: 16),
                      _label('Repeat'),
                      _pickerBox(_repeat, _pickRepeat),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryIndigo,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Add task',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeChip(String label, bool active, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppTheme.primaryIndigo : AppTheme.primarySoftTint,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : AppTheme.primaryIndigo,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );

  Widget _quickDateChip(String label, DateTime target) {
    final active = _startDate.year == target.year &&
        _startDate.month == target.month &&
        _startDate.day == target.day;
    return GestureDetector(
      onTap: () => setState(() {
        _startDate = target;
        _endDate = target;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppTheme.primaryIndigo : AppTheme.primarySoftTint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : AppTheme.primaryIndigo,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            color: AppTheme.headingNavy,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _pickerBox(String value, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.inputBorder),
          ),
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppTheme.bodyText, fontSize: 15),
          ),
        ),
      );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppTheme.mutedSlate, fontSize: 15),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppTheme.primaryIndigo, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.accentRose),
        ),
      );
}