import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/todo_entity.dart';
import '../screens/form_screen.dart';
import '../screens/home_screen.dart';
import '../screens/map_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/todo_detail_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        name: 'home',
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        name: 'todo',
        path: '/todo/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          return TodoDetailScreen(todoId: id ?? 0);
        },
      ),
      GoRoute(
        name: 'form',
        path: '/form',
        builder: (context, state) {
          return FormScreen(todo: state.extra as TodoEntity?);
        },
      ),
      GoRoute(
        name: 'settings',
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        name: 'map',
        path: '/map',
        builder: (context, state) => MapScreen(
          args: state.extra as MapScreenArgs?,
        ),
      ),
    ],
  );
});
