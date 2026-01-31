import 'package:dio/dio.dart';

import '../models/todo_dto.dart';

class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<List<TodoDto>> fetchTodos({int limit = 10}) async {
    const todoApiBase = 'https://jsonplaceholder.typicode.com';
    final response = await _dio.get<dynamic>(
      '$todoApiBase/todos',
      queryParameters: {
        '_limit': limit,
        'limit': limit,
      },
    );

    final data = response.data;
    final List<dynamic> rawItems;
    if (data is Map<String, dynamic> && data['todos'] is List) {
      rawItems = data['todos'] as List<dynamic>;
    } else if (data is List) {
      rawItems = data;
    } else {
      rawItems = [];
    }

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final mapped = Map<String, dynamic>.from(item);
          mapped['title'] ??= mapped['todo'];
          return TodoDto.fromJson(mapped);
        })
        .toList();
  }

  Future<Map<String, double>> fetchCurrencyRates({
    required String apiKey,
    String base = 'USD',
    List<String> symbols = const ['EUR', 'PLN'],
  }) async {
    final response = await _dio.get<dynamic>(
      '/v6/$apiKey/latest/$base',
    );

    final data = response.data;
    if (data is Map<String, dynamic>) {
      final rawRates = data['conversion_rates'];
      if (rawRates is Map) {
        final rates = Map<String, dynamic>.from(rawRates);
        final filtered = symbols.isEmpty
            ? rates
            : Map<String, dynamic>.fromEntries(
                rates.entries.where((entry) => symbols.contains(entry.key)),
              );
        return filtered.map((key, value) {
          final number = value is num ? value.toDouble() : double.nan;
          return MapEntry(key, number);
        })..removeWhere((key, value) => value.isNaN);
      }
    }

    return {};
  }
}
