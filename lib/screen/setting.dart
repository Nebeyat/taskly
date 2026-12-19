import 'package:flutter/material.dart';
import 'package:taskly/theme/theme.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({
    super.key,
    required this.signedInEmail,
    required this.categories,
    required this.onAddCategory,
    required this.onAddSubcategory,
    required this.onSignOut,
    required this.onBack,
  });

  final String signedInEmail;
  final Map<String, List<String>> categories;
  final ValueChanged<String> onAddCategory;
  final void Function(String category, String subcategory) onAddSubcategory;
  final VoidCallback onSignOut;
  final VoidCallback onBack;

  Future<void> _showAddDialog(
    BuildContext context, {
    required String title,
    required String hint,
    required ValueChanged<String> onSave,
  }) async {
    final c = TextEditingController();
    final value = await showDialog<String>(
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
              final text = c.text.trim();
              if (text.isNotEmpty) Navigator.of(ctx).pop(text);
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
    if (value != null) onSave(value);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 20, 24),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(
                Icons.chevron_left_rounded,
                size: 28,
                color: AppTheme.headingNavy,
              ),
            ),
            const Text(
              'Settings',
              style: TextStyle(
                color: AppTheme.headingNavy,
                fontWeight: FontWeight.w800,
                fontSize: 28,
              ),
            ),
          ],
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
                style: TextStyle(color: AppTheme.mutedSlate, fontSize: 12),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Categories & Subcategories',
              style: TextStyle(
                color: AppTheme.headingNavy,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: () => _showAddDialog(
                context,
                title: 'New Category',
                hint: 'e.g. Study',
                onSave: onAddCategory,
              ),
              child: const Text('+ Category'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final entry in categories.entries)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(
                        color: AppTheme.headingNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _showAddDialog(
                        context,
                        title: 'New Subcategory (${entry.key})',
                        hint: 'e.g. Reports',
                        onSave: (sub) => onAddSubcategory(entry.key, sub),
                      ),
                      child: const Text('+ Subcategory'),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final sub in entry.value)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primarySoftTint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          sub,
                          style: const TextStyle(
                            color: AppTheme.primaryIndigo,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton(
            onPressed: onSignOut,
            child: const Text('Sign out'),
          ),
        ),
      ],
    );
  }
}