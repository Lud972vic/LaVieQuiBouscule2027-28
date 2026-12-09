/// Gestion des abonnements : essai offert, geste commercial, historique.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import 'admin_backoffice_repository.dart';
import 'admin_ui.dart';

class AdminSubscriptionsScreen extends ConsumerStatefulWidget {
  const AdminSubscriptionsScreen({super.key});

  @override
  ConsumerState<AdminSubscriptionsScreen> createState() =>
      _AdminSubscriptionsScreenState();
}

class _AdminSubscriptionsScreenState
    extends ConsumerState<AdminSubscriptionsScreen> {
  final _search = TextEditingController();
  List<Map<String, dynamic>> _items = const [];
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
      final items = await ref
          .read(adminBackofficeRepositoryProvider)
          .subscriptions(_search.text.trim());
      if (mounted) setState(() => _items = items);
    } catch (error) {
      if (mounted) setState(() => _error = adminError(error, context));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _grant(Map<String, dynamic> item, {required bool trial}) async {
    final days = TextEditingController(text: trial ? '15' : '30');
    final reason = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(trial ? 'Offrir un essai' : 'Geste commercial'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: days,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Nombre de jours'),
            ),
            TextField(
              controller: reason,
              maxLength: 200,
              decoration: const InputDecoration(labelText: 'Motif'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(trial ? 'Offrir l’essai' : 'Accorder'),
          ),
        ],
      ),
    );
    if (accepted != true) {
      days.dispose();
      reason.dispose();
      return;
    }
    final parsedDays = int.tryParse(days.text) ?? 0;
    final textReason = reason.text.trim();
    days.dispose();
    reason.dispose();
    if (parsedDays < 1 || textReason.isEmpty) {
      if (mounted) adminSnack(context, 'Jours et motif obligatoires.');
      return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(adminBackofficeRepositoryProvider).grantPremium(
            item['user_id'] as String,
            days: parsedDays,
            reason: textReason,
            trial: trial,
          );
      if (mounted) adminSnack(context, 'Abonnement mis à jour.');
      await _load();
    } catch (error) {
      if (mounted) adminSnack(context, adminError(error, context));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sync(Map<String, dynamic> item) async {
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(adminBackofficeRepositoryProvider)
          .syncStripe(item['user_id'] as String);
      if (mounted) {
        adminSnack(
          context,
          result['synced'] == true
              ? 'Abonnement synchronisé depuis Stripe.'
              : (result['message'] as String? ?? 'Aucun abonnement Stripe.'),
        );
      }
      await _load();
    } catch (error) {
      if (mounted) adminSnack(context, adminError(error, context));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _history(Map<String, dynamic> item) async {
    try {
      final events = await ref
          .read(adminBackofficeRepositoryProvider)
          .subscriptionHistory(item['user_id'] as String);
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          children: [
            Text(
              'Historique — ${item['display_name'] ?? item['email']}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            if (events.isEmpty) const Text('Aucun événement.'),
            for (final event in events)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history),
                title: Text('${event['action']} · ${event['status'] ?? ''}'),
                subtitle: Text(
                  '${adminDate(event['created_at'])} · '
                  '${event['metadata'] ?? ''}',
                ),
              ),
          ],
        ),
      );
    } catch (error) {
      if (mounted) adminSnack(context, adminError(error, context));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: AppLocalizations.of(context)!.adminSubscriptions,
      eyebrow: 'Administration',
      subtitle: AppLocalizations.of(context)!.adminSubsSubtitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          AdminHeader(
            eyebrow: 'Administration',
            title: AppLocalizations.of(context)!.adminSubscriptions,
            subtitle:
                'Le webhook Stripe reste la source de vérité. Les gestes '
                'commerciaux sont tracés dans le journal d’audit.',
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _search,
            onSubmitted: (_) => _load(),
            decoration: InputDecoration(
              hintText: 'E-mail ou nom…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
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
          else if (_items.isEmpty)
            const AdminEmpty(message: 'Aucun abonnement trouvé.')
          else
            for (final item in _items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                  child: Row(
                    children: [
                      const Icon(Icons.workspace_premium_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['display_name'] as String? ?? 'Sans nom',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              item['email'] as String? ?? '',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              '${item['status']} · fin ${adminDate(item['current_period_end'])}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'trial') _grant(item, trial: true);
                          if (value == 'grant') _grant(item, trial: false);
                          if (value == 'sync') _sync(item);
                          if (value == 'history') _history(item);
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'trial',
                            child: Text('Offrir un essai'),
                          ),
                          PopupMenuItem(
                            value: 'grant',
                            child: Text('Geste commercial'),
                          ),
                          PopupMenuItem(
                            value: 'sync',
                            child: Text('Synchroniser Stripe'),
                          ),
                          PopupMenuItem(
                            value: 'history',
                            child: Text('Historique'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
