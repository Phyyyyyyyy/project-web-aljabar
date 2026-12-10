import 'api_client.dart';
import 'auth_service.dart';

class SubscriptionService {
  SubscriptionService._();

  static final SubscriptionService instance = SubscriptionService._();

  String get _token {
    final token = AuthService.instance.accessToken;
    if (token == null) {
      throw const ApiException('Silakan masuk kembali.');
    }
    return token;
  }

  Future<Map<String, dynamic>> getStatus() {
    return ApiClient.get(
      '${ApiClient.subscriptionBaseUrl}/subscription/status',
      token: _token,
    );
  }

  Future<Map<String, dynamic>> getCheckout() {
    return ApiClient.get(
      '${ApiClient.subscriptionBaseUrl}/subscription/checkout',
      token: _token,
    );
  }
}
