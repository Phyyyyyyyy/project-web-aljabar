import 'api_client.dart';
import 'auth_service.dart';

class ProfileService {
  ProfileService._();

  static final ProfileService instance = ProfileService._();

  String get _token {
    final token = AuthService.instance.accessToken;
    if (token == null) {
      throw const ApiException('Silakan masuk kembali.');
    }
    return token;
  }

  Future<Map<String, dynamic>> getProfile() {
    return ApiClient.get(
      '${ApiClient.profileBaseUrl}/profile/me',
      token: _token,
    );
  }

  Future<Map<String, dynamic>> updateProfile({
    String? name,
    required bool updatePhotoUrl,
    String? photoUrl,
  }) {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (updatePhotoUrl) body['photo_url'] = photoUrl;

    return ApiClient.patch(
      '${ApiClient.profileBaseUrl}/profile/me',
      body,
      token: _token,
    );
  }
}
