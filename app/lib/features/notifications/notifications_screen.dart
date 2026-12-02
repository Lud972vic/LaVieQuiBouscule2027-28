import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';

/// Notification telle qu'affichée.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.read,
    this.conversationId,
  });

  final String id;
  final String type;
  final String title;
  final String? body;
  final DateTime createdAt;
  final bool read;
  final String? conversationId;
}

final notificationsProvider =
    FutureProvider.autoDispose<List<AppNotification>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final rows = await client
      .from('notifications')
      .select('id, type, title, body, payload, read_at, created_at')
      .order('created_at', ascending: false)
      .limit(100);

  return rows.map((row) {
    final payload = row['payload'] as Map<String, dynamic>? ?? {};
    return AppNotification(
      id: row['id'] as String,
      type: row['type'] as String,
      title: row['title'] as String,
      body: row['body'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
      read: row['read_at'] != null,
      conversationId: payload['conversation_id'] as String?,
    );
  }).toList();
});

final unreadNotificationsCountProvider =
    FutureProvider.autoDispose<int>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final rows = await client
      .from('notifications')
      .select('id')
      .isFilter('read_at', null);
  return rows.length;
});

/// Centre de notifications : liste, lecture, navigation vers la discussion.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    final client = ref.read(supabaseClientProvider);
    await client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .isFilter('read_at', null);
    ref.invalidate(notificationsProvider);
    ref.invalidate(unreadNotificationsCountProvider);
  }

  Future<void> _open(BuildContext context, WidgetRef ref,
      AppNotification notification) async {
    final client = ref.read(supabaseClientProvider);
    if (!notification.read) {
      await client
          .from('notifications')
          .update({'read_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', notification.id);
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadNotificationsCountProvider);
    }
    if (notification.conversationId != null && context.mounted) {
      context.push('/chat/${notification.conversationId}');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => _markAllRead(context, ref),
            child: const Text('Tout marquer lu'),
          ),
        ],
      ),
      body: notifications.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur : $error')),
        data: (list) => list.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.notifications_none,
                        size: 64, color: Color(0xFF55605B)),
                    const SizedBox(height: 16),
                    Text(
                      'Aucune notification.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(notificationsProvider);
                  ref.invalidate(unreadNotificationsCountProvider);
                },
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final n = list[index];
                    return Card(
                      color: n.read
                          ? null
                          : const Color(0xFFFFF6EF),
                      child: ListTile(
                        leading: Icon(
                          n.type == 'message'
                              ? Icons.chat_bubble_outline
                              : Icons.notifications_outlined,
                          color: const Color(0xFF263F39),
                        ),
                        title: Text(
                          n.title,
                          style: TextStyle(
                            fontWeight:
                                n.read ? FontWeight.normal : FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          n.body ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Text(
                          _relativeTime(n.createdAt),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: const Color(0xFF55605B)),
                        ),
                        onTap: () => _open(context, ref, n),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }

  static String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt.toLocal());
    if (diff.inMinutes < 1) return "à l'instant";
    if (diff.inHours < 1) return 'il y a ${diff.inMinutes} min';
    if (diff.inDays < 1) return 'il y a ${diff.inHours} h';
    if (diff.inDays < 7) return 'il y a ${diff.inDays} j';
    return '${dt.toLocal().day.toString().padLeft(2, '0')}/'
        '${dt.toLocal().month.toString().padLeft(2, '0')}';
  }
}
