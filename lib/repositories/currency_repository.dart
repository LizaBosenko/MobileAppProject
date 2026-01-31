import 'dart:convert';

import '../env/env.dart';
import '../models/currency_rate_entity.dart';
import '../objectbox.g.dart';
import '../services/api_client.dart';
import '../services/objectbox_service.dart';

class CurrencyRepository {
  CurrencyRepository({
    required this.objectBox,
    required this.apiClient,
  });

  final ObjectBoxService objectBox;
  final ApiClient apiClient;

  Map<String, double> getCachedRates({String base = 'EUR'}) {
    final items = objectBox.currencyRateBox
        .query(CurrencyRateEntity_.base.equals(base))
        .build()
        .find();
    if (items.isEmpty) {
      return {};
    }
    items.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final latest = items.first;
    return _decodeRates(latest.ratesJson);
  }

  Future<Map<String, double>> fetchAndCacheRates({
    String base = 'USD',
    List<String> symbols = const ['EUR', 'PLN'],
  }) async {
    final rates = await apiClient.fetchCurrencyRates(
      apiKey: Env.apiKey,
      base: base,
      symbols: symbols,
    );
    if (rates.isNotEmpty) {
      await saveRates(base: base, rates: rates);
    }
    return rates;
  }

  Future<void> saveRates({
    required String base,
    required Map<String, double> rates,
  }) async {
    objectBox.currencyRateBox.put(
      CurrencyRateEntity(
        base: base,
        ratesJson: jsonEncode(rates),
        updatedAt: DateTime.now(),
      ),
    );
  }

  Map<String, double> _decodeRates(String json) {
    final data = jsonDecode(json);
    if (data is Map<String, dynamic>) {
      return data.map((key, value) {
        final number = value is num ? value.toDouble() : double.nan;
        return MapEntry(key, number);
      })..removeWhere((key, value) => value.isNaN);
    }
    return {};
  }
}
