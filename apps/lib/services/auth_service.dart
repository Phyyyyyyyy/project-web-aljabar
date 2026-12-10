import 'api_client.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  String? _accessToken;
  Map<String, dynamic>? _currentUser;

  String? get accessToken => _accessToken;
  Map<String, dynamic>? get currentUser => _currentUser;

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await ApiClient.post('${ApiClient.authBaseUrl}/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.post(
      '${ApiClient.authBaseUrl}/auth/login',
      {'email': email, 'password': password},
    );
    final token = response['access_token'];
    final user = response['user'];
    if (token is! String || user is! Map<String, dynamic>) {
      throw const ApiException('Respons login tidak berisi token atau profil.');
    }

    _accessToken = token;
    _currentUser = user;
    return user;
  }

  void logout() {
    _accessToken = null;
    _currentUser = null;
  }
}
