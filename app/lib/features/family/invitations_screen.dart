import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'circles_screen.dart';
import 'family_repository.dart';

final pendingInvitationsProvider =
    FutureProvider.autoDispose<List<PendingInvitation>>(
  (ref) => ref.watch(familyRepositoryProvider).fetchPendingInvitations(),
);

/// Invitations reçues : accepter (rejoint le cercle) ou refuser.
class InvitationsScreen extends ConsumerWidget {
  const InvitationsScreen({super.key});

  Future<void> _respond(
    BuildContext context,
    WidgetRef ref,
    PendingInvitation invitation, {
    required bool accept,
  }) async {
    try {
      if (accept) {
        final circleId = await ref
            .read(familyRepositoryProvider)
            .acceptInvitation(invitation.token);
        ref.invalidate(pendingInvitationsProvider);
        ref.invalidate(myCirclesProvider);
        if (context.mounted) context.push('/circles/$circleId');
      } else {
        await ref
            .read(familyRepositoryProvider)
            .declineInvitation(invitation.token);
        ref.invalidate(pendingInvitationsProvider);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Action impossible. Réessayez.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invitations = ref.watch(pendingInvitationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Invitations')),
      body: invitations.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur : $error')),
        data: (list) => list.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/illustrations/mailbox_j5kg.svg',
                      height: 170,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Aucune invitation en attente.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(pendingInvitationsProvider),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                  final invitation = list[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            invitation.circleName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Invité par ${invitation.invitedByName} — '
                            'rôle : ${invitation.role}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _respond(
                                    context,
                                    ref,
                                    invitation,
                                    accept: false,
                                  ),
                                  child: const Text('Refuser'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => _respond(
                                    context,
                                    ref,
                                    invitation,
                                    accept: true,
                                  ),
                                  child: const Text('Rejoindre'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                  },
                ),
              ),
      ),
    );
  }
}
