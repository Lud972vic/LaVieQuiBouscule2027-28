/// Configuration de l'application.
///
/// ATTENTION : ces valeurs sont celles de la stack Supabase LOCALE de
/// développement (clés de démonstration publiques de la CLI). Les clés de
/// production seront injectées par variables d'environnement au build —
/// jamais de service_role côté application (CDC §6).
class AppConfig {
  AppConfig._();

  static const supabaseUrl = 'http://127.0.0.1:54321';
  static const supabasePublishableKey =
      'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH';
}
