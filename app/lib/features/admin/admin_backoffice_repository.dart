/// RPC du back-office admin (D-80). Toutes les actions sont protégées
/// côté base par is_admin + AAL2 + session courte + rate limit.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class AdminBackofficeRepository {
  AdminBackofficeRepository(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    final data = await _client.rpc(
      'admin_search_users',
      params: {'p_query': query, 'p_limit': 100},
    );
    return _list(data);
  }

  Future<void> setSuspension(
    String userId, {
    required bool suspended,
    String? reason,
  }) async {
    await _client.rpc('admin_set_user_suspension', params: {
      'p_user_id': userId,
      'p_suspended': suspended,
      'p_reason': reason,
    });
  }

  Future<void> resetMfa(String userId) async {
    await _client.rpc('admin_reset_user_mfa', params: {'p_user_id': userId});
  }

  Future<void> setAdmin(String userId, bool isAdmin) async {
    await _client.rpc('admin_set_user_admin', params: {
      'p_user_id': userId,
      'p_is_admin': isAdmin,
    });
  }

  Future<List<Map<String, dynamic>>> subscriptions(String query) async {
    final data = await _client.rpc(
      'admin_list_subscriptions',
      params: {'p_query': query, 'p_limit': 100},
    );
    return _list(data);
  }

  Future<void> grantPremium(
    String userId, {
    required int days,
    required String reason,
    bool trial = false,
  }) async {
    await _client.rpc('admin_grant_premium', params: {
      'p_user_id': userId,
      'p_days': days,
      'p_reason': reason,
      'p_trial': trial,
    });
  }

  Future<Map<String, dynamic>> syncStripe(String userId) async {
    final response = await _client.functions.invoke(
      'admin-stripe-sync',
      body: {'user_id': userId},
    );
    final data = (response.data as Map?)?.cast<String, dynamic>() ?? {};
    if (data['error'] != null) throw StateError(data['error'] as String);
    return data;
  }

  Future<List<Map<String, dynamic>>> subscriptionHistory(String userId) async {
    final data = await _client.rpc(
      'admin_subscription_history',
      params: {'p_user_id': userId},
    );
    return _list(data);
  }

  Future<void> reportContent({
    required String entityType,
    required String entityId,
    required String reason,
    String? details,
  }) async {
    await _client.rpc('report_content', params: {
      'p_entity_type': entityType,
      'p_entity_id': entityId,
      'p_reason': reason,
      'p_details': details,
    });
  }

  Future<List<Map<String, dynamic>>> reports({String status = 'pending'}) async {
    final data = await _client.rpc(
      'admin_reports',
      params: {'p_status': status},
    );
    return _list(data);
  }

  Future<void> moderate(
    String reportId,
    String action, {
    String? resolution,
  }) async {
    await _client.rpc('admin_moderate_content', params: {
      'p_report_id': reportId,
      'p_action': action,
      'p_resolution': resolution,
    });
  }

  Future<Map<String, dynamic>> alerts() async {
    final data = await _client.rpc('admin_alerts');
    return (data as Map?)?.cast<String, dynamic>() ?? {};
  }

  Future<Map<String, dynamic>> auditExport() async {
    final data = await _client.rpc(
      'admin_audit_export',
      params: {'p_limit': 5000},
    );
    return (data as Map?)?.cast<String, dynamic>() ?? {};
  }

  List<Map<String, dynamic>> _list(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    }
    return const [];
  }
}

final adminBackofficeRepositoryProvider = Provider<AdminBackofficeRepository>(
  (ref) => AdminBackofficeRepository(ref.watch(supabaseClientProvider)),
);
