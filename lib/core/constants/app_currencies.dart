class AppCurrency {
  final String code;
  final String nameAr;
  final String symbolAr;
  final String symbolEn;

  const AppCurrency({
    required this.code,
    required this.nameAr,
    required this.symbolAr,
    required this.symbolEn,
  });
}

class AppCurrencies {
  static const List<AppCurrency> list = [
    AppCurrency(code: 'SAR', nameAr: 'ريال سعودي', symbolAr: 'ر.س', symbolEn: 'SAR'),
    AppCurrency(code: 'EGP', nameAr: 'جنيه مصري', symbolAr: 'ج.م', symbolEn: 'EGP'),
    AppCurrency(code: 'AED', nameAr: 'درهم إماراتي', symbolAr: 'د.إ', symbolEn: 'AED'),
    AppCurrency(code: 'KWD', nameAr: 'دينار كويتي', symbolAr: 'د.ك', symbolEn: 'KWD'),
    AppCurrency(code: 'QAR', nameAr: 'ريال قطري', symbolAr: 'ر.ق', symbolEn: 'QAR'),
    AppCurrency(code: 'BHD', nameAr: 'دينار بحريني', symbolAr: 'د.ب', symbolEn: 'BHD'),
    AppCurrency(code: 'OMR', nameAr: 'ريال عماني', symbolAr: 'ر.ع', symbolEn: 'OMR'),
    AppCurrency(code: 'JOD', nameAr: 'دينار أردني', symbolAr: 'د.أ', symbolEn: 'JOD'),
    AppCurrency(code: 'IQD', nameAr: 'دينار عراقي', symbolAr: 'د.ع', symbolEn: 'IQD'),
    AppCurrency(code: 'DZD', nameAr: 'دينار جزائري', symbolAr: 'د.ج', symbolEn: 'DZD'),
    AppCurrency(code: 'MAD', nameAr: 'درهم مغربي', symbolAr: 'د.م', symbolEn: 'MAD'),
    AppCurrency(code: 'TND', nameAr: 'دينار تونسي', symbolAr: 'د.ت', symbolEn: 'TND'),
    AppCurrency(code: 'USD', nameAr: 'دولار أمريكي', symbolAr: '\$', symbolEn: '\$'),
    AppCurrency(code: 'EUR', nameAr: 'يورو أوروبي', symbolAr: '€', symbolEn: '€'),
    AppCurrency(code: 'GBP', nameAr: 'جنيه إسترليني', symbolAr: '£', symbolEn: '£'),
    AppCurrency(code: 'TRY', nameAr: 'ليرة تركية', symbolAr: '₺', symbolEn: '₺'),
  ];

  static AppCurrency defaultCurrency = list[0]; // SAR default or EGP

  static AppCurrency fromCode(String code) {
    return list.firstWhere(
      (c) => c.code == code,
      orElse: () => defaultCurrency,
    );
  }
}

