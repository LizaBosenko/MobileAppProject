import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../generated/app_localizations.dart';
import '../providers/todo_providers.dart';
import 'map_screen.dart';

class TodoDetailScreen extends ConsumerWidget {
  const TodoDetailScreen({super.key, required this.todoId});

  final int todoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
    final todoAsync = ref.watch(todoByIdProvider(todoId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editTodo),
      ),
      body: todoAsync.when(
        data: (todo) {
          if (todo == null) {
            return Center(child: Text(l10n.loadFailed));
          }
          final hasLocation = todo.latitude != null && todo.longitude != null;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(todo.description),
                const SizedBox(height: 16),
                SwitchListTile(
                  value: todo.completed,
                  title: Text(l10n.completed),
                  onChanged: (value) => ref
                      .read(todoListProvider.notifier)
                      .toggleCompleted(todo, value),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.locationLabel),
                  subtitle: Text(
                    hasLocation
                        ? '${todo.latitude!.toStringAsFixed(5)}, ${todo.longitude!.toStringAsFixed(5)}'
                        : l10n.noLocation,
                  ),
                  trailing: hasLocation
                      ? Icon(
                          Icons.place,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                ),
                if (hasLocation)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => context.pushNamed(
                        'map',
                        extra: MapScreenArgs(
                          initialLocation:
                              LatLng(todo.latitude!, todo.longitude!),
                        ),
                      ),
                      icon: const Icon(Icons.map_outlined),
                      label: Text(l10n.openOnMap),
                    ),
                  ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => context.pushNamed('form', extra: todo),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(l10n.editTodo),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        await ref
                            .read(todoListProvider.notifier)
                            .deleteTodo(todo.id);
                        if (context.mounted) {
                          context.pop();
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.delete),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('${l10n.loadFailed}\n$error'),
        ),
      ),
    );
  }
}
