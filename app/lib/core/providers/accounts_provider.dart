import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/endpoints.dart';
import '../models/account.dart';

final accountsProvider = StateNotifierProvider<AccountsNotifier, AsyncValue<List<Account>>>((ref) {
  return AccountsNotifier(ref.read(apiClientProvider));
});

class AccountsNotifier extends StateNotifier<AsyncValue<List<Account>>> {
  final ApiClient _client;

  AccountsNotifier(this._client) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    if (!await _client.hasToken()) return;
    state = const AsyncValue.loading();
    try {
      final response = await _client.dio.get(Endpoints.accounts);
      final list = (response.data as List).map((e) => Account.fromJson(e as Map<String, dynamic>)).toList();
      state = AsyncValue.data(list);
    } on DioException catch (e) {
      state = AsyncValue.error(e, e.stackTrace ?? StackTrace.current);
    }
  }

  Future<void> create(Map<String, dynamic> data) async {
    await _client.dio.post(Endpoints.accounts, data: data);
    await load();
  }

  Future<void> update(int id, Map<String, dynamic> data) async {
    await _client.dio.put(Endpoints.account(id), data: data);
    await load();
  }

  Future<void> delete(int id) async {
    await _client.dio.delete(Endpoints.account(id));
    await load();
  }
}
