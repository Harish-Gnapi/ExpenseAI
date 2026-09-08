import 'package:flutter/material.dart';
import '../providers/expense_provider.dart';

class SyncHealthSheet extends StatefulWidget {
  const SyncHealthSheet({super.key, required this.provider});
  final ExpenseProvider provider;
  @override
  State<SyncHealthSheet> createState() => _SyncHealthSheetState();
}

class _SyncHealthSheetState extends State<SyncHealthSheet> {
  late var _health = widget.provider.syncHealth();
  bool _retrying = false;
  String status(String value) => switch (value) {
    'auth' => 'Sign in again to resume syncing',
    'conflict' =>
      'Changed on another device. Local change preserved; reconciliation required.',
    'attention' =>
      'Automatic retries stopped. Retry after correcting the cause.',
    'offline' => 'Waiting for internet',
    _ => 'Waiting to sync',
  };
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Sync health', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          const Text(
            'Changes stay on this device until the server confirms them. Use one device for editing while multi-device reconciliation is limited.',
          ),
          const SizedBox(height: 16),
          Flexible(
            child: FutureBuilder(
              future: _health,
              builder: (context, snapshot) {
                if (snapshot.hasError)
                  return const Text(
                    'Could not read sync status. Your records have been kept.',
                  );
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final rows = snapshot.data!;
                if (rows.isEmpty) return const Text('All changes are synced.');
                return ListView(
                  shrinkWrap: true,
                  children: rows
                      .map(
                        (row) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(row.label),
                          subtitle: Text(
                            '${status(row.status)}\nWaiting since ${row.queuedAt.toLocal().toString().split('.').first}',
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _retrying
                ? null
                : () async {
                    setState(() => _retrying = true);
                    try {
                      await widget.provider.retrySync();
                    } finally {
                      if (mounted)
                        setState(() {
                          _health = widget.provider.syncHealth();
                          _retrying = false;
                        });
                    }
                  },
            child: Text(_retrying ? 'Retrying…' : 'Retry eligible changes'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    ),
  );
}
