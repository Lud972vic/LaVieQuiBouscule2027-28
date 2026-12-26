import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class BetaException implements Exception {
  const BetaException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Inscription et retours de la beta privée (phase 1).
class BetaService {
  BetaService(this._client);

  final SupabaseClient _client;

  Future<void> signup({
    required String email,
    required String password,
    required String displayName,
    required String code,
  }) async {
    final response = await _client.functions.invoke(
      'beta-signup',
      body: {
        'email': email,
        'password': password,
        'display_name': displayName,
        'code': code,
      },
    );
    if (response.status >= 400) {
      final data = response.data;
      final message = data is Map && data['error'] is String
          ? data['error'] as String
          : 'Inscription beta impossible.';
      throw BetaException(message);
    }
  }

  Future<void> sendFeedback({
    required String category,
    required String message,
    String? page,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw const BetaException('Non authentifié.');
    await _client.from('beta_feedback').insert({
      'user_id': user.id,
      'category': category,
      'message': message.trim(),
      'page': page,
    });
  }

  Future<Map<String, dynamic>> metrics() async {
    final data = await _client.rpc('admin_beta_metrics');
    return (data as Map).cast<String, dynamic>();
  }

  Future<List<Map<String, dynamic>>> feedback() async {
    final data = await _client.rpc('admin_beta_feedback');
    return (data as List)
        .map((item) => (item as Map).cast<String, dynamic>())
        .toList();
  }

  Future<void> setFeedbackStatus(String id, String status) async {
    await _client.rpc(
      'admin_beta_feedback_set_status',
      params: {'p_id': id, 'p_status': status},
    );
  }
}

final betaServiceProvider = Provider<BetaService>(
  (ref) => BetaService(ref.watch(supabaseClientProvider)),
);

final betaMetricsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(betaServiceProvider).metrics(),
);

final betaFeedbackProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(betaServiceProvider).feedback(),
);
