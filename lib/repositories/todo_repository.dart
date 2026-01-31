import '../models/todo_dto.dart';
import '../models/todo_entity.dart';
import '../services/api_client.dart';
import '../services/objectbox_service.dart';

class TodoRepository {
  TodoRepository({
    required this.objectBox,
    required this.apiClient,
  });

  final ObjectBoxService objectBox;
  final ApiClient apiClient;

  Future<List<TodoEntity>> getTodos() async {
    final items = objectBox.todoBox.getAll();
    items.sort((a, b) => a.completed == b.completed
        ? a.title.compareTo(b.title)
        : a.completed
            ? 1
            : -1);
    return items;
  }

  Future<TodoEntity?> getTodo(int id) async {
    return objectBox.todoBox.get(id);
  }

  Future<void> saveTodo(TodoEntity todo) async {
    objectBox.todoBox.put(todo);
  }

  Future<void> deleteTodo(int id) async {
    objectBox.todoBox.remove(id);
  }

  Future<List<TodoEntity>> syncFromApi() async {
    final remote = await apiClient.fetchTodos(limit: 10);
    final entities = remote.map(_mapDto).toList();
    objectBox.todoBox.putMany(entities);
    return getTodos();
  }

  TodoEntity _mapDto(TodoDto dto) {
    final now = DateTime.now();
    final dueDate = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(Duration(days: (dto.id % 5) + 1));
    final latitude = 52.23 + (dto.userId % 5) * 0.01;
    final longitude = 21.01 + (dto.userId % 5) * 0.01;
    return TodoEntity(
      id: dto.id,
      title: dto.title,
      description: 'Synced from API',
      dueDate: dueDate,
      latitude: latitude,
      longitude: longitude,
      completed: dto.completed,
    );
  }
}
