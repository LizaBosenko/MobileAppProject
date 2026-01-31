import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'generated/app_localizations.dart';
import 'providers/settings_provider.dart';
import 'routes/app_router.dart';

class TodoApp extends ConsumerWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(appRouterProvider);

    return settings.when(
      data: (state) {
        final baseTextTheme = GoogleFonts.nunitoTextTheme();
        final lightTheme = FlexColorScheme.light(
          scheme: FlexScheme.material,
          useMaterial3: true,
        ).toTheme.copyWith(textTheme: baseTextTheme);

        final darkTheme = FlexColorScheme.dark(
          scheme: FlexScheme.materialHc,
          useMaterial3: true,
          darkIsTrueBlack: true,
          surfaceMode: FlexSurfaceMode.highScaffoldLowSurface,
          blendLevel: 24,
          subThemesData: const FlexSubThemesData(
            blendOnLevel: 24,
            blendOnColors: true,
            useMaterial3Typography: true,
            useM2StyleDividerInM3: true,
            defaultRadius: 12,
            elevatedButtonSchemeColor: SchemeColor.primary,
            outlinedButtonOutlineSchemeColor: SchemeColor.primary,
            inputDecoratorSchemeColor: SchemeColor.primary,
          ),
        ).toTheme.copyWith(textTheme: baseTextTheme);

        return MaterialApp.router(
          routerConfig: router,
          onGenerateTitle: (context) =>
              AppLocalizations.of(context).appTitle,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: state.themeMode,
          locale: state.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        );
      },
      loading: () => const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) => MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}
