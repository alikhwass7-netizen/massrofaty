import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../data/models/account_model.dart';
import '../../../providers/finance_provider.dart';

class AddEditAccountScreen extends StatefulWidget {
  final AccountModel? initialAccount;

  const AddEditAccountScreen({super.key, this.initialAccount});

  @override
  State<AddEditAccountScreen> createState() => _AddEditAccountScreenState();
}

class _AddEditAccountScreenState extends State<AddEditAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();

  String _selectedType = 'cash';
  String _selectedIconKey = 'cash';
  int _selectedColorValue = 0xFF10B981;

  final List<Map<String, dynamic>> _types = [
    {'type': 'cash', 'title': 'كاش', 'icon': 'cash'},
    {'type': 'bank', 'title': 'حساب بنكي', 'icon': 'bank'},
    {'type': 'wallet', 'title': 'محفظة رقمية', 'icon': 'wallet'},
    {'type': 'card', 'title': 'بطاقة دفع', 'icon': 'card'},
    {'type': 'savings', 'title': 'ادخار', 'icon': 'savings'},
  ];

  final List<int> _colors = [
    0xFF10B981, // Emerald
    0xFF0D9488, // Teal
    0xFF0284C7, // Blue
    0xFF6366F1, // Indigo
    0xFF8B5CF6, // Purple
    0xFFEC4899, // Pink
    0xFFF59E0B, // Amber
    0xFFEF4444, // Red
    0xFF64748B, // Slate
  ];

  @override
  void initState() {
    super.initState();
    final acc = widget.initialAccount;
    if (acc != null) {
      _nameController.text = acc.name;
      _balanceController.text = acc.balance.toStringAsFixed(acc.balance.truncateToDouble() == acc.balance ? 0 : 2);
      _selectedType = acc.type;
      _selectedIconKey = acc.iconKey;
      _selectedColorValue = acc.colorValue;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _saveAccount() async {
    if (!_formKey.currentState!.validate()) return;
    final balance = double.tryParse(_balanceController.text.trim()) ?? 0.0;
    final name = _nameController.text.trim();

    HapticFeedback.mediumImpact();
    final finance = context.read<FinanceProvider>();

    if (widget.initialAccount != null) {
      final updated = widget.initialAccount!.copyWith(
        name: name,
        type: _selectedType,
        balance: balance,
        iconKey: _selectedIconKey,
        colorValue: _selectedColorValue,
      );
      await finance.updateAccount(updated);
    } else {
      await finance.addAccount(
        name: name,
        type: _selectedType,
        initialBalance: balance,
        iconKey: _selectedIconKey,
        colorValue: _selectedColorValue,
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
    final isEditing = widget.initialAccount != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'تعديل الحساب' : 'إضافة حساب جديد'),
        actions: [
          if (isEditing && !widget.initialAccount!.isDefault)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expense),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('حذف الحساب'),
                    content: const Text('هل أنت متأكد من حذف هذا الحساب وكافة معاملاته المرتبطة؟'),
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
                  await finance.deleteAccount(widget.initialAccount!.id);
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Name Field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الحساب أو المحفظة',
                  hintText: 'مثال: محفظة كاش، حساب البنك الأهلي...',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'يرجى كتابة اسم الحساب';
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Balance Field
              TextFormField(
                controller: _balanceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: isEditing ? 'الرصيد الحالي' : 'الرصيد الافتتاحي',
                  hintText: '0.00',
                  suffixText: finance.currency.symbolAr,
                  prefixIcon: const Icon(Icons.attach_money_rounded),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'يرجى إدخال الرصيد';
                  if (double.tryParse(val) == null) return 'مبلغ غير صالح';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Account Type Selector
              Text(
                'نوع الحساب',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _types.map((item) {
                  final type = item['type'] as String;
                  final title = item['title'] as String;
                  final icon = item['icon'] as String;
                  final isSelected = _selectedType == type;

                  return ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIcons.getIcon(icon),
                          size: 16,
                          color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                        ),
                        const SizedBox(width: 6),
                        Text(title),
                      ],
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _selectedType = type;
                          _selectedIconKey = icon;
                        });
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Color Palette Selector
              Text(
                'لون الحساب',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colors.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final colorVal = _colors[index];
                    final isSelected = _selectedColorValue == colorVal;

                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedColorValue = colorVal);
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Color(colorVal),
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: isDark ? Colors.white : Colors.black, width: 3)
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white, size: 20)
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveAccount,
                  child: Text(
                    isEditing ? 'حفظ التعديلات' : 'إنشاء الحساب',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
