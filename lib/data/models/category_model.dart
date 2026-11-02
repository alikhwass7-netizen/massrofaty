class CategoryModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String iconKey;
  final int colorValue;
  final String type; // 'expense' or 'income'
  final bool isDefault;

  const CategoryModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.iconKey,
    required this.colorValue,
    required this.type,
    this.isDefault = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'icon_key': iconKey,
      'color_value': colorValue,
      'type': type,
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      nameAr: map['name_ar'] as String,
      nameEn: map['name_en'] as String,
      iconKey: map['icon_key'] as String,
      colorValue: map['color_value'] as int,
      type: map['type'] as String,
      isDefault: (map['is_default'] as int) == 1,
    );
  }

  CategoryModel copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    String? iconKey,
    int? colorValue,
    String? type,
    bool? isDefault,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
