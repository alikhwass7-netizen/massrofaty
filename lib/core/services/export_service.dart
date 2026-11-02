import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/account_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';

class ExportService {
  static Future<void> exportTransactionsToCSV({
    required List<TransactionModel> transactions,
    required List<CategoryModel> categories,
    required List<AccountModel> accounts,
  }) async {
    final categoryMap = {for (var c in categories) c.id: c.nameAr};
    final accountMap = {for (var a in accounts) a.id: a.name};

    final List<List<dynamic>> rows = [
      ['المعرف', 'النوع', 'المبلغ', 'التصنيف', 'الحساب', 'التاريخ', 'ملاحظات']
    ];

    for (final tx in transactions) {
      final typeAr = tx.type == 'expense'
          ? 'مصروف'
          : tx.type == 'income'
              ? 'دخل'
              : 'تحويل';
      final catName = categoryMap[tx.categoryId] ?? 'غير محدد';
      final accName = accountMap[tx.accountId] ?? 'غير محدد';

      rows.add([
        tx.id,
        typeAr,
        tx.amount,
        catName,
        accName,
        tx.date.toIso8601String().split('T').first,
        tx.note ?? '',
      ]);
    }

    final csvData = csv.encode(rows);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/masroofaty_transactions_${DateTime.now().millisecondsSinceEpoch}.csv');
    await file.writeAsString(csvData);

    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  static Future<void> exportFullBackupJSON({
    required List<TransactionModel> transactions,
    required List<AccountModel> accounts,
    required List<CategoryModel> categories,
  }) async {
    final Map<String, dynamic> backupData = {
      'app': 'masroofaty',
      'version': '1.0.0',
      'timestamp': DateTime.now().toIso8601String(),
      'transactions': transactions.map((t) => t.toMap()).toList(),
      'accounts': accounts.map((a) => a.toMap()).toList(),
      'categories': categories.map((c) => c.toMap()).toList(),
    };

    final jsonString = jsonEncode(backupData);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/masroofaty_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(jsonString);

    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }
}
