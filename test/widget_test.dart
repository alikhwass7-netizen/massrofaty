import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:massroofaty/presentation/screens/settings/privacy_policy_screen.dart';
import 'package:massroofaty/presentation/screens/splash/splash_screen.dart';
import 'package:massroofaty/presentation/widgets/custom_card.dart';
import 'package:massroofaty/presentation/widgets/empty_state_view.dart';
import 'package:massroofaty/presentation/widgets/balance_summary_card.dart';
import 'package:massroofaty/providers/finance_provider.dart';
import 'package:massroofaty/providers/security_provider.dart';
import 'package:massroofaty/providers/theme_provider.dart';

void main() {
  testWidgets('SplashScreen renders title and sub-elements', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => FinanceProvider()),
          ChangeNotifierProvider(create: (_) => SecurityProvider()),
        ],
        child: const MaterialApp(
          home: SplashScreen(),
        ),
      ),
    );

    expect(find.text('مصروفاتي'), findsOneWidget);
    expect(find.text('إدارة مالية ذكية ومحلية 100%'), findsOneWidget);
  });

  testWidgets('PrivacyPolicyScreen renders title and policy items', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PrivacyPolicyScreen(),
      ),
    );

    expect(find.text('سياسة الخصوصية'), findsOneWidget);
    expect(find.text('خصوصيتك أولويتنا المطلقة'), findsOneWidget);
    expect(find.text('1. التخزين المحلي الكامل (Offline-First)'), findsOneWidget);
  });
  testWidgets('CustomCard renders child properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CustomCard(
            child: Text('بطاقة اختبار'),
          ),
        ),
      ),
    );

    expect(find.text('بطاقة اختبار'), findsOneWidget);
  });

  testWidgets('EmptyStateView renders title, message and button', (WidgetTester tester) async {
    bool clicked = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateView(
            icon: Icons.receipt_rounded,
            title: 'لا توجد بيانات',
            message: 'قم بإضافة معاملة أولى',
            buttonText: 'إضافة',
            onButtonPressed: () => clicked = true,
          ),
        ),
      ),
    );

    expect(find.text('لا توجد بيانات'), findsOneWidget);
    expect(find.text('قم بإضافة معاملة أولى'), findsOneWidget);
    expect(find.text('إضافة'), findsOneWidget);

    await tester.tap(find.text('إضافة'));
    expect(clicked, true);
  });

  testWidgets('BalanceSummaryCard displays balance and currency', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BalanceSummaryCard(
            totalBalance: 12500.0,
            monthlyIncome: 15000.0,
            monthlyExpense: 2500.0,
            currencyCode: 'SAR',
          ),
        ),
      ),
    );

    expect(find.text('إجمالي الرصيد المتوفر'), findsOneWidget);
    expect(find.text('الدخل (الشهر)'), findsOneWidget);
    expect(find.text('المصروف (الشهر)'), findsOneWidget);
  });
}
