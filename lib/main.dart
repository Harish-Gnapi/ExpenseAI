import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_theme.dart';
import 'utils/constants.dart';

import 'providers/expense_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/budget_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/custom_category_provider.dart';
import 'providers/group_provider.dart';
// V4A providers
import 'providers/goal_provider.dart';
import 'providers/app_lock_provider.dart';
import 'screens/home_screen.dart';

import 'screens/transactions_screen.dart';
import 'screens/groups_screen.dart';
import 'screens/goals_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/lock_screen.dart';
import 'services/supabase_service.dart';
import 'services/push_notification_service.dart';
import 'widgets/app_tab_frame.dart';
import 'widgets/expense_storage_gate.dart';
import 'services/diagnostics_service.dart';
import 'services/home_widget_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await SupabaseService.initialize();
  } catch (_) {
    runApp(
      MaterialApp(
        home: ExpenseStorageGate(
          error:
              'Secure sign-in storage is unavailable. Unlock your device and retry. Existing records have been kept.',
          onRetry: main,
        ),
      ),
    );
    return;
  }
  try {
    await Firebase.initializeApp();
    await DiagnosticsService.initialize();
    await PushNotificationService.initialize();
  } catch (_) {}

  FlutterError.onError = (details) {
    if (kDebugMode) FlutterError.presentError(details);
    unawaited(DiagnosticsService.record(DiagnosticCode.uncaughtFailure));
  };

  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GroupProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => BudgetProvider()),
        ChangeNotifierProvider(create: (_) => CustomCategoryProvider()),
        ChangeNotifierProvider(create: (_) => GoalProvider()),
        ChangeNotifierProvider(create: (_) => AppLockProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          final isDark = themeProvider.isDark;

          SystemChrome.setSystemUIOverlayStyle(
            SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
              systemNavigationBarColor: isDark
                  ? AppColors.background
                  : AppColors.lightBackground,
              systemNavigationBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
            ),
          );

          return MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            // Use AppTheme.of() so all 6 themes are supported.
            // themeMode forced to dark so MaterialApp always uses [theme].
            theme: AppTheme.of(themeProvider.themeId),
            themeMode: ThemeMode.system,
            // Light theme still available as fallback
            darkTheme: AppTheme.of(themeProvider.themeId),
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool? _showOnboarding;
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();

    _authSubscription = SupabaseService.client.auth.onAuthStateChange.listen((
      data,
    ) {
      if (data.session == null) {
        _resetAllProviders();
      }
    });
  }

  void _resetAllProviders() {
    if (!mounted) return;
    context.read<ExpenseProvider>().reset();
    context.read<BudgetProvider>().reset();
    context.read<GoalProvider>().reset();
    context.read<GroupProvider>().reset();
    context.read<CustomCategoryProvider>().reset();
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  Future<void> _checkOnboarding() async {
    final show = await OnboardingScreen.shouldShow();
    if (mounted) setState(() => _showOnboarding = show);
  }

  @override
  Widget build(BuildContext context) {
    if (kDebugMode &&
        const bool.fromEnvironment('DESIGN_PREVIEW', defaultValue: false)) {
      return const AppShell();
    }

    return StreamBuilder<AuthState>(
      stream: SupabaseService.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting ||
            _showOnboarding == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryStart,
                strokeWidth: 2,
              ),
            ),
          );
        }

        final session = snapshot.data?.session;
        if (session == null) return const LoginScreen();

        if (_showOnboarding == true) {
          return OnboardingScreen(
            onComplete: () => setState(() => _showOnboarding = false),
          );
        }

        return const LockScreen(child: AppShell());
      },
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late final AnimationController _pageMotion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
    value: 1,
  );
  @override
  void dispose() {
    _pageMotion.dispose();
    super.dispose();
  }

  String? _widgetSignature;

  // Home | Activity | [Add — action] | Groups | Goals
  final List<Widget> _screens = [
    const HomeScreen(),
    const TransactionsScreen(),
    kDebugMode ? const _DebugBlankTab() : const SizedBox.shrink(),
    const GroupsScreen(),
    const GoalsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final expenses = context.watch<ExpenseProvider>();
    final budget = context.watch<BudgetProvider>().totalMonthlyBudget;
    final user = SupabaseService.client.auth.currentUser?.id;
    final now = DateTime.now();
    final today = expenses.expenses
        .where(
          (e) =>
              e.date.year == now.year &&
              e.date.month == now.month &&
              e.date.day == now.day,
        )
        .fold(0.0, (sum, e) => sum + e.amount);
    final signature = '$user|$today|${expenses.monthlyTotal}|$budget';
    if (expenses.storageReady && _widgetSignature != signature) {
      _widgetSignature = signature;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          HomeWidgetService.updateWidgets(
            todaySpend: today,
            monthlySpend: expenses.monthlyTotal,
            monthlyBudget: budget,
            topCategory: '—',
            expectedUserId: user,
          ),
        );
      });
    }
    if (!expenses.storageReady &&
        !(kDebugMode && const bool.fromEnvironment('DESIGN_PREVIEW'))) {
      return ExpenseStorageGate(
        error: expenses.storageError,
        onRetry: expenses.loadData,
      );
    }
    return AppTabFrame(
      body: AnimatedBuilder(
        animation: _pageMotion,
        builder: (context, child) {
          final value = Curves.easeOutCubic.transform(_pageMotion.value);
          return Opacity(
            opacity: .65 + value * .35,
            child: Transform.translate(
              offset: Offset(0, (1 - value) * 12),
              child: child,
            ),
          );
        },
        child: IndexedStack(index: _currentIndex, children: _screens),
      ),
      currentIndex: _currentIndex,
      onTab: (index) {
        if (index == 2) return; // Add tab handled below
        if (index == _currentIndex) return;
        setState(() => _currentIndex = index);
        if (MediaQuery.disableAnimationsOf(context)) {
          _pageMotion.value = 1;
        } else {
          _pageMotion.forward(from: 0);
        }
      },
      onAdd: () => showQuickExpenseEntry(context),
    );
  }
}

class _DebugBlankTab extends StatelessWidget {
  const _DebugBlankTab();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.red,
      body: Center(
        child: Text(
          "⚠ TAB INDEX 2 RENDERED — THIS IS A BUG",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

