import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../../ui/hover_shine.dart';
import '../../ui/lively_icon.dart';
import '../documents/document_composer_dialog.dart';
import '../documents/document_preview_dialog.dart';
import '../documents/documents_repository.dart';
import '../messaging/messaging_repository.dart';
import '../premium/premium_gate.dart';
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
    if (!await ensurePremium(context, ref)) return;
    if (!context.mounted) return;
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

  /// Renomme un cercle (owner/admin, contrôlé aussi par la policy UPDATE).
  Future<void> _renameCircle(
    BuildContext context,
    WidgetRef ref,
    MyCircle circle,
  ) async {
    final controller = TextEditingController(text: circle.name);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Renommer le cercle'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nom du cercle',
            prefixIcon: Icon(Icons.edit_outlined),
          ),
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty || !context.mounted) return;

    try {
      await ref
          .read(familyRepositoryProvider)
          .renameCircle(circleId: circle.id, name: name.trim());
      if (!context.mounted) return;
      ref.invalidate(myCirclesProvider);
      ref.invalidate(circleConversationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cercle renommé.')),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Renommage impossible.')),
        );
      }
    }
  }

  /// Supprime définitivement un cercle (propriétaire uniquement).
  Future<void> _deleteCircle(
    BuildContext context,
    WidgetRef ref,
    MyCircle circle,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.delete_forever_outlined,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: const Text('Supprimer ce cercle ?'),
        content: Text(
          '« ${circle.name} » et tous ses contenus (messages, documents, '
          'photos) seront définitivement supprimés pour tous les membres.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(familyRepositoryProvider).deleteCircle(circle.id);
      if (!context.mounted) return;
      ref.invalidate(myCirclesProvider);
      ref.invalidate(circleConversationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cercle supprimé.')),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    }
  }

  /// Quitte un cercle dont on n'est pas propriétaire (RPC `leave_circle`).
  Future<void> _leaveCircle(
    BuildContext context,
    WidgetRef ref,
    MyCircle circle,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Quitter ce cercle ?'),
        content: Text(
          'Vous ne verrez plus les messages, les documents ni les membres '
          'de « ${circle.name} ». Le propriétaire devra vous réinviter '
          'pour revenir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(familyRepositoryProvider).leaveCircle(circle.id);
      if (!context.mounted) return;
      ref.invalidate(myCirclesProvider);
      ref.invalidate(circleConversationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vous avez quitté « ${circle.name} ».')),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is PostgrestException
                  ? error.message
                  : 'Impossible de quitter le cercle.',
            ),
          ),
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
          label: Text(AppLocalizations.of(context)!.circlesNew),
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
                  eyebrow: AppLocalizations.of(context)!.circlesEyebrow,
                  title: AppLocalizations.of(context)!.circlesTitle,
                  subtitle: AppLocalizations.of(context)!.circlesSubtitle,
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
                          title: AppLocalizations.of(context)!.circlesEmptyTitle,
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
                              onRename: () =>
                                  _renameCircle(context, ref, list[i]),
                              onDelete: () =>
                                  _deleteCircle(context, ref, list[i]),
                              onLeave: () =>
                                  _leaveCircle(context, ref, list[i]),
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

class _CircleCard extends ConsumerWidget {
  const _CircleCard({
    required this.circle,
    required this.index,
    required this.onTap,
    required this.onChat,
    required this.onRename,
    required this.onDelete,
    required this.onLeave,
    this.conversation,
  });

  final MyCircle circle;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onChat;
  final VoidCallback onRename;
  final VoidCallback onDelete;
  final VoidCallback onLeave;
  final ConversationInfo? conversation;

  String _role(AppLocalizations l10n) {
    return switch (circle.role) {
      'owner' => l10n.circlesOwner,
      'admin' => l10n.circlesAdmin,
      'guest' => l10n.circlesGuest,
      _ => l10n.circlesMember,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    // Sous 380 px, les actions passent SOUS le texte : la colonne garde
    // toute la largeur pour le nom, le dernier message et les documents.
    final compact = MediaQuery.sizeOf(context).width < 380;

    final textBlock = Column(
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
              label: _role(l10n),
              tone: circle.role == 'owner' || circle.role == 'admin'
                  ? PillTone.accent
                  : PillTone.neutral,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.circlesPrivate,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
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
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
        _CircleDocuments(circleId: circle.id),
      ],
    );

    final avatar = InitialsAvatar(
      name: circle.name,
      size: compact ? 46 : 56,
      seed: index,
    );
    final chatButton = _ChatButton(
      unread: conversation?.unreadCount ?? 0,
      onTap: onChat,
    );
    final menuButton = _CircleMenu(
      circle: circle,
      onRename: onRename,
      onDelete: onDelete,
      onLeave: onLeave,
    );

    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      semanticLabel: 'Ouvrir le cercle ${circle.name}',
      child: SurfaceCard(
        padding: const EdgeInsets.all(16),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      avatar,
                      const SizedBox(width: 10),
                      Expanded(child: textBlock),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      chatButton,
                      const SizedBox(width: 6),
                      menuButton,
                      const Spacer(),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 17,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  avatar,
                  const SizedBox(width: 15),
                  Expanded(child: textBlock),
                  const SizedBox(width: 6),
                  chatButton,
                  const SizedBox(width: 6),
                  menuButton,
                ],
              ),
      ),
    );
  }
}

