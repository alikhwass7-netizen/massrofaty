import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/account_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../providers/finance_provider.dart';
import '../../widgets/account_picker_sheet.dart';
import '../../widgets/category_picker_sheet.dart';

class AddEditTransactionScreen extends StatefulWidget {
  final TransactionModel? initialTransaction;
  final String? defaultType; // 'expense' or 'income'

  const AddEditTransactionScreen({
    super.key,
    this.initialTransaction,
    this.defaultType,
  });

  @override
  State<AddEditTransactionScreen> createState() => _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late String _selectedType;
  CategoryModel? _selectedCategory;
  AccountModel? _selectedAccount;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    final tx = widget.initialTransaction;
    if (tx != null) {
      _selectedType = tx.type;
      _amountController.text = tx.amount.toStringAsFixed(tx.amount.truncateToDouble() == tx.amount ? 0 : 2);
      _noteController.text = tx.note ?? '';
      _selectedDate = tx.date;
    } else {
      _selectedType = widget.defaultType ?? 'expense';
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final finance = context.read<FinanceProvider>();
      if (tx != null) {
        setState(() {
          _selectedCategory = finance.getCategoryById(tx.categoryId);
          _selectedAccount = finance.getAccountById(tx.accountId);
        });
      } else {
        final availableCategories = _selectedType == 'expense'
            ? finance.expenseCategories
            : finance.incomeCategories;
        setState(() {
          if (availableCategories.isNotEmpty) {
            _selectedCategory = availableCategories.first;
          }
          if (finance.accounts.isNotEmpty) {
            _selectedAccount = finance.accounts.first;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onTypeChanged(String newType) {
    if (_selectedType == newType) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedType = newType;
      final finance = context.read<FinanceProvider>();
      final list = newType == 'expense' ? finance.expenseCategories : finance.incomeCategories;
      _selectedCategory = list.isNotEmpty ? list.first : null;
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار التصنيف')),
      );
      return;
    }
    if (_selectedAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار الحساب')),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال مبلغ صحيح أكبر من صفر')),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    final finance = context.read<FinanceProvider>();

    if (widget.initialTransaction != null) {
      final updatedTx = widget.initialTransaction!.copyWith(
        type: _selectedType,
        amount: amount,
        categoryId: _selectedCategory!.id,
        accountId: _selectedAccount!.id,
        date: _selectedDate,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      );
      await finance.updateTransaction(widget.initialTransaction!, updatedTx);
    } else {
      await finance.addTransaction(
        type: _selectedType,
        amount: amount,
        categoryId: _selectedCategory!.id,
        accountId: _selectedAccount!.id,
        date: _selectedDate,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();
    final isEditing = widget.initialTransaction != null;

    final categories = _selectedType == 'expense'
        ? finance.expenseCategories
        : finance.incomeCategories;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'تعديل المعاملة' : 'معاملة جديدة'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expense),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('حذف المعاملة'),
                    content: const Text('هل أنت متأكد من رغبتك في حذف هذه المعاملة؟'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('حذف'),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  await finance.deleteTransaction(widget.initialTransaction!);
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type Toggle Selector (Expense / Income)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _onTypeChanged('expense'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _selectedType == 'expense' ? AppColors.expense : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'مصروف 💸',
                            style: TextStyle(
                              color: _selectedType == 'expense' ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _onTypeChanged('income'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _selectedType == 'income' ? AppColors.income : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'دخل 💰',
                            style: TextStyle(
                              color: _selectedType == 'income' ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Large Amount Input Display
              Center(
                child: Column(
                  children: [
                    Text(
                      'المبلغ (${finance.currency.symbolAr})',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    IntrinsicWidth(
                      child: TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: _selectedType == 'expense' ? AppColors.expense : AppColors.income,
                        ),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          fillColor: Colors.transparent,
                          hintStyle: TextStyle(
                            fontSize: 40,
                            color: isDark ? Colors.white24 : Colors.black12,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'أدخل المبلغ';
                          }
                          final parsed = double.tryParse(value);
                          if (parsed == null || parsed <= 0) {
                            return 'مبلغ غير صالح';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Category Picker Box
              _buildSelectionBox(
                label: 'التصنيف',
                title: _selectedCategory?.nameAr ?? 'اختر التصنيف',
                icon: _selectedCategory != null
                    ? AppIcons.getIcon(_selectedCategory!.iconKey)
                    : Icons.category_rounded,
                iconColor: _selectedCategory != null
                    ? Color(_selectedCategory!.colorValue)
                    : Colors.grey,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => CategoryPickerSheet(
                      categories: categories,
                      selectedCategoryId: _selectedCategory?.id,
                      onCategorySelected: (cat) {
                        setState(() => _selectedCategory = cat);
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // Account Picker Box
              _buildSelectionBox(
                label: 'الحساب / المحفظة',
                title: _selectedAccount?.name ?? 'اختر الحساب',
                subtitle: _selectedAccount != null
                    ? 'الرصيد: ${_selectedAccount!.balance} ${finance.currency.symbolAr}'
                    : null,
                icon: _selectedAccount != null
                    ? AppIcons.getIcon(_selectedAccount!.iconKey)
                    : Icons.account_balance_wallet_rounded,
                iconColor: _selectedAccount != null
                    ? Color(_selectedAccount!.colorValue)
                    : Colors.grey,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => AccountPickerSheet(
                      accounts: finance.accounts,
                      selectedAccountId: _selectedAccount?.id,
                      currencyCode: finance.currencyCode,
                      onAccountSelected: (acc) {
                        setState(() => _selectedAccount = acc);
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // Date Picker Box
              _buildSelectionBox(
                label: 'التاريخ',
                title: DateFormatter.formatFull(_selectedDate),
                icon: Icons.calendar_today_rounded,
                iconColor: AppColors.primaryLight,
                onTap: _selectDate,
              ),
              const SizedBox(height: 14),

              // Notes Input
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات وتفاصيل (اختياري)',
                  hintText: 'مثال: مشتريات السوبرماركت الأسبوعية...',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 36),

              // Save Action Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveTransaction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedType == 'expense' ? AppColors.expense : AppColors.income,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: Text(
                    isEditing ? 'حفظ التعديلات' : 'إضافة المعاملة',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionBox({
    required String label,
    required String title,
    String? subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF131A24) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.lightTextPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_left_rounded,
              color: isDark ? Colors.white38 : Colors.black26,
            ),
          ],
        ),
      ),
    );
  }
}
