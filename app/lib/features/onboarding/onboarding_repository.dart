/// Suivi de l'onboarding (introduction affichée une seule fois).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class OnboardingRepository {
  OnboardingRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  Future<bool> needsOnboarding() async {
    final row = await _client
        .from('profiles')
        .select('onboarding_completed_at')
        .eq('id', _uid)
        .maybeSingle();
    return row?['onboarding_completed_at'] == null;
  }

  Future<void> complete() async {
    await _client.rpc('complete_onboarding');
  }
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(ref.watch(supabaseClientProvider)),
);

final needsOnboardingProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(onboardingRepositoryProvider).needsOnboarding(),
);
