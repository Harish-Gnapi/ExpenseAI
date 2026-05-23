import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/expense_provider.dart';
import '../models/category.dart';
import '../services/ai_service.dart';
import '../utils/constants.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen>
    with TickerProviderStateMixin {
  final _amountCtrl = TextEditingController();
  final _merchantCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  final FocusNode _amountFocusNode = FocusNode();
  final FocusNode _merchantFocusNode = FocusNode();
  final FocusNode _notesFocusNode = FocusNode();

  ExpenseCategory _category = ExpenseCategory.food;
  DateTime _date = DateTime.now();
  bool _isSaving = false;
  bool _isScanning = false;

  late AnimationController _amountPulseCtrl;
  late Animation<double> _amountPulseAnim;

  late AnimationController _sweepCtrl;
  late Animation<double> _sweepAnim;

  @override
  void initState() {
    super.initState();
    _amountFocusNode.addListener(() => setState(() {}));
    _merchantFocusNode.addListener(() => setState(() {}));
    _notesFocusNode.addListener(() => setState(() {}));

    _amountPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _amountPulseAnim = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _amountPulseCtrl, curve: Curves.easeInOut),
    );

    _sweepCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _sweepAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _sweepCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _merchantCtrl.dispose();
    _notesCtrl.dispose();
    _amountFocusNode.dispose();
    _merchantFocusNode.dispose();
    _notesFocusNode.dispose();
    _amountPulseCtrl.dispose();
    _sweepCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    HapticFeedback.lightImpact();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.dark(
            primary: AppColors.primaryStart,
            surface: Theme.of(context).colorScheme.surface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _scanReceipt() async {
    if (!AIService.isConfigured) {
      _snack('Add your Gemini API key to use receipt scanning', isError: true);
      return;
    }
    final source = await _showImageSourceDialog();
    if (source == null || !mounted) return;

    final image =
        await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (image == null || !mounted) return;

    setState(() {
      _isScanning = true;
      _sweepCtrl.repeat();
    });
    HapticFeedback.mediumImpact();

    try {
      final bytes = await image.readAsBytes();
      final result = await AIService.scanReceipt(bytes, 'image/jpeg');
      if (result != null && mounted) {
        setState(() {
          final amt = result['amount'];
          if (amt != null) {
            _amountCtrl.text = (amt is int ? amt.toDouble() : amt as double)
                .toStringAsFixed(0);
          }
          final merchant = result['merchant'] as String?;
          if (merchant?.isNotEmpty == true) _merchantCtrl.text = merchant!;
          final dateStr = result['date'] as String?;
          if (dateStr != null) {
            try {
              _date = DateTime.parse(dateStr);
            } catch (_) {}
          }
          final catStr = result['category'] as String?;
          if (catStr != null) {
            try {
              _category =
                  ExpenseCategory.values.firstWhere((c) => c.name == catStr);
            } catch (_) {}
          }
        });
        _snack('Receipt scanned! Review & confirm.');
      } else if (mounted) {
        _snack('Could not extract data. Fill manually.', isError: true);
      }
    } catch (_) {
      if (mounted) _snack('Scan failed. Fill manually.', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _sweepCtrl.stop();
        });
      }
    }
  }

  Future<ImageSource?> _showImageSourceDialog() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outline.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              _sourceOption(ctx, Icons.camera_alt_rounded, 'Take a Photo',
                  ImageSource.camera),
              const SizedBox(height: 12),
              _sourceOption(ctx, Icons.photo_library_rounded,
                  'Choose from Gallery', ImageSource.gallery),
            ],
          ),
        );
      },
    );
  }

  Widget _sourceOption(
      BuildContext ctx, IconData icon, String label, ImageSource src) {
    final cs = Theme.of(ctx).colorScheme;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pop(ctx, src);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: cs.onSurface.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: cs.outline.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryStart, size: 22),
            const SizedBox(width: 14),
            Text(label,
                style:
                    TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface)),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final amtText = _amountCtrl.text.trim();
    if (amtText.isEmpty ||
        double.tryParse(amtText) == null ||
        double.parse(amtText) <= 0) {
      HapticFeedback.lightImpact();
      _snack('Enter a valid amount', isError: true);
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _isSaving = true);

    try {
      await context.read<ExpenseProvider>().addExpense(
            title: _merchantCtrl.text.trim().isEmpty
                ? _category.label
                : _merchantCtrl.text.trim(),
            amount: double.parse(amtText),
            category: _category,
            date: _date,
            notes:
                _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          );

      if (mounted) {
        HapticFeedback.heavyImpact();
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(context);
        messenger.showSnackBar(SnackBar(
          content: Row(children: [
            const Icon(Icons.check_circle_rounded,
                color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text('₹$amtText added!',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ]),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ));
      }
    } catch (e) {
      if (mounted) {
        _snack('Error: $e', isError: true);
        setState(() => _isSaving = false);
      }
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: isError ? AppColors.error : AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.surface,
              shape: BoxShape.circle,
              border: Border.all(color: cs.outline.withOpacity(0.12)),
            ),
            child: Icon(Icons.close_rounded, size: 18, color: cs.onSurface),
          ),
        ),
        title: Text('New Expense',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.3)),
        centerTitle: true,
      ),
      bottomNavigationBar: _buildSaveButton(cs),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildAmountInput(cs),
            const SizedBox(height: 24),
            _buildScanButton(),
            const SizedBox(height: 28),
            _buildLabel('CATEGORY'),
            const SizedBox(height: 12),
            _buildCategoryPills(cs),
            const SizedBox(height: 24),
            _buildDetailsCard(cs),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountInput(ColorScheme cs) {
    final hasFocus = _amountFocusNode.hasFocus;

    return Center(
      child: ScaleTransition(
        scale: hasFocus ? _amountPulseAnim : const AlwaysStoppedAnimation(1.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: cs.surface.withOpacity(0.8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: hasFocus
                  ? AppColors.primaryStart.withOpacity(0.4)
                  : cs.outline.withOpacity(0.12),
            ),
            boxShadow: hasFocus
                ? [
                    BoxShadow(
                      color: AppColors.primaryStart.withOpacity(0.15),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ShaderMask(
                shaderCallback: (b) => AppColors.goldGradient.createShader(b),
                child: const Text('₹',
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w400,
                        color: Colors.white)),
              ),
              const SizedBox(width: 8),
              IntrinsicWidth(
                child: TextField(
                  controller: _amountCtrl,
                  focusNode: _amountFocusNode,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  autofocus: true,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 52, fontWeight: FontWeight.w900, color: cs.onSurface, letterSpacing: -2),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    fillColor: Colors.transparent,
                    hintText: '0',
                    hintStyle: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2,
                        color: cs.onSurface.withOpacity(0.18)),
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Container(
                width: 2,
                height: 44,
                margin: const EdgeInsets.only(left: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryStart.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScanButton() {
    Widget buttonContent = Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryEnd, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _isScanning
            ? [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppColors.primaryEnd),
                ),
                const SizedBox(width: 10),
                const Text('Extracting Receipt...',
                    style: TextStyle(
                        color: AppColors.primaryEnd,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 1)),
              ]
            : const [
                Icon(Icons.document_scanner_outlined,
                    color: AppColors.primaryEnd, size: 20),
                SizedBox(width: 10),
                Text('SCAN RECEIPT WITH AI',
                    style: TextStyle(
                      color: AppColors.primaryEnd,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      letterSpacing: 1,
                    )),
              ],
      ),
    );

    if (_isScanning) {
      buttonContent = AnimatedBuilder(
        animation: _sweepAnim,
        builder: (context, child) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                child!,
                Positioned(
                  left: 0,
                  right: 0,
                  top: (56 * _sweepAnim.value).clamp(0.0, 56.0),
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.primaryEnd,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryEnd.withOpacity(0.8),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        child: buttonContent,
      );
    }

    return GestureDetector(
      onTap: _isScanning ? null : _scanReceipt,
      child: buttonContent,
    );
  }

  Widget _buildCategoryPills(ColorScheme cs) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: ExpenseCategory.values.map((cat) {
          final selected = _category == cat;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _category = cat);
            },
            child: AnimatedScale(
              scale: selected ? 1.06 : 1.0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.elasticOut,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  gradient: selected
                      ? LinearGradient(
                          colors: [cat.color, cat.color.withOpacity(0.75)])
                      : null,
                  color: selected ? null : cs.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? Colors.transparent
                        : cs.outline.withOpacity(0.12),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(cat.icon,
                        color: selected
                            ? Colors.white
                            : cs.onSurface.withOpacity(0.5),
                        size: 22),
                    const SizedBox(height: 6),
                    Text(cat.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : cs.onSurface.withOpacity(0.5),
                        )),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDetailsCard(ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outline.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          _cardField(
            label: 'MERCHANT',
            focused: _merchantFocusNode.hasFocus,
            child: TextField(
              controller: _merchantCtrl,
              focusNode: _merchantFocusNode,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface),
              decoration: InputDecoration(
                hintText: 'e.g. Zomato Delivery',
                hintStyle: TextStyle(
                    color: cs.onSurface.withOpacity(0.3), fontSize: 15, fontWeight: FontWeight.w500),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                fillColor: Colors.transparent,
              ),
            ),
          ),
          Divider(height: 1, color: cs.outline.withOpacity(0.1)),
          _cardField(
            label: 'DATE & TIME',
            focused: false,
            child: GestureDetector(
              onTap: _selectDate,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatDate(_date),
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  Icon(Icons.calendar_month_outlined,
                      size: 18, color: cs.onSurface.withOpacity(0.4)),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: cs.outline.withOpacity(0.1)),
          _cardField(
            label: 'NOTES (OPTIONAL)',
            focused: _notesFocusNode.hasFocus,
            child: TextField(
              controller: _notesCtrl,
              focusNode: _notesFocusNode,
              maxLines: 3,
              minLines: 1,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface),
              decoration: InputDecoration(
                hintText: 'Add details...',
                hintStyle: TextStyle(
                    color: cs.onSurface.withOpacity(0.3), fontSize: 15, fontWeight: FontWeight.w500),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                fillColor: Colors.transparent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardField({required String label, required bool focused, required Widget child}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: focused ? AppColors.primaryStart.withOpacity(0.04) : Colors.transparent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.4),
              )),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildSaveButton(ColorScheme cs) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: GestureDetector(
          onTap: _isSaving ? null : _save,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 58,
            decoration: BoxDecoration(
              gradient: _isSaving ? null : AppColors.primaryGradient,
              color: _isSaving ? cs.onSurface.withOpacity(0.1) : null,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: AppColors.primaryStart),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline_rounded,
                            color: Colors.white, size: 20),
                        SizedBox(width: 10),
                        Text('SAVE EXPENSE',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 1.0,
                            )),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
        ));
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${months[d.month - 1]} ${d.day}, ${d.year} • $h:$m';
  }
}
