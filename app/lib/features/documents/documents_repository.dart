/// Couche « données » du module documents : textes riches rangés
/// par cercle familial (voir `supabase/migrations/20261207000000_documents.sql`).
///
/// Le contenu est stocké en JSONB au format **Delta de flutter_quill**
/// (`{"ops": [...]}`) : la base ne sait pas le lire, seul l'éditeur
/// Quill l'interprète. On le transporte tel quel (String JSON) pour
/// éviter toute perte de structure.
///
/// Sécurité : la RLS garantit que seuls les membres du cercle voient
/// et modifient ses documents — les écrans ne refont pas ces checks.
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

/// Un document familial : titre + contenu Delta sérialisé.
class FamilyDocument {
  const FamilyDocument({
    required this.id,
    required this.circleId,
    required this.title,
    required this.contentJson,
    required this.createdBy,
    this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String circleId;
  final String title;

  /// JSON Delta de Quill, sous forme de chaîne (pour `QuillController.fromJson`).
  final String contentJson;
  final String createdBy;
  final String? updatedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory FamilyDocument.fromRow(Map<String, dynamic> row) {
    final content = row['content'];
    return FamilyDocument(
      id: row['id'] as String,
      circleId: row['circle_id'] as String,
      title: (row['title'] as String?) ?? 'Sans titre',
      contentJson: content is String ? content : jsonEncode(content ?? {}),
      createdBy: row['created_by'] as String,
      updatedBy: row['updated_by'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: DateTime.parse(row['updated_at'] as String),
    );
  }

  /// Liste des opérations Delta attendue par `Document.fromJson`.
  ///
  /// ⚠️ En base on stocke `{"ops": [...]}` ; Quill veut la **liste**.
  /// Une base vide ou un JSON abîmé retombe sur un document vide.
  List<dynamic> get deltaOps {
    try {
      final decoded = jsonDecode(contentJson);
      if (decoded is Map) return (decoded['ops'] as List?) ?? const [];
      if (decoded is List) return decoded;
    } catch (_) {
      // Contenu illisible : on affiche un document vide plutôt que crasher.
    }
    return const [];
  }
}

class DocumentsRepository {
  DocumentsRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  /// Documents d'un cercle, du plus récemment modifié au plus ancien.
  Future<List<FamilyDocument>> fetchDocuments(String circleId) async {
    final rows = await _client
        .from('documents')
        .select()
        .eq('circle_id', circleId)
        .order('updated_at', ascending: false);
    return (rows as List)
        .map((r) => FamilyDocument.fromRow(r as Map<String, dynamic>))
        .toList();
  }

  /// Un seul document (pour l'éditeur).
  Future<FamilyDocument> fetchDocument(String documentId) async {
    final row = await _client
        .from('documents')
        .select()
        .eq('id', documentId)
        .single();
    return FamilyDocument.fromRow(row);
  }

  /// Crée un document. Retourne son id.
  Future<String> createDocument({
    required String circleId,
    required String title,
    required String contentJson,
  }) async {
    final row = await _client
        .from('documents')
        .insert({
          'circle_id': circleId,
          'title': title,
          'content': jsonDecode(contentJson),
          'created_by': _uid,
        })
        .select('id')
        .single();
    return row['id'] as String;
  }

  /// Met à jour titre + contenu.
  Future<void> updateDocument({
    required String documentId,
    required String title,
    required String contentJson,
  }) async {
    await _client
        .from('documents')
        .update({
          'title': title,
          'content': jsonDecode(contentJson),
        })
        .eq('id', documentId);
  }

  /// Supprime un document (tout membre du cercle peut, voir RLS).
  Future<void> deleteDocument(String documentId) async {
    await _client.from('documents').delete().eq('id', documentId);
  }

  /// Publie une carte de ce document dans le chat de son cercle (D-41).
  ///
  /// Le message ne contient qu'une référence : le titre et le contenu
  /// restent ceux du document, modifiables par la suite. La RPC vérifie
  /// en base que l'appelant est bien membre du cercle.
  Future<void> shareInCircleChat(String documentId) async {
    await _client.rpc(
      'share_document_in_circle_chat',
      params: {'p_document_id': documentId},
    );
  }
}

/// Provider global du repository documents.
final documentsRepositoryProvider = Provider<DocumentsRepository>(
  (ref) => DocumentsRepository(ref.watch(supabaseClientProvider)),
);

/// Documents d'un cercle — `autoDispose` : rechargé à chaque visite.
final circleDocumentsProvider = FutureProvider.autoDispose
    .family<List<FamilyDocument>, String>(
      (ref, circleId) =>
          ref.watch(documentsRepositoryProvider).fetchDocuments(circleId),
    );

/// Un document seul — `autoDispose`.
final familyDocumentProvider = FutureProvider.autoDispose
    .family<FamilyDocument, String>(
      (ref, documentId) =>
          ref.watch(documentsRepositoryProvider).fetchDocument(documentId),
    );
