// ── filename: lib/main.dart ──
import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_theme.dart';
import 'utils/constants.dart';
import 'utils/transitions.dart';
import 'providers/expense_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/budget_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/custom_category_provider.dart';
import 'providers/group_provider.dart';
// V4A providers
import 'providers/goal_provider.dart';
import 'providers/emi_provider.dart';
import 'providers/tax_provider.dart';
import 'providers/app_lock_provider.dart';
import 'providers/gamification_provider.dart';
import 'providers/coach_provider.dart';
import 'screens/home_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/goals_screen.dart';
import 'screens/groups_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/lock_screen.dart';
import 'screens/coach_screen.dart';
import 'services/supabase_service.dart';
import 'services/push_notification_service.dart';
import 'services/net_worth_service.dart';
import 'widgets/bottom_nav.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  await NetWorthService.init();

  try {
    await Firebase.initializeApp();
    await PushNotificationService.initialize();
  } catch (_) {}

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
        ChangeNotifierProvider(create: (_) => EmiProvider()),
        ChangeNotifierProvider(create: (_) => TaxProvider()),
        ChangeNotifierProvider(create: (_) => AppLockProvider()),
        ChangeNotifierProvider(create: (_) => GamificationProvider()),
        ChangeNotifierProvider(create: (_) => CoachProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          final isDark = themeProvider.isDark;

          SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: isDark ? AppColors.surface : Colors.white,
            systemNavigationBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
          ));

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

    _authSubscription = SupabaseService.client.auth.onAuthStateChange.listen((data) {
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
    context.read<EmiProvider>().reset();
    context.read<TaxProvider>().reset();
    context.read<GamificationProvider>().reset();
    context.read<GroupProvider>().reset();
    context.read<CustomCategoryProvider>().reset();
    context.read<CoachProvider>().reset();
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
    return StreamBuilder<AuthState>(
      stream: SupabaseService.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting || _showOnboarding == null) {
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

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  // Home | Insights | [Add — FAB] | Coach | Goals
  final List<Widget> _screens = [
    const HomeScreen(),
    const InsightsScreen(),
    kDebugMode ? const _DebugBlankTab() : const SizedBox.shrink(),
    const CoachScreen(),
    const GoalsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 2) return; // Add tab handled below
          setState(() => _currentIndex = index);
        },
        onAddTap: () {
          Navigator.push(
            context,
            sharedAxisRoute(const AddExpenseScreen()),
          );
        },
      ),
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
