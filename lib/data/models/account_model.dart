class AccountModel {
  final String id;
  final String name;
  final String type; // 'cash', 'bank', 'wallet', 'card', 'savings'
  final double balance;
  final double initialBalance;
  final String iconKey;
  final int colorValue;
  final bool isDefault;

  const AccountModel({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.initialBalance,
    required this.iconKey,
    required this.colorValue,
    this.isDefault = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'balance': balance,
      'initial_balance': initialBalance,
      'icon_key': iconKey,
      'color_value': colorValue,
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      balance: (map['balance'] as num).toDouble(),
      initialBalance: (map['initial_balance'] as num).toDouble(),
      iconKey: map['icon_key'] as String,
      colorValue: map['color_value'] as int,
      isDefault: (map['is_default'] as int) == 1,
    );
  }

  AccountModel copyWith({
    String? id,
    String? name,
    String? type,
    double? balance,
    double? initialBalance,
    String? iconKey,
    int? colorValue,
    bool? isDefault,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      initialBalance: initialBalance ?? this.initialBalance,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

