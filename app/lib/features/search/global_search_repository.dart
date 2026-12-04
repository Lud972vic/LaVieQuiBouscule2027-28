/// Recherche globale (messages, documents, souvenirs, albums).
///
/// Les requêtes passent par la RLS : seuls les contenus accessibles à
/// l'utilisateur remontent. Les résultats sont fusionnés et dédupliqués
/// côté client, puis affichés avec un lien direct.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class SearchHit {
  const SearchHit({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final String type;
  final String title;
  final String subtitle;
  final String route;
}

class GlobalSearchRepository {
  GlobalSearchRepository(this._client);

  final SupabaseClient _client;

  Future<List<SearchHit>> search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < 2) return const [];
    final pattern = '%$query%';
    final hits = <SearchHit>[];
    final seen = <String>{};

    void add(SearchHit hit) {
      if (seen.add('${hit.type}:${hit.route}')) hits.add(hit);
    }

    // Messages.
    final messageRows = await _client
        .from('messages')
        .select(
          'id, conversation_id, body, created_at, '
          'profiles!messages_author_id_fkey(display_name), '
          'conversations!messages_conversation_id_fkey(title, circle_id)',
        )
        .ilike('body', pattern)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false)
        .limit(20);
    for (final row in messageRows) {
      final conversation = row['conversations'] as Map<String, dynamic>?;
      final profile = row['profiles'] as Map<String, dynamic>?;
      final title = conversation?['title'] as String? ?? 'Discussion';
      add(
        SearchHit(
          type: 'Message',
          title: row['body'] as String? ?? '',
          subtitle:
              '${profile?['display_name'] ?? 'Membre'} · $title',
          route: '/chat/${row['conversation_id']}'
              '?title=${Uri.encodeComponent(title)}',
        ),
      );
    }

    // Documents.
    final documentRows = await _client
        .from('documents')
        .select('id, circle_id, title, circles(name)')
        .ilike('title', pattern)
        .limit(20);
    for (final row in documentRows) {
      final circle = row['circles'] as Map<String, dynamic>?;
      add(
        SearchHit(
          type: 'Document',
          title: row['title'] as String? ?? 'Sans titre',
          subtitle: circle?['name'] as String? ?? 'Cercle',
          route: '/circles/${row['circle_id']}/documents/${row['id']}',
        ),
      );
    }

    // Souvenirs : titre et récit.
    for (final column in const ['title', 'story']) {
      final rows = await _client
          .from('memories')
          .select('id, circle_id, title, story, circles(name)')
          .ilike(column, pattern)
          .limit(15);
      for (final row in rows) {
        final circle = row['circles'] as Map<String, dynamic>?;
        add(
          SearchHit(
            type: 'Souvenir',
            title: row['title'] as String? ?? 'Souvenir',
            subtitle: circle?['name'] as String? ?? 'Cercle',
            route: '/circles/${row['circle_id']}/story',
          ),
        );
      }
    }

    // Albums : titre et description.
    for (final column in const ['title', 'description']) {
      final rows = await _client
          .from('albums')
          .select('id, circle_id, title, description, circles(name)')
          .ilike(column, pattern)
          .limit(15);
      for (final row in rows) {
        final circle = row['circles'] as Map<String, dynamic>?;
        final title = row['title'] as String? ?? 'Album';
        add(
          SearchHit(
            type: 'Album',
            title: title,
            subtitle: circle?['name'] as String? ?? 'Cercle',
            route: '/circles/${row['circle_id']}/albums/${row['id']}'
                '?title=${Uri.encodeComponent(title)}',
          ),
        );
      }
    }

    return hits;
  }
}

final globalSearchRepositoryProvider = Provider<GlobalSearchRepository>(
  (ref) => GlobalSearchRepository(ref.watch(supabaseClientProvider)),
);
