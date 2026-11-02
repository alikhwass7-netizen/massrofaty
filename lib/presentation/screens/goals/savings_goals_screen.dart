import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/saving_goal_model.dart';
import '../../../providers/finance_provider.dart';
import '../../widgets/empty_state_view.dart';
import 'add_edit_goal_screen.dart';

class SavingsGoalsScreen extends StatelessWidget {
  const SavingsGoalsScreen({super.key});

  void _showDepositDialog(BuildContext context, SavingGoalModel goal, FinanceProvider finance) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('إيداع في هدف: ${goal.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'المتبقي للوصول للهدف: ${CurrencyFormatter.format(goal.remainingAmount, currencyCode: finance.currencyCode)}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'مبلغ الإيداع',
                suffixText: finance.currency.symbolAr,
                prefixIcon: const Icon(Icons.savings_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text.trim()) ?? 0.0;
              if (amount <= 0) return;
              HapticFeedback.mediumImpact();
              await finance.depositToGoal(goal, amount);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('تأكيد الإيداع'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();
    final goals = finance.savingGoals;

    final totalSaved = goals.fold(0.0, (s, g) => s + g.currentAmount);
    final totalTarget = goals.fold(0.0, (s, g) => s + g.targetAmount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('أهداف الادخار'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_goals',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditGoalScreen()),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('هدف جديد', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: goals.isEmpty
          ? EmptyStateView(
              icon: Icons.flag_rounded,
              title: 'لا توجد أهداف ادخار',
              message: 'حدد أهدافك المالية (سفر، سيارة، زواج، طوارئ) وتابع تقدمك خطوة بخطوة',
              buttonText: 'إنشاء أول هدف',
              onButtonPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddEditGoalScreen()),
                );
              },
            )
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Total Savings Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGradientDark,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'إجمالي ما تم ادخاره للأهداف',
                            style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${totalTarget > 0 ? ((totalSaved / totalTarget) * 100).toStringAsFixed(0) : 0}% من الهدف الكلي',
                              style: const TextStyle(color: AppColors.primaryLight, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${CurrencyFormatter.format(totalSaved, currencyCode: finance.currencyCode)} / ${CurrencyFormatter.formatCompact(totalTarget, currencyCode: finance.currencyCode)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  'قائمة الأهداف (${goals.length})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 12),

                // Goals List
                ...goals.map((goal) {
                  final goalColor = Color(goal.colorValue);
                  final isDone = goal.isCompleted;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF131A24) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDone
                            ? Colors.green.withValues(alpha: 0.4)
                            : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: goalColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(AppIcons.getIcon(goal.iconKey), color: goalColor, size: 24),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      goal.title,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: isDark ? Colors.white : AppColors.lightTextPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isDone
                                          ? 'تم تحقيق الهدف بنجاح! 🎉'
                                          : 'المتبقي: ${CurrencyFormatter.format(goal.remainingAmount, currencyCode: finance.currencyCode)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isDone ? Colors.green : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${(goal.progress * 100).toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: isDone ? Colors.green : goalColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: goal.progress,
                              minHeight: 8,
                              backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                              valueColor: AlwaysStoppedAnimation<Color>(isDone ? Colors.green : goalColor),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (goal.targetDate != null)
                                Text(
                                  'الموعد: ${DateFormatter.formatShort(goal.targetDate!)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                  ),
                                )
                              else
                                const SizedBox(),
                              Row(
                                children: [
                                  if (!isDone)
                                    ElevatedButton.icon(
                                      onPressed: () => _showDepositDialog(context, goal, finance),
                                      icon: const Icon(Icons.add_rounded, size: 16),
                                      label: const Text('إيداع'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: goalColor,
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    ),
                                  const SizedBox(width: 6),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 18),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AddEditGoalScreen(initialGoal: goal),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 60),
              ],
            ),
    );
  }
}
