/// Accès aux compteurs du tableau de bord administrateur (D-79).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class AdminDashboardRepository {
  AdminDashboardRepository(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>> stats() async {
    final data = await _client.rpc('admin_dashboard_stats');
    return (data as Map?)?.cast<String, dynamic>() ?? {};
  }
}

final adminDashboardRepositoryProvider = Provider<AdminDashboardRepository>(
  (ref) => AdminDashboardRepository(ref.watch(supabaseClientProvider)),
);

final adminDashboardStatsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(adminDashboardRepositoryProvider).stats(),
);
