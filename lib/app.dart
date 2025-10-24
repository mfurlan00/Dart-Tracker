import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import 'core/strings.dart';
import 'core/theme.dart';
import 'features/settings/settings_controller.dart';
import 'routing/app_router.dart';

class DartTrackerApp extends ConsumerWidget {
  const DartTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp(
      title: S.of(context).appTitle,
      navigatorKey: router.navigatorKey,
      onGenerateRoute: router.onGenerateRoute,
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: settings.themeMode,
      supportedLocales: const [Locale('es', 'ES')],
      locale: const Locale('es', 'ES'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: '/',
    );
  }
}