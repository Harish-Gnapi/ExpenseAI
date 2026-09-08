import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/budget_provider.dart';
import '../utils/constants.dart';

/// 3-screen onboarding flow shown only on first launch.
/// Stores completion flag in SharedPreferences ('onboarding_done').
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();

  static Future<bool> shouldShow() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool('onboarding_done') ?? false);
  }
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _pageCtrl = PageController();
  final _budgetCtrl = TextEditingController();
  final FocusNode _budgetFocusNode = FocusNode();
  int _currentPage = 0;
  bool _isCompleting = false;
  String? _budgetError;

  static const _totalPages = 3;

  late List<AnimationController> _pageAnimCtrls;

  @override
  void initState() {
    super.initState();
    _budgetFocusNode.addListener(() => setState(() {}));

    _pageAnimCtrls = List.generate(
      _totalPages,
      (_) => AnimationController(
          vsync: this, duration: const Duration(milliseconds: 1000)),
    );

    _pageAnimCtrls[0].forward();

    // Trigger frame updates for PageView parallax when controller is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pageCtrl.addListener(() {
        setState(() {});
      });
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _budgetCtrl.dispose();
    _budgetFocusNode.dispose();
    for (final c in _pageAnimCtrls) c.dispose();
    super.dispose();
  }

  Future<void> _markComplete({bool saveBudget = true}) async {
    if (_isCompleting) return;

    final normalized = _budgetCtrl.text.trim().replaceAll(',', '');
    final budget = normalized.isEmpty ? null : double.tryParse(normalized);
    if (saveBudget &&
        normalized.isNotEmpty &&
        (budget == null || budget <= 0)) {
      setState(() {
        _budgetError = 'Enter a valid monthly budget greater than zero.';
        _currentPage = 1;
      });
      await _pageCtrl.animateToPage(
        1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    setState(() {
      _isCompleting = true;
      _budgetError = null;
    });

    if (saveBudget && budget != null) {
      final saved =
          await context.read<BudgetProvider>().setOverallBudget(budget);
      if (!saved) {
        if (!mounted) return;
        setState(() => _isCompleting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your budget could not be saved. Check your connection or skip for now.',
            ),
          ),
        );
        return;
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) widget.onComplete();
  }

  void _next() {
    if (_currentPage < _totalPages - 1) {
      _pageCtrl.nextPage(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOutCubic);
    } else {
      _markComplete();
    }
  }

  Widget _buildParallaxItem({
    required int pageIndex,
    required Widget child,
  }) {
    double offset = 0.0;
    if (_pageCtrl.hasClients && _pageCtrl.position.haveDimensions) {
      final page = _pageCtrl.page ?? 0.0;
      offset = (page - pageIndex) * 70.0; // Parallax translation speed
    }
    return Transform.translate(
      offset: Offset(offset, 0.0),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // ── Pages ────────────────────────────────────────────────────
          PageView(
            controller: _pageCtrl,
            onPageChanged: (i) {
              setState(() => _currentPage = i);
              _pageAnimCtrls[i].forward(from: 0);
            },
            children: [
              _buildWelcomePage(cs),
              _buildBudgetPage(cs),
              _buildNotifPage(cs),
            ],
          ),

          // ── Skip button ──────────────────────────────────────────────
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: TextButton(
                  onPressed: _isCompleting
                      ? null
                      : () => _markComplete(saveBudget: false),
                  child: Text('Skip',
                      style: TextStyle(
                          color: cs.onSurface.withOpacity(0.4),
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),

          // ── Bottom controls ──────────────────────────────────────────
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Dot indicators with premium glowing shadow
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_totalPages, (i) {
                        final isActive = _currentPage == i;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            gradient:
                                isActive ? AppColors.primaryGradient : null,
                            color: isActive
                                ? null
                                : cs.onSurface.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: isActive
                                ? [
                                    BoxShadow(
                                      color: AppColors.primaryStart
                                          .withOpacity(0.35),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : [],
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                    // CTA
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isCompleting ? null : _next,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryStart.withOpacity(0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Container(
                            alignment: Alignment.center,
                            child: _isCompleting
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _currentPage == _totalPages - 1
                                        ? 'Get Started'
                                        : 'Continue',
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.5,
                                        color: Colors.white),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Page 1: Welcome ──────────────────────────────────────────────────────

  Widget _buildWelcomePage(ColorScheme cs) {
    final ctrl = _pageAnimCtrls[0];

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 160),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildParallaxItem(
            pageIndex: 0,
            child: StaggeredEntrance(
              pageIndex: 0,
              itemIndex: 0,
              controller: ctrl,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryStart.withOpacity(0.35),
                      blurRadius: 40,
                      spreadRadius: -5,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: const Icon(Icons.account_balance_wallet_rounded,
                    color: Colors.white, size: 48),
              ),
            ),
          ),
          const SizedBox(height: 40),
          StaggeredEntrance(
            pageIndex: 0,
            itemIndex: 1,
            controller: ctrl,
            child: ShaderMask(
              shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
              child: const Text(
                'Welcome to\nExpenseAI',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -1,
                    height: 1.25),
              ),
            ),
          ),
          const SizedBox(height: 16),
          StaggeredEntrance(
            pageIndex: 0,
            itemIndex: 2,
            controller: ctrl,
            child: Text(
              'Smart spending tracking with\nAI-powered insights',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: cs.onSurface.withOpacity(0.55),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.55),
            ),
          ),
          const SizedBox(height: 40),
          StaggeredEntrance(
            pageIndex: 0,
            itemIndex: 3,
            controller: ctrl,
            child: _bullet('🤖', 'AI expense categorization', cs),
          ),
          const SizedBox(height: 14),
          StaggeredEntrance(
            pageIndex: 0,
            itemIndex: 4,
            controller: ctrl,
            child: _bullet('📊', 'Smart budget suggestions', cs),
          ),
          const SizedBox(height: 14),
          StaggeredEntrance(
            pageIndex: 0,
            itemIndex: 5,
            controller: ctrl,
            child: _bullet('🔔', 'Auto-track from notifications', cs),
          ),
        ],
      ),
    );
  }

  // ── Page 2: Monthly Budget ───────────────────────────────────────────────

  Widget _buildBudgetPage(ColorScheme cs) {
    final ctrl = _pageAnimCtrls[1];
    final isFocused = _budgetFocusNode.hasFocus;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 90, 32, 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildParallaxItem(
            pageIndex: 1,
            child: StaggeredEntrance(
              pageIndex: 1,
              itemIndex: 0,
              controller: ctrl,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.accentAlt.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(Icons.savings_rounded,
                    color: AppColors.accentAlt, size: 36),
              ),
            ),
          ),
          const SizedBox(height: 32),
          StaggeredEntrance(
            pageIndex: 1,
            itemIndex: 1,
            controller: ctrl,
            child: Text('Set Your\nMonthly Budget',
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    height: 1.25)),
          ),
          const SizedBox(height: 12),
          StaggeredEntrance(
            pageIndex: 1,
            itemIndex: 2,
            controller: ctrl,
            child: Text(
              'Helps us track spending and alert you before you overspend.',
              style: TextStyle(
                  color: cs.onSurface.withOpacity(0.5),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.5),
            ),
          ),
          const SizedBox(height: 36),
          StaggeredEntrance(
            pageIndex: 1,
            itemIndex: 3,
            controller: ctrl,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.surface.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isFocused
                      ? AppColors.accentAlt.withOpacity(0.5)
                      : cs.outline.withOpacity(0.12),
                ),
                boxShadow: isFocused
                    ? [
                        BoxShadow(
                          color: AppColors.accentAlt.withOpacity(0.15),
                          blurRadius: 15,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Monthly limit',
                      style: TextStyle(
                          color: cs.onSurface.withOpacity(0.45),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5)),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.goldGradient.createShader(b),
                        child: const Text('₹',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                                height: 1.4)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _budgetCtrl,
                          focusNode: _budgetFocusNode,
                          keyboardType: TextInputType.number,
                          style: TextStyle(
                              color: cs.onSurface,
                              fontSize: 34,
                              fontWeight: FontWeight.w900),
                          decoration: InputDecoration(
                            errorText: _budgetError,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintText: '20,000',
                            hintStyle: TextStyle(
                                color: cs.onSurface.withOpacity(0.2),
                                fontSize: 34,
                                fontWeight: FontWeight.w900),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          StaggeredEntrance(
            pageIndex: 1,
            itemIndex: 4,
            controller: ctrl,
            child: Text('You can set per-category budgets later in Settings.',
                style: TextStyle(
                    color: cs.onSurface.withOpacity(0.38),
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  // ── Page 3: Notifications ────────────────────────────────────────────────

  Widget _buildNotifPage(ColorScheme cs) {
    final ctrl = _pageAnimCtrls[2];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 90, 32, 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildParallaxItem(
            pageIndex: 2,
            child: StaggeredEntrance(
              pageIndex: 2,
              itemIndex: 0,
              controller: ctrl,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(Icons.notifications_active_rounded,
                    color: AppColors.success, size: 36),
              ),
            ),
          ),
          const SizedBox(height: 32),
          StaggeredEntrance(
            pageIndex: 2,
            itemIndex: 1,
            controller: ctrl,
            child: Text('Auto-Track\nExpenses',
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    height: 1.25)),
          ),
          const SizedBox(height: 12),
          StaggeredEntrance(
            pageIndex: 2,
            itemIndex: 2,
            controller: ctrl,
            child: Text(
              'Enable notification access to automatically detect and log UPI & bank transactions.',
              style: TextStyle(
                  color: cs.onSurface.withOpacity(0.5),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.5),
            ),
          ),
          const SizedBox(height: 36),
          StaggeredEntrance(
            pageIndex: 2,
            itemIndex: 3,
            controller: ctrl,
            child: _notifRow(Icons.bolt_rounded, AppColors.accentAlt,
                'Instant Detection', 'Captured the moment payment happens', cs),
          ),
          const SizedBox(height: 16),
          StaggeredEntrance(
            pageIndex: 2,
            itemIndex: 4,
            controller: ctrl,
            child: _notifRow(Icons.privacy_tip_rounded, AppColors.primaryStart,
                'Private & Secure', 'Only payment notifications processed', cs),
          ),
          const SizedBox(height: 16),
          StaggeredEntrance(
            pageIndex: 2,
            itemIndex: 5,
            controller: ctrl,
            child: _notifRow(Icons.category_rounded, AppColors.primaryEnd,
                'Auto-Categorized', 'Merchants matched to categories', cs),
          ),
          const SizedBox(height: 28),
          StaggeredEntrance(
            pageIndex: 2,
            itemIndex: 6,
            controller: ctrl,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.success.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.success, size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'After "Get Started", grant notification access in your device Settings.',
                      style: TextStyle(
                          color: cs.onSurface.withOpacity(0.65),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Widget _bullet(String emoji, String label, ColorScheme cs) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Text(label,
            style: TextStyle(
                color: cs.onSurface.withOpacity(0.75),
                fontSize: 15,
                fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _notifRow(IconData icon, Color color, String title, String subtitle,
      ColorScheme cs) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyle(
                      color: cs.onSurface.withOpacity(0.45),
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Staggered Entrance Animation helper widget ───────────────────────────────

class StaggeredEntrance extends StatelessWidget {
  final int pageIndex;
  final int itemIndex;
  final AnimationController controller;
  final Widget child;

  const StaggeredEntrance({
    super.key,
    required this.pageIndex,
    required this.itemIndex,
    required this.controller,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final start = (itemIndex * 0.1).clamp(0.0, 1.0);
    final end = (start + 0.65).clamp(0.0, 1.0);

    final fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: Interval(start, end, curve: Curves.easeOut),
      ),
    );

    final slide =
        Tween<Offset>(begin: const Offset(0.0, 0.12), end: Offset.zero).animate(
      CurvedAnimation(
        parent: controller,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      ),
    );

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: child,
      ),
    );
  }
}