/// Menu d'actions d'une carte de cercle (renommer, quitter, supprimer).
class _CircleMenu extends StatelessWidget {
  const _CircleMenu({
    required this.circle,
    required this.onRename,
    required this.onDelete,
    required this.onLeave,
  });

  final MyCircle circle;
  final VoidCallback onRename;
  final VoidCallback onDelete;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopupMenuButton<_CircleAction>(
      tooltip: AppLocalizations.of(context)!.circlesActions,
      icon: const Icon(Icons.more_horiz_rounded, size: 20),
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceContainerHigh,
        foregroundColor: colors.onSurfaceVariant,
        minimumSize: const Size(36, 36),
        shape: const CircleBorder(),
      ),
      onSelected: (action) => switch (action) {
        _CircleAction.rename => onRename(),
        _CircleAction.leave => onLeave(),
        _CircleAction.delete => onDelete(),
      },
      itemBuilder: (context) => [
        if (circle.role == 'owner' || circle.role == 'admin')
          PopupMenuItem(
            value: _CircleAction.rename,
            child: _MenuRow(icon: Icons.edit_outlined, label: AppLocalizations.of(context)!.circlesRename),
          ),
        if (circle.role != 'owner')
          PopupMenuItem(
            value: _CircleAction.leave,
            child: _MenuRow(
              icon: Icons.logout_rounded,
              label: AppLocalizations.of(context)!.circlesLeave,
            ),
          ),
        if (circle.role == 'owner')
          PopupMenuItem(
            value: _CircleAction.delete,
            child: _MenuRow(
              icon: Icons.delete_outline_rounded,
              label: AppLocalizations.of(context)!.circlesDelete,
              color: colors.error,
            ),
          ),
      ],
    );
  }
}

/// Actions disponibles dans le menu d'une carte de cercle.
enum _CircleAction { rename, leave, delete }

/// Ligne d'un menu contextuel (icône + libellé).
class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tone = color ?? Theme.of(context).colorScheme.onSurface;
    return Row(
      children: [
        Icon(icon, size: 19, color: tone),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: tone)),
      ],
    );
  }
}

/// Documents récents affichés sous un cercle (D-44).
///
/// Chargés par cercle via [circleDocumentsProvider] ; un appui ouvre
/// l'aperçu en modale (lecture seule). Rien n'est affiché si le cercle
/// n'a pas encore de document.
class _CircleDocuments extends ConsumerWidget {
  const _CircleDocuments({required this.circleId});

  final String circleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(circleDocumentsProvider(circleId));
    final list = documents.value ?? const <FamilyDocument>[];
    if (list.isEmpty) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final document in list.take(2))
            Material(
              color: colors.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(999),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => showDocumentPreview(
                  context,
                  document,
                  onEdit: () => showDocumentEditor(
                    context,
                    ref,
                    circleId: circleId,
                    documentId: document.id,
                  ),
                ),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 210),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 14,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          document.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (list.length > 2)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 2),
              child: Text(
                '+${list.length - 2}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
        ],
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
          tooltip: AppLocalizations.of(context)!.circlesOpenDiscussion,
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
