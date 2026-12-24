/// Immutable worldwide currency entry for the Zakat Calculator.
///
/// Default gold & silver rates per gram are derived from USD baseline rates
/// (`_baseGoldUsdPerGram` & `_baseSilverUsdPerGram`) multiplied by
/// [usdExchangeRate], and users can fine-tune their exact local market rate
/// inside the calculator at any time.
class ZakatCurrency {
  const ZakatCurrency({
    required this.code,
    required this.symbol,
    required this.flag,
    required this.nameEn,
    required this.usdExchangeRate,
    this.nameUr,
    this.decimals = 0,
  });

  final String code;
  final String symbol;
  final String flag;
  final String nameEn;
  final String? nameUr;
  final double usdExchangeRate;
  final int decimals;

  static const double _baseGoldUsdPerGram = 88.0;
  static const double _baseSilverUsdPerGram = 1.05;

  double get defaultGoldPerGram => _roundRate(_baseGoldUsdPerGram * usdExchangeRate);
  double get defaultSilverPerGram => _roundRate(_baseSilverUsdPerGram * usdExchangeRate);

  static double _roundRate(double raw) {
    if (raw >= 100) return raw.roundToDouble();
    return (raw * 100).roundToDouble() / 100;
  }

  String localizedName({required bool isUrdu}) =>
      (isUrdu && nameUr != null) ? nameUr! : nameEn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ZakatCurrency && other.code == code);

  @override
  int get hashCode => code.hashCode;
}

/// Complete catalog of 120+ worldwide currencies with popular Islamic & global
/// currencies highlighted first for instant 1-tap selection.
abstract final class ZakatCurrenciesCatalog {
  static const ZakatCurrency defaultCurrency = ZakatCurrency(
    code: 'PKR',
    symbol: 'Rs',
    flag: '🇵🇰',
    nameEn: 'Pakistani Rupee',
    nameUr: 'پاکستانی روپیہ',
    usdExchangeRate: 278.5,
  );

  static const List<String> popularCodes = [
    'PKR',
    'USD',
    'GBP',
    'SAR',
    'AED',
    'EUR',
    'INR',
    'MYR',
    'IDR',
    'TRY',
    'EGP',
    'CAD',
    'AUD',
    'BDT',
  ];

