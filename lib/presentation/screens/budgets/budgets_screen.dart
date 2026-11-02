import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/budget_model.dart';
import '../../../providers/finance_provider.dart';
import '../../widgets/empty_state_view.dart';
import 'add_edit_budget_dialog.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();
    final budgets = finance.budgets;

    // Calculate total budgeted and total spent on budgeted categories
    double totalBudgeted = 0.0;
    double totalSpentOnBudgets = 0.0;

    for (final b in budgets) {
      totalBudgeted += b.amount;
      totalSpentOnBudgets += finance.getCategorySpentThisMonth(b.categoryId);
    }

    final overallRatio = totalBudgeted > 0 ? (totalSpentOnBudgets / totalBudgeted).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الميزانيات الشهرية'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_budgets',
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const AddEditBudgetDialog(),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('ميزانية جديدة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: budgets.isEmpty
          ? EmptyStateView(
              icon: Icons.pie_chart_outline_rounded,
              title: 'لا توجد ميزانيات محددة',
              message: 'حدد ميزانيات شهرية لتصنيفاتك (كالمطاعم، التسوق، البقالة) لتفادي الإسراف',
              buttonText: 'تحديد ميزانية',
              onButtonPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => const AddEditBudgetDialog(),
                );
              },
            )
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Total Budget Overview Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'إجمالي الميزانيات المحددة للشهر',
                            style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${(overallRatio * 100).toStringAsFixed(0)}% مستهلك',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${CurrencyFormatter.format(totalSpentOnBudgets, currencyCode: finance.currencyCode)} / ${CurrencyFormatter.format(totalBudgeted, currencyCode: finance.currencyCode)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: overallRatio,
                          minHeight: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            overallRatio > 0.9 ? const Color(0xFFFDA4AF) : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  'تفاصيل الميزانيات بحسب التصنيف (${budgets.length})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 12),

                // Budget Items List
                ...budgets.map((b) => _buildBudgetCard(context, b, finance, isDark)),
                const SizedBox(height: 60),
              ],
            ),
    );
  }

  Widget _buildBudgetCard(BuildContext context, BudgetModel budget, FinanceProvider finance, bool isDark) {
    final cat = finance.getCategoryById(budget.categoryId);
    final spent = finance.getCategorySpentThisMonth(budget.categoryId);
    final remaining = budget.amount - spent;
    final ratio = budget.amount > 0 ? (spent / budget.amount).clamp(0.0, 1.0) : 0.0;
    final isExceeded = spent > budget.amount;

    final catColor = cat != null ? Color(cat.colorValue) : AppColors.primary;
    final progressColor = isExceeded
        ? AppColors.expense
        : ratio > 0.8
            ? AppColors.accentGold
            : AppColors.income;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131A24) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isExceeded
              ? AppColors.expense.withValues(alpha: 0.4)
              : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
          width: isExceeded ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => AddEditBudgetDialog(initialBudget: budget),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      cat != null ? AppIcons.getIcon(cat.iconKey) : Icons.category_rounded,
                      color: catColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cat?.nameAr ?? 'تصنيف',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isExceeded
                              ? 'تجاوزت الميزانية بمقدار ${CurrencyFormatter.format(spent - budget.amount, currencyCode: finance.currencyCode)} ⚠️'
                              : 'المتبقي: ${CurrencyFormatter.format(remaining, currencyCode: finance.currencyCode)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isExceeded ? AppColors.expense : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.format(spent, currencyCode: finance.currencyCode),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isExceeded ? AppColors.expense : (isDark ? Colors.white : AppColors.lightTextPrimary),
                        ),
                      ),
                      Text(
                        'من ${CurrencyFormatter.formatCompact(budget.amount, currencyCode: finance.currencyCode)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 6,
                  backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
