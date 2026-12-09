/// Section admin « Sauvegarde locale et restauration ».
///
/// Route : `/admin/backup`. Réservée aux profils `is_admin`.
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import '../transmission/legacy_admin_repository.dart';

class AdminBackupScreen extends ConsumerWidget {
  const AdminBackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(isAdminProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/profile'),
        ),
        leadingWidth: 64,
        title: Text(AppLocalizations.of(context)!.adminBackupTitle),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              PageIntro(
                eyebrow: AppLocalizations.of(context)!.adminTitle,
                title: AppLocalizations.of(context)!.adminBackupIntroTitle,
                subtitle: AppLocalizations.of(context)!.adminBackupIntroSubtitle,
              ),
              const SizedBox(height: 16),
              if (!admin)
                const SurfaceCard(
                  padding: EdgeInsets.all(18),
                  child: Text('Cette section est réservée aux administrateurs.'),
                )
              else ...[
                _CommandCard(
                  title: '1. Sauvegarder maintenant',
                  description:
                      'Génère un ZIP avec database.sql et les fichiers Storage. '
                      'Le dossier backups/ est ignoré par Git.',
                  command:
                      'cd C:\\Users\\Lud972vic\\Documents\\LaVieQuiBouscule\n'
                      'powershell -ExecutionPolicy Bypass -File scripts\\backup-local.ps1',
                ),
                const SizedBox(height: 12),
                _CommandCard(
                  title: '2. Vérifier une sauvegarde',
                  description:
                      'Contrôle que le ZIP contient bien le SQL et les fichiers.',
                  command:
                      'Get-ChildItem backups\n'
                      'Expand-Archive backups\\<date>.zip -DestinationPath backups\\verif\n'
                      'Select-String "INSERT INTO" backups\\verif\\database.sql | Measure-Object',
                ),
                const SizedBox(height: 12),
                _CommandCard(
                  title: '3. Tester une restauration',
                  description:
                      '⚠️ Ne restaure jamais directement la base de travail. '
                      'Crée une base restore_test, restaure, vérifie, puis supprime.',
                  command:
                      'docker exec -i supabase_db_LaVieQuiBouscule createdb -U postgres restore_test\n'
                      'docker exec -i supabase_db_LaVieQuiBouscule psql -U postgres -d restore_test -f - < backups\\verif\\database.sql\n'
                      'docker exec -i supabase_db_LaVieQuiBouscule psql -U postgres -d restore_test -c "select count(*) from public.profiles;"\n'
                      'docker exec -i supabase_db_LaVieQuiBouscule dropdb -U postgres restore_test',
                  danger: true,
                ),
                const SizedBox(height: 12),
                _CommandCard(
                  title: '4. Planifier chaque nuit',
                  description:
                      'Task Scheduler lance le script à 03:30. Vérifie le dossier '
                      'backups/ et la rétention de 7 jours.',
                  command:
                      'schtasks /Create /SC DAILY /ST 03:30 /TN "LaVieQuiBouscule-Backup" '
                      '/TR "powershell -ExecutionPolicy Bypass -File '
                      'C:\\Users\\Lud972vic\\Documents\\LaVieQuiBouscule\\scripts\\backup-local.ps1"',
                ),
                const SizedBox(height: 14),
                const SurfaceCard(
                  padding: EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Limites',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• Le dump ne contient pas les secrets Vault.\n'
                        '• Storage est copié depuis /mnt du conteneur.\n'
                        '• En production, active les backups + PITR Supabase.\n'
                        '• Teste une restauration sur staging au moins une fois '
                        'par trimestre.',
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CommandCard extends StatelessWidget {
  const _CommandCard({
    required this.title,
    required this.description,
    required this.command,
    this.danger = false,
  });

  final String title;
  final String description;
  final String command;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Copier',
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: command));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Commande copiée.')),
                    );
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 19),
              ),
            ],
          ),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: danger ? colors.error : colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: danger
                    ? colors.error.withValues(alpha: 0.35)
                    : colors.outlineVariant,
              ),
            ),
            child: SelectableText(
              command,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminBackupCard extends ConsumerWidget {
  const AdminBackupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(isAdminProvider).value ?? false;
    if (!admin) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.backup_outlined,
              color: colors.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sauvegarde locale',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  'Postgres + Storage · restauration testable',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push('/admin/backup'),
            child: const Text('Ouvrir'),
          ),
        ],
      ),
    );
  }
}
