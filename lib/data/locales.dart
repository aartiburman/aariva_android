import '../models/app_locale.dart';

class AppLocales {
  static const List<CountryInfo> countries = [
    CountryInfo(code: 'IN', name: 'India', flag: '🇮🇳', phoneCode: '+91'),
    CountryInfo(code: 'US', name: 'United States', flag: '🇺🇸', phoneCode: '+1'),
    CountryInfo(code: 'GB', name: 'United Kingdom', flag: '🇬🇧', phoneCode: '+44'),
    CountryInfo(code: 'NP', name: 'Nepal', flag: '🇳🇵', phoneCode: '+977'),
    CountryInfo(code: 'BD', name: 'Bangladesh', flag: '🇧🇩', phoneCode: '+880'),
    CountryInfo(code: 'AE', name: 'UAE', flag: '🇦🇪', phoneCode: '+971'),
    CountryInfo(code: 'SA', name: 'Saudi Arabia', flag: '🇸🇦', phoneCode: '+966'),
    CountryInfo(code: 'SG', name: 'Singapore', flag: '🇸🇬', phoneCode: '+65'),
    CountryInfo(code: 'MY', name: 'Malaysia', flag: '🇲🇾', phoneCode: '+60'),
    CountryInfo(code: 'AU', name: 'Australia', flag: '🇦🇺', phoneCode: '+61'),
    CountryInfo(code: 'CA', name: 'Canada', flag: '🇨🇦', phoneCode: '+1'),
    CountryInfo(code: 'PK', name: 'Pakistan', flag: '🇵🇰', phoneCode: '+92'),
    CountryInfo(code: 'LK', name: 'Sri Lanka', flag: '🇱🇰', phoneCode: '+94'),
    CountryInfo(code: 'QA', name: 'Qatar', flag: '🇶🇦', phoneCode: '+974'),
    CountryInfo(code: 'OM', name: 'Oman', flag: '🇴🇲', phoneCode: '+968'),
    CountryInfo(code: 'KW', name: 'Kuwait', flag: '🇰🇼', phoneCode: '+965'),
    CountryInfo(code: 'BH', name: 'Bahrain', flag: '🇧🇭', phoneCode: '+973'),
  ];

  static const List<LanguageInfo> languages = [
    LanguageInfo(code: 'hi', name: 'Hinglish', nativeName: 'हिंग्लिश'),
    LanguageInfo(code: 'en', name: 'English', nativeName: 'English'),
    LanguageInfo(code: 'hi_IN', name: 'Hindi', nativeName: 'हिन्दी'),
    LanguageInfo(code: 'ne', name: 'Nepali', nativeName: 'नेपाली'),
    LanguageInfo(code: 'bn', name: 'Bengali', nativeName: 'বাংলা'),
    LanguageInfo(code: 'ar', name: 'Arabic', nativeName: 'العربية'),
    LanguageInfo(code: 'ur', name: 'Urdu', nativeName: 'اردو'),
    LanguageInfo(code: 'ta', name: 'Tamil', nativeName: 'தமிழ்'),
    LanguageInfo(code: 'te', name: 'Telugu', nativeName: 'తెలుగు'),
    LanguageInfo(code: 'mr', name: 'Marathi', nativeName: 'मराठी'),
    LanguageInfo(code: 'gu', name: 'Gujarati', nativeName: 'ગુજરાતી'),
    LanguageInfo(code: 'kn', name: 'Kannada', nativeName: 'ಕನ್ನಡ'),
    LanguageInfo(code: 'ml', name: 'Malayalam', nativeName: 'മലയാളം'),
    LanguageInfo(code: 'pa', name: 'Punjabi', nativeName: 'ਪੰਜਾਬੀ'),
    LanguageInfo(code: 'ms', name: 'Malay', nativeName: 'Bahasa Melayu'),
    LanguageInfo(code: 'zh', name: 'Chinese', nativeName: '中文'),
    LanguageInfo(code: 'th', name: 'Thai', nativeName: 'ไทย'),
  ];

