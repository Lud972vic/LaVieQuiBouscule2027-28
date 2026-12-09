/// Gestion des utilisateurs : recherche, suspension, MFA, rôle admin.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import 'admin_backoffice_repository.dart';
import 'admin_ui.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final _search = TextEditingController();
  List<Map<String, dynamic>> _users = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final users = await ref
          .read(adminBackofficeRepositoryProvider)
          .searchUsers(_search.text.trim());
      if (mounted) setState(() => _users = users);
    } catch (error) {
      if (mounted) setState(() => _error = adminError(error, context));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) adminSnack(context, success);
      await _load();
    } catch (error) {
      if (mounted) adminSnack(context, adminError(error, context));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirm(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<String?> _askReason() async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Suspendre ce compte'),
        content: TextField(
          controller: controller,
          maxLength: 200,
          decoration: const InputDecoration(
            labelText: 'Motif (visible dans l’audit)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Suspendre'),
          ),
        ],
      ),
    );
    controller.dispose();
    return reason;
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: AppLocalizations.of(context)!.adminUsers,
      eyebrow: 'Administration',
      subtitle: AppLocalizations.of(context)!.adminUsersSubtitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          AdminHeader(
            eyebrow: 'Administration',
            title: AppLocalizations.of(context)!.adminUsers,
            subtitle:
                'Les actions sensibles sont auditées. La MFA (TOTP) et une '
                'session de moins de 30 minutes sont obligatoires.',
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _load(),
            decoration: InputDecoration(
              hintText: 'E-mail ou nom…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Rechercher',
                onPressed: _load,
                icon: const Icon(Icons.arrow_forward),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_busy) const LinearProgressIndicator(),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            AdminEmpty(message: _error!)
          else if (_users.isEmpty)
            const AdminEmpty(message: 'Aucun utilisateur trouvé.')
          else
            for (final user in _users) _UserCard(
              user: user,
              onAction: _handleAction,
            ),
        ],
      ),
    );
  }

  Future<void> _handleAction(String action, Map<String, dynamic> user) async {
    final id = user['id'] as String;
    final name = user['display_name'] ?? user['email'] ?? 'cet utilisateur';
    switch (action) {
      case 'suspend':
        final reason = await _askReason();
        if (reason == null || reason.isEmpty) return;
        await _run(
          () => ref
              .read(adminBackofficeRepositoryProvider)
              .setSuspension(id, suspended: true, reason: reason),
          '$name suspendu.',
        );
      case 'reactivate':
        if (!await _confirm('Réactiver', 'Réactiver $name ?')) return;
        await _run(
          () => ref
              .read(adminBackofficeRepositoryProvider)
              .setSuspension(id, suspended: false),
          '$name réactivé.',
        );
      case 'promote':
        if (!await _confirm('Promouvoir admin', 'Donner le rôle admin à $name ?')) {
          return;
        }
        await _run(
          () => ref.read(adminBackofficeRepositoryProvider).setAdmin(id, true),
          '$name est maintenant administrateur.',
        );
      case 'demote':
        if (!await _confirm('Retirer admin', 'Retirer le rôle admin à $name ?')) {
          return;
        }
        await _run(
          () => ref.read(adminBackofficeRepositoryProvider).setAdmin(id, false),
          'Rôle admin retiré à $name.',
        );
      case 'mfa':
        if (!await _confirm(
          'Réinitialiser la MFA',
          'Supprimer les facteurs TOTP de $name ? Cette personne devra les réenrôler.',
        )) {
          return;
        }
        await _run(
          () => ref.read(adminBackofficeRepositoryProvider).resetMfa(id),
          'MFA réinitialisée pour $name.',
        );
    }
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user, required this.onAction});

  final Map<String, dynamic> user;
  final Future<void> Function(String action, Map<String, dynamic> user) onAction;

  @override
  Widget build(BuildContext context) {
    final suspended = user['suspended_at'] != null;
    final admin = user['is_admin'] == true;
    final mfa = (user['mfa_factors'] as num?)?.toInt() ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SurfaceCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          children: [
            CircleAvatar(
              child: Text(
                (user['display_name'] as String? ?? '?')
                    .substring(0, 1)
                    .toUpperCase(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user['display_name'] as String? ?? 'Sans nom',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    user['email'] as String? ?? '',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    children: [
                      if (admin) const Chip(label: Text('Admin')),
                      if (suspended) const Chip(label: Text('Suspendu')),
                      Chip(
                        label: Text(
                          '${user['subscription_status'] ?? 'none'} · MFA $mfa',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) => onAction(value, user),
              itemBuilder: (context) => [
                if (suspended)
                  const PopupMenuItem(
                    value: 'reactivate',
                    child: Text('Réactiver'),
                  )
                else
                  const PopupMenuItem(
                    value: 'suspend',
                    child: Text('Suspendre'),
                  ),
                PopupMenuItem(
                  value: admin ? 'demote' : 'promote',
                  child: Text(admin ? 'Retirer admin' : 'Promouvoir admin'),
                ),
                const PopupMenuItem(
                  value: 'mfa',
                  child: Text('Réinitialiser la MFA'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
