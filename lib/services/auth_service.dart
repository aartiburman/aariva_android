import 'api_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> login(String emailOrPhone, String password, {String lang = 'en', String ipAddress = '', String deviceToken = '', String deviceType = 'android'}) async {
    final response = await _api.post('/userlogin', body: {
      'email_or_phone': emailOrPhone,
      'password': password,
      'lang': lang,
      'ip_address': ipAddress,
      'device_token': deviceToken,
      'device_type': deviceType,
    });
    return response;
  }

  Future<Map<String, dynamic>> signup(String name, String emailOrPhone, String password, {String deviceToken = '', String deviceType = 'android', String referralCode = '', String lang = 'en'}) async {
    final response = await _api.post('/signup', body: {
      'name': name,
      'email_or_phone': emailOrPhone,
      'password': password,
      'device_token': deviceToken,
      'device_type': deviceType,
      if (referralCode.isNotEmpty) 'referral_code': referralCode,
      'lang': lang,
    });
    return response;
  }

  Future<Map<String, dynamic>> forgotPassword(String emailOrPhone) async {
    final response = await _api.post('/forgot-password', body: {
      'email_or_phone': emailOrPhone,
    });
    return response;
  }

  Future<Map<String, dynamic>> verifyOtp(String emailOrPhone, String otp) async {
    final response = await _api.post('/verify-otp', body: {
      'email_or_phone': emailOrPhone,
      'otp': otp,
    });
    return response;
  }

  Future<Map<String, dynamic>> resetPassword(String emailOrPhone, String password, String confirmPassword) async {
    final response = await _api.post('/reset-password', body: {
      'email_or_phone': emailOrPhone,
      'password': password,
      'confirm_password': confirmPassword,
    });
    return response;
  }

  Future<Map<String, dynamic>> logout(String userId) async {
    final response = await _api.get('/logout', queryParams: {'user_id': userId});
    return response;
  }

  Future<Map<String, dynamic>> getUserProfile(String userId, {String lang = 'en'}) async {
    final response = await _api.get('/my-profile', queryParams: {'user_id': userId, 'lang': lang});
    return response;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await _api.post('/update-profile', body: data);
    return response;
  }

  Future<Map<String, dynamic>> changePassword(String userId, String currentPassword, String newPassword, String confirmPassword) async {
    final response = await _api.post('/change-password', body: {
      'user_id': userId,
      'current_password': currentPassword,
      'new_password': newPassword,
      'cofirm_password': confirmPassword,
    });
    return response;
  }

  Future<Map<String, dynamic>> socialLogin(Map<String, dynamic> data) async {
    final response = await _api.post('/social-login', body: data);
    return response;
  }

  Future<Map<String, dynamic>> getMyCard(String userId) async {
    final response = await _api.get('/get_my_card', queryParams: {'user_id': userId});
    return response;
  }

  Future<Map<String, dynamic>> updateCard(Map<String, dynamic> data) async {
    final response = await _api.post('/update-card', body: data);
    return response;
  }

  Future<Map<String, dynamic>> deleteCard(String userId, String cardId) async {
    final response = await _api.post('/delete-card', body: {'user_id': userId, 'card_id': cardId});
    return response;
  }

  Future<Map<String, dynamic>> editCard(String cardId) async {
    final response = await _api.get('/edit-card', queryParams: {'card_id': cardId});
    return response;
  }
}
