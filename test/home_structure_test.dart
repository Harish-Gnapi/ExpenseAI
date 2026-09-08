import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker/app_theme.dart';
import 'package:expense_tracker/providers/expense_provider.dart';
import 'package:expense_tracker/providers/budget_provider.dart';
import 'package:expense_tracker/screens/home_screen.dart';
import 'package:expense_tracker/screens/add_expense_screen.dart';
import 'package:expense_tracker/widgets/app_tab_frame.dart';
import 'package:expense_tracker/widgets/bottom_nav.dart';
import 'package:expense_tracker/widgets/budget_status_card.dart';
import 'package:expense_tracker/widgets/expense_card.dart';
import '../integration_test/design_reference_test.dart'
    show ReferenceExpenses, ReferenceBudget;

void main() {
  testWidgets('Home is status only and its single Add opens a bottom sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ExpenseProvider>(
            create: (_) => ReferenceExpenses(),
          ),
          ChangeNotifierProvider<BudgetProvider>(
            create: (_) => ReferenceBudget(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: Builder(
            builder: (context) => AppTabFrame(
              currentIndex: 0,
              onTab: (_) {},
              onAdd: () => showQuickExpenseEntry(context),
              body: const HomeScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BudgetStatusCard), findsOneWidget);
    expect(find.byType(ExpenseCard), findsNothing);
    for (final removed in [
      'Recent transactions',
      'View all',
      'Insights',
      'Budget',
      'Review shared expenses',
      'Start a purchase goal',
    ]) {
      expect(find.text(removed), findsNothing);
    }
    expect(find.byTooltip('Add expense'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(AddExpenseScreen), findsOneWidget);
    tester.view.viewInsets = FakeViewPadding(
      bottom: 240 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.getBottomRight(find.text('SAVE EXPENSE')).dy,
      lessThan(
        tester.view.physicalSize.height / tester.view.devicePixelRatio - 240,
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'all tab viewports end above the dock at compact size and large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final tab in [0, 1, 3, 4]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            home: AppTabFrame(
              currentIndex: tab,
              onTab: (_) {},
              onAdd: () {},
              body: ListView(
                children: List.generate(
                  50,
                  (i) => ListTile(title: Text('Row $i')),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('ExpenseAI'), findsOneWidget);
        final viewport = tester.getRect(
          find.byKey(const ValueKey('tab-viewport')),
        );
        final dock = tester.getRect(find.byType(BottomNav));
        expect(viewport.bottom, lessThanOrEqualTo(dock.top));
        await tester.drag(find.byType(ListView), const Offset(0, -1500));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byKey(const ValueKey('tab-viewport'))).bottom,
          lessThanOrEqualTo(dock.top),
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('budget progress handles unset and exceeded budgets', (
    tester,
  ) async {
    for (final budget in [0.0, 100.0]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(body: BudgetStatusCard(spent: 125, budget: budget)),
        ),
      );
      await tester.pumpAndSettle();
      final progress = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(progress.value, budget == 0 ? 0 : 1);
      expect(
        find.textContaining(
          budget == 0 ? 'No monthly budget set' : 'over budget',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
