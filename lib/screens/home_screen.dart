import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../generated/app_localizations.dart';
import '../providers/todo_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final todosAsync = ref.watch(todoListProvider);
    final currencyAsync = ref.watch(currencyRatesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () => context.pushNamed('map'),
            tooltip: l10n.mapTitle,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.replaceNamed('settings'),
            tooltip: l10n.settingsTitle,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () => context.pushNamed('form'),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addTodo),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: currencyAsync.when(
              data: (rates) => Row(
                children: [
                  Icon(
                    Icons.currency_exchange,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      rates.isEmpty
                          ? l10n.apiStatusEmpty
                          : '${l10n.apiStatusLabel}: ${_formatRates(rates)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (rates.isEmpty)
                    TextButton(
                      onPressed: () => ref.invalidate(currencyRatesProvider),
                      child: Text(l10n.apiStatusRetry),
                    ),
                ],
              ),
              loading: () => Row(
                children: [
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.apiStatusLoading,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              error: (error, stack) => Row(
                children: [
                  const Icon(Icons.cloud_off, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.apiStatusError,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: todosAsync.when(
              data: (todos) {
                if (todos.isEmpty) {
                  return Center(child: Text(l10n.emptyList));
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (context, index) {
                    final todo = todos[index];
                    final dueDate = todo.dueDate;
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    final overdue = dueDate != null &&
                        !todo.completed &&
                        dueDate.isBefore(today);
                    return ListTile(
                      title: Text(todo.title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (todo.description.isNotEmpty)
                            Text(todo.description),
                          if (dueDate != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    overdue
                                        ? Icons.warning_amber_rounded
                                        : Icons.event_outlined,
                                    size: 16,
                                    color: overdue
                                        ? Theme.of(context)
                                            .colorScheme
                                            .error
                                        : null,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${l10n.dueDateShort}: '
                                    '${MaterialLocalizations.of(context).formatShortDate(dueDate)}',
                                    style: overdue
                                        ? TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .error,
                                            fontWeight: FontWeight.w600,
                                          )
                                        : null,
                                  ),
                                  if (overdue) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .errorContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        l10n.overdue,
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onErrorContainer,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                            ),
                        ],
                      ),
                      trailing: Switch(
                        value: todo.completed,
                        onChanged: (value) => ref
                            .read(todoListProvider.notifier)
                            .toggleCompleted(todo, value),
                      ),
                      onTap: () => context.pushNamed(
                        'todo',
                        pathParameters: {'id': todo.id.toString()},
                      ),
                    );
                  },
          separatorBuilder: (context, index) =>
            const Divider(height: 1),
                  itemCount: todos.length,
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('${l10n.loadFailed}\n$error'),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed('form'),
        icon: const Icon(Icons.add),
        label: Text(l10n.addTodo),
      ),
    );
  }

  String _formatRates(Map<String, double> rates) {
    final entries = rates.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    return entries
        .map((entry) => '${entry.key} ${entry.value.toStringAsFixed(2)}')
        .join(' • ');
  }
}
