/// Configuration de l'application.
///
/// Les valeurs par défaut pointent vers la stack Supabase LOCALE de
/// développement (clés de démonstration publiques de la CLI). En production,
/// elles sont injectées au build par `--dart-define` :
///
/// ```bash
/// flutter build web --release \
///   --dart-define=SUPABASE_URL=https://nas.exemple.fr/sb \
///   --dart-define=SUPABASE_ANON_KEY=sb_publishable_... \
///   --dart-define=STRIPE_PUBLISHABLE_KEY=pk_live_...
/// ```
///
/// Jamais de `service_role` côté application (CDC §6).
class AppConfig {
  AppConfig._();

  /// URL publique de l'API Supabase (ex. `https://nas.exemple.fr/sb`).
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'http://127.0.0.1:55321',
  );

  /// Clé publique (anon / publishable). Jamais la clé service_role.
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH',
  );

  /// Clé publique Stripe (jamais la clé secrète côté app).
  static const stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue:
        'pk_test_51UjKafIBDjOyMypvJ21sYGrIxeGK0fJASVT9GxFyd9cqzcwpLHKhOiLUY1W8X3V4PnqkqyU1XeUzQlviCt94lIzT00g9BkqXu3',
  );

  /// Vrai quand l'app pointe vers la stack locale (outils de démo actifs).
  static bool get isLocalDev =>
      supabaseUrl.contains('127.0.0.1') || supabaseUrl.contains('localhost');
}
