import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../messaging/messaging_repository.dart';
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

/// Détail d'un cercle : membres et invitation (owner/admin).
class CircleDetailScreen extends ConsumerStatefulWidget {
  const CircleDetailScreen({super.key, required this.circleId});

  final String circleId;

  @override
  ConsumerState<CircleDetailScreen> createState() => _CircleDetailScreenState();
}

class _CircleDetailScreenState extends ConsumerState<CircleDetailScreen> {
  final _emailController = TextEditingController();
  String _inviteRole = 'member';
  bool _inviting = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _openChat() async {
    try {
      final convId = await ref
          .read(messagingRepositoryProvider)
          .circleConversationId(widget.circleId);
      if (mounted) {
        final name = ref.read(circleNameProvider(widget.circleId)).value ??
            'Discussion';
        context.push('/chat/$convId?title=${Uri.encodeComponent(name)}');
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Discussion indisponible.')),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invitation envoyée à $email.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invitation impossible. Réessayez.')),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(circleName.value ?? 'Cercle'),
      ),
      body: members.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur : $error')),
        data: (list) {
          // Mon rôle vient de la liste des membres elle-même
          // (isSelf) — pas de provider supplémentaire qui peut échouer.
          final myRole = list
              .firstWhere((m) => m.isSelf,
                  orElse: () => const CircleMemberInfo(
                      userId: '', displayName: '', role: 'member', isSelf: true))
              .role;
          final canInvite = myRole == 'owner' || myRole == 'admin';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: _openChat,
                  icon: const Icon(Icons.forum_outlined),
                  label: const Text('Ouvrir la discussion'),
                ),
              ),
              const SizedBox(height: 24),
              Text('Membres', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...list.map(
              (member) => ListTile(
                leading: CircleAvatar(
                  child: Text(
                    member.displayName.isEmpty
                        ? '?'
                        : member.displayName.characters.first.toUpperCase(),
                  ),
                ),
                title: Text(member.displayName),
                subtitle: Text(member.role),
                trailing:
                    member.isSelf ? const Chip(label: Text('Vous')) : null,
              ),
            ),
            if (canInvite) ...[
              const SizedBox(height: 32),
              Text('Inviter un proche',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Adresse e-mail',
                  hintText: 'prenom@exemple.fr',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _inviteRole,
                      decoration: const InputDecoration(labelText: 'Rôle'),
                      items: const [
                        DropdownMenuItem(value: 'member', child: Text('Membre')),
                        DropdownMenuItem(value: 'admin', child: Text('Admin')),
                        DropdownMenuItem(value: 'guest', child: Text('Invité')),
                      ],
                      onChanged: (value) =>
                          setState(() => _inviteRole = value ?? 'member'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: FilledButton(
                      onPressed: _inviting ? null : _invite,
                      child: _inviting
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Inviter'),
                    ),
                  ),
                ],
              ),
            ],
          ],
          );
        },
      ),
    );
  }
}
