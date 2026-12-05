/// File d'attente d'administration des actes de décès (D-57).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class LegacyDeathReview {
  const LegacyDeathReview({
    required this.caseId,
    required this.ownerId,
    required this.ownerName,
    required this.reporterName,
    required this.certificatePath,
    required this.authority,
    required this.reference,
    required this.issuedOn,
    required this.reportedAt,
  });

  final String caseId;
  final String ownerId;
  final String ownerName;
  final String? reporterName;
  final String? certificatePath;
  final String? authority;
  final String? reference;
  final DateTime? issuedOn;
  final DateTime reportedAt;
}

class LegacyAdminRepository {
  LegacyAdminRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  Future<bool> isAdmin() async {
    final row = await _client
        .from('profiles')
        .select('is_admin')
        .eq('id', _uid)
        .maybeSingle();
    return row?['is_admin'] == true;
  }

  Future<List<LegacyDeathReview>> fetchPending() async {
    final data = await _client.rpc('pending_legacy_deaths');
    final list = data is List ? data : const [];
    return list.map((raw) {
      final row = (raw as Map).cast<String, dynamic>();
      return LegacyDeathReview(
        caseId: row['case_id'] as String,
        ownerId: row['owner_id'] as String,
        ownerName: row['owner_name'] as String? ?? 'Un proche',
        reporterName: row['reporter_name'] as String?,
        certificatePath: row['certificate_path'] as String?,
        authority: row['authority'] as String?,
        reference: row['reference'] as String?,
        issuedOn: row['issued_on'] == null
            ? null
            : DateTime.parse(row['issued_on'] as String),
        reportedAt: DateTime.parse(row['reported_at'] as String),
      );
    }).toList();
  }

  Future<int> review({
    required String caseId,
    required bool approve,
    String? reason,
  }) async {
    final data = await _client.rpc(
      'review_legacy_death',
      params: {
        'p_case_id': caseId,
        'p_approve': approve,
        'p_reason': reason,
      },
    );
    return (data as num?)?.toInt() ?? 0;
  }

  Future<String?> certificateUrl(String path) async {
    try {
      return await _client.storage
          .from('legacy-certificates')
          .createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }
}

final legacyAdminRepositoryProvider = Provider<LegacyAdminRepository>(
  (ref) => LegacyAdminRepository(ref.watch(supabaseClientProvider)),
);

final isAdminProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(legacyAdminRepositoryProvider).isAdmin(),
);

final pendingDeathReviewsProvider =
    FutureProvider.autoDispose<List<LegacyDeathReview>>(
      (ref) => ref.watch(legacyAdminRepositoryProvider).fetchPending(),
    );
