import '../../../core/secure_storage.dart';
import 'auth_api.dart';

class AuthRepository {
  AuthRepository(this._api);
  final AuthApi _api;

  Future<void> login(String email, String password) async {
    final json = await _api.login(email: email, password: password);

    final token = json['data']?['token'] as String?;
    if (token == null || token.isEmpty) {
      throw Exception('Token não veio na resposta do login.');
    }

    await SecureStore.saveToken(token);
  }

  Future<void> logout() async {
    await _api.logout();
    await SecureStore.clearToken();
  }
}
