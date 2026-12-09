/// Langue de l'interface, persistée dans `profiles.locale`.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers.dart';

class LocaleController extends AsyncNotifier<Locale> {
  SupabaseClient get _client => ref.read(supabaseClientProvider);

  @override
  Future<Locale> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const Locale('fr');

    try {
      final row = await _client
          .from('profiles')
          .select('locale')
          .eq('id', user.id)
          .maybeSingle();
      return _parse(row?['locale'] as String?);
    } catch (_) {
      return const Locale('fr');
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = AsyncData(locale);
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    try {
      await _client
          .from('profiles')
          .update({'locale': locale.languageCode})
          .eq('id', user.id);
    } catch (_) {
      // La langue reste appliquée localement même si l'enregistrement échoue.
    }
  }

  Locale _parse(String? value) {
    final code = (value ?? 'fr').split('-').first.toLowerCase();
    return code == 'en' ? const Locale('en') : const Locale('fr');
  }
}

final localeProvider = AsyncNotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);
