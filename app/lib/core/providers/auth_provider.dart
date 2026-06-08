import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/endpoints.dart';
import 'accounts_provider.dart';
import 'categories_provider.dart';
import 'transactions_provider.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

final authProvider = StateNotifierProvider<AuthNotifier, AuthStatus>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<AuthStatus> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(AuthStatus.loading) {
    _checkToken();
  }

  ApiClient get _client => _ref.read(apiClientProvider);

  Future<void> _checkToken() async {
    final has = await _client.hasToken();
    state = has ? AuthStatus.authenticated : AuthStatus.unauthenticated;
  }

  Future<String?> login(String username, String password) async {
    try {
      final response = await _client.dio.post(
        Endpoints.login,
        data: {'username': username, 'password': password},
      );
      final token = response.data['token'] as String;
      await _client.saveToken(token);
      state = AuthStatus.authenticated;

      // reload all data providers now that the token is available
      _ref.invalidate(accountsProvider);
      _ref.invalidate(categoriesProvider);
      _ref.invalidate(transactionsProvider);

      return null;
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] as String? ?? 'Erro ao fazer login';
      return msg;
    }
  }

  Future<void> logout() async {
    await _client.clearToken();
    state = AuthStatus.unauthenticated;
  }
}
