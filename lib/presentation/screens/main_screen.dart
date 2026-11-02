import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/quick_action_sheet.dart';
import 'accounts/transfer_screen.dart';
import 'analytics/analytics_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'debts/add_edit_debt_screen.dart';
import 'goals/add_edit_goal_screen.dart';
import 'hub/hub_screen.dart';
import 'settings/settings_screen.dart';
import 'transactions/add_edit_transaction_screen.dart';
import 'transactions/transactions_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  void _showQuickActions() {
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

    final screens = [
      DashboardScreen(onNavigateTab: (idx) => _onTabTapped(idx)),
      const TransactionsScreen(),
      const AnalyticsScreen(),
      const HubScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_main',
        onPressed: _showQuickActions,
        backgroundColor: AppColors.primary,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.miniCenterDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: isDark ? const Color(0xFF131A24) : Colors.white,
        elevation: 10,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left pair
              Row(
                children: [
                  _buildNavItem(0, Icons.dashboard_rounded, Icons.dashboard_outlined, 'الرئيسية'),
                  _buildNavItem(1, Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'المعاملات'),
                ],
              ),
              const SizedBox(width: 48), // Gap for Notch / Center FAB
              // Right pair
              Row(
                children: [
                  _buildNavItem(2, Icons.insights_rounded, Icons.insights_outlined, 'التقارير'),
                  _buildNavItem(3, Icons.grid_view_rounded, Icons.grid_view_outlined, 'الأدوات'),
                  _buildNavItem(4, Icons.settings_rounded, Icons.settings_outlined, 'الإعدادات'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isSelected = _currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isSelected
        ? (isDark ? AppColors.primaryLight : AppColors.primary)
        : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted);

    return InkWell(
      onTap: () => _onTabTapped(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSelected ? activeIcon : inactiveIcon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

