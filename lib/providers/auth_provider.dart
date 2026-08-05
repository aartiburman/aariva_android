import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/app_locale.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../data/locales.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();

  User? _user;
  bool _isLoading = false;
  bool _isCheckingAuth = false;
  String? _error;
  String? _userId;
  String? _employeeId;

  LocaleInfo _locale = AppLocales.defaultLocale;

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  bool get isCheckingAuth => _isCheckingAuth;
  String? get error => _error;
  String? get userId => _userId;
  String? get employeeId => _employeeId;
  LocaleInfo get locale => _locale;

  String? _str(dynamic v) => v is String ? v : null;

  void setLocale(LocaleInfo locale) {
    _locale = locale;
    _persistLocale();
    notifyListeners();
  }

  void setCountry(CountryInfo country) {
    final currency = AppLocales.getCurrencyForCountry(country.code);
    final availableLanguages = AppLocales.getLanguagesForCountry(country.code);
    LanguageInfo language;
    if (availableLanguages.any((l) => l.code == _locale.language.code)) {
      language = _locale.language;
    } else {
      language = availableLanguages.first;
    }
    _locale = LocaleInfo(country: country, language: language, currency: currency);
    _persistLocale();
    notifyListeners();
  }

  void setLanguage(LanguageInfo language) {
    _locale = LocaleInfo(country: _locale.country, language: language, currency: _locale.currency);
    _persistLocale();
    notifyListeners();
  }

  Future<void> _persistLocale() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale_country', _locale.country.code);
    await prefs.setString('locale_language', _locale.language.code);
  }

  Future<void> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final countryCode = prefs.getString('locale_country') ?? 'IN';
    final languageCode = prefs.getString('locale_language') ?? 'hi';

    final country = AppLocales.countries.firstWhere(
      (c) => c.code == countryCode,
      orElse: () => AppLocales.defaultLocale.country,
    );
    final currency = AppLocales.getCurrencyForCountry(country.code);
    final availableLanguages = AppLocales.getLanguagesForCountry(country.code);
    final language = availableLanguages.firstWhere(
      (l) => l.code == languageCode,
      orElse: () => availableLanguages.first,
    );

    _locale = LocaleInfo(country: country, language: language, currency: currency);
    notifyListeners();
  }

  Future<void> login(String emailOrPhone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final deviceToken = await NotificationService().getDeviceToken();
      final response = await _authService.login(
        emailOrPhone,
        password,
        lang: _locale.langParam,
        deviceToken: deviceToken,
      );
      final prefs = await SharedPreferences.getInstance();

      final token = response['token'] as String?;
      if (token != null) {
        _apiService.setToken(token);
        await prefs.setString('auth_token', token);
      }

      final userData = response['data'] as Map<String, dynamic>? ?? response['user'] as Map<String, dynamic>? ?? {};
      _userId = userData['id']?.toString() ?? response['user_id']?.toString() ?? '';
      if (_userId!.isNotEmpty) {
        await prefs.setString('user_id', _userId!);
      }

      _employeeId = _str(userData['employeeId']) ??
          _str(userData['employee_id']) ??
          _str(userData['empId']) ??
          _str(userData['emp_id']) ??
          _str(response['employeeId']) ??
          _str(response['employee_id']) ??
          _employeeId;

      _user = User(
        id: _userId ?? '',
        name: _str(userData['name']) ?? _str(userData['username']) ?? '',
        email: _str(userData['email']) ?? emailOrPhone,
        phone: _str(userData['phone']) ?? _str(userData['mobile']) ?? '',
        avatar: _str(userData['avatar']) ?? _str(userData['profile_image']),
        employeeId: _employeeId,
      );
      await prefs.setString('user_email', _user!.email);
      if (_employeeId != null && _employeeId!.isNotEmpty) {
        await prefs.setString('employee_id', _employeeId!);
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signup(String name, String emailOrPhone, String password, {String referralCode = ''}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.signup(
        name,
        emailOrPhone,
        password,
        referralCode: referralCode,
        lang: _locale.langParam,
      );
      final prefs = await SharedPreferences.getInstance();

      final token = response['token'] as String?;
      if (token != null) {
        _apiService.setToken(token);
        await prefs.setString('auth_token', token);
      }

      final userData = response['data'] as Map<String, dynamic>? ?? response['user'] as Map<String, dynamic>? ?? {};
      _userId = userData['id']?.toString() ?? response['user_id']?.toString() ?? '';
      if (_userId!.isNotEmpty) {
        await prefs.setString('user_id', _userId!);
      }

      _employeeId = _str(userData['employeeId']) ??
          _str(userData['employee_id']) ??
          _str(userData['empId']) ??
          _str(userData['emp_id']) ??
          _str(response['employeeId']) ??
          _str(response['employee_id']) ??
          _employeeId;

      _user = User(
        id: _userId ?? '',
        name: _str(userData['name']) ?? name,
        email: _str(userData['email']) ?? emailOrPhone,
        phone: _str(userData['phone']) ?? _str(userData['mobile']) ?? '',
        avatar: _str(userData['avatar']) ?? _str(userData['profile_image']),
      );
      await prefs.setString('user_email', _user!.email);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    if (_userId != null) {
      try {
        await _authService.logout(_userId!);
      } catch (_) {}
    }
    _apiService.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_email');
    await prefs.remove('user_id');
    await prefs.remove('employee_id');
    _user = null;
    _userId = null;
    _employeeId = null;
    notifyListeners();
  }

  void updateUser({String? name, String? email, String? phone}) {
    if (_user == null) return;
    _user = User(
      id: _user!.id,
      name: name ?? _user!.name,
      email: email ?? _user!.email,
      phone: phone ?? _user!.phone,
      avatar: _user!.avatar,
    );
    notifyListeners();
  }

  Future<void> checkAuth() async {
    _isCheckingAuth = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final email = prefs.getString('user_email');
    final savedUserId = prefs.getString('user_id');
    final savedEmployeeId = prefs.getString('employee_id');

    if (token != null) {
      _apiService.setToken(token);
      _userId = savedUserId;
      _employeeId = savedEmployeeId;
      try {
        final uid = savedUserId ?? '';
        if (uid.isNotEmpty) {
          final response = await _authService.getUserProfile(uid);
          final userData = response['data'] as Map<String, dynamic>? ?? response['user'] as Map<String, dynamic>? ?? {};
          _userId = userData['id']?.toString() ?? uid;
          _employeeId = _str(userData['employeeId']) ??
              _str(userData['employee_id']) ??
              _str(userData['empId']) ??
              _str(userData['emp_id']) ??
              _str(response['employeeId']) ??
              _str(response['employee_id']) ??
              savedEmployeeId;
          _user = User(
            id: _userId ?? '',
            name: _str(userData['name']) ?? '',
            email: _str(userData['email']) ?? email ?? '',
            phone: _str(userData['phone']) ?? '',
            avatar: _str(userData['avatar']) ?? _str(userData['profile_image']),
            employeeId: _employeeId,
          );
          if (_employeeId != null && _employeeId!.isNotEmpty) {
            await prefs.setString('employee_id', _employeeId!);
          }
        }
      } catch (_) {
        _user = email != null
            ? User(id: savedUserId ?? '1', name: 'User', email: email, employeeId: savedEmployeeId)
            : null;
      }
    }

    _isCheckingAuth = false;
    notifyListeners();
  }
}
