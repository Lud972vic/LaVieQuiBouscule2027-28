import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../../ui/hover_shine.dart';
import '../documents/documents_repository.dart';
import '../memories/memories_repository.dart';
import '../messaging/messaging_repository.dart';
import 'circles_screen.dart';
import 'family_repository.dart';

/// Nom du cercle (lecture directe ; la policy SELECT
/// n'autorise que les membres — on y est déjà).
final circleNameProvider =
    FutureProvider.autoDispose.family<String, String>((ref, circleId) async {
  final repo = ref.watch(familyRepositoryProvider);
  final row = await repo.client
      .from('circles')
      .select('name')
      .eq('id', circleId)
      .single();
  return row['name'] as String;
});

final circleMembersProvider =
    FutureProvider.autoDispose.family<List<CircleMemberInfo>, String>(
  (ref, circleId) =>
      ref.watch(familyRepositoryProvider).fetchCircleMembers(circleId),
);

/// Écran de détail d'un cercle : membres, invitation, renommage, suppression.
///
/// Route : `/circles/:circleId` (paramètre d'URL → `widget.circleId`).
///
/// Logique de permissions : le rôle de l'utilisateur courant est lu dans
/// la liste des membres (`isSelf` + `role`). Trois niveaux :
/// - `owner` : tout + suppression du cercle ;
/// - `admin` : renommer + inviter ;
/// - `member`/`guest` : lecture seule.
/// L'UI cache les actions, mais la vraie sécurité reste les policies RLS
/// en base : ne jamais se fier uniquement à `canManage`/`canInvite`.
class CircleDetailScreen extends ConsumerStatefulWidget {
  const CircleDetailScreen({super.key, required this.circleId});

  final String circleId;

  @override
  ConsumerState<CircleDetailScreen> createState() => _CircleDetailScreenState();
}