  static const List<CurrencyInfo> currencies = [
    CurrencyInfo(code: 'INR', symbol: '₹', name: 'Indian Rupee'),
    CurrencyInfo(code: 'USD', symbol: '\$', name: 'US Dollar'),
    CurrencyInfo(code: 'GBP', symbol: '£', name: 'British Pound'),
    CurrencyInfo(code: 'NPR', symbol: 'Rs.', name: 'Nepalese Rupee'),
    CurrencyInfo(code: 'BDT', symbol: '৳', name: 'Bangladeshi Taka'),
    CurrencyInfo(code: 'AED', symbol: 'د.إ', name: 'UAE Dirham'),
    CurrencyInfo(code: 'SAR', symbol: '﷼', name: 'Saudi Riyal'),
    CurrencyInfo(code: 'SGD', symbol: 'S\$', name: 'Singapore Dollar'),
    CurrencyInfo(code: 'MYR', symbol: 'RM', name: 'Malaysian Ringgit'),
    CurrencyInfo(code: 'AUD', symbol: 'A\$', name: 'Australian Dollar'),
    CurrencyInfo(code: 'CAD', symbol: 'C\$', name: 'Canadian Dollar'),
    CurrencyInfo(code: 'PKR', symbol: '₨', name: 'Pakistani Rupee'),
    CurrencyInfo(code: 'LKR', symbol: '₨', name: 'Sri Lankan Rupee'),
    CurrencyInfo(code: 'QAR', symbol: '﷼', name: 'Qatari Riyal'),
    CurrencyInfo(code: 'OMR', symbol: '﷼', name: 'Omani Rial'),
    CurrencyInfo(code: 'KWD', symbol: 'د.ك', name: 'Kuwaiti Dinar'),
    CurrencyInfo(code: 'BHD', symbol: '.د.ب', name: 'Bahraini Dinar'),
  ];

  static const Map<String, String> countryDefaultCurrency = {
    'IN': 'INR',
    'US': 'USD',
    'GB': 'GBP',
    'NP': 'NPR',
    'BD': 'BDT',
    'AE': 'AED',
    'SA': 'SAR',
    'SG': 'SGD',
    'MY': 'MYR',
    'AU': 'AUD',
    'CA': 'CAD',
    'PK': 'PKR',
    'LK': 'LKR',
    'QA': 'QAR',
    'OM': 'OMR',
    'KW': 'KWD',
    'BH': 'BHD',
  };

  static const Map<String, List<String>> countryLanguages = {
    'IN': ['hi', 'en', 'hi_IN', 'bn', 'ta', 'te', 'mr', 'gu', 'kn', 'ml', 'pa'],
    'US': ['en', 'zh', 'hi'],
    'GB': ['en', 'ur', 'hi', 'pa', 'bn', 'ar'],
    'NP': ['ne', 'hi', 'en'],
    'BD': ['bn', 'en', 'hi'],
    'AE': ['ar', 'en', 'hi', 'ur', 'ml'],
    'SA': ['ar', 'en', 'ur', 'hi'],
    'SG': ['en', 'zh', 'ms', 'ta', 'hi'],
    'MY': ['ms', 'en', 'zh', 'ta'],
    'AU': ['en', 'zh', 'hi'],
    'CA': ['en', 'zh', 'hi', 'pa'],
    'PK': ['ur', 'en', 'hi', 'pa'],
    'LK': ['ta', 'en', 'hi'],
    'QA': ['ar', 'en', 'hi', 'ur'],
    'OM': ['ar', 'en', 'hi', 'ur'],
    'KW': ['ar', 'en', 'hi'],
    'BH': ['ar', 'en', 'hi', 'ur'],
  };

  static LocaleInfo get defaultLocale {
    final country = countries.firstWhere((c) => c.code == 'IN');
    final language = languages.firstWhere((l) => l.code == 'hi');
    final currency = currencies.firstWhere((c) => c.code == 'INR');
    return LocaleInfo(country: country, language: language, currency: currency);
  }

  static CurrencyInfo getCurrencyForCountry(String countryCode) {
    final code = countryDefaultCurrency[countryCode] ?? 'INR';
    return currencies.firstWhere((c) => c.code == code);
  }

  static List<LanguageInfo> getLanguagesForCountry(String countryCode) {
    final codes = countryLanguages[countryCode] ?? ['en'];
    return languages.where((l) => codes.contains(l.code)).toList();
  }
}
