import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/endpoints.dart';
import '../models/category.dart';

final categoriesProvider = StateNotifierProvider<CategoriesNotifier, AsyncValue<List<Category>>>((ref) {
  return CategoriesNotifier(ref.read(apiClientProvider));
});

class CategoriesNotifier extends StateNotifier<AsyncValue<List<Category>>> {
  final ApiClient _client;

  CategoriesNotifier(this._client) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    if (!await _client.hasToken()) return;
    state = const AsyncValue.loading();
    try {
      final response = await _client.dio.get(Endpoints.categories);
      final list = (response.data as List).map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
      state = AsyncValue.data(list);
    } on DioException catch (e) {
      state = AsyncValue.error(e, e.stackTrace ?? StackTrace.current);
    }
  }

  Future<void> create(Map<String, dynamic> data) async {
    await _client.dio.post(Endpoints.categories, data: data);
    await load();
  }

  Future<void> update(int id, Map<String, dynamic> data) async {
    await _client.dio.put(Endpoints.category(id), data: data);
    await load();
  }

  Future<void> delete(int id) async {
    await _client.dio.delete(Endpoints.category(id));
    await load();
  }
}
