/// Modération : signalements, masquage, suppression et traçabilité.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import 'admin_backoffice_repository.dart';
import 'admin_ui.dart';

class AdminModerationScreen extends ConsumerStatefulWidget {
  const AdminModerationScreen({super.key});

  @override
  ConsumerState<AdminModerationScreen> createState() =>
      _AdminModerationScreenState();
}

class _AdminModerationScreenState extends ConsumerState<AdminModerationScreen> {
  List<Map<String, dynamic>> _reports = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final reports =
          await ref.read(adminBackofficeRepositoryProvider).reports();
      if (mounted) setState(() => _reports = reports);
    } catch (error) {
      if (mounted) setState(() => _error = adminError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _moderate(
    Map<String, dynamic> report,
    String action,
  ) async {
    if (action == 'delete') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Supprimer le contenu'),
          content: const Text(
            'Le contenu sera retiré pour tous les membres. '
            'L’action reste tracée dans l’audit.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(adminBackofficeRepositoryProvider).moderate(
            report['id'] as String,
            action,
          );
      if (mounted) adminSnack(context, 'Signalement traité.');
      await _load();
    } catch (error) {
      if (mounted) adminSnack(context, adminError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: AppLocalizations.of(context)!.adminModeration,
      eyebrow: 'Administration',
      subtitle: AppLocalizations.of(context)!.adminModerationSubtitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          AdminHeader(
            eyebrow: 'Administration',
            title: AppLocalizations.of(context)!.adminModeration,
            subtitle:
                'Masquer ou supprimer un contenu, ou classer le signalement. '
                'Chaque décision est auditée.',
          ),
          const SizedBox(height: 14),
          if (_busy) const LinearProgressIndicator(),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            AdminEmpty(message: _error!)
          else if (_reports.isEmpty)
            const AdminEmpty(message: 'Aucun signalement en attente.')
          else
            for (final report in _reports)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Chip(label: Text('${report['entity_type']}')),
                          const Spacer(),
                          Text(
                            adminDate(report['created_at']),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        report['reason'] as String? ?? 'Signalement',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (report['details'] != null)
                        Text(report['details'] as String),
                      const SizedBox(height: 6),
                      Text(
                        'Aperçu : ${report['preview'] ?? '—'}',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        'Signalé par ${report['reporter_name'] ?? '—'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () => _moderate(report, 'hide'),
                            child: const Text('Masquer'),
                          ),
                          OutlinedButton(
                            onPressed: () => _moderate(report, 'delete'),
                            child: const Text('Supprimer'),
                          ),
                          TextButton(
                            onPressed: () => _moderate(report, 'dismiss'),
                            child: const Text('Classer'),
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
