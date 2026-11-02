import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/budget_model.dart';
import '../../../providers/finance_provider.dart';

class AddEditBudgetDialog extends StatefulWidget {
  final BudgetModel? initialBudget;

  const AddEditBudgetDialog({super.key, this.initialBudget});

  @override
  State<AddEditBudgetDialog> createState() => _AddEditBudgetDialogState();
}

class _AddEditBudgetDialogState extends State<AddEditBudgetDialog> {
  final _amountController = TextEditingController();
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    final b = widget.initialBudget;
    if (b != null) {
      _amountController.text = b.amount.toStringAsFixed(b.amount.truncateToDouble() == b.amount ? 0 : 2);
      _selectedCategoryId = b.categoryId;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final isEditing = widget.initialBudget != null;
    final expenseCats = finance.expenseCategories;

    // Ensure _selectedCategoryId is initialized from available categories if not yet set
    if (_selectedCategoryId == null && expenseCats.isNotEmpty) {
      final existingCatIds = finance.budgets.map((x) => x.categoryId).toSet();
      final available = expenseCats.where((c) => !existingCatIds.contains(c.id)).toList();
      _selectedCategoryId = available.isNotEmpty ? available.first.id : expenseCats.first.id;
    }

    final hasValidCategory = expenseCats.any((c) => c.id == _selectedCategoryId);
    final activeValue = hasValidCategory ? _selectedCategoryId : (expenseCats.isNotEmpty ? expenseCats.first.id : null);

    return AlertDialog(
      title: Text(isEditing ? 'تعديل الميزانية' : 'تحديد ميزانية شهرية'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('التصنيف:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: activeValue,
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
              items: expenseCats.map((c) {
                return DropdownMenuItem<String>(
                  value: c.id,
                  child: Text(c.nameAr),
                );
              }).toList(),
              onChanged: isEditing ? null : (catId) => setState(() => _selectedCategoryId = catId),
            ),
            const SizedBox(height: 16),
            const Text('الميزانية المحددة:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: '0.00',
                suffixText: finance.currency.symbolAr,
                prefixIcon: const Icon(Icons.attach_money_rounded),
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (isEditing)
          TextButton(
            onPressed: () async {
              await finance.deleteBudget(widget.initialBudget!.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('حذف', style: TextStyle(color: AppColors.expense)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () async {
            final categoryId = activeValue;
            if (categoryId == null) return;
            final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
            if (amount <= 0) return;

            final now = DateTime.now();
            await finance.setBudget(
              categoryId: categoryId,
              amount: amount,
              month: now.month,
              year: now.year,
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
