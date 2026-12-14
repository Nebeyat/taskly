import 'package:flutter/material.dart';
import 'package:taskly/theme/theme.dart';

class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.description,
    required this.dueDate,
    required this.category,
    required this.reminder,
    required this.repeat,
  });

  final String title;
  final String description;
  final DateTime dueDate;
  final String category;
  final String reminder;
  final String repeat;
}

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  String _category = 'Work';
  String _reminder = '30 minutes before';
  String _repeat = 'Does not repeat';

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}, ${date.year}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  Future<void> _pickOption({
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.headingNavy,
                ),
              ),
            ),
            for (final option in options)
              ListTile(
                title: Text(option),
                trailing: option == current
                    ? const Icon(Icons.check_rounded,
                        color: AppTheme.primaryIndigo)
                    : null,
                onTap: () => Navigator.of(context).pop(option),
              ),
          ],
        ),
      ),
    );
    if (result != null && mounted) onSelected(result);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      TaskDraft(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dueDate: _dueDate,
        category: _category,
        reminder: _reminder,
        repeat: _repeat,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      size: 28,
                      color: AppTheme.headingNavy,
                    ),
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
                      _label('Due date'),
                      _pickerBox(_formatDate(_dueDate), _pickDate),
                      const SizedBox(height: 16),
                      _label('Category'),
                      _pickerBox(
                        _category,
                        () => _pickOption(
                          title: 'Category',
                          options: const [
                            'Work',
                            'Work / Backend',
                            'Work / Mobile',
                            'Personal',
                          ],
                          current: _category,
                          onSelected: (v) => setState(() => _category = v),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _label('Reminder'),
                      _pickerBox(
                        _reminder,
                        () => _pickOption(
                          title: 'Reminder',
                          options: const [
                            'No reminder',
                            'At due time',
                            '15 minutes before',
                            '30 minutes before',
                            '1 hour before',
                          ],
                          current: _reminder,
                          onSelected: (v) => setState(() => _reminder = v),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _label('Repeat'),
                      _pickerBox(
                        _repeat,
                        () => _pickOption(
                          title: 'Repeat',
                          options: const [
                            'Does not repeat',
                            'Daily',
                            'Weekly',
                            'Monthly',
                          ],
                          current: _repeat,
                          onSelected: (v) => setState(() => _repeat = v),
                        ),
                      ),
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