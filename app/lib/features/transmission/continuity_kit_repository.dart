/// Kit de continuité (D-38 / D-54) : métadonnées de version et
/// génération locale des deux parts PDF.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';
import 'continuity_kit_archive.dart';
import 'continuity_kit_pdf.dart';

class ContinuityKitInfo {
  const ContinuityKitInfo({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.contactAId,
    required this.contactBId,
  });

  final String id;
  final int version;
  final DateTime createdAt;
  final String? contactAId;
  final String? contactBId;
}

class ContinuityKitDraft {
  const ContinuityKitDraft({
    required this.pdfA,
    required this.pdfB,
    required this.shareA,
    required this.shareB,
  });

  final Uint8List pdfA;
  final Uint8List pdfB;
  final String shareA;
  final String shareB;
}

class ContinuityKitRepository {
  ContinuityKitRepository(this._client);

  final SupabaseClient _client;

  Future<ContinuityKitInfo?> fetchActive() async {
    final row = await _client
        .from('continuity_kits')
        .select('id, version, created_at, contact_a_id, contact_b_id')
        .eq('status', 'active')
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) return null;
    return ContinuityKitInfo(
      id: row['id'] as String,
      version: (row['version'] as num).toInt(),
      createdAt: DateTime.parse(row['created_at'] as String),
      contactAId: row['contact_a_id'] as String?,
      contactBId: row['contact_b_id'] as String?,
    );
  }

  Future<ContinuityKitInfo> create({
    required String contactAId,
    required String contactBId,
  }) async {
    final data = await _client.rpc(
      'create_continuity_kit',
      params: {'p_contact_a': contactAId, 'p_contact_b': contactBId},
    );
    final row = (data as Map).cast<String, dynamic>();
    return ContinuityKitInfo(
      id: row['id'] as String,
      version: (row['version'] as num).toInt(),
      createdAt: DateTime.parse(row['created_at'] as String),
      contactAId: contactAId,
      contactBId: contactBId,
    );
  }
}

class ContinuityKitService {
  const ContinuityKitService();

  Future<ContinuityKitDraft> generate({
    required String ownerName,
    required String contactAName,
    required String contactBName,
    required String keyBase64,
    required int version,
    required DateTime createdAt,
  }) async {
    final key = base64Decode(keyBase64);
    if (key.length != 32) {
      throw StateError('Clé de chiffrement invalide');
    }

    final random = Random.secure();
    final shareA = Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    final shareB = Uint8List.fromList(
      List<int>.generate(32, (index) => key[index] ^ shareA[index]),
    );
    final shareABase64 = base64Encode(shareA);
    final shareBBase64 = base64Encode(shareB);

    final pdfA = await buildContinuityKitPdf(
      ownerName: ownerName,
      contactName: contactAName,
      otherContactName: contactBName,
      partLabel: 'A',
      shareBase64: shareABase64,
      version: version,
      createdAt: createdAt,
    );
    final pdfB = await buildContinuityKitPdf(
      ownerName: ownerName,
      contactName: contactBName,
      otherContactName: contactAName,
      partLabel: 'B',
      shareBase64: shareBBase64,
      version: version,
      createdAt: createdAt,
    );

    return ContinuityKitDraft(
      pdfA: pdfA,
      pdfB: pdfB,
      shareA: shareABase64,
      shareB: shareBBase64,
    );
  }
}

final continuityKitRepositoryProvider = Provider<ContinuityKitRepository>(
  (ref) => ContinuityKitRepository(ref.watch(supabaseClientProvider)),
);

final activeContinuityKitProvider =
    FutureProvider.autoDispose<ContinuityKitInfo?>(
      (ref) => ref.watch(continuityKitRepositoryProvider).fetchActive(),
    );

final continuityKitServiceProvider = Provider<ContinuityKitService>(
  (ref) => const ContinuityKitService(),
);

final continuityKitArchiveServiceProvider =
    Provider<ContinuityKitArchiveService>(
      (ref) => const ContinuityKitArchiveService(),
    );
