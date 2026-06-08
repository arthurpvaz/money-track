import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/endpoints.dart';
import '../models/transaction.dart';

final selectedMonthProvider = StateProvider<DateTime>((ref) => DateTime.now());

final transactionsProvider = StateNotifierProvider<TransactionsNotifier, AsyncValue<List<Transaction>>>((ref) {
  final month = ref.watch(selectedMonthProvider);
  return TransactionsNotifier(ref.read(apiClientProvider), month);
});

final monthlySummaryProvider = FutureProvider.autoDispose.family<MonthlySummary, String>((ref, month) async {
  final client = ref.read(apiClientProvider);
  if (!await client.hasToken()) return MonthlySummary.empty();
  final response = await client.dio.get(Endpoints.reportsMonthly, queryParameters: {'month': month});
  return MonthlySummary.fromJson(response.data as Map<String, dynamic>);
});

class TransactionsNotifier extends StateNotifier<AsyncValue<List<Transaction>>> {
  final ApiClient _client;
  final DateTime _month;

  TransactionsNotifier(this._client, this._month) : super(const AsyncValue.loading()) {
    load();
  }

  String get _monthStr =>
      '${_month.year.toString().padLeft(4, '0')}-${_month.month.toString().padLeft(2, '0')}';

  Future<void> load() async {
    if (!await _client.hasToken()) return;
    state = const AsyncValue.loading();
    try {
      final response = await _client.dio.get(
        Endpoints.transactions,
        queryParameters: {'month': _monthStr},
      );
      final list = (response.data as List).map((e) => Transaction.fromJson(e as Map<String, dynamic>)).toList();
      state = AsyncValue.data(list);
    } on DioException catch (e) {
      state = AsyncValue.error(e, e.stackTrace ?? StackTrace.current);
    }
  }

  Future<void> create(Map<String, dynamic> data) async {
    await _client.dio.post(Endpoints.transactions, data: data);
    await load();
  }

  Future<void> update(int id, Map<String, dynamic> data) async {
    await _client.dio.put(Endpoints.transaction(id), data: data);
    await load();
  }

  Future<void> delete(int id) async {
    await _client.dio.delete(Endpoints.transaction(id));
    await load();
  }
}