  static const List<ZakatCurrency> all = [
    defaultCurrency,
    ZakatCurrency(code: 'USD', symbol: '\$', flag: '🇺🇸', nameEn: 'US Dollar', nameUr: 'امریکی ڈالر', usdExchangeRate: 1.0, decimals: 2),
    ZakatCurrency(code: 'GBP', symbol: '£', flag: '🇬🇧', nameEn: 'British Pound', nameUr: 'برطانوی پاؤنڈ', usdExchangeRate: 0.79, decimals: 2),
    ZakatCurrency(code: 'EUR', symbol: '€', flag: '🇪🇺', nameEn: 'Euro', nameUr: 'یورو', usdExchangeRate: 0.93, decimals: 2),
    ZakatCurrency(code: 'SAR', symbol: 'SAR', flag: '🇸🇦', nameEn: 'Saudi Riyal', nameUr: 'سعودی ریال', usdExchangeRate: 3.75),
    ZakatCurrency(code: 'AED', symbol: 'AED', flag: '🇦🇪', nameEn: 'UAE Dirham', nameUr: 'اماراتی درہم', usdExchangeRate: 3.67),
    ZakatCurrency(code: 'INR', symbol: '₹', flag: '🇮🇳', nameEn: 'Indian Rupee', nameUr: 'بھارتی روپیہ', usdExchangeRate: 85.0),
    ZakatCurrency(code: 'BDT', symbol: '৳', flag: '🇧🇩', nameEn: 'Bangladeshi Taka', nameUr: 'بنگلہ دیشی ٹکہ', usdExchangeRate: 120.0),
    ZakatCurrency(code: 'MYR', symbol: 'RM', flag: '🇲🇾', nameEn: 'Malaysian Ringgit', nameUr: 'ملائیشین رنگٹ', usdExchangeRate: 4.45, decimals: 2),
    ZakatCurrency(code: 'IDR', symbol: 'Rp', flag: '🇮🇩', nameEn: 'Indonesian Rupiah', nameUr: 'انڈونیشین روپیہ', usdExchangeRate: 16200.0),
    ZakatCurrency(code: 'TRY', symbol: '₺', flag: '🇹🇷', nameEn: 'Turkish Lira', nameUr: 'ترک لیرا', usdExchangeRate: 35.2),
    ZakatCurrency(code: 'EGP', symbol: 'E£', flag: '🇪🇬', nameEn: 'Egyptian Pound', nameUr: 'مصری پاؤنڈ', usdExchangeRate: 50.5),
    ZakatCurrency(code: 'CAD', symbol: 'CA\$', flag: '🇨🇦', nameEn: 'Canadian Dollar', nameUr: 'کینیڈین ڈالر', usdExchangeRate: 1.41, decimals: 2),
    ZakatCurrency(code: 'AUD', symbol: 'A\$', flag: '🇦🇺', nameEn: 'Australian Dollar', nameUr: 'آسٹریلین ڈالر', usdExchangeRate: 1.58, decimals: 2),
    ZakatCurrency(code: 'QAR', symbol: 'QAR', flag: '🇶🇦', nameEn: 'Qatari Riyal', nameUr: 'قطری ریال', usdExchangeRate: 3.64),
    ZakatCurrency(code: 'KWD', symbol: 'KD', flag: '🇰🇼', nameEn: 'Kuwaiti Dinar', nameUr: 'کویتی دینار', usdExchangeRate: 0.31, decimals: 2),
    ZakatCurrency(code: 'BHD', symbol: 'BD', flag: '🇧🇭', nameEn: 'Bahraini Dinar', nameUr: 'بحرینی دینار', usdExchangeRate: 0.38, decimals: 2),
    ZakatCurrency(code: 'OMR', symbol: 'OMR', flag: '🇴🇲', nameEn: 'Omani Rial', nameUr: 'عمانی ریال', usdExchangeRate: 0.385, decimals: 2),
    ZakatCurrency(code: 'JOD', symbol: 'JD', flag: '🇯🇴', nameEn: 'Jordanian Dinar', nameUr: 'اردنی دینار', usdExchangeRate: 0.71, decimals: 2),
    ZakatCurrency(code: 'AFN', symbol: '؋', flag: '🇦🇫', nameEn: 'Afghan Afghani', nameUr: 'افغان افغانی', usdExchangeRate: 70.0),
    ZakatCurrency(code: 'ALL', symbol: 'L', flag: '🇦🇱', nameEn: 'Albanian Lek', usdExchangeRate: 92.0),
    ZakatCurrency(code: 'DZD', symbol: 'DA', flag: '🇩🇿', nameEn: 'Algerian Dinar', usdExchangeRate: 134.0),
    ZakatCurrency(code: 'AOA', symbol: 'Kz', flag: '🇦🇴', nameEn: 'Angolan Kwanza', usdExchangeRate: 912.0),
    ZakatCurrency(code: 'ARS', symbol: 'ARS', flag: '🇦🇷', nameEn: 'Argentine Peso', usdExchangeRate: 1020.0),
    ZakatCurrency(code: 'AMD', symbol: '֏', flag: '🇦🇲', nameEn: 'Armenian Dram', usdExchangeRate: 396.0),
    ZakatCurrency(code: 'AZN', symbol: '₼', flag: '🇦🇿', nameEn: 'Azerbaijani Manat', usdExchangeRate: 1.70, decimals: 2),
    ZakatCurrency(code: 'BSD', symbol: 'B\$', flag: '🇧🇸', nameEn: 'Bahamian Dollar', usdExchangeRate: 1.0, decimals: 2),
    ZakatCurrency(code: 'BBD', symbol: 'Bds\$', flag: '🇧🇧', nameEn: 'Barbadian Dollar', usdExchangeRate: 2.0, decimals: 2),
    ZakatCurrency(code: 'BYN', symbol: 'Br', flag: '🇧🇾', nameEn: 'Belarusian Ruble', usdExchangeRate: 3.27, decimals: 2),
    ZakatCurrency(code: 'BZD', symbol: 'BZ\$', flag: '🇧🇿', nameEn: 'Belize Dollar', usdExchangeRate: 2.0, decimals: 2),
    ZakatCurrency(code: 'BMD', symbol: 'BD\$', flag: '🇧🇲', nameEn: 'Bermudian Dollar', usdExchangeRate: 1.0, decimals: 2),
    ZakatCurrency(code: 'BTN', symbol: 'Nu', flag: '🇧🇹', nameEn: 'Bhutanese Ngultrum', usdExchangeRate: 85.0),
    ZakatCurrency(code: 'BOB', symbol: 'Bs', flag: '🇧🇴', nameEn: 'Bolivian Boliviano', usdExchangeRate: 6.91, decimals: 2),
    ZakatCurrency(code: 'BAM', symbol: 'KM', flag: '🇧🇦', nameEn: 'Bosnia-Herzegovina Mark', usdExchangeRate: 1.82, decimals: 2),
    ZakatCurrency(code: 'BWP', symbol: 'P', flag: '🇧🇼', nameEn: 'Botswana Pula', usdExchangeRate: 13.7, decimals: 2),
    ZakatCurrency(code: 'BRL', symbol: 'R\$', flag: '🇧🇷', nameEn: 'Brazilian Real', usdExchangeRate: 6.05, decimals: 2),
    ZakatCurrency(code: 'BND', symbol: 'B\$', flag: '🇧🇳', nameEn: 'Brunei Dollar', usdExchangeRate: 1.35, decimals: 2),
    ZakatCurrency(code: 'BGN', symbol: 'лв', flag: '🇧🇬', nameEn: 'Bulgarian Lev', usdExchangeRate: 1.82, decimals: 2),
    ZakatCurrency(code: 'BIF', symbol: 'FBu', flag: '🇧🇮', nameEn: 'Burundian Franc', usdExchangeRate: 2910.0),
    ZakatCurrency(code: 'KHR', symbol: '៛', flag: '🇰🇭', nameEn: 'Cambodian Riel', usdExchangeRate: 4060.0),
    ZakatCurrency(code: 'XAF', symbol: 'FCFA', flag: '🇨🇲', nameEn: 'Central African CFA Franc', usdExchangeRate: 610.0),
    ZakatCurrency(code: 'CLP', symbol: 'CLP', flag: '🇨🇱', nameEn: 'Chilean Peso', usdExchangeRate: 985.0),
    ZakatCurrency(code: 'CNY', symbol: '¥', flag: '🇨🇳', nameEn: 'Chinese Yuan', usdExchangeRate: 7.28, decimals: 2),
    ZakatCurrency(code: 'COP', symbol: 'COP', flag: '🇨🇴', nameEn: 'Colombian Peso', usdExchangeRate: 4380.0),
    ZakatCurrency(code: 'KMF', symbol: 'CF', flag: '🇰🇲', nameEn: 'Comorian Franc', usdExchangeRate: 458.0),
    ZakatCurrency(code: 'CRC', symbol: '₡', flag: '🇨🇷', nameEn: 'Costa Rican Colón', usdExchangeRate: 508.0),
    ZakatCurrency(code: 'CZK', symbol: 'Kč', flag: '🇨🇿', nameEn: 'Czech Koruna', usdExchangeRate: 23.8),
    ZakatCurrency(code: 'DKK', symbol: 'kr', flag: '🇩🇰', nameEn: 'Danish Krone', usdExchangeRate: 6.94, decimals: 2),
    ZakatCurrency(code: 'DJF', symbol: 'Fdj', flag: '🇩🇯', nameEn: 'Djiboutian Franc', usdExchangeRate: 177.7),
    ZakatCurrency(code: 'DOP', symbol: 'RD\$', flag: '🇩🇴', nameEn: 'Dominican Peso', usdExchangeRate: 60.5),
    ZakatCurrency(code: 'ETB', symbol: 'Br', flag: '🇪🇹', nameEn: 'Ethiopian Birr', usdExchangeRate: 126.0),
    ZakatCurrency(code: 'FJD', symbol: 'FJ\$', flag: '🇫🇯', nameEn: 'Fijian Dollar', usdExchangeRate: 2.27, decimals: 2),
    ZakatCurrency(code: 'GMD', symbol: 'D', flag: '🇬🇲', nameEn: 'Gambian Dalasi', usdExchangeRate: 71.0),
    ZakatCurrency(code: 'GEL', symbol: '₾', flag: '🇬🇪', nameEn: 'Georgian Lari', usdExchangeRate: 2.80, decimals: 2),
    ZakatCurrency(code: 'GHS', symbol: 'GH₵', flag: '🇬🇭', nameEn: 'Ghanaian Cedi', usdExchangeRate: 14.9, decimals: 2),
    ZakatCurrency(code: 'GTQ', symbol: 'Q', flag: '🇬🇹', nameEn: 'Guatemalan Quetzal', usdExchangeRate: 7.71, decimals: 2),
    ZakatCurrency(code: 'GNF', symbol: 'FG', flag: '🇬🇳', nameEn: 'Guinean Franc', usdExchangeRate: 8600.0),
    ZakatCurrency(code: 'GYD', symbol: 'G\$', flag: '🇬🇾', nameEn: 'Guyanese Dollar', usdExchangeRate: 209.0),
    ZakatCurrency(code: 'HTG', symbol: 'G', flag: '🇭🇹', nameEn: 'Haitian Gourde', usdExchangeRate: 131.0),
    ZakatCurrency(code: 'HNL', symbol: 'L', flag: '🇭🇳', nameEn: 'Honduran Lempira', usdExchangeRate: 25.3),
    ZakatCurrency(code: 'HKD', symbol: 'HK\$', flag: '🇭🇰', nameEn: 'Hong Kong Dollar', usdExchangeRate: 7.78, decimals: 2),
    ZakatCurrency(code: 'HUF', symbol: 'Ft', flag: '🇭🇺', nameEn: 'Hungarian Forint', usdExchangeRate: 392.0),
    ZakatCurrency(code: 'ISK', symbol: 'kr', flag: '🇮🇸', nameEn: 'Icelandic Króna', usdExchangeRate: 138.0),
    ZakatCurrency(code: 'IRR', symbol: 'IRR', flag: '🇮🇷', nameEn: 'Iranian Rial', usdExchangeRate: 42000.0),
    ZakatCurrency(code: 'IQD', symbol: 'IQD', flag: '🇮🇶', nameEn: 'Iraqi Dinar', usdExchangeRate: 1310.0),
    ZakatCurrency(code: 'JMD', symbol: 'J\$', flag: '🇯🇲', nameEn: 'Jamaican Dollar', usdExchangeRate: 156.0),
    ZakatCurrency(code: 'JPY', symbol: '¥', flag: '🇯🇵', nameEn: 'Japanese Yen', usdExchangeRate: 154.0),
    ZakatCurrency(code: 'KZT', symbol: '₸', flag: '🇰🇿', nameEn: 'Kazakhstani Tenge', usdExchangeRate: 525.0),
    ZakatCurrency(code: 'KES', symbol: 'KSh', flag: '🇰🇪', nameEn: 'Kenyan Shilling', usdExchangeRate: 129.0),
    ZakatCurrency(code: 'KGS', symbol: 'сом', flag: '🇰🇬', nameEn: 'Kyrgyzstani Som', usdExchangeRate: 87.0),
    ZakatCurrency(code: 'LAK', symbol: '₭', flag: '🇱🇦', nameEn: 'Lao Kip', usdExchangeRate: 21900.0),
    ZakatCurrency(code: 'LBP', symbol: 'L£', flag: '🇱🇧', nameEn: 'Lebanese Pound', usdExchangeRate: 89500.0),
    ZakatCurrency(code: 'LSL', symbol: 'L', flag: '🇱🇸', nameEn: 'Lesotho Loti', usdExchangeRate: 18.2),
    ZakatCurrency(code: 'LRD', symbol: 'L\$', flag: '🇱🇷', nameEn: 'Liberian Dollar', usdExchangeRate: 186.0),
    ZakatCurrency(code: 'LYD', symbol: 'LD', flag: '🇱🇾', nameEn: 'Libyan Dinar', usdExchangeRate: 4.88, decimals: 2),
    ZakatCurrency(code: 'MOP', symbol: 'MOP\$', flag: '🇲🇴', nameEn: 'Macanese Pataca', usdExchangeRate: 8.01, decimals: 2),
    ZakatCurrency(code: 'MKD', symbol: 'ден', flag: '🇲🇰', nameEn: 'Macedonian Denar', usdExchangeRate: 57.2),
    ZakatCurrency(code: 'MGA', symbol: 'Ar', flag: '🇲🇬', nameEn: 'Malagasy Ariary', usdExchangeRate: 4680.0),
    ZakatCurrency(code: 'MWK', symbol: 'MK', flag: '🇲🇼', nameEn: 'Malawian Kwacha', usdExchangeRate: 1735.0),
    ZakatCurrency(code: 'MVR', symbol: 'Rf', flag: '🇲🇻', nameEn: 'Maldivian Rufiyaa', usdExchangeRate: 15.4, decimals: 2),
    ZakatCurrency(code: 'MRU', symbol: 'UM', flag: '🇲🇷', nameEn: 'Mauritanian Ouguiya', usdExchangeRate: 39.8),
    ZakatCurrency(code: 'MUR', symbol: '₨', flag: '🇲🇺', nameEn: 'Mauritian Rupee', usdExchangeRate: 46.5),
    ZakatCurrency(code: 'MXN', symbol: 'MX\$', flag: '🇲🇽', nameEn: 'Mexican Peso', usdExchangeRate: 20.3, decimals: 2),
    ZakatCurrency(code: 'MDL', symbol: 'L', flag: '🇲🇩', nameEn: 'Moldovan Leu', usdExchangeRate: 18.2),
    ZakatCurrency(code: 'MNT', symbol: '₮', flag: '🇲🇳', nameEn: 'Mongolian Tögrög', usdExchangeRate: 3420.0),
    ZakatCurrency(code: 'MAD', symbol: 'MAD', flag: '🇲🇦', nameEn: 'Moroccan Dirham', usdExchangeRate: 10.0, decimals: 2),
    ZakatCurrency(code: 'MZN', symbol: 'MT', flag: '🇲🇿', nameEn: 'Mozambican Metical', usdExchangeRate: 63.9),
    ZakatCurrency(code: 'MMK', symbol: 'K', flag: '🇲🇲', nameEn: 'Myanmar Kyat', usdExchangeRate: 2100.0),
    ZakatCurrency(code: 'NAD', symbol: 'N\$', flag: '🇳🇦', nameEn: 'Namibian Dollar', usdExchangeRate: 18.2),
    ZakatCurrency(code: 'NPR', symbol: 'Rs', flag: '🇳🇵', nameEn: 'Nepalese Rupee', usdExchangeRate: 136.0),
    ZakatCurrency(code: 'NZD', symbol: 'NZ\$', flag: '🇳🇿', nameEn: 'New Zealand Dollar', usdExchangeRate: 1.72, decimals: 2),
    ZakatCurrency(code: 'NIO', symbol: 'C\$', flag: '🇳🇮', nameEn: 'Nicaraguan Córdoba', usdExchangeRate: 36.8),
    ZakatCurrency(code: 'NGN', symbol: '₦', flag: '🇳🇬', nameEn: 'Nigerian Naira', usdExchangeRate: 1545.0),
    ZakatCurrency(code: 'NOK', symbol: 'kr', flag: '🇳🇴', nameEn: 'Norwegian Krone', usdExchangeRate: 11.1, decimals: 2),
    ZakatCurrency(code: 'PAB', symbol: 'B/.', flag: '🇵🇦', nameEn: 'Panamanian Balboa', usdExchangeRate: 1.0, decimals: 2),
    ZakatCurrency(code: 'PGK', symbol: 'K', flag: '🇵🇬', nameEn: 'Papua New Guinean Kina', usdExchangeRate: 4.0, decimals: 2),
    ZakatCurrency(code: 'PYG', symbol: '₲', flag: '🇵🇾', nameEn: 'Paraguayan Guaraní', usdExchangeRate: 7820.0),
    ZakatCurrency(code: 'PEN', symbol: 'S/', flag: '🇵🇪', nameEn: 'Peruvian Sol', usdExchangeRate: 3.74, decimals: 2),
    ZakatCurrency(code: 'PHP', symbol: '₱', flag: '🇵🇭', nameEn: 'Philippine Peso', usdExchangeRate: 58.5),
    ZakatCurrency(code: 'PLN', symbol: 'zł', flag: '🇵🇱', nameEn: 'Polish Złoty', usdExchangeRate: 4.05, decimals: 2),
    ZakatCurrency(code: 'RON', symbol: 'lei', flag: '🇷🇴', nameEn: 'Romanian Leu', usdExchangeRate: 4.63, decimals: 2),
    ZakatCurrency(code: 'RUB', symbol: '₽', flag: '🇷🇺', nameEn: 'Russian Ruble', usdExchangeRate: 102.0),
    ZakatCurrency(code: 'RWF', symbol: 'RF', flag: '🇷🇼', nameEn: 'Rwandan Franc', usdExchangeRate: 1380.0),
    ZakatCurrency(code: 'WST', symbol: 'WS\$', flag: '🇼🇸', nameEn: 'Samoan Tālā', usdExchangeRate: 2.78, decimals: 2),
    ZakatCurrency(code: 'RSD', symbol: 'дин', flag: '🇷🇸', nameEn: 'Serbian Dinar', usdExchangeRate: 109.0),
    ZakatCurrency(code: 'SCR', symbol: '₨', flag: '🇸🇨', nameEn: 'Seychellois Rupee', usdExchangeRate: 14.3),
    ZakatCurrency(code: 'SLL', symbol: 'Le', flag: '🇸🇱', nameEn: 'Sierra Leonean Leone', usdExchangeRate: 22.6),
    ZakatCurrency(code: 'SGD', symbol: 'S\$', flag: '🇸🇬', nameEn: 'Singapore Dollar', usdExchangeRate: 1.35, decimals: 2),
    ZakatCurrency(code: 'SOS', symbol: 'Sh', flag: '🇸🇴', nameEn: 'Somali Shilling', usdExchangeRate: 571.0),
    ZakatCurrency(code: 'ZAR', symbol: 'R', flag: '🇿🇦', nameEn: 'South African Rand', usdExchangeRate: 18.2, decimals: 2),
    ZakatCurrency(code: 'KRW', symbol: '₩', flag: '🇰🇷', nameEn: 'South Korean Won', usdExchangeRate: 1435.0),
    ZakatCurrency(code: 'LKR', symbol: 'Rs', flag: '🇱🇰', nameEn: 'Sri Lankan Rupee', usdExchangeRate: 291.0),
    ZakatCurrency(code: 'SDG', symbol: 'SDG', flag: '🇸🇩', nameEn: 'Sudanese Pound', usdExchangeRate: 601.0),
    ZakatCurrency(code: 'SRD', symbol: 'SR\$', flag: '🇸🇷', nameEn: 'Surinamese Dollar', usdExchangeRate: 35.4),
    ZakatCurrency(code: 'SEK', symbol: 'kr', flag: '🇸🇪', nameEn: 'Swedish Krona', usdExchangeRate: 10.9, decimals: 2),
    ZakatCurrency(code: 'CHF', symbol: 'CHF', flag: '🇨🇭', nameEn: 'Swiss Franc', usdExchangeRate: 0.89, decimals: 2),
    ZakatCurrency(code: 'SYP', symbol: 'S£', flag: '🇸🇾', nameEn: 'Syrian Pound', usdExchangeRate: 13000.0),
    ZakatCurrency(code: 'TWD', symbol: 'NT\$', flag: '🇹🇼', nameEn: 'New Taiwan Dollar', usdExchangeRate: 32.5),
    ZakatCurrency(code: 'TJS', symbol: 'SM', flag: '🇹🇯', nameEn: 'Tajikistani Somoni', usdExchangeRate: 10.9),
    ZakatCurrency(code: 'TZS', symbol: 'TSh', flag: '🇹🇿', nameEn: 'Tanzanian Shilling', usdExchangeRate: 2630.0),
    ZakatCurrency(code: 'THB', symbol: '฿', flag: '🇹🇭', nameEn: 'Thai Baht', usdExchangeRate: 34.4),
    ZakatCurrency(code: 'TTD', symbol: 'TT\$', flag: '🇹🇹', nameEn: 'Trinidad & Tobago Dollar', usdExchangeRate: 6.78, decimals: 2),
    ZakatCurrency(code: 'TND', symbol: 'DT', flag: '🇹🇳', nameEn: 'Tunisian Dinar', usdExchangeRate: 3.15, decimals: 2),
    ZakatCurrency(code: 'TMT', symbol: 'm', flag: '🇹🇲', nameEn: 'Turkmenistani Manat', usdExchangeRate: 3.50, decimals: 2),
    ZakatCurrency(code: 'UGX', symbol: 'USh', flag: '🇺🇬', nameEn: 'Ugandan Shilling', usdExchangeRate: 3680.0),
    ZakatCurrency(code: 'UAH', symbol: '₴', flag: '🇺🇦', nameEn: 'Ukrainian Hryvnia', usdExchangeRate: 41.6),
    ZakatCurrency(code: 'UYU', symbol: '\$U', flag: '🇺🇾', nameEn: 'Uruguayan Peso', usdExchangeRate: 43.2),
    ZakatCurrency(code: 'UZS', symbol: 'soʻm', flag: '🇺🇿', nameEn: 'Uzbekistani Som', usdExchangeRate: 12850.0),
    ZakatCurrency(code: 'VND', symbol: '₫', flag: '🇻🇳', nameEn: 'Vietnamese Dong', usdExchangeRate: 25400.0),
    ZakatCurrency(code: 'XOF', symbol: 'CFA', flag: '🇸🇳', nameEn: 'West African CFA Franc', usdExchangeRate: 610.0),
    ZakatCurrency(code: 'YER', symbol: 'YER', flag: '🇾🇪', nameEn: 'Yemeni Rial', usdExchangeRate: 250.0),
    ZakatCurrency(code: 'ZMW', symbol: 'ZK', flag: '🇿🇲', nameEn: 'Zambian Kwacha', usdExchangeRate: 27.6),
  ];

  static ZakatCurrency byCode(String code) {
    final upper = code.toUpperCase();
    for (final c in all) {
      if (c.code == upper) return c;
    }
    return defaultCurrency;
  }

  static List<ZakatCurrency> get popular =>
      popularCodes.map(byCode).toList(growable: false);

  static List<ZakatCurrency> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where(
          (c) =>
              c.code.toLowerCase().contains(q) ||
              c.nameEn.toLowerCase().contains(q) ||
              (c.nameUr?.contains(q) ?? false) ||
              c.symbol.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }
}

