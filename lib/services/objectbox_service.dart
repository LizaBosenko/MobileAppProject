import '../models/currency_rate_entity.dart';
import '../models/todo_entity.dart';
import '../objectbox.g.dart';

class ObjectBoxService {
  ObjectBoxService._(this.store) {
    todoBox = Box<TodoEntity>(store);
    currencyRateBox = Box<CurrencyRateEntity>(store);
  }

  final Store store;
  late final Box<TodoEntity> todoBox;
  late final Box<CurrencyRateEntity> currencyRateBox;

  static Future<ObjectBoxService> create() async {
    final store = await openStore();
    return ObjectBoxService._(store);
  }

  void close() => store.close();
}
