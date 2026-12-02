import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'messaging_repository.dart';

final conversationsProvider =
    FutureProvider.autoDispose<List<ConversationInfo>>(
      (ref) => ref.watch(messagingRepositoryProvider).fetchConversations(),
    );

/// Liste des discussions : salons de cercles et échanges privés.
class ConversationsScreen extends ConsumerStatefulWidget {
  const ConversationsScreen({super.key});

  @override
  ConsumerState<ConversationsScreen> createState() =>
      _ConversationsScreenState();
}

class _ConversationsScreenState extends ConsumerState<ConversationsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conversations = ref.watch(conversationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Discussions')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher une discussion…',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                filled: true,
                fillColor: const Color(0xFFFFFDF9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: conversations.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Erreur : $error')),
              data: (list) {
                final visible = _query.isEmpty
                    ? list
                    : list
                          .where(
                            (c) =>
                                c.title.toLowerCase().contains(_query) ||
                                c.peerName.toLowerCase().contains(_query) ||
                                c.lastMessagePreview.toLowerCase().contains(
                                  _query,
                                ),
                          )
                          .toList();
                if (visible.isEmpty) {
                  return Center(
                    child: Text(
                      _query.isEmpty
                          ? (list.isEmpty
                                ? 'Aucune discussion pour le moment.\n'
                                      'Ouvrez la discussion d’un cercle depuis son détail.'
                                : 'Aucun résultat.')
                          : 'Aucune discussion ne correspond.',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(conversationsProvider),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final conv = visible[index];
                      return _ConversationTile(conv: conv);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conv});

  final ConversationInfo conv;

  @override
  Widget build(BuildContext context) {
    final isCircle = conv.kind == 'circle';
    return Card(
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isCircle
                  ? const [Color(0xFF3E6B5F), Color(0xFF1B302B)]
                  : const [Color(0xFFC47D62), Color(0xFF8B422A)],
            ),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isCircle ? Icons.groups_outlined : Icons.person_outline,
            color: Colors.white,
            size: 22,
          ),
        ),
        title: Text(conv.title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(
          conv.lastMessagePreview,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (conv.lastMessageAt != null)
              Text(
                _formatTime(conv.lastMessageAt!),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: const Color(0xFF55605B)),
              ),
            if (conv.unreadCount > 0)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFC47D62),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${conv.unreadCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        onTap: () => context.push(
          '/chat/${conv.id}?title=${Uri.encodeComponent(conv.title)}',
        ),
      ),
    );
  }

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      return '${local.hour.toString().padLeft(2, '0')}:'
          '${local.minute.toString().padLeft(2, '0')}';
    }
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}';
  }
}
