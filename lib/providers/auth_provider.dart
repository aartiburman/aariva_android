import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();

  User? _user;
  bool _isLoading = false;
  String? _error;
  String? _userId;

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get userId => _userId;

  String? _str(dynamic v) => v is String ? v : null;

  Future<void> login(String emailOrPhone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.login(emailOrPhone, password);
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

      _user = User(
        id: _userId ?? '',
        name: _str(userData['name']) ?? _str(userData['username']) ?? '',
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

  Future<void> signup(String name, String emailOrPhone, String password, {String referralCode = ''}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.signup(name, emailOrPhone, password, referralCode: referralCode);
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
    _user = null;
    _userId = null;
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
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final email = prefs.getString('user_email');
    final savedUserId = prefs.getString('user_id');

    if (token != null) {
      _apiService.setToken(token);
      _userId = savedUserId;
      try {
        final uid = savedUserId ?? '';
        if (uid.isNotEmpty) {
          final response = await _authService.getUserProfile(uid);
          final userData = response['data'] as Map<String, dynamic>? ?? response['user'] as Map<String, dynamic>? ?? {};
          _userId = userData['id']?.toString() ?? uid;
          _user = User(
            id: _userId ?? '',
            name: _str(userData['name']) ?? '',
            email: _str(userData['email']) ?? email ?? '',
            phone: _str(userData['phone']) ?? '',
            avatar: _str(userData['avatar']) ?? _str(userData['profile_image']),
          );
        }
      } catch (_) {
        _user = email != null ? User(id: savedUserId ?? '1', name: 'User', email: email) : null;
      }
      notifyListeners();
    }
  }
}
