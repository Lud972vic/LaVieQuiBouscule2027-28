import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';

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
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Toutes les notifications sont lues.')),
      );
    }
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) async {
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
    final unread = notifications.value?.where((n) => !n.read).length ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(),
        ),
        leadingWidth: 64,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              onPressed: unread == 0
                  ? null
                  : () => _markAllRead(context, ref),
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: const Text('Tout lire'),
            ),
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(notificationsProvider);
              ref.invalidate(unreadNotificationsCountProvider);
              await Future<void>.delayed(const Duration(milliseconds: 320));
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 34),
              children: [
                PageIntro(
                  eyebrow: 'Le fil',
                  title: 'Notifications',
                  subtitle:
                      'Les nouvelles de vos cercles, au même endroit.',
                  trailing: notifications.hasValue
                      ? StatusPill(
                          label: unread == 0 ? 'À jour' : '$unread',
                          icon: unread == 0
                              ? Icons.check_circle_outline_rounded
                              : Icons.mark_email_unread_outlined,
                          tone: unread == 0
                              ? PillTone.success
                              : PillTone.accent,
                        )
                      : null,
                ),
                const SizedBox(height: 22),
                notifications.when(
                  loading: () => const SkeletonList(
                    count: 4,
                    height: 72,
                    padding: EdgeInsets.zero,
                  ),
                  error: (error, _) => ErrorState(
                    message:
                        'Impossible de charger vos notifications pour le moment.',
                    onRetry: () {
                      ref.invalidate(notificationsProvider);
                      ref.invalidate(unreadNotificationsCountProvider);
                    },
                  ),
                  data: (list) {
                    if (list.isEmpty) {
                      return const FadeSlideIn(
                        child: EmptyState(
                          icon: Icons.notifications_none_rounded,
                          title: 'Aucune notification',
                          message:
                              'Les nouveaux messages et invitations '
                              'apparaîtront ici.',
                        ),
                      );
                    }

                    return Column(
                      children: [
                        for (var i = 0; i < list.length; i++) ...[
                          FadeSlideIn(
                            delay: Duration(
                              milliseconds: 40 + (i > 8 ? 8 : i) * 45,
                            ),
                            child: _NotificationCard(
                              notification: list[i],
                              onTap: () => _open(context, ref, list[i]),
                            ),
                          ),
                          if (i != list.length - 1)
                            const SizedBox(height: 10),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final unread = !notification.read;

    final (icon, gradient) = switch (notification.type) {
      'message' => (
        Icons.chat_bubble_outline_rounded,
        const [AppColors.green, Color(0xFF3E6B5F)],
      ),
      'invitation' => (
        Icons.mail_outline_rounded,
        const [AppColors.terracotta, AppColors.terracottaInk],
      ),
      _ => (
        Icons.notifications_none_rounded,
        const [Color(0xFFB9926B), Color(0xFF8B5E3C)],
      ),
    };

    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      semanticLabel: notification.title,
      child: SurfaceCard(
        padding: const EdgeInsets.all(16),
        borderColor: unread
            ? colors.secondary.withValues(alpha: 0.45)
            : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GradientIcon(icon: icon, gradient: gradient, size: 46),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (notification.body != null &&
                      notification.body!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      notification.body!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.45,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: colors.outline,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _relativeTime(notification.createdAt),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.outline,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (notification.conversationId != null) ...[
                        const SizedBox(width: 10),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: colors.secondary,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (unread)
              Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.only(top: 6, left: 8),
                decoration: const BoxDecoration(
                  color: AppColors.terracotta,
                  shape: BoxShape.circle,
                ),
              ),
          ],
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
