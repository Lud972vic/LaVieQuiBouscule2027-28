/// Statut Premium et création de session Stripe Checkout (D-61).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class PremiumStatus {
  const PremiumStatus({
    required this.isPremium,
    required this.status,
    required this.plan,
    required this.trialEnd,
    required this.currentPeriodEnd,
    required this.commitmentEnd,
    required this.cancelAtPeriodEnd,
  });

  final bool isPremium;
  final String status;
  final String plan;
  final DateTime? trialEnd;
  final DateTime? currentPeriodEnd;
  final DateTime? commitmentEnd;
  final bool cancelAtPeriodEnd;

  static PremiumStatus fromJson(Map<String, dynamic> row) {
    DateTime? date(Object? value) =>
        value == null ? null : DateTime.parse(value as String);
    return PremiumStatus(
      isPremium: row['is_premium'] == true,
      status: row['status'] as String? ?? 'none',
      plan: row['plan'] as String? ?? 'free',
      trialEnd: date(row['trial_end']),
      currentPeriodEnd: date(row['current_period_end']),
      commitmentEnd: date(row['commitment_end']),
      cancelAtPeriodEnd: row['cancel_at_period_end'] == true,
    );
  }
}

class PremiumRepository {
  PremiumRepository(this._client);

  final SupabaseClient _client;

  Future<PremiumStatus> fetchStatus() async {
    final data = await _client.rpc('my_premium_status');
    return PremiumStatus.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<String> createCheckout() async {
    final response = await _client.functions.invoke(
      'create-checkout-session',
    );
    return _urlFrom(response.data);
  }

  Future<String> createPortal() async {
    final response = await _client.functions.invoke(
      'create-portal-session',
    );
    return _urlFrom(response.data);
  }

  Future<void> cancelSubscription() async {
    try {
      final response = await _client.functions.invoke('cancel-subscription');
      final data = response.data;
      if (data is Map && data['error'] != null) {
        throw StateError(data['error'] as String);
      }
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] != null) {
        throw StateError(details['error'] as String);
      }
      rethrow;
    }
  }

  String _urlFrom(Object? data) {
    if (data is Map && data['url'] is String) {
      return data['url'] as String;
    }
    throw StateError('URL Stripe absente');
  }
}

final premiumRepositoryProvider = Provider<PremiumRepository>(
  (ref) => PremiumRepository(ref.watch(supabaseClientProvider)),
);

final premiumStatusProvider = FutureProvider.autoDispose<PremiumStatus>(
  (ref) => ref.watch(premiumRepositoryProvider).fetchStatus(),
);
