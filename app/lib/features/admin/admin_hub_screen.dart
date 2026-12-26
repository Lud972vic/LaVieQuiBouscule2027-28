/// Hub d'administration : compteurs et accès aux outils opérationnels.
///
/// Route : `/admin`. Réservée aux profils `is_admin`.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import '../tours/guided_tour.dart';
import '../transmission/legacy_admin_repository.dart';
import 'admin_dashboard_repository.dart';
import 'admin_ui.dart';

class AdminHubScreen extends ConsumerWidget {
  const AdminHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(isAdminProvider).value ?? false;
    final l10n = AppLocalizations.of(context)!;
    final stats = ref.watch(adminDashboardStatsProvider);

    return GuidedTourHost(
      path: '/admin',
      child: Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/profile'),
        ),
        leadingWidth: 64,
        title: Text(l10n.adminTitle),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              PageIntro(
                eyebrow: 'Administration',
                title: 'Piloter\nla plateforme',
                subtitle: l10n.adminIntroSubtitle,
              ),
              const SizedBox(height: 16),
              if (!admin)
                SurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Text(l10n.adminReserved),
                )
              else ...[
                const AdminMfaBanner(),
                TourAnchor(
                  id: 'admin_stats',
                  child: stats.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => const SurfaceCard(
                      padding: EdgeInsets.all(16),
                      child: Text('Compteurs indisponibles pour le moment.'),
                    ),
                    data: (data) => _StatsGrid(data: data),
                  ),
                ),
                const SizedBox(height: 20),
                TourAnchor(
                  id: 'admin_tools',
                  child: _AdminTile(
                    icon: Icons.people_outline,
                    title: l10n.adminUsers,
                    subtitle: l10n.adminUsersSubtitle,
                    route: '/admin/users',
                  ),
                ),
                _AdminTile(
                  icon: Icons.workspace_premium_outlined,
                  title: l10n.adminSubscriptions,
                  subtitle: l10n.adminSubsSubtitle,
                  route: '/admin/subscriptions',
                ),
                _AdminTile(
                  icon: Icons.flag_outlined,
                  title: l10n.adminModeration,
                  subtitle: l10n.adminModerationSubtitle,
                  route: '/admin/moderation',
                ),
                _AdminTile(
                  icon: Icons.notifications_active_outlined,
                  title: l10n.adminAlerts,
                  subtitle: l10n.adminAlertsSubtitle,
                  route: '/admin/alerts',
                ),
                _AdminTile(
                  icon: Icons.fact_check_outlined,
                  title: l10n.adminDeaths,
                  subtitle: l10n.adminDeathsSubtitle,
                  route: '/admin/deaths',
                ),
                _AdminTile(
                  icon: Icons.manage_accounts_outlined,
                  title: l10n.adminSecurity,
                  subtitle: l10n.adminSecuritySubtitle,
                  route: '/admin/security',
                ),
                _AdminTile(
                  icon: Icons.receipt_long_outlined,
                  title: l10n.adminAudit,
                  subtitle: l10n.adminAuditSubtitle,
                  route: '/admin/audit',
                ),
                _AdminTile(
                  icon: Icons.outgoing_mail,
                  title: l10n.adminEmails,
                  subtitle: l10n.adminEmailsSubtitle,
                  route: '/admin/emails',
                ),
                _AdminTile(
                  icon: Icons.backup_outlined,
                  title: l10n.adminBackup,
                  subtitle: l10n.adminBackupSubtitle,
                  route: '/admin/backup',
                ),
                _AdminTile(
                  icon: Icons.science_outlined,
                  title: l10n.adminBeta,
                  subtitle: l10n.adminBetaSubtitle,
                  route: '/admin/beta',
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Membres', data['profiles'], Icons.people_outline),
      ('Cercles', data['circles'], Icons.groups_outlined),
      ('Messages', data['messages'], Icons.chat_bubble_outline),
      ('Actes à vérifier', data['pending_deaths'], Icons.fact_check_outlined),
      ('E-mails en alerte', data['email_issues'], Icons.mark_email_unread_outlined),
      ('Premium actifs', data['premium_active'], Icons.workspace_premium_outlined),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final item in items)
          SizedBox(
            width: 160,
            child: SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(item.$3, size: 20, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    '${item.$2 ?? 0}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    item.$1,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _AdminTile extends StatelessWidget {
  const _AdminTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;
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
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
