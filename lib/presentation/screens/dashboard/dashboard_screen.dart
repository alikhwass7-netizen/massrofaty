import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/account_model.dart';
import '../../../providers/finance_provider.dart';
import '../../widgets/balance_summary_card.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/quick_action_sheet.dart';
import '../../widgets/transaction_tile.dart';
import '../accounts/add_edit_account_screen.dart';
import '../accounts/transfer_screen.dart';
import '../debts/add_edit_debt_screen.dart';
import '../goals/add_edit_goal_screen.dart';
import '../transactions/add_edit_transaction_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigateTab;

  const DashboardScreen({super.key, this.onNavigateTab});

  void _showQuickActions(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => QuickActionSheet(
        onAddExpense: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditTransactionScreen(defaultType: 'expense'),
            ),
          );
        },
        onAddIncome: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditTransactionScreen(defaultType: 'income'),
            ),
          );
        },
        onTransfer: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TransferScreen()),
          );
        },
        onAddDebt: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditDebtScreen()),
          );
        },
        onAddGoal: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditGoalScreen()),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();

    if (finance.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final recentTransactions = finance.transactions.take(5).toList();
    final last7Days = finance.getLast7DaysSpending();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => finance.refreshAll(),
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Custom Header Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'مرحباً بك 👋',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                ),
                              ),
                              Text(
                                'مصروفاتي',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Quick Action / Add button
                      InkWell(
                        onTap: () => _showQuickActions(context),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.add_rounded, color: AppColors.primary, size: 20),
                              SizedBox(width: 4),
                              Text(
                                'إجراء',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Hero Balance Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: BalanceSummaryCard(
                    totalBalance: finance.totalBalance,
                    monthlyIncome: finance.totalIncomeThisMonth,
                    monthlyExpense: finance.totalExpenseThisMonth,
                    currencyCode: finance.currencyCode,
                  ),
                ),
              ),

              // Accounts Carousel
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'المحافظ والحسابات',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.lightTextPrimary,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const AddEditAccountScreen()),
                              );
                            },
                            child: const Row(
                              children: [
                                Icon(Icons.add, size: 16, color: AppColors.primaryLight),
                                SizedBox(width: 4),
                                Text(
                                  'إضافة حساب',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 105,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: finance.accounts.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final acc = finance.accounts[index];
                          return _buildAccountMiniCard(context, acc, finance.currencyCode, isDark);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Spending Chart (Last 7 Days)
              if (last7Days.any((d) => (d['amount'] as double) > 0)) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20, top: 22, bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF131A24) : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'حركة المصروفات (آخر 7 أيام)',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                                ),
                              ),
                              Icon(Icons.bar_chart_rounded, color: isDark ? Colors.white54 : Colors.black45, size: 20),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 120,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: (last7Days.map((e) => e['amount'] as double).reduce((a, b) => a > b ? a : b) * 1.25)
                                    .clamp(100.0, double.infinity),
                                barTouchData: BarTouchData(
                                  touchTooltipData: BarTouchTooltipData(
                                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                      return BarTooltipItem(
                                        CurrencyFormatter.formatCompact(rod.toY, currencyCode: finance.currencyCode),
                                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                                      );
                                    },
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (val, meta) {
                                        final idx = val.toInt();
                                        if (idx >= 0 && idx < last7Days.length) {
                                          final date = last7Days[idx]['day'] as DateTime;
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 6),
                                            child: Text(
                                              '${date.day}/${date.month}',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                              ),
                                            ),
                                          );
                                        }
                                        return const SizedBox();
                                      },
                                    ),
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                gridData: const FlGridData(show: false),
                                barGroups: List.generate(last7Days.length, (idx) {
                                  final amount = last7Days[idx]['amount'] as double;
                                  return BarChartGroupData(
                                    x: idx,
                                    barRods: [
                                      BarChartRodData(
                                        toY: amount,
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFF43F5E), Color(0xFFFB7185)],
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                        ),
                                        width: 14,
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],

              // Recent Transactions Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 22, bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'آخر المعاملات',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.lightTextPrimary,
                        ),
                      ),
                      if (recentTransactions.isNotEmpty && onNavigateTab != null)
                        InkWell(
                          onTap: () => onNavigateTab!(1), // Switch to Transactions tab
                          child: const Text(
                            'عرض الكل',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Recent Transactions List or Empty State
              if (recentTransactions.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyStateView(
                    icon: Icons.receipt_long_rounded,
                    title: 'لا توجد معاملات بعد',
                    message: 'سجل أول مصروف أو دخل وابدأ بالتحكم في أموالك بذكاء!',
                    buttonText: 'تسجيل معاملة أولى',
                    onButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddEditTransactionScreen(defaultType: 'expense'),
                        ),
                      );
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(left: 20, right: 20, bottom: 40),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final tx = recentTransactions[index];
                        final cat = finance.getCategoryById(tx.categoryId);
                        final acc = finance.getAccountById(tx.accountId);
                        final toAcc = tx.toAccountId != null ? finance.getAccountById(tx.toAccountId!) : null;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TransactionTile(
                            transaction: tx,
                            category: cat,
                            account: acc,
                            toAccount: toAcc,
                            currencyCode: finance.currencyCode,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEditTransactionScreen(initialTransaction: tx),
                                ),
                              );
                            },
                            onDelete: () => finance.deleteTransaction(tx),
                          ),
                        );
                      },
                      childCount: recentTransactions.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountMiniCard(BuildContext context, AccountModel acc, String currencyCode, bool isDark) {
    final accColor = Color(acc.colorValue);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddEditAccountScreen(initialAccount: acc),
          ),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 155,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF131A24) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(AppIcons.getIcon(acc.iconKey), color: accColor, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    acc.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.lightTextPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text(
              CurrencyFormatter.format(acc.balance, currencyCode: currencyCode),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: acc.balance >= 0
                    ? (isDark ? Colors.white : AppColors.lightTextPrimary)
                    : AppColors.expense,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
