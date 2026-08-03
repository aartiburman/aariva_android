class CountryInfo {
  final String code;
  final String name;
  final String flag;
  final String phoneCode;

  const CountryInfo({
    required this.code,
    required this.name,
    required this.flag,
    required this.phoneCode,
  });
}

class LanguageInfo {
  final String code;
  final String name;
  final String nativeName;

  const LanguageInfo({
    required this.code,
    required this.name,
    required this.nativeName,
  });
}

class CurrencyInfo {
  final String code;
  final String symbol;
  final String name;

  const CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
  });
}

class LocaleInfo {
  final CountryInfo country;
  final LanguageInfo language;
  final CurrencyInfo currency;

  const LocaleInfo({
    required this.country,
    required this.language,
    required this.currency,
  });

  String get langParam => language.code;
}
