import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/export_service.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/finance_provider.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/transaction_tile.dart';
import 'add_edit_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all'; // 'all', 'expense', 'income', 'transfer'
  int _selectedMonthOffset = 0; // 0 = current month, -1 = last month, etc.

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();

    final now = DateTime.now();
    final targetMonthDate = DateTime(now.year, now.month + _selectedMonthOffset, 1);

    // Filter transactions
    final filtered = finance.transactions.where((tx) {
      // Month filter
      if (tx.date.year != targetMonthDate.year || tx.date.month != targetMonthDate.month) {
        return false;
      }
      // Type filter
      if (_selectedFilter != 'all' && tx.type != _selectedFilter) {
        return false;
      }
      // Search query
      final q = _searchController.text.trim().toLowerCase();
      if (q.isNotEmpty) {
        final cat = finance.getCategoryById(tx.categoryId);
        final acc = finance.getAccountById(tx.accountId);
        final note = tx.note?.toLowerCase() ?? '';
        final catName = cat?.nameAr.toLowerCase() ?? '';
        final accName = acc?.name.toLowerCase() ?? '';
        if (!note.contains(q) && !catName.contains(q) && !accName.contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    // Calculate totals for filtered list
    final filteredExpense = filtered
        .where((t) => t.type == 'expense')
        .fold(0.0, (sum, t) => sum + t.amount);
    final filteredIncome = filtered
        .where((t) => t.type == 'income')
        .fold(0.0, (sum, t) => sum + t.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل المعاملات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: 'تصدير كملف CSV',
            onPressed: () async {
              HapticFeedback.lightImpact();
              await ExportService.exportTransactionsToCSV(
                transactions: finance.transactions,
                categories: finance.categories,
                accounts: finance.accounts,
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_transactions',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditTransactionScreen(defaultType: 'expense'),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('معاملة جديدة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Month Selector Carousel
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF131A24) : Colors.white,
              border: Border(
                bottom: BorderSide(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () {
                    setState(() => _selectedMonthOffset--);
                  },
                ),
                Text(
                  '${_getMonthName(targetMonthDate.month)} ${targetMonthDate.year}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: _selectedMonthOffset < 0
                      ? () {
                          setState(() => _selectedMonthOffset++);
                        }
                      : null,
                ),
              ],
            ),
          ),

          // Search Field
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'ابحث في المعاملات، التصنيفات، الملاحظات...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                _buildFilterChip('الكل', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('المصاريف 💸', 'expense'),
                const SizedBox(width: 8),
                _buildFilterChip('الدخل 💰', 'income'),
                const SizedBox(width: 8),
                _buildFilterChip('التحويلات ⇄', 'transfer'),
              ],
            ),
          ),

          // Quick Filter Summary Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'المصروف: -${CurrencyFormatter.formatCompact(filteredExpense, currencyCode: finance.currencyCode)}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.expense),
                ),
                Text(
                  'الدخل: +${CurrencyFormatter.formatCompact(filteredIncome, currencyCode: finance.currencyCode)}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.income),
                ),
              ],
            ),
          ),

          // List of Transactions or Empty State
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.receipt_long_rounded,
                    title: 'لا توجد معاملات مطابقة',
                    message: 'لم يتم العثور على أي معاملات في هذا الشهر أو مع هذا الفلتر',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 80),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final tx = filtered[index];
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
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : null,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 13,
      ),
      onSelected: (val) {
        if (val) {
          setState(() => _selectedFilter = value);
        }
      },
    );
  }

  String _getMonthName(int month) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر'
    ];
    return months[month - 1];
  }
}
