import 'package:flutter/material.dart';

/// Keeps unavailable financial records from looking like an empty ledger.
class ExpenseStorageGate extends StatelessWidget {
  const ExpenseStorageGate({
    super.key,
    required this.error,
    required this.onRetry,
  });
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error == null)
                  const CircularProgressIndicator()
                else
                  Icon(
                    Icons.lock_outline,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                const SizedBox(height: 24),
                Text(
                  error == null
                      ? 'Opening your saved records'
                      : 'Your records need attention',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  error ??
                      'Please wait while we prepare your secure expense storage.',
                  textAlign: TextAlign.center,
                ),
                if (error != null) ...[
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Do not uninstall or clear app data to fix this. Changes that have not synced may only exist on this device.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
