/// Alertes admin : actes en attente, e-mails en échec, sauvegardes.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import 'admin_backoffice_repository.dart';
import 'admin_ui.dart';

class AdminAlertsScreen extends ConsumerStatefulWidget {
  const AdminAlertsScreen({super.key});

  @override
  ConsumerState<AdminAlertsScreen> createState() => _AdminAlertsScreenState();
}

class _AdminAlertsScreenState extends ConsumerState<AdminAlertsScreen> {
  Map<String, dynamic>? _alerts;
  bool _loading = true;
  bool _exporting = false;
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
      final alerts = await ref.read(adminBackofficeRepositoryProvider).alerts();
      if (mounted) setState(() => _alerts = alerts);
    } catch (error) {
      if (mounted) setState(() => _error = adminError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _exportAudit() async {
    setState(() => _exporting = true);
    try {
      final data =
          await ref.read(adminBackofficeRepositoryProvider).auditExport();
      final logs = (data['logs'] as List?) ?? const [];
      String cell(dynamic value) =>
          '"${(value ?? '').toString().replaceAll('"', '""')}"';
      final rows = <String>[
        'date;acteur;action;type;entite;details',
        for (final raw in logs)
          if (raw is Map)
            [
              cell(raw['created_at']),
              cell(raw['actor_name']),
              cell(raw['action']),
              cell(raw['entity_type']),
              cell(raw['entity_id']),
              cell(jsonEncode(raw['metadata'])),
            ].join(';'),
      ];
      await FileSaver.instance.saveFile(
        name:
            'journal-audit-${DateTime.now().toIso8601String().split('T').first}',
        bytes: Uint8List.fromList(utf8.encode(rows.join('\n'))),
        fileExtension: 'csv',
        mimeType: MimeType.custom,
        customMimeType: 'text/csv',
      );
      if (mounted) adminSnack(context, 'Journal exporté en CSV.');
    } catch (error) {
      if (mounted) adminSnack(context, adminError(error));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alerts = _alerts;
    return AdminPage(
      title: AppLocalizations.of(context)!.adminAlerts,
      eyebrow: 'Administration',
      subtitle: AppLocalizations.of(context)!.adminAlertsSubtitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          AdminHeader(
            eyebrow: 'Administration',
            title: AppLocalizations.of(context)!.adminAlerts,
            subtitle:
                'Les alertes sont calculées à la demande. Le journal d’audit '
                'est append-only et exportable en CSV.',
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            AdminEmpty(message: _error!)
          else if (alerts != null) ...[
            _AlertTile(
              icon: Icons.fact_check_outlined,
              label: 'Actes de décès en attente',
              value: alerts['pending_deaths'] ?? 0,
              route: '/admin/deaths',
            ),
            _AlertTile(
              icon: Icons.mark_email_unread_outlined,
              label: 'E-mails en échec ou en plainte',
              value: alerts['email_issues'] ?? 0,
              route: '/admin/emails',
            ),
            _AlertTile(
              icon: Icons.flag_outlined,
              label: 'Signalements ouverts',
              value: alerts['open_reports'] ?? 0,
              route: '/admin/moderation',
            ),
            _AlertTile(
              icon: Icons.person_off_outlined,
              label: 'Comptes suspendus',
              value: alerts['suspended_users'] ?? 0,
              route: '/admin/users',
            ),
            SurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dernière sauvegarde',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    adminDate(alerts['last_backup_at']),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (alerts['backup_stale'] == true)
                    const Text(
                      '⚠️ Aucune sauvegarde réussie depuis plus de 2 jours.',
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            onPressed: _exporting ? null : _exportAudit,
            icon: _exporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_outlined),
            label: const Text('Exporter le journal d’audit'),
          ),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.route,
  });

  final IconData icon;
  final String label;
  final dynamic value;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SurfaceCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          onTap: () => context.push(route),
          leading: Icon(icon),
          title: Text(label),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${value ?? 0}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
