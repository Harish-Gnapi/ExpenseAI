import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../services/ai_service.dart';
import '../services/merchant_category_matcher.dart';
import '../utils/constants.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});
  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _amount = TextEditingController();
  final _merchant = TextEditingController();
  final _notes = TextEditingController();
  final _amountFocus = FocusNode();
  ExpenseCategory _category = ExpenseCategory.uncategorized;
  bool _categoryChosen = false;
  bool _details = false;
  bool _saving = false;
  bool _scanning = false;
  bool _receipt = false;
  DateTime _date = DateTime.now();
  String? _error;
  Duration get _motion => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 240);
  @override
  void dispose() {
    _amount.dispose();
    _merchant.dispose();
    _notes.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  void _merchantChanged(String value) {
    if (!_categoryChosen)
      setState(() => _category = MerchantCategoryMatcher.match(value));
  }

  Future<void> _pickCategory() async {
    FocusScope.of(context).unfocus();
    final selected = await showModalBottomSheet<ExpenseCategory>(
      context: context,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => FractionallySizedBox(
        heightFactor: .72,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Choose category',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close category picker',
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  for (final category in [
                    ExpenseCategory.uncategorized,
                    ...ExpenseCategory.values.where(
                      (c) => c != ExpenseCategory.uncategorized,
                    ),
                  ])
                    ListTile(
                      key: ValueKey('category-${category.name}'),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      selected: category == _category,
                      leading: CircleAvatar(
                        backgroundColor: category.color.withValues(alpha: .15),
                        child: Icon(category.icon, color: category.color),
                      ),
                      title: Text(category.label),
                      trailing: category == _category
                          ? const Icon(Icons.check_rounded)
                          : null,
                      onTap: () => Navigator.pop(ctx, category),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      HapticFeedback.selectionClick();
      setState(() {
        _category = selected;
        _categoryChosen = true;
      });
    }
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? now : _date,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    if (!mounted) return;
    setState(
      () => _date = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _date.hour,
        time?.minute ?? _date.minute,
      ),
    );
  }

  Future<void> _scan() async {
    FocusScope.of(context).unfocus();
    if (!AIService.isConfigured) {
      setState(
        () => _error =
            'Receipt scanning is not available yet. You can still enter this expense.',
      );
      return;
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose a photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    setState(() {
      _scanning = true;
      _error = null;
    });
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
      );
      if (image == null) return;
      final result = await AIService.scanReceipt(
        await image.readAsBytes(),
        'image/jpeg',
      );
      if (!mounted) return;
      if (result == null) {
        setState(
          () =>
              _error = 'Could not read the receipt. Your entry is still here.',
        );
        return;
      }
      setState(() {
        _receipt = true;
        final amount = result['amount'];
        if (amount is num && amount.isFinite && amount > 0)
          _amount.text = amount.toStringAsFixed(2);
        final merchant = result['merchant'];
        if (merchant is String && merchant.trim().isNotEmpty)
          _merchant.text = merchant;
        if (!_categoryChosen) {
          final suggested = result['category'];
          _category =
              ExpenseCategory.values
                  .where((c) => c.name == suggested)
                  .firstOrNull ??
              MerchantCategoryMatcher.match(_merchant.text);
        }
        final date = DateTime.tryParse(result['date']?.toString() ?? '');
        if (date != null && date.year >= 2020 && !date.isAfter(DateTime.now()))
          _date = date;
      });
    } catch (_) {
      if (mounted)
        setState(
          () => _error =
              'Could not scan the receipt. Try again or enter it manually.',
        );
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _save() async {
    if (_saving || _scanning) return;
    final amount = double.tryParse(_amount.text.trim());
    if (amount == null || !amount.isFinite || amount <= 0) {
      setState(() => _error = 'Enter an amount greater than zero.');
      _amountFocus.requestFocus();
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<ExpenseProvider>().addExpense(
        title: _merchant.text.trim().isEmpty
            ? _category.label
            : _merchant.text.trim(),
        amount: amount,
        category: _category,
        date: _date,
        merchant: _merchant.text.trim().isEmpty ? null : _merchant.text.trim(),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        source: _receipt ? ExpenseSource.receipt : ExpenseSource.manual,
      );
      if (!mounted) return;
      HapticFeedback.lightImpact();
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(const SnackBar(content: Text('Expense saved')));
    } catch (_) {
      if (mounted)
        setState(() {
          _saving = false;
          _error = 'Could not save. Your entry is still here; please retry.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          _category == ExpenseCategory.income ? 'New income' : 'New expense',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
        ),
        actions: [
          IconButton(
            tooltip: 'Close entry',
            onPressed: _saving ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: FilledButton(
              onPressed: _saving || _scanning ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent,
                disabledBackgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: AnimatedSwitcher(
                duration: _motion,
                child: _saving
                    ? const SizedBox(
                        key: ValueKey('saving'),
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _category == ExpenseCategory.income
                            ? 'SAVE INCOME'
                            : 'SAVE EXPENSE',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const ValueKey('entry-amount'),
              controller: _amount,
              focusNode: _amountFocus,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              inputFormatters: [
                TextInputFormatter.withFunction(
                  (oldValue, newValue) =>
                      RegExp(r'^\d{0,10}(\.\d{0,2})?$').hasMatch(newValue.text)
                      ? newValue
                      : oldValue,
                ),
              ],
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w400,
                color: cs.onSurface,
                letterSpacing: -1.5,
              ),
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '₹ ',
                hintText: '0',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('entry-merchant'),
              controller: _merchant,
              onChanged: _merchantChanged,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Merchant (optional)',
                prefixIcon: Icon(Icons.storefront_outlined),
              ),
            ),
            const SizedBox(height: 12),
            AnimatedSize(
              duration: _motion,
              alignment: Alignment.centerLeft,
              curve: Curves.easeOutCubic,
              child: ActionChip(
                key: const ValueKey('category-chip'),
                avatar: Icon(_category.icon, color: _category.color, size: 18),
                label: Text(
                  '${!_categoryChosen && _category != ExpenseCategory.uncategorized ? 'Suggested: ' : ''}${_category.label}',
                ),
                onPressed: _pickCategory,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () {
                FocusScope.of(context).unfocus();
                setState(() => _details = !_details);
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_details ? 'Less details' : 'More details'),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: _details ? .5 : 0,
                    duration: _motion,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: _motion,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _details
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        children: [
                          ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            tileColor: cs.surface,
                            leading: const Icon(Icons.calendar_today_outlined),
                            title: const Text('Date & time'),
                            subtitle: Text(
                              DateFormat('d MMM yyyy · HH:mm').format(_date),
                            ),
                            onTap: _pickDate,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            key: const ValueKey('entry-notes'),
                            controller: _notes,
                            minLines: 2,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Notes (optional)',
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _scanning ? null : _scan,
                            icon: _scanning
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.document_scanner_outlined),
                            label: Text(
                              _scanning
                                  ? 'Reading receipt…'
                                  : 'Scan receipt with AI',
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                            ),
                          ),
                          if (_receipt)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Receipt imported. Review before saving.',
                              ),
                            ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(_error!, style: TextStyle(color: cs.error)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
