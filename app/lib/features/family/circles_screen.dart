import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../../ui/hover_shine.dart';
import '../../ui/lively_icon.dart';
import '../messaging/messaging_repository.dart';
import 'family_repository.dart';

/// Discussions de cercle indexées par circle_id : permet d'afficher
/// sur chaque carte l'aperçu du dernier message et les non lus.
final circleConversationsProvider =
    FutureProvider.autoDispose<Map<String, ConversationInfo>>((ref) async {
  final conversations =
      await ref.watch(messagingRepositoryProvider).fetchConversations();
  return {
    for (final c in conversations)
      if (c.kind == 'circle' && c.circleId != null) c.circleId!: c,
  };
});

/// Écran « Cercles » : liste des cercles familiaux de l'utilisateur.
///
/// Route : `/circles` (branche 2 du shell de navigation, voir app_router.dart).
///
/// Fonctionnalités :
/// - afficher chaque cercle avec rôle, membres et dernier message
///   (via [circleConversationsProvider], qui pioche dans le module messaging) ;
/// - créer un cercle ([_createCircle] → RPC `create_circle`) ;
/// - ouvrir directement la discussion d'un cercle ([_openCircleChat]).
///
/// Dépendances : [myCirclesProvider] et [familyRepositoryProvider]
/// (family_repository.dart), [messagingRepositoryProvider]
/// (messaging_repository.dart). Après une création, `ref.invalidate`
/// force le rechargement des cercles.
class CirclesScreen extends ConsumerWidget {
  const CirclesScreen({super.key});

  Future<void> _createCircle(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.terracotta, AppColors.terracottaInk],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.groups_outlined,
            color: AppColors.ivoryStrong,
          ),
        ),
        title: const Text('Nouveau cercle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Donnez-lui un nom qui rassemble : la famille, les cousins, '
              'les amis de toujours…',
              style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Nom du cercle',
                hintText: 'Ex. Famille Martin',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              onSubmitted: (value) => Navigator.pop(dialogContext, value),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Créer'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (name == null || name.trim().isEmpty || !context.mounted) return;

    try {
      final circleId = await ref
          .read(familyRepositoryProvider)
          .createCircle(name.trim());
      if (!context.mounted) return;
      ref.invalidate(myCirclesProvider);
      context.push('/circles/$circleId');
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Création impossible. Réessayez.')),
        );
      }
    }
  }

  /// Ouvre (ou crée) le salon de discussion du cercle et y navigue.
  Future<void> _openCircleChat(
    BuildContext context,
    WidgetRef ref,
    MyCircle circle,
  ) async {
    try {
      final convId = await ref
          .read(messagingRepositoryProvider)
          .circleConversationId(circle.id);
      if (context.mounted) {
        context.push('/chat/$convId?title=${Uri.encodeComponent(circle.name)}');
      }
    } catch (e) {
      debugPrint('openCircleChat failed: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Discussion indisponible : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final circles = ref.watch(myCirclesProvider);
    final conversations =
        ref.watch(circleConversationsProvider).value ?? const {};
    final count = circles.value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(),
        ),
        leadingWidth: 64,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Nouveau cercle',
              onPressed: () => _createCircle(context, ref),
              icon: const Icon(Icons.add_rounded),
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerLowest,
                side: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: HoverShine(
        borderRadius: 999,
        child: FloatingActionButton.extended(
          onPressed: () => _createCircle(context, ref),
          icon: const LivelyIcon(icon: Icons.add_rounded, size: 22),
          label: const Text('Nouveau cercle'),
        ),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(myCirclesProvider),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              children: [
                PageIntro(
                  eyebrow: 'Vos familles',
                  title: 'Les cercles qui\nvous rassemblent',
                  subtitle:
                      'Chaque cercle est un espace privé pour vos proches. '
                      'Invitez, discutez, gardez le lien.',
                  trailing: circles.hasValue
                      ? StatusPill(
                          label: '$count',
                          icon: Icons.groups_outlined,
                          tone: PillTone.success,
                        )
                      : null,
                ),
                const SizedBox(height: 22),
                circles.when(
                  loading: () => const SkeletonList(
                    count: 3,
                    padding: EdgeInsets.zero,
                  ),
                  error: (error, _) => ErrorState(
                    message:
                        'Impossible de charger vos cercles pour le moment.',
                    onRetry: () => ref.invalidate(myCirclesProvider),
                  ),
                  data: (list) {
                    if (list.isEmpty) {
                      return FadeSlideIn(
                        child: EmptyState(
                          illustration:
                              'assets/illustrations/houses_owky.svg',
                          title: 'Votre premier cercle vous attend',
                          message:
                              'Réunissez vos proches dans un espace privé, '
                              'puis invitez-les par e-mail. Tout commence ici.',
                          actionLabel: 'Créer mon premier cercle',
                          onAction: () => _createCircle(context, ref),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        for (var i = 0; i < list.length; i++) ...[
                          FadeSlideIn(
                            delay: Duration(milliseconds: 40 + i * 55),
                            child: _CircleCard(
                              circle: list[i],
                              index: i,
                              conversation: conversations[list[i].id],
                              onTap: () =>
                                  context.push('/circles/${list[i].id}'),
                              onChat: () =>
                                  _openCircleChat(context, ref, list[i]),
                            ),
                          ),
                          if (i != list.length - 1)
                            const SizedBox(height: 12),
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

class _CircleCard extends StatelessWidget {
  const _CircleCard({
    required this.circle,
    required this.index,
    required this.onTap,
    required this.onChat,
    this.conversation,
  });

  final MyCircle circle;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onChat;
  final ConversationInfo? conversation;

  String get _role {
    return switch (circle.role) {
      'owner' => 'Propriétaire',
      'admin' => 'Admin',
      'guest' => 'Invité',
      _ => 'Membre',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      semanticLabel: 'Ouvrir le cercle ${circle.name}',
      child: SurfaceCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            InitialsAvatar(name: circle.name, size: 56, seed: index),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    circle.name,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      StatusPill(
                        label: _role,
                        tone: circle.role == 'owner' || circle.role == 'admin'
                            ? PillTone.accent
                            : PillTone.neutral,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Espace privé',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (conversation != null) ...[
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          conversation!.lastMessageIsMedia
                              ? Icons.perm_media_outlined
                              : Icons.chat_bubble_outline_rounded,
                          size: 13,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            conversation!.lastMessagePreview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                              color: conversation!.unreadCount > 0
                                  ? colors.onSurface
                                  : colors.onSurfaceVariant,
                              fontWeight: conversation!.unreadCount > 0
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            _ChatButton(
              unread: conversation?.unreadCount ?? 0,
              onTap: onChat,
            ),
            const SizedBox(width: 6),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 17,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton « ouvrir la discussion du cercle » avec pastille non lus.
class _ChatButton extends StatelessWidget {
  const _ChatButton({required this.unread, required this.onTap});

  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Ouvrir la discussion',
          onPressed: onTap,
          icon: LivelyIcon(
            icon: Icons.forum_outlined,
            size: 20,
            color: colors.primary,
          ),
          style: IconButton.styleFrom(
            backgroundColor: colors.primaryContainer.withValues(alpha: 0.55),
            minimumSize: const Size(40, 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
        if (unread > 0)
          Positioned(
            top: -3,
            right: -3,
            // Décoratif : ne doit pas intercepter le tap du bouton discussion.
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 1.5,
                ),
                constraints: const BoxConstraints(minWidth: 17),
                decoration: BoxDecoration(
                  color: AppColors.terracotta,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: colors.surfaceContainerLowest,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  unread > 9 ? '9+' : '$unread',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
