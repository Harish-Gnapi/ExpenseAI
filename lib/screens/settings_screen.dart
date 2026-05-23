import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/budget_provider.dart';
import '../providers/app_lock_provider.dart';
import '../services/csv_export_service.dart';
import '../services/pdf_report_service.dart';
import '../services/app_lock_service.dart';
import '../services/supabase_service.dart';
import '../utils/constants.dart';
import 'budget_screen.dart';
import 'emi_screen.dart';
import 'tax_screen.dart';
import 'categories_screen.dart';
import 'lock_screen.dart';
import 'achievements_screen.dart';
import 'split_bill_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isExporting = false;
  bool _isExportingPdf = false;
  bool _isSigningOut = false;

  Future<void> _generatePdfReport() async {
    setState(() => _isExportingPdf = true);
    try {
      final expenses = context.read<ExpenseProvider>().expenses;
      if (expenses.isEmpty) {
        _showSnack('No expenses to report', isError: true);
        return;
      }
      final budgets = context.read<BudgetProvider>().budgets;
      final now = DateTime.now();
      await PdfReportService.generateAndShare(
        expenses: expenses,
        budgets: budgets,
        month: now.month,
        year: now.year,
        currency: context.read<SettingsProvider>().currencySymbol,
        healthScore: 75,
      );
    } catch (e) {
      if (mounted) _showSnack('PDF failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isExportingPdf = false);
    }
  }

  Future<void> _exportCsv() async {
    setState(() => _isExporting = true);
    try {
      final expenses = context.read<ExpenseProvider>().expenses;
      if (expenses.isEmpty) {
        _showSnack('No expenses to export', isError: true);
        return;
      }
      final path = await CsvExportService.export(expenses);
      if (mounted) _showSnack('Saved to $path');
    } catch (e) {
      if (mounted) _showSnack('Export failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return AlertDialog(
          backgroundColor: cs.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Sign out?',
              style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.w700)),
          content: Text('You will be returned to the login screen.',
              style: TextStyle(
                  color: cs.onSurface.withOpacity(0.6), fontSize: 13)),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          actions: [
            Row(children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  style: TextButton.styleFrom(
                    backgroundColor: cs.onSurface.withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text('Cancel',
                      style: TextStyle(
                          color: cs.onSurface.withOpacity(0.6),
                          fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.accent.withOpacity(0.15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Sign out',
                      style: TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            ]),
          ],
        );
      },
    );

    if (confirmed != true) return;
    setState(() => _isSigningOut = true);
    try {
      await SupabaseService.client.auth.signOut();
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500)),
      backgroundColor: isError ? AppColors.accent : AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cs.outline.withOpacity(0.4)),
            ),
            child: Icon(Icons.arrow_back_ios_new_rounded,
                color: cs.onSurface.withOpacity(0.6), size: 14),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Settings',
            style: TextStyle(
                color: cs.onSurface,
                fontSize: 17,
                fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          // ── Appearance ──────────────────────────────────────────────────
          _buildSectionHeader('Appearance', cs),
          _buildCard(
            cs,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.palette_outlined,
                          color: AppColors.primaryStart, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'App Theme',
                        style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _buildThemeTile(
                        id: AppThemeId.light,
                        label: 'Light',
                        icon: Icons.light_mode_rounded,
                        bgColor: const Color(0xFFF5F3FF),
                        iconColor: const Color(0xFF7C3AED),
                        textColor: const Color(0xFF1A1A2E),
                        themeProvider: themeProvider,
                        cs: cs,
                      ),
                      const SizedBox(width: 12),
                      _buildThemeTile(
                        id: AppThemeId.dark,
                        label: 'Dark',
                        icon: Icons.dark_mode_rounded,
                        bgColor: const Color(0xFF1D1A24),
                        iconColor: const Color(0xFF06B6D4),
                        textColor: Colors.white,
                        themeProvider: themeProvider,
                        cs: cs,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Currency ────────────────────────────────────────────────────
          _buildSectionHeader('Currency', cs),
          _buildCard(
            cs,
            child: Column(
              children: SettingsProvider.currencies.asMap().entries.map((e) {
                final idx = e.key;
                final c = e.value;
                final selected = c['symbol'] == settings.currencySymbol;
                final isLast = idx == SettingsProvider.currencies.length - 1;
                return Column(
                  children: [
                    InkWell(
                      onTap: () => settings.setCurrency(c['symbol']!),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primaryStart.withOpacity(0.15)
                                    : cs.onSurface.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  c['symbol']!,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? AppColors.primaryStart
                                        : cs.onSurface.withOpacity(0.6),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c['name']!,
                                      style: TextStyle(
                                          color: cs.onSurface,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600)),
                                  Text(c['symbol']!,
                                      style: TextStyle(
                                          color: cs.onSurface.withOpacity(0.4),
                                          fontSize: 12)),
                                ],
                              ),
                            ),
                            if (selected)
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryStart,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 13),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (!isLast)
                      Divider(
                          height: 1,
                          color: cs.outline.withOpacity(0.15),
                          indent: 70),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          // ── Categories ──────────────────────────────────────────────────
          _buildSectionHeader('Categories', cs),
          _buildCard(
            cs,
            child: _buildNavRow(
              icon: Icons.donut_large_rounded,
              iconColor: AppColors.primaryEnd,
              title: 'Manage Categories',
              subtitle: 'Add or remove custom categories',
              cs: cs,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CategoriesScreen())),
            ),
          ),
          const SizedBox(height: 20),

          // ── Finance Tools ───────────────────────────────────────────────
          _buildSectionHeader('Finance Tools', cs),
          _buildCard(
            cs,
            child: Column(
              children: [
                _buildNavRow(
                  icon: Icons.account_balance_rounded,
                  iconColor: const Color(0xFF10B981),
                  title: 'EMI Tracker',
                  subtitle: 'Track your active loan EMIs',
                  cs: cs,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const EMIScreen())),
                ),
                Divider(
                    height: 1, color: cs.outline.withOpacity(0.15), indent: 70),
                _buildNavRow(
                  icon: Icons.account_balance_wallet_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  title: '80C Tax Savings',
                  subtitle: 'Track Section 80C investments',
                  cs: cs,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const TaxScreen())),
                ),
                Divider(
                    height: 1, color: cs.outline.withOpacity(0.15), indent: 70),
                _buildNavRow(
                  icon: Icons.call_split_rounded,
                  iconColor: AppColors.primaryEnd,
                  title: 'Split Bills',
                  subtitle: 'Create shared expense groups',
                  cs: cs,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SplitBillScreen())),
                ),
                Divider(
                    height: 1, color: cs.outline.withOpacity(0.15), indent: 70),
                _buildNavRow(
                  icon: Icons.emoji_events_outlined,
                  iconColor: const Color(0xFFFFCC00),
                  title: 'Achievements',
                  subtitle: 'View your badges and level',
                  cs: cs,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AchievementsScreen())),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Security ────────────────────────────────────────────────────
          _buildSectionHeader('Security', cs),
          _buildCard(
            cs,
            child: Column(
              children: [
                Consumer<AppLockProvider>(
                  builder: (context, lockProvider, _) => _buildToggleRow(
                    icon: Icons.lock_rounded,
                    iconColor: const Color(0xFF8B5CF6),
                    title: 'App Lock',
                    subtitle: lockProvider.isEnabled
                        ? 'Lock active — ${lockProvider.timeoutMinutes == 0 ? "Always" : "${lockProvider.timeoutMinutes} min timeout"}'
                        : 'Protect app with biometric / PIN',
                    cs: cs,
                    trailing: Switch(
                      value: lockProvider.isEnabled,
                      onChanged: (v) async {
                        if (v && !await lockProvider.hasPin()) {
                          final result = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PinSetupScreen()),
                          );
                          if (result == true) lockProvider.setEnabled(true);
                        } else {
                          lockProvider.setEnabled(v);
                        }
                      },
                      activeColor: AppColors.primaryStart,
                    ),
                  ),
                ),
                Consumer<AppLockProvider>(
                  builder: (context, lockProvider, _) {
                    if (!lockProvider.isEnabled) return const SizedBox.shrink();
                    return Column(
                      children: [
                        Divider(
                            height: 1,
                            color: cs.outline.withOpacity(0.15),
                            indent: 70),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              const SizedBox(width: 54),
                              Expanded(
                                child: Text('Lock after',
                                    style: TextStyle(
                                        color: cs.onSurface.withOpacity(0.6),
                                        fontSize: 13)),
                              ),
                              DropdownButton<int>(
                                value: lockProvider.timeoutMinutes,
                                dropdownColor: cs.surface,
                                underline: const SizedBox(),
                                items: const [
                                  DropdownMenuItem(
                                      value: 0, child: Text('Always')),
                                  DropdownMenuItem(
                                      value: 1, child: Text('1 min')),
                                  DropdownMenuItem(
                                      value: 5, child: Text('5 min')),
                                  DropdownMenuItem(
                                      value: 15, child: Text('15 min')),
                                ],
                                onChanged: (v) {
                                  if (v != null)
                                    lockProvider.setTimeoutMinutes(v);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Budgets ─────────────────────────────────────────────────────
          _buildSectionHeader('Budgets', cs),
          _buildCard(
            cs,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BudgetScreen()),
              ),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primaryStart.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.savings_rounded,
                          color: AppColors.primaryStart, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Monthly Budgets',
                              style: TextStyle(
                                  color: cs.onSurface,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600)),
                          Text('Set limits per category',
                              style: TextStyle(
                                  color: cs.onSurface.withOpacity(0.4),
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded,
                        size: 14, color: cs.onSurface.withOpacity(0.3)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Notifications ───────────────────────────────────────────────
          _buildSectionHeader('Notifications', cs),
          _buildCard(
            cs,
            child: Consumer<AppLockProvider>(
              builder: (context, lockProvider, _) => _buildToggleRow(
                icon: Icons.notifications_outlined,
                iconColor: const Color(0xFFF59E0B),
                title: 'Daily Reminder',
                subtitle: 'Remind to log expenses at 8 PM',
                cs: cs,
                trailing: Switch(
                  value: lockProvider.dailyReminderEnabled,
                  onChanged: (v) => lockProvider.setDailyReminder(v),
                  activeColor: AppColors.primaryStart,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Data ────────────────────────────────────────────────────────
          _buildSectionHeader('Data', cs),
          _buildCard(
            cs,
            child: Column(
              children: [
                InkWell(
                  onTap: _isExportingPdf ? null : _generatePdfReport,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primaryStart.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.picture_as_pdf_rounded,
                              color: AppColors.primaryStart, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Monthly PDF Report',
                                  style: TextStyle(
                                      color: cs.onSurface,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600)),
                              Text('Generate & share this month\'s report',
                                  style: TextStyle(
                                      color: cs.onSurface.withOpacity(0.4),
                                      fontSize: 12)),
                            ],
                          ),
                        ),
                        if (_isExportingPdf)
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: cs.onSurface.withOpacity(0.4)),
                          )
                        else
                          Icon(Icons.arrow_forward_ios_rounded,
                              size: 14, color: cs.onSurface.withOpacity(0.3)),
                      ],
                    ),
                  ),
                ),
                Divider(
                    height: 1, color: cs.outline.withOpacity(0.15), indent: 70),
                InkWell(
                  onTap: _isExporting ? null : _exportCsv,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.file_download_outlined,
                              color: Color(0xFF10B981), size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Export to CSV',
                                  style: TextStyle(
                                      color: cs.onSurface,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600)),
                              Text('Download all transactions',
                                  style: TextStyle(
                                      color: cs.onSurface.withOpacity(0.4),
                                      fontSize: 12)),
                            ],
                          ),
                        ),
                        if (_isExporting)
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: cs.onSurface.withOpacity(0.4)),
                          )
                        else
                          Icon(Icons.arrow_forward_ios_rounded,
                              size: 14, color: cs.onSurface.withOpacity(0.3)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Account ─────────────────────────────────────────────────────
          _buildSectionHeader('Account', cs),
          _buildCard(
            cs,
            child: InkWell(
              onTap: _isSigningOut ? null : _signOut,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.logout_rounded,
                          color: AppColors.accent, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Sign Out',
                              style: TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600)),
                          Text('Return to login screen',
                              style: TextStyle(
                                  color: cs.onSurface.withOpacity(0.4),
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                    if (_isSigningOut)
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.accent),
                      )
                    else
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: cs.onSurface.withOpacity(0.3)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  Widget _buildThemeTile({
    required AppThemeId id,
    required String label,
    required IconData icon,
    required Color bgColor,
    required Color iconColor,
    required Color textColor,
    required ThemeProvider themeProvider,
    required ColorScheme cs,
  }) {
    final isSelected = themeProvider.themeId == id;
    return Expanded(
      child: GestureDetector(
        onTap: () => themeProvider.setTheme(id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          height: 90,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryStart
                  : cs.outline.withOpacity(0.15),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primaryStart.withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: iconColor, size: 26),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryStart,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 11,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10, top: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: cs.onSurface.withOpacity(0.4),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildCard(ColorScheme cs, {required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline.withOpacity(0.15)),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _buildToggleRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required ColorScheme cs,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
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
                        fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: TextStyle(
                        color: cs.onSurface.withOpacity(0.4), fontSize: 12)),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildNavRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required ColorScheme cs,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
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
                          fontWeight: FontWeight.w600)),
                  Text(subtitle,
                      style: TextStyle(
                          color: cs.onSurface.withOpacity(0.4), fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: cs.onSurface.withOpacity(0.3)),
          ],
        ),
      ),
    );
  }
}
