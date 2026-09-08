import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import '../widgets/fintech_heading.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/goal.dart';
import '../providers/goal_provider.dart';
import '../providers/settings_provider.dart';
import '../services/ai_service.dart';
import '../utils/constants.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen>
    with TickerProviderStateMixin {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _celebrateGoal() {
    _confettiController.play();
    HapticFeedback.heavyImpact();
  }

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<SettingsProvider>().currencySymbol;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const FintechHeading(first: 'Saving', second: 'Goals'),
            toolbarHeight: 116,
            actions: [
              IconButton(
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                onPressed: () => _showAddGoalSheet(context, currency),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Consumer<GoalProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryStart,
                    strokeWidth: 2,
                  ),
                );
              }
              if (provider.goals.isEmpty) {
                return _EmptyGoalsState(
                  onAdd: () => _showAddGoalSheet(context, currency),
                );
              }
              return RefreshIndicator(
                onRefresh: provider.load,
                color: AppColors.primaryStart,
                child: ListView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  children: [
                    _SummaryHeader(goals: provider.goals, currency: currency),
                    const SizedBox(height: 20),
                    ...provider.goals.map(
                      (goal) => _GoalCard(
                        goal: goal,
                        currency: currency,
                        onContribute: () => _showContributeSheet(
                          context,
                          goal,
                          provider,
                          currency,
                        ),
                        onDelete: () => _confirmDelete(context, goal, provider),
                        onCelebrate: _celebrateGoal,
                        onAiCoach: () =>
                            _loadAiCoaching(context, goal, provider, currency),
                        aiCoaching: provider.aiCoachingFor(goal.id),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        // ── Confetti overlay ──────────────────────────────────────────────
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              AppColors.primaryStart,
              AppColors.primaryEnd,
              Color(0xFFF59E0B),
              Color(0xFF10B981),
              Color(0xFFEF4444),
            ],
            numberOfParticles: 40,
            gravity: 0.3,
          ),
        ),
      ],
    );
  }

  Future<void> _loadAiCoaching(
    BuildContext context,
    FinancialGoal goal,
    GoalProvider provider,
    String currency,
  ) async {
    final now = DateTime.now();
    final daysLeft = goal.deadline.difference(now).inDays;
    final remaining = goal.remainingAmount;

    if (daysLeft <= 0) {
      provider.setAiCoaching(
        goal.id,
        '⚠️ This goal is overdue. Consider extending the deadline or increasing contributions.',
      );
      return;
    }

    final monthlySavingsNeeded = remaining / (daysLeft / 30.0);
    final dailySavingsNeeded = remaining / daysLeft;

    final prompt =
        '''
You are a friendly financial coach. A user has this savings goal:
- Goal: "${goal.title}"
- Target: $currency${goal.targetAmount.toStringAsFixed(0)}
- Saved so far: $currency${goal.currentAmount.toStringAsFixed(0)} (${(goal.progressPercent * 100).toInt()}%)
- Remaining: $currency${remaining.toStringAsFixed(0)}
- Deadline: ${DateFormat('d MMM yyyy').format(goal.deadline)} ($daysLeft days left)
- Monthly savings needed: $currency${monthlySavingsNeeded.toStringAsFixed(0)}
- Daily savings needed: $currency${dailySavingsNeeded.toStringAsFixed(0)}

Give a SHORT (2-3 sentences) motivational coaching message. Include specific numbers. Be concise and friendly.
''';

    provider.setAiCoaching(goal.id, '⏳ Getting AI advice...');
    try {
      final advice = await AIService.generateText(prompt);
      provider.setAiCoaching(
        goal.id,
        advice ?? 'Keep going! You\'re making progress.',
      );
    } catch (_) {
      provider.setAiCoaching(
        goal.id,
        'Save $currency${monthlySavingsNeeded.toStringAsFixed(0)}/month or $currency${dailySavingsNeeded.toStringAsFixed(0)}/day to hit your goal on time!',
      );
    }
  }

  void _showAddGoalSheet(BuildContext context, String currency) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddGoalSheet(currency: currency),
    );
  }

  void _showContributeSheet(
    BuildContext context,
    FinancialGoal goal,
    GoalProvider provider,
    String currency,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContributeSheet(
        goal: goal,
        currency: currency,
        onContribute: (amount, note) async {
          final wasComplete = goal.isCompleted;
          final ok = await provider.addContribution(
            goalId: goal.id,
            amount: amount,
            note: note,
          );
          if (ok && !wasComplete) {
            final updated = provider.goals.firstWhere((g) => g.id == goal.id);
            if (updated.progressPercent >= 1.0) {
              _celebrateGoal();
            }
          }
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    FinancialGoal goal,
    GoalProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return AlertDialog(
          backgroundColor: cs.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Delete Goal?',
            style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Are you sure you want to delete "${goal.title}"? All contributions will also be deleted.',
            style: TextStyle(color: cs.onSurface.withOpacity(0.6)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await provider.deleteGoal(goal.id);
    }
  }
}

// ── Summary header ─────────────────────────────────────────────────────────

class _SummaryHeader extends StatelessWidget {
  final List<FinancialGoal> goals;
  final String currency;
  const _SummaryHeader({required this.goals, required this.currency});

  @override
  Widget build(BuildContext context) {
    final active = goals.where((g) => !g.isCompleted).length;
    final completed = goals.where((g) => g.isCompleted).length;
    final totalTarget = goals.fold<double>(0, (s, g) => s + g.targetAmount);
    final totalSaved = goals.fold<double>(0, (s, g) => s + g.currentAmount);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryStart.withOpacity(0.25),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'GOALS OVERVIEW',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$currency${totalSaved.toStringAsFixed(0)} / $currency${totalTarget.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: totalTarget > 0
                  ? (totalSaved / totalTarget).clamp(0.0, 1.0)
                  : 0,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Chip(label: '$active Active', icon: Icons.flag_rounded),
              const SizedBox(width: 8),
              _Chip(label: '$completed Done', icon: Icons.check_circle_rounded),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _Chip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 12),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Goal card ──────────────────────────────────────────────────────────────

class _GoalCard extends StatefulWidget {
  final FinancialGoal goal;
  final String currency;
  final VoidCallback onContribute;
  final VoidCallback onDelete;
  final VoidCallback onCelebrate;
  final VoidCallback onAiCoach;
  final String? aiCoaching;

  const _GoalCard({
    required this.goal,
    required this.currency,
    required this.onContribute,
    required this.onDelete,
    required this.onCelebrate,
    required this.onAiCoach,
    this.aiCoaching,
  });

  @override
  State<_GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends State<_GoalCard> with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late Animation<double> _progressAnim;
  bool _expanded = false;

  AnimationController? _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _slide = Tween<Offset>(
      begin: const Offset(0.06, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    _progressAnim = Tween<double>(begin: 0, end: widget.goal.progressPercent)
        .animate(
          CurvedAnimation(
            parent: _ctrl,
            curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _ctrl.forward();

    // Shimmer effect if goal is close to completion (>=85%)
    if (widget.goal.progressPercent >= 0.85 && !widget.goal.isCompleted) {
      _shimmerCtrl = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2),
      )..repeat();
    }

    if (widget.goal.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onCelebrate());
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _shimmerCtrl?.dispose();
    super.dispose();
  }

  Color get _goalColor {
    try {
      return Color(int.parse('FF${widget.goal.colorHex}', radix: 16));
    } catch (_) {
      return AppColors.primaryStart;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final goal = widget.goal;
    final daysLeft = goal.daysRemaining;
    final pct = (goal.progressPercent * 100).toInt();

    String targetSpeedText = '';
    if (!goal.isCompleted && daysLeft > 0) {
      final remaining = goal.remainingAmount;
      if (goal.frequency == 'weekly') {
        final weeksLeft = daysLeft / 7.0;
        final weeklyRate = remaining / (weeksLeft > 0 ? weeksLeft : 1.0);
        targetSpeedText =
            'Target: ${widget.currency}${weeklyRate.toStringAsFixed(0)} / week';
      } else {
        final monthsLeft = daysLeft / 30.0;
        final monthlyRate = remaining / (monthsLeft > 0 ? monthsLeft : 1.0);
        targetSpeedText =
            'Target: ${widget.currency}${monthlyRate.toStringAsFixed(0)} / month';
      }
    }

    Widget progressWidget = AnimatedBuilder(
      animation: _progressAnim,
      builder: (_, __) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: _progressAnim.value,
          minHeight: 8,
          backgroundColor: _goalColor.withOpacity(0.1),
          valueColor: AlwaysStoppedAnimation<Color>(_goalColor),
        ),
      ),
    );

    // Apply shimmering overlay if close to 100%
    if (_shimmerCtrl != null) {
      progressWidget = AnimatedBuilder(
        animation: _shimmerCtrl!,
        builder: (context, child) {
          final val = _shimmerCtrl!.value;
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              return LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.0),
                  Colors.white.withOpacity(0.4),
                  Colors.white.withOpacity(0.0),
                ],
                stops: [
                  (val - 0.25).clamp(0.0, 1.0),
                  val,
                  (val + 0.25).clamp(0.0, 1.0),
                ],
              ).createShader(bounds);
            },
            child: child,
          );
        },
        child: progressWidget,
      );
    }

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: cs.surface.withOpacity(0.8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: goal.isCompleted
                  ? _goalColor.withOpacity(0.5)
                  : cs.outline.withOpacity(isDark ? 0.2 : 0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.03 : 0.01),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────────────
              InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _expanded = !_expanded);
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _goalColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _iconFromName(goal.iconName),
                          color: _goalColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    goal.title,
                                    style: TextStyle(
                                      color: cs.onSurface,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (goal.isCompleted)
                                  const Text(
                                    '🎉',
                                    style: TextStyle(fontSize: 16),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              goal.isCompleted
                                  ? 'Goal completed!'
                                  : daysLeft <= 0
                                  ? 'Overdue'
                                  : '$daysLeft days left • ${DateFormat('d MMM').format(goal.deadline)}',
                              style: TextStyle(
                                color: daysLeft <= 0 && !goal.isCompleted
                                    ? AppColors.accent
                                    : cs.onSurface.withOpacity(0.5),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (targetSpeedText.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _goalColor.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: _goalColor.withOpacity(0.15),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          goal.frequency == 'weekly'
                                              ? Icons.rotate_right_rounded
                                              : Icons.calendar_today_rounded,
                                          size: 10,
                                          color: _goalColor,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          targetSpeedText,
                                          style: TextStyle(
                                            color: _goalColor,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${widget.currency}${goal.currentAmount.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: _goalColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '/ ${widget.currency}${goal.targetAmount.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: cs.onSurface.withOpacity(0.4),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ── Progress bar ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    progressWidget,
                    const SizedBox(height: 6),
                    Text(
                      '$pct% saved',
                      style: TextStyle(
                        color: cs.onSurface.withOpacity(0.45),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Expanded section ─────────────────────────────────────────
              if (_expanded) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: _ActionButton(
                              icon: Icons.add_rounded,
                              label: 'Contribute',
                              color: _goalColor,
                              onTap: widget.onContribute,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ActionButton(
                              icon: Icons.psychology_rounded,
                              label: 'AI Coach',
                              color: AppColors.primaryEnd,
                              onTap: widget.onAiCoach,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _ActionButton(
                            icon: Icons.delete_outline_rounded,
                            label: '',
                            color: AppColors.accent,
                            onTap: widget.onDelete,
                            iconOnly: true,
                          ),
                        ],
                      ),

                      // AI coaching
                      if (widget.aiCoaching != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primaryStart.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.primaryStart.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('🤖 ', style: TextStyle(fontSize: 14)),
                              Expanded(
                                child: Text(
                                  widget.aiCoaching!,
                                  style: TextStyle(
                                    color: cs.onSurface.withOpacity(0.85),
                                    fontSize: 13,
                                    height: 1.45,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFromName(String name) {
    const map = {
      'savings': Icons.savings_rounded,
      'home': Icons.home_rounded,
      'car': Icons.directions_car_rounded,
      'school': Icons.school_rounded,
      'flight': Icons.flight_rounded,
      'health': Icons.favorite_rounded,
      'shopping': Icons.shopping_bag_rounded,
      'business': Icons.business_center_rounded,
      'emergency': Icons.emergency_rounded,
      'phone': Icons.phone_android_rounded,
    };
    return map[name] ?? Icons.savings_rounded;
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool iconOnly;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.iconOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: 10,
          horizontal: iconOnly ? 12 : 16,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            if (!iconOnly && label.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Add goal bottom sheet ──────────────────────────────────────────────────

class _AddGoalSheet extends StatefulWidget {
  final String currency;
  const _AddGoalSheet({required this.currency});

  @override
  State<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends State<_AddGoalSheet> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  DateTime _deadline = DateTime.now().add(const Duration(days: 180));
  String _selectedIcon = 'savings';
  String _selectedColor = '7C3AED';
  String _selectedFrequency = 'monthly';
  bool _isSaving = false;

  static const _icons = [
    ('savings', Icons.savings_rounded),
    ('home', Icons.home_rounded),
    ('car', Icons.directions_car_rounded),
    ('school', Icons.school_rounded),
    ('flight', Icons.flight_rounded),
    ('health', Icons.favorite_rounded),
    ('shopping', Icons.shopping_bag_rounded),
    ('business', Icons.business_center_rounded),
    ('emergency', Icons.emergency_rounded),
    ('phone', Icons.phone_android_rounded),
  ];

  static const _colors = [
    '7C3AED',
    '06B6D4',
    'EF4444',
    '10B981',
    'F59E0B',
    '8B5CF6',
    'EC4899',
    '3B82F6',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', ''));
    if (amount == null || amount <= 0) return;

    setState(() => _isSaving = true);
    final provider = context.read<GoalProvider>();
    await provider.addGoal(
      FinancialGoal(
        id: '',
        userId: '',
        title: _titleCtrl.text.trim(),
        targetAmount: amount,
        currentAmount: 0,
        deadline: _deadline,
        iconName: _selectedIcon,
        colorHex: _selectedColor,
        createdAt: DateTime.now(),
        frequency: _selectedFrequency,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottom),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outline.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'New Goal',
              style: TextStyle(
                color: cs.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),

            // Title
            _TextField(
              controller: _titleCtrl,
              label: 'Goal title',
              hint: 'e.g. Emergency Fund',
            ),
            const SizedBox(height: 14),

            // Amount
            _TextField(
              controller: _amountCtrl,
              label: 'Target amount (${widget.currency})',
              hint: 'e.g. 50000',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),

            // Deadline
            Text(
              'Deadline',
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.6),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _deadline,
                  firstDate: DateTime.now().add(const Duration(days: 1)),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                );
                if (picked != null) {
                  setState(() => _deadline = picked);
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: cs.onSurface.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: cs.onSurface.withOpacity(0.5),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('d MMMM yyyy').format(_deadline),
                      style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Tracking Frequency (Weekly vs Monthly)
            Text(
              'Track Money Saved By',
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.6),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: cs.onSurface.withOpacity(0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.onSurface.withOpacity(0.06)),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedFrequency = 'weekly');
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedFrequency == 'weekly'
                              ? AppColors.primaryStart
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _selectedFrequency == 'weekly'
                              ? [
                                  BoxShadow(
                                    color: AppColors.primaryStart.withOpacity(
                                      0.3,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            'Week',
                            style: TextStyle(
                              color: _selectedFrequency == 'weekly'
                                  ? Colors.white
                                  : cs.onSurface.withOpacity(0.7),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedFrequency = 'monthly');
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedFrequency == 'monthly'
                              ? AppColors.primaryStart
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _selectedFrequency == 'monthly'
                              ? [
                                  BoxShadow(
                                    color: AppColors.primaryStart.withOpacity(
                                      0.3,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            'Month',
                            style: TextStyle(
                              color: _selectedFrequency == 'monthly'
                                  ? Colors.white
                                  : cs.onSurface.withOpacity(0.7),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Icon picker
            Text(
              'Icon',
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.6),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _icons.map((e) {
                final selected = e.$1 == _selectedIcon;
                return InkWell(
                  onTap: () => setState(() => _selectedIcon = e.$1),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primaryStart.withOpacity(0.15)
                          : cs.onSurface.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(10),
                      border: selected
                          ? Border.all(color: AppColors.primaryStart, width: 2)
                          : null,
                    ),
                    child: Icon(
                      e.$2,
                      color: selected
                          ? AppColors.primaryStart
                          : cs.onSurface.withOpacity(0.5),
                      size: 20,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Color picker
            Text(
              'Color',
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.6),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _colors.map((hex) {
                final color = Color(int.parse('FF$hex', radix: 16));
                final selected = hex == _selectedColor;
                return InkWell(
                  onTap: () => setState(() => _selectedColor = hex),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: cs.onSurface, width: 3)
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryStart,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Create Goal',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Contribute sheet ───────────────────────────────────────────────────────

class _ContributeSheet extends StatefulWidget {
  final FinancialGoal goal;
  final String currency;
  final Future<void> Function(double amount, String? note) onContribute;

  const _ContributeSheet({
    required this.goal,
    required this.currency,
    required this.onContribute,
  });

  @override
  State<_ContributeSheet> createState() => _ContributeSheetState();
}

class _ContributeSheetState extends State<_ContributeSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', ''));
    if (amount == null || amount <= 0) return;
    setState(() => _isSaving = true);
    await widget.onContribute(
      amount,
      _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottom),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outline.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Add Contribution',
            style: TextStyle(
              color: cs.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            widget.goal.title,
            style: TextStyle(
              color: cs.onSurface.withOpacity(0.5),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          _TextField(
            controller: _amountCtrl,
            label: 'Amount (${widget.currency})',
            hint: '0',
            keyboardType: TextInputType.number,
            autofocus: true,
          ),
          const SizedBox(height: 12),
          _TextField(
            controller: _noteCtrl,
            label: 'Note (optional)',
            hint: 'e.g. Monthly savings transfer',
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryStart,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Save',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────────────

class _EmptyGoalsState extends StatefulWidget {
  final VoidCallback onAdd;
  const _EmptyGoalsState({required this.onAdd});

  @override
  State<_EmptyGoalsState> createState() => _EmptyGoalsStateState();
}

class _EmptyGoalsStateState extends State<_EmptyGoalsState>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatCtrl;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(
      begin: 0.0,
      end: 12.0,
    ).animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _floatAnim,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, -_floatAnim.value),
                child: child,
              );
            },
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryStart.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.savings_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No goals yet',
            style: TextStyle(
              color: cs.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Set a savings goal and track\nyour progress towards it.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: cs.onSurface.withOpacity(0.5),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: widget.onAdd,
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text(
              'Create First Goal',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryStart,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared text field ──────────────────────────────────────────────────────

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final bool autofocus;

  const _TextField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: cs.onSurface.withOpacity(0.6),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          autofocus: autofocus,
          style: TextStyle(
            color: cs.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: cs.onSurface.withOpacity(0.35),
              fontWeight: FontWeight.w500,
            ),
            filled: true,
            fillColor: cs.onSurface.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}
