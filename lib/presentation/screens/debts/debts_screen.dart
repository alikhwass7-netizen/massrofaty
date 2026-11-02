import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/debt_model.dart';
import '../../../providers/finance_provider.dart';
import '../../widgets/empty_state_view.dart';
import 'add_edit_debt_screen.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showPaymentDialog(BuildContext context, DebtModel debt, FinanceProvider finance) {
    final controller = TextEditingController(text: debt.remainingAmount.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تسجيل دفعة لـ ${debt.personName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'المبلغ المتبقي: ${CurrencyFormatter.format(debt.remainingAmount, currencyCode: finance.currencyCode)}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'مبلغ الدفعة المدفوعة',
                suffixText: finance.currency.symbolAr,
                prefixIcon: const Icon(Icons.payment_rounded),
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
              await finance.payDebtPartialOrFull(debt, amount);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('تأكيد الدفعة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();
    final debts = finance.debts;

    final owesMeList = debts.where((d) => d.type == 'owes_me').toList();
    final iOweList = debts.where((d) => d.type == 'i_owe').toList();

    final totalOwesMe = owesMeList.where((d) => !d.isSettled).fold(0.0, (s, d) => s + d.remainingAmount);
    final totalIOwe = iOweList.where((d) => !d.isSettled).fold(0.0, (s, d) => s + d.remainingAmount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الديون والالتزامات'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'مستحقات لي (${owesMeList.where((d) => !d.isSettled).length})'),
            Tab(text: 'ديون عليّ (${iOweList.where((d) => !d.isSettled).length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_debts',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditDebtScreen()),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('تسجيل دين', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Summary Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF131A24) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('أموال مستحقة لك', style: TextStyle(fontSize: 12, color: AppColors.income)),
                      const SizedBox(height: 2),
                      Text(
                        CurrencyFormatter.formatCompact(totalOwesMe, currencyCode: finance.currencyCode),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.income),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 32, color: Colors.grey.withValues(alpha: 0.2)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('التزامات عليك', style: TextStyle(fontSize: 12, color: AppColors.expense)),
                      const SizedBox(height: 2),
                      Text(
                        CurrencyFormatter.formatCompact(totalIOwe, currencyCode: finance.currencyCode),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.expense),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDebtList(owesMeList, finance, isDark, true),
                _buildDebtList(iOweList, finance, isDark, false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebtList(List<DebtModel> list, FinanceProvider finance, bool isDark, bool isOwesMe) {
    if (list.isEmpty) {
      return EmptyStateView(
        icon: Icons.handshake_rounded,
        title: isOwesMe ? 'لا توجد مستحقات لك' : 'لا توجد ديون عليك',
        message: isOwesMe
            ? 'سجل أي مبالغ أقرضتها لأصدقاء أو عملاء لمتابعة سدادها'
            : 'ممتاز! ليس عليك أي التزامات مالية مسجلة حالياً',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 4, bottom: 80),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final debt = list[index];
        final isSettled = debt.isSettled;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF131A24) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSettled
                  ? Colors.green.withValues(alpha: 0.3)
                  : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: (isOwesMe ? AppColors.income : AppColors.expense).withValues(alpha: 0.15),
                          child: Icon(
                            isOwesMe ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                            color: isOwesMe ? AppColors.income : AppColors.expense,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              debt.personName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : AppColors.lightTextPrimary,
                              ),
                            ),
                            if (debt.dueDate != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'الاستحقاق: ${DateFormatter.formatShort(debt.dueDate!)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.format(debt.remainingAmount, currencyCode: finance.currencyCode),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isSettled ? Colors.green : (isOwesMe ? AppColors.income : AppColors.expense),
                          ),
                        ),
                        if (debt.paidAmount > 0)
                          Text(
                            'سُدد: ${CurrencyFormatter.formatCompact(debt.paidAmount, currencyCode: finance.currencyCode)}',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                      ],
                    ),
                  ],
                ),
                if (debt.note != null && debt.note!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    debt.note!,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: debt.progress,
                    minHeight: 5,
                    backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                    valueColor: AlwaysStoppedAnimation<Color>(isSettled ? Colors.green : AppColors.primary),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (isSettled)
                      const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 16),
                          SizedBox(width: 4),
                          Text('تم السداد بالكامل', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: () => _showPaymentDialog(context, debt, finance),
                        icon: const Icon(Icons.payments_outlined, size: 16),
                        label: const Text('تسجيل سداد دفعة'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => AddEditDebtScreen(initialDebt: debt)),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.expense),
                          onPressed: () async {
                            await finance.deleteDebt(debt.id);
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
      },
    );
  }
}
