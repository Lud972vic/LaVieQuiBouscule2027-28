/// Point d'entrée de l'application « La vie qui bouscule ».
///
/// Rôle du fichier : c'est le premier code exécuté par Flutter. Il fait 3 choses,
/// dans cet ordre précis (l'ordre compte !) :
///   1. `WidgetsFlutterBinding.ensureInitialized()` : prépare les plugins natifs
///      avant tout appel `await`. Sans cette ligne, l'initialisation de Supabase
///      plantera au démarrage.
///   2. `Supabase.initialize(...)` : connecte l'app au backend (base de données,
///      authentification, temps réel). Les identifiants viennent de [AppConfig].
///   3. `runApp(...)` : lance l'interface. `ProviderScope` active Riverpod,
///      le gestionnaire d'état utilisé dans tout le projet.
///
/// Dépendances : [AppConfig] (identifiants), [routerProvider] (navigation),
/// [AppTheme] (couleurs/thème clair et sombre).
library;

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/app_config.dart';
import 'core/locale_controller.dart';
import 'l10n/app_localizations.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );

  runApp(const ProviderScope(child: LaVieQuiBousculeApp()));
}

class LaVieQuiBousculeApp extends ConsumerWidget {
  const LaVieQuiBousculeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider).value ?? const Locale('fr');

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // ⚠️ `FlutterQuillLocalizations.delegate` est obligatoire : sans lui,
      // l'écran « Modifier le document » plante au premier rendu avec
      // « FlutterQuillLocalizations instance is required and could not found ».
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FlutterQuillLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
