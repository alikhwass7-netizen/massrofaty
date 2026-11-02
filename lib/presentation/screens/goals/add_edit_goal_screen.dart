import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/saving_goal_model.dart';
import '../../../providers/finance_provider.dart';

class AddEditGoalScreen extends StatefulWidget {
  final SavingGoalModel? initialGoal;

  const AddEditGoalScreen({super.key, this.initialGoal});

  @override
  State<AddEditGoalScreen> createState() => _AddEditGoalScreenState();
}

class _AddEditGoalScreenState extends State<AddEditGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetController = TextEditingController();

  DateTime? _targetDate;
  String _selectedIconKey = 'goal';
  int _selectedColorValue = 0xFF10B981;

  final List<String> _icons = ['goal', 'savings', 'travel', 'shopping', 'transport', 'housing', 'bills', 'electronics'];

  final List<int> _colors = [
    0xFF10B981, // Emerald
    0xFF0D9488, // Teal
    0xFF0284C7, // Blue
    0xFF6366F1, // Indigo
    0xFF8B5CF6, // Purple
    0xFFEC4899, // Pink
    0xFFF59E0B, // Amber
  ];

  @override
  void initState() {
    super.initState();
    final g = widget.initialGoal;
    if (g != null) {
      _titleController.text = g.title;
      _targetController.text = g.targetAmount.toStringAsFixed(g.targetAmount.truncateToDouble() == g.targetAmount ? 0 : 2);
      _targetDate = g.targetDate;
      _selectedIconKey = g.iconKey;
      _selectedColorValue = g.colorValue;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _saveGoal() async {
    if (!_formKey.currentState!.validate()) return;
    final target = double.tryParse(_targetController.text.trim()) ?? 0.0;
    if (target <= 0) return;

    HapticFeedback.mediumImpact();
    final finance = context.read<FinanceProvider>();

    if (widget.initialGoal != null) {
      final updated = widget.initialGoal!.copyWith(
        title: _titleController.text.trim(),
        targetAmount: target,
        targetDate: _targetDate,
        iconKey: _selectedIconKey,
        colorValue: _selectedColorValue,
      );
      await finance.updateSavingGoal(updated);
    } else {
      await finance.addSavingGoal(
        title: _titleController.text.trim(),
        targetAmount: target,
        targetDate: _targetDate,
        iconKey: _selectedIconKey,
        colorValue: _selectedColorValue,
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();
    final isEditing = widget.initialGoal != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'تعديل هدف الادخار' : 'هدف ادخار جديد'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expense),
              onPressed: () async {
                final nav = Navigator.of(context);
                await finance.deleteSavingGoal(widget.initialGoal!.id);
                nav.pop();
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
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'اسم الهدف',
                  hintText: 'مثال: شراء سيارة، رحلة سياحية، صندوق طوارئ...',
                  prefixIcon: Icon(Icons.flag_rounded),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'أدخل اسم الهدف';
                  return null;
                },
              ),
              const SizedBox(height: 18),

              TextFormField(
                controller: _targetController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'المبلغ المستهدف ادخاره',
                  hintText: '0.00',
                  suffixText: finance.currency.symbolAr,
                  prefixIcon: const Icon(Icons.savings_rounded),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'أدخل المبلغ';
                  if (double.tryParse(val) == null) return 'مبلغ غير صالح';
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Target Date Picker
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _targetDate ?? DateTime.now().add(const Duration(days: 90)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                  );
                  if (picked != null) {
                    setState(() => _targetDate = picked);
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF131A24) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الموعد النهائي المستهدف (اختياري)',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _targetDate != null ? DateFormatter.formatFull(_targetDate!) : 'لم يتم تحديد تاريخ',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : AppColors.lightTextPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_targetDate != null)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => setState(() => _targetDate = null),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'رمز الهدف',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: _icons.map((ic) {
                  final isSelected = _selectedIconKey == ic;
                  return ChoiceChip(
                    label: Icon(AppIcons.getIcon(ic), size: 20),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    onSelected: (val) {
                      if (val) setState(() => _selectedIconKey = ic);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              Text(
                'اللون المميز للهدف',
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
                      onTap: () => setState(() => _selectedColorValue = colorVal),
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
                        child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveGoal,
                  child: Text(
                    isEditing ? 'حفظ التعديلات' : 'إنشاء هدف الادخار',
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
