import 'package:flutter/material.dart';
import '../screens/settings_screen.dart';
import '../screens/add_expense_screen.dart';
import '../utils/transitions.dart';
import 'bottom_nav.dart';

Future<void> showQuickExpenseEntry(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      useSafeArea: true,
      showDragHandle: true,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: MediaQuery.removeViewInsets(
          context: sheetContext,
          removeBottom: true,
          child: const FractionallySizedBox(
            heightFactor: .92,
            child: AddExpenseScreen(),
          ),
        ),
      ),
    );

/// Shared chrome reserves the dock's complete height and clips every tab viewport.
class AppTabFrame extends StatelessWidget {
  const AppTabFrame({
    super.key,
    required this.body,
    required this.currentIndex,
    required this.onTab,
    required this.onAdd,
  });
  final Widget body;
  final int currentIndex;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: false,
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              children: [
                Image.asset(
                  'assets/icon/expenseai_logo_midnight_cobalt_transparent.png',
                  width: 32,
                  height: 32,
                  semanticLabel: 'ExpenseAI logo',
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'ExpenseAI',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 20,
                      letterSpacing: -.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Shared expenses',
                  onPressed: () => onTab(3),
                  icon: const Icon(Icons.people_outline_rounded),
                ),
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () => Navigator.push(
                    context,
                    sharedAxisRoute(const SettingsScreen()),
                  ),
                  icon: const Icon(Icons.account_circle_outlined),
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRect(key: const ValueKey('tab-viewport'), child: body),
          ),
        ],
      ),
    ),
    bottomNavigationBar: BottomNav(
      currentIndex: currentIndex,
      onTap: onTab,
      onAddTap: onAdd,
    ),
  );
}