class _CircleDetailScreenState extends ConsumerState<CircleDetailScreen> {
  // Contrôleur du champ e-mail d'invitation : vit dans le State car il
  // survit aux rebuilds du formulaire (sinon le texte serait effacé).
  final _emailController = TextEditingController();
  String _inviteRole = 'member';
  bool _inviting = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(circleNameProvider(widget.circleId));
    ref.invalidate(circleMembersProvider(widget.circleId));
    await Future<void>.delayed(const Duration(milliseconds: 380));
  }

  Future<void> _openChat() async {
    try {
      final convId = await ref
          .read(messagingRepositoryProvider)
          .circleConversationId(widget.circleId);
      if (mounted) {
        final name =
            ref.read(circleNameProvider(widget.circleId)).value ?? 'Discussion';
        context.push('/chat/$convId?title=${Uri.encodeComponent(name)}');
      }
    } catch (e, st) {
      debugPrint('openChat failed: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Discussion indisponible : $e')),
        );
      }
    }
  }

  /// Ouvre (ou crée) une discussion privée 1-à-1 avec un membre.
  Future<void> _openDirectChat(CircleMemberInfo member) async {
    try {
      final convId = await ref
          .read(messagingRepositoryProvider)
          .directConversationId(member.userId);
      if (!mounted) return;
      context.push(
        '/chat/$convId?title=${Uri.encodeComponent(member.displayName)}',
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is PostgrestException
                  ? error.message
                  : AppLocalizations.of(context)!.circlePrivateUnavailable,
            ),
          ),
        );
      }
    }
  }

  /// Renomme le cercle (owner/admin).
  Future<void> _renameCircle(String currentName) async {
    final controller = TextEditingController(text: currentName);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Renommer le cercle'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Nom du cercle'),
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
    if (name == null || name.trim().isEmpty || !mounted) return;

    try {
      await ref.read(familyRepositoryProvider).renameCircle(
            circleId: widget.circleId,
            name: name,
          );
      if (!mounted) return;
      ref.invalidate(circleNameProvider(widget.circleId));
      ref.invalidate(myCirclesProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Renommage impossible : $e')),
        );
      }
    }
  }

  /// Supprime définitivement le cercle (propriétaire uniquement).
  Future<void> _deleteCircle() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: const Text('Supprimer ce cercle ?'),
        content: const Text(
          'Le cercle, ses membres, ses discussions et ses invitations '
          'seront définitivement supprimés. Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref
          .read(familyRepositoryProvider)
          .deleteCircle(widget.circleId);
      if (!mounted) return;
      ref.invalidate(myCirclesProvider);
      ref.invalidate(circleConversationsProvider);
      context.go('/circles');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Suppression impossible : $e')),
        );
      }
    }
  }

  /// Quitte le cercle (tout membre non propriétaire, RPC `leave_circle`).
  Future<void> _leaveCircle(String circleName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Quitter ce cercle ?'),
        content: Text(
          'Vous ne verrez plus les messages, les documents ni les membres '
          'de « $circleName ». Le propriétaire devra vous réinviter pour '
          'revenir.',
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
    if (confirmed != true || !mounted) return;

    try {
      await ref.read(familyRepositoryProvider).leaveCircle(widget.circleId);
      if (!mounted) return;
      ref.invalidate(myCirclesProvider);
      ref.invalidate(circleConversationsProvider);
      context.go('/circles');
    } catch (error) {
      if (mounted) {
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

  /// Retire un membre du cercle (owner/admin, règles appliquées en base).
  Future<void> _removeMember(CircleMemberInfo member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Retirer ce membre ?'),
        content: Text(
          '« ${member.displayName} » perdra l’accès aux messages, documents '
          'et membres de ce cercle.',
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
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref.read(familyRepositoryProvider).removeMember(
            circleId: widget.circleId,
            userId: member.userId,
          );
      if (!mounted) return;
      ref.invalidate(circleMembersProvider(widget.circleId));
      ref.invalidate(myCirclesProvider);
      ref.invalidate(circleConversationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.circleRemoved(member.displayName))),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is PostgrestException
                  ? error.message
                  : 'Retrait impossible.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _invite() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adresse e-mail invalide.')),
      );
      return;
    }

    setState(() => _inviting = true);
    try {
      await ref.read(familyRepositoryProvider).inviteToCircle(
            circleId: widget.circleId,
            email: email,
            role: _inviteRole,
          );
      _emailController.clear();
      if (mounted) {
        ref.invalidate(circleInvitationsProvider(widget.circleId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.circleInvitationSent(email))),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.circleInvitationError)),
        );
      }
    } finally {
      if (mounted) setState(() => _inviting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final circleName = ref.watch(circleNameProvider(widget.circleId));
    final members = ref.watch(circleMembersProvider(widget.circleId));
    final myRole = members.value
        ?.where((m) => m.isSelf)
        .map((m) => m.role)
        .firstOrNull;
    final canManage = myRole == 'owner' || myRole == 'admin';

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          // Lien direct (web) : revenir à la liste des cercles, pas à l'accueil.
          child: SoftBackButton(fallbackLocation: '/circles'),
        ),
        leadingWidth: 64,
        actions: [
          if (canManage)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: IconButton(
                tooltip: 'Renommer le cercle',
                onPressed: () => _renameCircle(
                  circleName.value ?? 'Nouveau cercle',
                ),
                icon: const Icon(Icons.edit_outlined),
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
          if (myRole == 'owner')
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: IconButton(
                tooltip: 'Supprimer le cercle',
                onPressed: _deleteCircle,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: Theme.of(context).colorScheme.error,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerLowest,
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.error.withValues(
                      alpha: 0.4,
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Actualiser',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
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
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: members.when(
              loading: () => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  PageIntro(
                    eyebrow: 'Cercle familial',
                    title: circleName.value ?? 'Votre cercle',
                    subtitle: 'Chargement des membres…',
                  ),
                  const SizedBox(height: 22),
                  const SkeletonList(
                    count: 3,
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              error: (error, _) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  PageIntro(
                    eyebrow: 'Cercle familial',
                    title: circleName.value ?? 'Votre cercle',
                  ),
                  const SizedBox(height: 22),
                  ErrorState(
                    message: 'Impossible de charger les membres du cercle.',
                    onRetry: () => _refresh(),
                  ),
                ],
              ),
              data: (list) {
                final myRole = list
                    .firstWhere(
                      (m) => m.isSelf,
                      orElse: () => const CircleMemberInfo(
                        userId: '',
                        displayName: '',
                        role: 'member',
                        isSelf: true,
                      ),
                    )
                    .role;
                final canInvite = myRole == 'owner' || myRole == 'admin';
                final canModerate = canInvite;
                final sorted = [...list]..sort((a, b) {
                    if (a.isSelf) return -1;
                    if (b.isSelf) return 1;
                    return a.displayName.toLowerCase().compareTo(
                          b.displayName.toLowerCase(),
                        );
                  });

                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                  children: [
                    FadeSlideIn(
                      child: PageIntro(
                        eyebrow: 'Cercle familial',
                        title: circleName.value ?? 'Votre cercle',
                        subtitle:
                            '${list.length} membre${list.length > 1 ? 's' : ''} '
                            'réuni${list.length > 1 ? 's' : ''} dans un espace privé.',
                        trailing: StatusPill(
                          label: '${list.length}',
                          icon: Icons.people_outline_rounded,
                          tone: PillTone.success,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 60),
                      child: _ConversationCard(
                        members: sorted,
                        onOpen: _openChat,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 80),
                      child: _DocumentsCard(
                        circleId: widget.circleId,
                        onOpen: () => context.push(
                          '/circles/${widget.circleId}/documents',
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 90),
                      child: _MemoriesCard(
                        circleId: widget.circleId,
                        onAlbums: () => context.push(
                          '/circles/${widget.circleId}/albums',
                        ),
                        onStory: () => context.push(
                          '/circles/${widget.circleId}/story',
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 110),
                      child: SectionHeader(
                        eyebrow: 'Les visages',
                        title: 'Membres du cercle',
                        trailing: StatusPill(
                          label: '${list.length}',
                          tone: PillTone.neutral,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 150),
                      child: SurfaceCard(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            for (var i = 0; i < sorted.length; i++) ...[
                              _MemberRow(
                                member: sorted[i],
                                index: i,
                                // Un admin ne peut retirer que les membres et
                                // invités ; le propriétaire ne peut pas être
                                // retiré. Les RPC refont ce contrôle en base.
                                canRemove: canModerate &&
                                    !sorted[i].isSelf &&
                                    sorted[i].role != 'owner' &&
                                    (myRole == 'owner' ||
                                        sorted[i].role != 'admin'),
                                onRemove: () => _removeMember(sorted[i]),
                                onMessage: sorted[i].isSelf
                                    ? null
                                    : () => _openDirectChat(sorted[i]),
                              ),
                              if (i != sorted.length - 1)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                  ),
                                  child: Divider(
                                    height: 1,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .outlineVariant
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (canInvite) ...[
                      const SizedBox(height: 28),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 210),
                        child: SectionHeader(
                          eyebrow: 'Faire grandir le cercle',
                          title: 'Inviter un proche',
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 250),
                        child: _InviteCard(
                          emailController: _emailController,
                          role: _inviteRole,
                          inviting: _inviting,
                          onRoleChanged: (value) =>
                              setState(() => _inviteRole = value),
                          onInvite: _invite,
                        ),
                      ),
                    ],
                    if (canInvite) ...[
                      const SizedBox(height: 14),
                      _PendingInvitationsCard(circleId: widget.circleId),
                    ],
                    // Le propriétaire ne peut pas quitter : il supprime le
                    // cercle. Les autres membres peuvent partir à tout moment.
                    if (myRole != 'owner') ...[
                      const SizedBox(height: 26),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 290),
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _leaveCircle(circleName.value ?? 'ce cercle'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor:
                                Theme.of(context).colorScheme.error,
                            minimumSize: const Size(0, 52),
                            side: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .error
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                          icon: const Icon(Icons.logout_rounded, size: 19),
                          label: const Text('Quitter le cercle'),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({required this.members, required this.onOpen});

  final List<CircleMemberInfo> members;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final preview = members.take(4).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.green,
            AppColors.greenDeep,
            Color(0xFF3D4F3D),
          ],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenDeep.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < preview.length; i++)
                Padding(
                  padding: EdgeInsets.only(right: i == preview.length - 1 ? 0 : 0),
                  child: Transform.translate(
                    offset: Offset(i * -8.0, 0),
                    child: UserAvatar(
                      name: preview[i].displayName,
                      imageUrl: preview[i].avatarUrl,
                      size: 42,
                      seed: i,
                      onDark: true,
                      circular: true,
                    ),
                  ),
                ),
              if (members.length > 4)
                Transform.translate(
                  offset: const Offset(-24, 0),
                  child: Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      '+${members.length - 4}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.ivoryStrong,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.circleAllInOne,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.ivoryStrong,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Un message, une photo, un vocal : les petits riens '
            'qui gardent le lien.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.ivoryStrong.withValues(alpha: 0.68),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          HoverShine(
            borderRadius: 20,
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onOpen,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ivoryStrong,
                  foregroundColor: AppColors.green,
                  minimumSize: const Size(0, 48),
                ),
                icon: const Icon(Icons.forum_outlined, size: 19),
                label: const Text('Ouvrir la discussion'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte d'accès aux souvenirs du cercle (Phase 4).
class _MemoriesCard extends ConsumerWidget {
  const _MemoriesCard({
    required this.circleId,
    required this.onAlbums,
    required this.onStory,
  });

  final String circleId;
  final VoidCallback onAlbums;
  final VoidCallback onStory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final albumCount = ref.watch(albumsProvider(circleId)).value?.length;
    final memories = ref.watch(memoriesProvider(circleId));
    final media = ref.watch(circleMediaProvider(circleId));
    final storyCount = memories.hasValue && media.hasValue
        ? memories.value!.length + media.value!.length
        : null;
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.terracottaSoft, AppColors.terracotta],
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.photo_library_outlined,
                  size: 21,
                  color: AppColors.ivoryStrong,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Souvenirs du cercle',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context)!.circleAlbumsSubtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: onAlbums,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  icon: const Icon(Icons.photo_album_outlined, size: 18),
                  label: Text(
                    albumCount == null ? 'Albums' : 'Albums · $albumCount',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onStory,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  icon: const Icon(Icons.auto_stories_outlined, size: 18),
                  label: Text(
                    storyCount == null
                        ? 'Notre histoire'
                        : 'Notre histoire · $storyCount',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Carte d'accès aux documents familiaux du cercle (textes riches Quill).
class _DocumentsCard extends ConsumerWidget {
  const _DocumentsCard({required this.circleId, required this.onOpen});

  final String circleId;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final count = ref.watch(circleDocumentsProvider(circleId)).value?.length;
    return PressableScale(
      onTap: onOpen,
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                Icons.auto_stories_outlined,
                size: 21,
                color: colors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Documents du cercle',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppLocalizations.of(context)!.circleDocsSubtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (count != null)
              StatusPill(
                label: '$count',
                icon: Icons.description_outlined,
                tone: PillTone.neutral,
              ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, color: colors.outline),
          ],
        ),
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.index,
    this.canRemove = false,
    this.onRemove,
    this.onMessage,
  });

  final CircleMemberInfo member;
  final int index;
  final bool canRemove;
  final VoidCallback? onRemove;
  final VoidCallback? onMessage;

  String _role(AppLocalizations l10n) {
    return switch (member.role) {
      'owner' => l10n.circlesOwner,
      'admin' => l10n.circlesAdmin,
      'guest' => l10n.circlesGuest,
      _ => l10n.circlesMember,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          UserAvatar(
            name: member.displayName,
            imageUrl: member.avatarUrl,
            size: 44,
            seed: index,
            circular: true,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.displayName.isEmpty
                            ? 'Membre'
                            : member.displayName,
                        style: Theme.of(context).textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (member.isSelf) ...[
                      const SizedBox(width: 8),
                      StatusPill(label: 'Vous', tone: PillTone.accent),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  _role(AppLocalizations.of(context)!),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (!member.isSelf)
            IconButton(
              tooltip: AppLocalizations.of(context)!.circlePrivateChat,
              onPressed: onMessage,
              icon: Icon(
                Icons.forum_outlined,
                size: 20,
                color: colors.primary,
              ),
            ),
          if (canRemove)
            IconButton(
              tooltip: 'Retirer du cercle',
              onPressed: onRemove,
              icon: Icon(
                Icons.person_remove_outlined,
                size: 20,
                color: colors.error,
              ),
            )
          else if (!member.isSelf)
            Icon(
              Icons.circle,
              size: 8,
              color: colors.primary.withValues(alpha: 0.45),
            ),
        ],
      ),
    );
  }
}

/// Invitations envoyées mais pas encore acceptées, avec renvoi.
class _PendingInvitationsCard extends ConsumerStatefulWidget {
  const _PendingInvitationsCard({required this.circleId});

  final String circleId;

  @override
  ConsumerState<_PendingInvitationsCard> createState() =>
      _PendingInvitationsCardState();
}

class _PendingInvitationsCardState
    extends ConsumerState<_PendingInvitationsCard> {
  String? _busyId;

  String _date(DateTime date) {
    final d = date.toLocal();
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  String _role(String role) => switch (role) {
        'admin' => AppLocalizations.of(context)!.circlesAdmin,
        'guest' => AppLocalizations.of(context)!.circlesGuest,
        _ => AppLocalizations.of(context)!.circlesMember,
      };

  Future<void> _resend(CircleInvitation invitation) async {
    if (_busyId != null) return;
    setState(() => _busyId = invitation.id);
    try {
      final expiresAt = await ref
          .read(familyRepositoryProvider)
          .resendInvitation(invitation.id);
      if (!mounted) return;
      ref.invalidate(circleInvitationsProvider(widget.circleId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.circleInvitationExtended(_date(expiresAt)),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is PostgrestException
                ? error.message
                : 'Renvoi de l’invitation impossible.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final invitations = ref.watch(circleInvitationsProvider(widget.circleId));
    final list = invitations.value ?? const <CircleInvitation>[];
    if (list.isEmpty) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.mark_email_unread_outlined,
                size: 20,
                color: colors.primary,
              ),
              const SizedBox(width: 9),
              Text(
                'Invitations en attente',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Ces personnes n’ont pas encore rejoint le cercle. '
            '${AppLocalizations.of(context)!.circleResendHint}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          for (final invitation in list)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          invitation.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          '${_role(invitation.role)} · expire le '
                          '${_date(invitation.expiresAt)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Renvoyer l’invitation',
                    onPressed: _busyId == null
                        ? () => _resend(invitation)
                        : null,
                    icon: _busyId == invitation.id
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            Icons.refresh_rounded,
                            size: 20,
                            color: colors.primary,
                          ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard({
    required this.emailController,
    required this.role,
    required this.inviting,
    required this.onRoleChanged,
    required this.onInvite,
  });

  final TextEditingController emailController;
  final String role;
  final bool inviting;
  final ValueChanged<String> onRoleChanged;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.person_add_alt_1_outlined,
                  size: 20,
                  color: colors.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Un proche vous manque ?',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Il recevra une invitation par e-mail. Vous choisissez son rôle '
            'dans le cercle.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 540;
              final emailField = TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Adresse e-mail',
                  hintText: 'prenom@exemple.fr',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
              );
              final roleField = DropdownButtonFormField<String>(
                initialValue: role,
                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.circleRoleLabel),
                items: [
                  DropdownMenuItem(value: 'member', child: Text(AppLocalizations.of(context)!.circlesMember)),
                  DropdownMenuItem(value: 'admin', child: Text(AppLocalizations.of(context)!.circlesAdmin)),
                  DropdownMenuItem(value: 'guest', child: Text(AppLocalizations.of(context)!.circlesGuest)),
                ],
                onChanged: (value) => onRoleChanged(value ?? 'member'),
              );

              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    emailField,
                    const SizedBox(height: 12),
                    roleField,
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: inviting ? null : onInvite,
                      icon: inviting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(inviting ? 'Envoi…' : 'Envoyer l’invitation'),
                    ),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: emailField),
                  const SizedBox(width: 12),
                  SizedBox(width: 150, child: roleField),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      onPressed: inviting ? null : onInvite,
                      child: inviting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Inviter'),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
