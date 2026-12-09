import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'family_repository.dart';

final pendingInvitationsProvider =
    FutureProvider.autoDispose<List<PendingInvitation>>(
  (ref) => ref.watch(familyRepositoryProvider).fetchPendingInvitations(),
);

/// Invitations reçues : accepter (rejoint le cercle) ou refuser.
///
/// Route : `/invitations` (branche « Cercles » du shell de navigation).
///
/// Flux d'une invitation : un owner/admin invite par e-mail
/// ([FamilyRepository.inviteToCircle]) → une ligne dans `invitations`
/// avec un `token` → cet écran liste les tokens valides de l'utilisateur
/// (via la RPC `my_pending_invitations`, car la RLS masque le cercle
/// à l'invité) → accepter appelle `accept_invitation` qui l'ajoute
/// au cercle et renvoie son id pour naviguer dessus.
class InvitationsScreen extends ConsumerStatefulWidget {
  const InvitationsScreen({super.key});

  @override
  ConsumerState<InvitationsScreen> createState() => _InvitationsScreenState();
}

class _InvitationsScreenState extends ConsumerState<InvitationsScreen> {
  /// Token de l'invitation en cours de traitement : bloque les autres
  /// boutons pour éviter les doubles clics pendant l'appel réseau.
  String? _busyToken;

  Future<void> _respond(
    PendingInvitation invitation, {
    required bool accept,
  }) async {
    if (_busyToken != null) return;
    setState(() => _busyToken = invitation.token);
    try {
      if (accept) {
        final circleId = await ref
            .read(familyRepositoryProvider)
            .acceptInvitation(invitation.token);
        ref.invalidate(pendingInvitationsProvider);
        ref.invalidate(myCirclesProvider);
        if (mounted) context.push('/circles/$circleId');
      } else {
        await ref
            .read(familyRepositoryProvider)
            .declineInvitation(invitation.token);
        ref.invalidate(pendingInvitationsProvider);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Action impossible. Réessayez.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyToken = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final invitations = ref.watch(pendingInvitationsProvider);
    final count = invitations.value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/circles'),
        ),
        leadingWidth: 64,
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(pendingInvitationsProvider);
              await Future<void>.delayed(const Duration(milliseconds: 320));
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 34),
              children: [
                PageIntro(
                  eyebrow: AppLocalizations.of(context)!.invitationsEyebrow,
                  title: 'Des proches vous\ninvitent',
                  subtitle: AppLocalizations.of(context)!.invitationsSubtitle,
                  trailing: invitations.hasValue
                      ? StatusPill(
                          label: '$count',
                          icon: Icons.mail_outline_rounded,
                          tone: count > 0
                              ? PillTone.accent
                              : PillTone.neutral,
                        )
                      : null,
                ),
                const SizedBox(height: 22),
                invitations.when(
                  loading: () => const SkeletonList(
                    count: 2,
                    height: 150,
                    padding: EdgeInsets.zero,
                  ),
                  error: (error, _) => ErrorState(
                    message:
                        'Impossible de charger vos invitations pour le moment.',
                    onRetry: () => ref.invalidate(pendingInvitationsProvider),
                  ),
                  data: (list) {
                    if (list.isEmpty) {
                      return FadeSlideIn(
                        child: EmptyState(
                          illustration:
                              'assets/illustrations/mailbox_j5kg.svg',
                          title: 'La boîte est vide',
                          message:
                              'Aucune invitation en attente. Vos proches '
                              'peuvent vous inviter par e-mail à tout moment.',
                        ),
                      );
                    }

                    return Column(
                      children: [
                        for (var i = 0; i < list.length; i++) ...[
                          FadeSlideIn(
                            delay: Duration(milliseconds: 40 + i * 60),
                            child: _InvitationCard(
                              invitation: list[i],
                              index: i,
                              busy: _busyToken == list[i].token,
                              disabled: _busyToken != null,
                              onAccept: () =>
                                  _respond(list[i], accept: true),
                              onDecline: () =>
                                  _respond(list[i], accept: false),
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

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({
    required this.invitation,
    required this.index,
    required this.busy,
    required this.disabled,
    required this.onAccept,
    required this.onDecline,
  });

  final PendingInvitation invitation;
  final int index;
  final bool busy;
  final bool disabled;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  String get _role {
    return switch (invitation.role) {
      'owner' => 'Propriétaire',
      'admin' => 'Admin',
      'guest' => 'Invité',
      _ => 'Membre',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(
                name: invitation.circleName,
                size: 54,
                seed: index,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      invitation.circleName,
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppLocalizations.of(context)!.invitationsInvitedBy(invitation.invitedByName),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(label: _role, tone: PillTone.accent),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 16,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.invitationsValidUntil(_dateLabel(invitation.expiresAt)),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: disabled ? null : onDecline,
                  child: Text(AppLocalizations.of(context)!.invitationsRefuse),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: disabled ? null : onAccept,
                  child: AnimatedSwitcher(
                    duration: appMotion(
                      context,
                      const Duration(milliseconds: 180),
                    ),
                    child: busy
                        ? const SizedBox(
                            key: ValueKey('busy'),
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Row(
                            key: const ValueKey('idle'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(AppLocalizations.of(context)!.invitationsJoin),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward_rounded, size: 17),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _dateLabel(DateTime date) {
    const months = [
      'janv.',
      'févr.',
      'mars',
      'avr.',
      'mai',
      'juin',
      'juil.',
      'août',
      'sept.',
      'oct.',
      'nov.',
      'déc.',
    ];
    final local = date.toLocal();
    return '${local.day} ${months[local.month - 1]}';
  }
}
