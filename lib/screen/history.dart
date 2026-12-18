import 'package:flutter/material.dart';
import 'package:taskly/theme/theme.dart';

class HistoryTab extends StatelessWidget {
  const HistoryTab({
    super.key,
    required this.history,
  });

  final List<String> history;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
        ],
      ),
    );
  }
}