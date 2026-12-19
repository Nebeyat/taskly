import 'package:flutter/material.dart';
import 'package:taskly/theme/theme.dart';

class HistoryTab extends StatelessWidget {
  const HistoryTab({
    super.key,
    required this.history,
    required this.onBack,
  });

  final List<String> history;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                'History',
                style: TextStyle(
                  color: AppTheme.headingNavy,
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: history.isEmpty
                  ? const Center(
                      child: Text(
                        'No task history yet',
                        style: TextStyle(color: AppTheme.mutedSlate),
                      ),
                    )
                  : ListView.builder(
                      itemCount: history.length,
                      itemBuilder: (_, i) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.history_rounded,
                          color: AppTheme.primaryIndigo,
                        ),
                        title: Text(history[i]),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}