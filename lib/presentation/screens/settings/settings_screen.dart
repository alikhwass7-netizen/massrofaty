import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_currencies.dart';
import '../../../core/services/export_service.dart';
import '../../../providers/finance_provider.dart';
import '../../../providers/security_provider.dart';
import '../../../providers/theme_provider.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showCurrencyPicker(BuildContext context, FinanceProvider finance) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Material(
          color: isDark ? const Color(0xFF131A24) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 24, left: 20, right: 20),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const Text(
                'اختر العملة الرئيسية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.5),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: AppCurrencies.list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final curr = AppCurrencies.list[index];
                    final isSelected = curr.code == finance.currencyCode;

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          curr.symbolAr,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ),
                      title: Text(curr.nameAr, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${curr.code} (${curr.symbolEn})'),
                      trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        finance.setCurrency(curr.code);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
      },
    );
  }

  void _showPinDialog(BuildContext context, SecurityProvider security) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعيين رمز القفل (PIN)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('أدخل رمز مرور مكون من 4 أرقام لقفل التطبيق'),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: '••••',
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              final pin = controller.text.trim();
              if (pin.length == 4) {
                await security.setPin(pin);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('تفعيل'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = context.watch<FinanceProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final security = context.watch<SecurityProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Section: Preferences
          _buildSectionHeader('التفضيلات العامة', isDark),
          _buildSettingsCard(
            isDark: isDark,
            children: [
              ListTile(
                leading: _buildIcon(Icons.currency_exchange_rounded, AppColors.primary),
                title: const Text('العملة الرئيسية'),
                subtitle: Text('${finance.currency.nameAr} (${finance.currency.symbolAr})'),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => _showCurrencyPicker(context, finance),
              ),
              const Divider(height: 1),
              ListTile(
                leading: _buildIcon(Icons.dark_mode_outlined, AppColors.accentPurple),
                title: const Text('المظهر الداكن'),
                subtitle: Text(
                  themeProvider.themeMode == ThemeMode.system
                      ? 'تلقائي (حسب النظام)'
                      : themeProvider.themeMode == ThemeMode.dark
                          ? 'داكن دائماً'
                          : 'فاتح دائماً',
                ),
                trailing: DropdownButton<ThemeMode>(
                  value: themeProvider.themeMode,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: ThemeMode.system, child: Text('النظام')),
                    DropdownMenuItem(value: ThemeMode.light, child: Text('فاتح')),
                    DropdownMenuItem(value: ThemeMode.dark, child: Text('داكن')),
                  ],
                  onChanged: (mode) {
                    if (mode != null) themeProvider.setThemeMode(mode);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Section: Security
          _buildSectionHeader('الأمان والخصوصية (iOS)', isDark),
          _buildSettingsCard(
            isDark: isDark,
            children: [
              SwitchListTile(
                secondary: _buildIcon(Icons.face_unlock_rounded, AppColors.accentBlue),
                title: const Text('بصمة الوجه / الإصبع (Face ID)'),
                subtitle: const Text('قفل التطبيق وطلب الهوية عند الدخول'),
                value: security.isBiometricEnabled,
                activeThumbColor: AppColors.primary,
                onChanged: (val) async {
                  HapticFeedback.lightImpact();
                  await security.setBiometricEnabled(val);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: _buildIcon(Icons.pin_rounded, AppColors.accentGold),
                title: const Text('رمز المرور (PIN)'),
                subtitle: Text(security.isPinEnabled ? 'مفعّل برمز خاص' : 'معطّل'),
                value: security.isPinEnabled,
                activeThumbColor: AppColors.primary,
                onChanged: (val) {
                  if (val) {
                    _showPinDialog(context, security);
                  } else {
                    security.disablePin();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Section: Backup & Data
          _buildSectionHeader('النسخ الاحتياطي وتصدير البيانات', isDark),
          _buildSettingsCard(
            isDark: isDark,
            children: [
              ListTile(
                leading: _buildIcon(Icons.table_chart_outlined, AppColors.income),
                title: const Text('تصدير المعاملات (Excel / CSV)'),
                subtitle: const Text('مشاركة ملف جدول بجميع المصاريف والدخل'),
                trailing: const Icon(Icons.share_outlined, size: 20),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await ExportService.exportTransactionsToCSV(
                    transactions: finance.transactions,
                    categories: finance.categories,
                    accounts: finance.accounts,
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: _buildIcon(Icons.cloud_upload_outlined, AppColors.accentBlue),
                title: const Text('نسخة احتياطية كاملة (JSON)'),
                subtitle: const Text('حفظ نسخة شاملة لكافة حساباتك ومعاملاتك'),
                trailing: const Icon(Icons.ios_share_rounded, size: 20),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await ExportService.exportFullBackupJSON(
                    transactions: finance.transactions,
                    accounts: finance.accounts,
                    categories: finance.categories,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Section: Privacy Policy
          _buildSectionHeader('الخصوصية والبيانات', isDark),
          _buildSettingsCard(
            isDark: isDark,
            children: [
              ListTile(
                leading: _buildIcon(Icons.privacy_tip_outlined, AppColors.primary),
                title: const Text('سياسة الخصوصية'),
                subtitle: const Text('تعرف على كيفية حماية بياناتك محلياً 100%'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required bool isDark, required List<Widget> children}) {
    return Material(
      color: isDark ? const Color(0xFF131A24) : Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
