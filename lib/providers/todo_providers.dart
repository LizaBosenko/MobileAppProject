import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../env/env.dart';
import '../models/todo_entity.dart';
import '../repositories/currency_repository.dart';
import '../repositories/todo_repository.dart';
import '../services/api_client.dart';
import '../services/objectbox_service.dart';

final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(baseUrl: Env.apiUrl));
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});

final currencyRepositoryProvider = FutureProvider<CurrencyRepository>((ref) async {
  final objectBox = await ref.watch(objectBoxProvider.future);
  return CurrencyRepository(
    objectBox: objectBox,
    apiClient: ref.watch(apiClientProvider),
  );
});

final currencyRatesProvider = FutureProvider<Map<String, double>>((ref) async {
  final repository = await ref.watch(currencyRepositoryProvider.future);
  try {
    final rates = await repository.fetchAndCacheRates();
    if (rates.isNotEmpty) {
      return rates;
    }
  } catch (_) {
    // fall back to cache
  }
  return repository.getCachedRates();
});

final objectBoxProvider = FutureProvider<ObjectBoxService>((ref) async {
  final service = await ObjectBoxService.create();
  ref.onDispose(service.close);
  return service;
});

final todoRepositoryProvider = FutureProvider<TodoRepository>((ref) async {
  final objectBox = await ref.watch(objectBoxProvider.future);
  return TodoRepository(
    objectBox: objectBox,
    apiClient: ref.watch(apiClientProvider),
  );
});

class TodoListNotifier extends AsyncNotifier<List<TodoEntity>> {
  @override
  Future<List<TodoEntity>> build() async {
    final repository = await ref.watch(todoRepositoryProvider.future);
    return repository.getTodos();
  }

  Future<void> addTodo(TodoEntity todo) async {
    final repository = await ref.watch(todoRepositoryProvider.future);
    await repository.saveTodo(todo);
    state = AsyncValue.data(await repository.getTodos());
  }

  Future<void> updateTodo(TodoEntity todo) async {
    final repository = await ref.watch(todoRepositoryProvider.future);
    await repository.saveTodo(todo);
    state = AsyncValue.data(await repository.getTodos());
  }

  Future<void> deleteTodo(int id) async {
    final repository = await ref.watch(todoRepositoryProvider.future);
    await repository.deleteTodo(id);
    state = AsyncValue.data(await repository.getTodos());
  }

  Future<void> toggleCompleted(TodoEntity todo, bool value) async {
    final repository = await ref.watch(todoRepositoryProvider.future);
    await repository.saveTodo(
      TodoEntity(
        id: todo.id,
        title: todo.title,
        description: todo.description,
        dueDate: todo.dueDate,
        completed: value,
        attachmentPath: todo.attachmentPath,
        latitude: todo.latitude,
        longitude: todo.longitude,
      ),
    );
    state = AsyncValue.data(await repository.getTodos());
  }

  Future<void> syncFromApi() async {
    final repository = await ref.watch(todoRepositoryProvider.future);
    state = const AsyncValue.loading();
    state = AsyncValue.data(await repository.syncFromApi());
  }
}

final todoListProvider = AsyncNotifierProvider<TodoListNotifier, List<TodoEntity>>(
  TodoListNotifier.new,
);

final todoByIdProvider = FutureProvider.family<TodoEntity?, int>((ref, id) async {
  final repository = await ref.watch(todoRepositoryProvider.future);
  return repository.getTodo(id);
});
