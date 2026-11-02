import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('سياسة الخصوصية'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_user_rounded, color: Colors.white, size: 36),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'خصوصيتك أولويتنا المطلقة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'تطبيق مصروفاتي يعمل محلياً بالكامل دون أي خوادم خارجية.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _buildPolicySection(
            icon: Icons.storage_rounded,
            title: '1. التخزين المحلي الكامل (Offline-First)',
            content:
                'جميع بياناتك المالية، بما في ذلك المعاملات، الحسابات، الميزانيات، والديون، يتم تخزينها محلياً فقط على ذاكرة جهازك عبر قاعدة بيانات مشفرة ومؤمنة (SQLite). لا يتم إرسال أي معلومة إلى أي خادم خارجي أو سحابي إطلاقاً.',
            isDark: isDark,
          ),
          const SizedBox(height: 14),

          _buildPolicySection(
            icon: Icons.no_accounts_rounded,
            title: '2. لا يتطلب تسجيل دخول أو حساب شخصي',
            content:
                'لا يطلب التطبيق بريدك الإلكتروني، رقم هاتفك، اسمك، أو أي بيانات تعريفية شخصية، مما يضمن هويتك المجهولة تماماً واستقلالية بياناتك.',
            isDark: isDark,
          ),
          const SizedBox(height: 14),

          _buildPolicySection(
            icon: Icons.fingerprint_rounded,
            title: '3. حماية البصمة وقفل الشاشة (Face ID / Touch ID)',
            content:
                'عند تفعيل خاصية القفل ببصمة الوجه أو رمز المرور، تتم عملية التحقق بالكامل عبر نظام التشغيل (iOS / Android) المحلي بجهازك ولا يستطيع التطبيق الاطلاع على بياناتك البيومترية الحيوية أو حفظها.',
            isDark: isDark,
          ),
          const SizedBox(height: 14),

          _buildPolicySection(
            icon: Icons.ios_share_rounded,
            title: '4. تصدير ومشاركة البيانات',
            content:
                'البيانات ملكك بالكامل. يمكنك تصدير سجل معاملاتك بصيغة ملفات Excel / CSV أو أخذ نسخة احتياطية JSON ومشاركتها أو حفظها أينما تشاء بإرادتك الشخصية.',
            isDark: isDark,
          ),
          const SizedBox(height: 14),

          _buildPolicySection(
            icon: Icons.block_rounded,
            title: '5. عدم وجود إعلانات أو أدوات تتبع (No Ads / No Trackers)',
            content:
                'تطبيق مصروفاتي خالٍ تماماً من أي برمجيات إعلانية أو أدوات تحليل سلوك المستخدم الخارجية، ولا يتم تتبع أي نشاط داخل التطبيق.',
            isDark: isDark,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildPolicySection({
    required IconData icon,
    required String title,
    required String content,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131A24) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

