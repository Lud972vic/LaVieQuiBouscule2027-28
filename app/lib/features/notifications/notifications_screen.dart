import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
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
    this.messageId,
  });

  final String id;
  final String type;
  final String title;
  final String? body;
  final DateTime createdAt;
  final bool read;
  final String? conversationId;
  final String? messageId;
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
      messageId: payload['message_id'] as String?,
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

/// Centre de notifications : par défaut seules les non lues sont
/// affichées ; un filtre donne accès à l'historique complet.
///
/// Route : `/notifications` (branche 4 du shell de navigation).
///
/// Modèle : la table `notifications` (créée côté Supabase, remplie par
/// des triggers — ex. nouveau message). Une notification est « lue »
/// quand `read_at` est renseigné ; `payload.conversation_id` permet
/// d'ouvrir directement le chat concerné.
///
/// ⚠️ Ce fichier interroge Supabase DIRECTEMENT (pas de repository
/// dédié comme family/messaging) : c'est un choix assumé car les
/// requêtes sont simples. `unreadNotificationsCountProvider` est
/// aussi utilisé par AppShell pour le badge de la barre du bas.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends ConsumerState<NotificationsScreen> {
  /// false = non lues uniquement (défaut), true = toutes.
  bool _showAll = false;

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
    if (notification.type == 'legacy_message' && context.mounted) {
      context.push('/transmission/mots/recus');
    } else if (notification.type == 'legacy_death_report' && context.mounted) {
      context.push('/transmission/mots');
    } else if ((notification.type == 'legacy_death_pending' ||
            notification.type == 'legacy_death_rejected') &&
        context.mounted) {
      context.push('/transmission/mots');
    } else if (notification.type == 'legacy_death_reviewed' &&
        context.mounted) {
      context.push('/profile');
    } else if (notification.type == 'legacy_alive' && context.mounted) {
      context.push('/profile');
    } else if ((notification.type == 'legacy_activity_30' ||
            notification.type == 'legacy_activity_60') &&
        context.mounted) {
      context.push('/transmission/mots');
    } else if (notification.type == 'legacy_contact_check' &&
        context.mounted) {
      context.push('/profile');
    } else if (notification.type == 'invitation' && context.mounted) {
      context.go('/invitations');
    } else if (notification.conversationId != null && context.mounted) {
      context.push('/chat/${notification.conversationId}');
    }
  }

  /// Marque une seule notification comme lue, sans l'ouvrir.
  Future<void> _markRead(AppNotification notification) async {
    final client = ref.read(supabaseClientProvider);
    await client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', notification.id);
    ref.invalidate(notificationsProvider);
    ref.invalidate(unreadNotificationsCountProvider);
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationsProvider);
    final all = notifications.value ?? const <AppNotification>[];
    final unread = all.where((n) => !n.read).length;
    final visible = _showAll ? all : all.where((n) => !n.read).toList();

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
              label: Text(AppLocalizations.of(context)!.notificationsMarkAll),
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
                  eyebrow: AppLocalizations.of(context)!.notificationsEyebrow,
                  title: AppLocalizations.of(context)!.notificationsTitle,
                  subtitle:
                      AppLocalizations.of(context)!.notificationsIntroSubtitle,
                  trailing: notifications.hasValue
                      ? StatusPill(
                          label: unread == 0
                              ? AppLocalizations.of(context)!.notificationsUpToDateShort
                              : '$unread',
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
                FadeSlideIn(
                  delay: const Duration(milliseconds: 50),
                  child: Row(
                    children: [
                      _FilterPill(
                        label: AppLocalizations.of(context)!.notificationsUnread,
                        count: unread,
                        selected: !_showAll,
                        onTap: () => setState(() => _showAll = false),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: AppLocalizations.of(context)!.notificationsAll,
                        count: all.length,
                        selected: _showAll,
                        onTap: () => setState(() => _showAll = true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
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
                  data: (_) {
                    if (visible.isEmpty) {
                      if (!_showAll && all.isNotEmpty) {
                        return FadeSlideIn(
                          child: EmptyState(
                            icon: Icons.done_all_rounded,
                            title: AppLocalizations.of(context)!.notificationsUpToDate,
                            message:
                                'Toutes les notifications ont été lues. '
                                'Consultez « Toutes » pour revoir '
                                'l’historique.',
                            actionLabel: 'Voir toutes',
                            onAction: () => setState(() => _showAll = true),
                          ),
                        );
                      }
                      return FadeSlideIn(
                        child: EmptyState(
                          icon: Icons.notifications_none_rounded,
                          title: AppLocalizations.of(context)!.notificationsEmpty,
                          message:
                              'Les nouveaux messages et invitations '
                              'apparaîtront ici.',
                        ),
                      );
                    }

                    return Column(
                      children: [
                        for (var i = 0; i < visible.length; i++) ...[
                          FadeSlideIn(
                            delay: Duration(
                              milliseconds: 40 + (i > 8 ? 8 : i) * 45,
                            ),
                            child: _NotificationCard(
                              notification: visible[i],
                              onTap: () => _open(context, ref, visible[i]),
                              onMarkRead: visible[i].read
                                  ? null
                                  : () => _markRead(visible[i]),
                            ),
                          ),
                          if (i != visible.length - 1)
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

/// Pastille de filtre « Non lues / Toutes » avec compteur.
class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: appMotion(context, const Duration(milliseconds: 160)),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.outlineVariant.withValues(alpha: 0.6),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.16),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? colors.onPrimary : colors.onSurface,
              ),
            ),
            const SizedBox(width: 7),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? colors.onPrimary.withValues(alpha: 0.18)
                    : colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? colors.onPrimary : colors.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.onTap,
    this.onMarkRead,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback? onMarkRead;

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
              Column(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: const BoxDecoration(
                      color: AppColors.terracotta,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (onMarkRead != null)
                    IconButton(
                      tooltip: AppLocalizations.of(context)!.notificationsMarkRead,
                      onPressed: onMarkRead,
                      icon: Icon(
                        Icons.mark_email_read_outlined,
                        size: 17,
                        color: colors.onSurfaceVariant,
                      ),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                ],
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
