import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class QuickActionSheet extends StatelessWidget {
  final VoidCallback onAddExpense;
  final VoidCallback onAddIncome;
  final VoidCallback onTransfer;
  final VoidCallback onAddDebt;
  final VoidCallback onAddGoal;

  const QuickActionSheet({
    super.key,
    required this.onAddExpense,
    required this.onAddIncome,
    required this.onTransfer,
    required this.onAddDebt,
    required this.onAddGoal,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? const Color(0xFF131A24) : Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 32, left: 24, right: 24),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Text(
            'إجراء سريع',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 18),

          // Primary Two Actions (Expense & Income)
          Row(
            children: [
              Expanded(
                child: _buildActionTile(
                  title: 'تسجيل مصروف',
                  subtitle: 'سحب مالي',
                  icon: Icons.arrow_upward_rounded,
                  color: AppColors.expense,
                  onTap: () {
                    Navigator.pop(context);
                    onAddExpense();
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildActionTile(
                  title: 'تسجيل دخل',
                  subtitle: 'إيداع مالي',
                  icon: Icons.arrow_downward_rounded,
                  color: AppColors.income,
                  onTap: () {
                    Navigator.pop(context);
                    onAddIncome();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Secondary Actions Row
          Row(
            children: [
              Expanded(
                child: _buildActionTile(
                  title: 'تحويل داخلي',
                  subtitle: 'بين المحافظ',
                  icon: Icons.sync_alt_rounded,
                  color: AppColors.transfer,
                  onTap: () {
                    Navigator.pop(context);
                    onTransfer();
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildActionTile(
                  title: 'دين أو التزام',
                  subtitle: 'لك أو عليك',
                  icon: Icons.handshake_rounded,
                  color: AppColors.accentGold,
                  onTap: () {
                    Navigator.pop(context);
                    onAddDebt();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.2), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
