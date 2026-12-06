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

class LegacyAuditEntry {
  const LegacyAuditEntry({
    required this.id,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.metadata,
    required this.createdAt,
    required this.actorName,
  });

  final int id;
  final String action;
  final String entityType;
  final String? entityId;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final String? actorName;
}

class LegacyEmailEvent {
  const LegacyEmailEvent({
    required this.id,
    required this.eventType,
    required this.emailId,
    required this.recipient,
    required this.subject,
    required this.occurredAt,
    required this.createdAt,
  });

  final int id;
  final String eventType;
  final String? emailId;
  final String? recipient;
  final String? subject;
  final DateTime? occurredAt;
  final DateTime createdAt;
}

class LegacyEmailMonitor {
  const LegacyEmailMonitor({
    required this.total,
    required this.delivered,
    required this.bounced,
    required this.complained,
    required this.events,
  });

  final int total;
  final int delivered;
  final int bounced;
  final int complained;
  final List<LegacyEmailEvent> events;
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

  Future<List<LegacyAuditEntry>> fetchAuditLogs({int limit = 100}) async {
    final data = await _client.rpc(
      'admin_audit_logs',
      params: {'p_limit': limit},
    );
    final list = data is List ? data : const [];
    return list.map((raw) {
      final row = (raw as Map).cast<String, dynamic>();
      return LegacyAuditEntry(
        id: (row['id'] as num).toInt(),
        action: row['action'] as String? ?? '',
        entityType: row['entity_type'] as String? ?? '',
        entityId: row['entity_id'] as String?,
        metadata: (row['metadata'] as Map?)?.cast<String, dynamic>() ??
            const {},
        createdAt: DateTime.parse(row['created_at'] as String),
        actorName: row['actor_name'] as String?,
      );
    }).toList();
  }

  Future<LegacyEmailMonitor> fetchEmailMonitor() async {
    final data = await _client.rpc(
      'admin_email_events',
      params: {'p_limit': 100},
    );
    final row = (data as Map).cast<String, dynamic>();
    final summary = (row['summary'] as Map?)?.cast<String, dynamic>() ?? {};
    final events = (row['events'] as List? ?? const []).map((raw) {
      final event = (raw as Map).cast<String, dynamic>();
      DateTime? date(Object? value) =>
          value == null ? null : DateTime.parse(value as String);
      return LegacyEmailEvent(
        id: (event['id'] as num).toInt(),
        eventType: event['event_type'] as String? ?? '',
        emailId: event['email_id'] as String?,
        recipient: event['recipient'] as String?,
        subject: event['subject'] as String?,
        occurredAt: date(event['occurred_at']),
        createdAt: DateTime.parse(event['created_at'] as String),
      );
    }).toList();
    return LegacyEmailMonitor(
      total: (summary['total'] as num?)?.toInt() ?? 0,
      delivered: (summary['delivered'] as num?)?.toInt() ?? 0,
      bounced: (summary['bounced'] as num?)?.toInt() ?? 0,
      complained: (summary['complained'] as num?)?.toInt() ?? 0,
      events: events,
    );
  }

  Future<void> logCertificateView(String caseId) async {
    await _client.rpc(
      'log_legacy_certificate_view',
      params: {'p_case_id': caseId},
    );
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

final adminAuditLogsProvider =
    FutureProvider.autoDispose<List<LegacyAuditEntry>>(
      (ref) => ref.watch(legacyAdminRepositoryProvider).fetchAuditLogs(),
    );

final adminEmailMonitorProvider =
    FutureProvider.autoDispose<LegacyEmailMonitor>(
      (ref) => ref.watch(legacyAdminRepositoryProvider).fetchEmailMonitor(),
    );

final pendingDeathReviewsProvider =
    FutureProvider.autoDispose<List<LegacyDeathReview>>(
      (ref) => ref.watch(legacyAdminRepositoryProvider).fetchPending(),
    );
