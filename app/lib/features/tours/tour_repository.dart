/// Préférences des visites guidées (D-63).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class TourPrefs {
  const TourPrefs({required this.enabled, required this.seenPages});

  final bool enabled;
  final Set<String> seenPages;
}

class TourRepository {
  TourRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  Future<TourPrefs> fetch() async {
    final row = await _client
        .from('profiles')
        .select('tours_enabled, tour_seen_pages')
        .eq('id', _uid)
        .maybeSingle();
    final raw = row?['tour_seen_pages'];
    return TourPrefs(
      enabled: row?['tours_enabled'] != false,
      seenPages: raw is List ? raw.cast<String>().toSet() : <String>{},
    );
  }

  Future<void> markSeen(String page) async {
    await _client.rpc('mark_tour_seen', params: {'p_page': page});
  }

  Future<void> setEnabled(bool enabled) async {
    await _client.rpc('set_tours_enabled', params: {'p_enabled': enabled});
  }
}

final tourRepositoryProvider = Provider<TourRepository>(
  (ref) => TourRepository(ref.watch(supabaseClientProvider)),
);

final tourPrefsProvider = FutureProvider.autoDispose<TourPrefs>(
  (ref) => ref.watch(tourRepositoryProvider).fetch(),
);
