import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/finance_provider.dart';
import '../accounts/accounts_screen.dart';
import '../budgets/budgets_screen.dart';
import '../debts/debts_screen.dart';
import '../goals/savings_goals_screen.dart';

class HubScreen extends StatelessWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الأدوات المالية'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          _buildHubTile(
            context: context,
            title: 'المحافظ والحسابات',
            subtitle: '${finance.accounts.length} حسابات • رصيد كلي: ${CurrencyFormatter.formatCompact(finance.totalBalance, currencyCode: finance.currencyCode)}',
            icon: Icons.account_balance_wallet_rounded,
            color: AppColors.primary,
            isDark: isDark,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountsScreen()));
            },
          ),
          const SizedBox(height: 14),

          _buildHubTile(
            context: context,
            title: 'الميزانيات الشهرية',
            subtitle: '${finance.budgets.length} ميزانيات محددة لهذا الشهر',
            icon: Icons.pie_chart_rounded,
            color: AppColors.accentGold,
            isDark: isDark,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const BudgetsScreen()));
            },
          ),
          const SizedBox(height: 14),

          _buildHubTile(
            context: context,
            title: 'الديون والالتزامات',
            subtitle: '${finance.debts.where((d) => !d.isSettled).length} التزامات نشطة (لك وعليك)',
            icon: Icons.handshake_rounded,
            color: AppColors.income,
            isDark: isDark,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const DebtsScreen()));
            },
          ),
          const SizedBox(height: 14),

          _buildHubTile(
            context: context,
            title: 'أهداف الادخار',
            subtitle: '${finance.savingGoals.length} أهداف ادخارية قيد التحقيق',
            icon: Icons.flag_rounded,
            color: AppColors.accentPurple,
            isDark: isDark,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SavingsGoalsScreen()));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHubTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF131A24) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_left_rounded, color: isDark ? Colors.white38 : Colors.black26),
          ],
        ),
      ),
    );
  }
}
