/// FAQ du projet (D-75).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class FaqEntry {
  const FaqEntry({
    required this.category,
    required this.question,
    required this.answer,
  });

  final String category;
  final String question;
  final String answer;
}

class FaqRepository {
  FaqRepository(this._client);

  final SupabaseClient _client;

  Future<List<FaqEntry>> fetchAll() async {
    final rows = await _client
        .from('faq_entries')
        .select('category, question, answer')
        .order('category')
        .order('id');
    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      return FaqEntry(
        category: row['category'] as String? ?? 'Projet',
        question: row['question'] as String? ?? '',
        answer: row['answer'] as String? ?? '',
      );
    }).toList();
  }

  Future<List<FaqEntry>> search(String query) async {
    final data = await _client.rpc(
      'search_faq',
      params: {'p_query': query, 'p_limit': 8},
    );
    final list = data is List ? data : const [];
    return list.map((raw) {
      final row = (raw as Map).cast<String, dynamic>();
      return FaqEntry(
        category: row['category'] as String? ?? 'Projet',
        question: row['question'] as String? ?? '',
        answer: row['answer'] as String? ?? '',
      );
    }).toList();
  }
}

final faqRepositoryProvider = Provider<FaqRepository>(
  (ref) => FaqRepository(ref.watch(supabaseClientProvider)),
);

final faqProvider = FutureProvider.autoDispose<List<FaqEntry>>(
  (ref) => ref.watch(faqRepositoryProvider).fetchAll(),
);
