import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../env/env.dart';
import '../generated/app_localizations.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.goNamed('home');
            }
          },
        ),
      ),
      body: settingsAsync.when(
        data: (state) {
          final isDark = state.themeMode == ThemeMode.dark;
          final localeCode = state.locale?.languageCode;
          final dropdownTextStyle = Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.theme,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              SwitchListTile(
                value: isDark,
                title: Text(isDark ? l10n.darkMode : l10n.lightMode),
                onChanged: (value) => ref
                    .read(settingsProvider.notifier)
                    .updateTheme(value ? ThemeMode.dark : ThemeMode.light),
              ),
              TextButton(
                onPressed: () => ref
                    .read(settingsProvider.notifier)
                    .updateTheme(ThemeMode.system),
                child: Text(
                  l10n.systemMode,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.language,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: localeCode ?? 'system',
                  style: dropdownTextStyle,
                  dropdownColor: Theme.of(context).colorScheme.surface,
                  iconEnabledColor: Theme.of(context).colorScheme.onSurface,
                  selectedItemBuilder: (context) {
                    return [
                      Text(l10n.systemMode, style: dropdownTextStyle),
                      Text('English', style: dropdownTextStyle),
                      Text('Polski', style: dropdownTextStyle),
                    ];
                  },
                  items: [
                    DropdownMenuItem(
                      value: 'system',
                      child: Text(l10n.systemMode, style: dropdownTextStyle),
                    ),
                    DropdownMenuItem(
                      value: 'en',
                      child: Text('English', style: dropdownTextStyle),
                    ),
                    DropdownMenuItem(
                      value: 'pl',
                      child: Text('Polski', style: dropdownTextStyle),
                    ),
                  ],
                  onChanged: (value) {
                    final notifier = ref.read(settingsProvider.notifier);
                    if (value == null || value == 'system') {
                      notifier.updateLocale(null);
                    } else {
                      notifier.updateLocale(Locale(value));
                    }
                  },
                ),
              ),
              const Divider(height: 32),
              ListTile(
                title: Text(l10n.apiUrlLabel),
                subtitle: SelectableText(Env.apiUrl),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('$error')),
      ),
    );
  }
}
