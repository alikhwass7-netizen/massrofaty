import 'package:flutter/material.dart';

class AppIcons {
  static const Map<String, IconData> categoryIcons = {
    // Expense
    'food': Icons.restaurant_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'groceries': Icons.local_grocery_store_rounded,
    'transport': Icons.directions_car_rounded,
    'bills': Icons.receipt_long_rounded,
    'housing': Icons.home_rounded,
    'health': Icons.local_hospital_rounded,
    'entertainment': Icons.movie_filter_rounded,
    'education': Icons.school_rounded,
    'family': Icons.family_restroom_rounded,
    'travel': Icons.flight_takeoff_rounded,
    'gifts': Icons.card_giftcard_rounded,
    'cafe': Icons.local_cafe_rounded,
    'sport': Icons.fitness_center_rounded,
    'maintenance': Icons.build_rounded,
    'electronics': Icons.devices_rounded,
    'other_expense': Icons.category_rounded,

    // Income
    'salary': Icons.account_balance_wallet_rounded,
    'freelance': Icons.laptop_mac_rounded,
    'investment': Icons.trending_up_rounded,
    'business': Icons.storefront_rounded,
    'bonus': Icons.military_tech_rounded,
    'rental': Icons.real_estate_agent_rounded,
    'gift_income': Icons.redeem_rounded,
    'other_income': Icons.savings_rounded,

    // Accounts
    'cash': Icons.payments_rounded,
    'bank': Icons.account_balance_rounded,
    'wallet': Icons.wallet_rounded,
    'card': Icons.credit_card_rounded,
    'savings': Icons.savings_rounded,
    'crypto': Icons.currency_bitcoin_rounded,

    // Goals & Debts
    'goal': Icons.flag_rounded,
    'debt_in': Icons.arrow_downward_rounded,
    'debt_out': Icons.arrow_upward_rounded,
  };

  static IconData getIcon(String key) {
    return categoryIcons[key] ?? Icons.category_rounded;
  }
}

