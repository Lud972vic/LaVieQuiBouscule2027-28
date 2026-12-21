/// Carte « Outils de test » : génère ou purge la démonstration.
///
/// Visible uniquement quand l'application pointe vers Supabase local
/// (`127.0.0.1` / `localhost`). En production, la carte ne s'affiche pas
/// et les RPC refusent de s'exécuter (garde-fou dans `seed.sql`).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../config/app_config.dart';
import '../../ui/brand.dart';
import '../family/family_repository.dart';
import '../family/circles_screen.dart';
import '../family/invitations_screen.dart';
import '../messaging/conversations_screen.dart';
import '../notifications/notifications_screen.dart';
import 'demo_service.dart';

class DemoToolsCard extends ConsumerStatefulWidget {
  const DemoToolsCard({super.key});

  @override
  ConsumerState<DemoToolsCard> createState() => _DemoToolsCardState();
}

class _DemoToolsCardState extends ConsumerState<DemoToolsCard> {
  bool _busy = false;

  bool get _isLocal => AppConfig.isLocalDev;

  @override
  Widget build(BuildContext context) {
    if (!_isLocal) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.science_outlined,
                  size: 21,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.demoToolsTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      AppLocalizations.of(context)!.demoToolsSubtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.demoToolsDescription,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.demoAccountsHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _busy ? null : _seed,
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: Text(_busy ? AppLocalizations.of(context)!.demoProcessing : AppLocalizations.of(context)!.demoCreate),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : _purge,
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.error,
              side: BorderSide(color: colors.error.withValues(alpha: 0.35)),
            ),
            icon: const Icon(Icons.delete_sweep_outlined, size: 18),
            label: Text(AppLocalizations.of(context)!.demoPurge),
          ),
        ],
      ),
    );
  }

  Future<void> _seed() async {
    DemoSeedResult? result;
    final ok = await _run((onProgress) async {
      result = await ref.read(demoServiceProvider).seed(onProgress: onProgress);
    });
    if (!mounted || !ok || result == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Démo créée : ${result!.circles} familles, '
          '${result!.messages} messages, ${result!.documents} documents, '
          '${result!.invitations} invitations.',
        ),
      ),
    );
    context.go('/circles');
  }

  Future<void> _purge() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.delete_sweep_outlined,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: Text(AppLocalizations.of(dialogContext)!.demoPurgeTitle),
        content: Text(AppLocalizations.of(dialogContext)!.demoPurgeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(dialogContext)!.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppLocalizations.of(dialogContext)!.demoPurge),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final ok = await _run((onProgress) async {
      await ref.read(demoServiceProvider).purge(onProgress: onProgress);
    });
    if (!mounted || !ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.demoPurged)),
    );
  }

  /// Lance une opération avec une modale de progression bloquante.
  Future<bool> _run(
    Future<void> Function(void Function(String)) action,
  ) async {
    if (_busy) return false;
    setState(() => _busy = true);

    final progress = ValueNotifier<String>('Préparation…');
    var dialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DemoProgressDialog(progress: progress),
    ).then((_) => dialogOpen = false);

    try {
      await action((step) => progress.value = step);
      if (!mounted) return false;
      if (dialogOpen) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      _invalidate();
      return true;
    } catch (error) {
      if (!mounted) return false;
      if (dialogOpen) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorMessage(error))),
      );
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
      // Laisse la modale se fermer avant de libérer le notifier.
      Future<void>.delayed(
        const Duration(milliseconds: 400),
        progress.dispose,
      );
    }
  }

  void _invalidate() {
    ref.invalidate(myCirclesProvider);
    ref.invalidate(circleConversationsProvider);
    ref.invalidate(conversationsProvider);
    ref.invalidate(pendingInvitationsProvider);
    ref.invalidate(unreadNotificationsCountProvider);
  }

  String _errorMessage(Object error) {
    if (error is PostgrestException) {
      return 'Mode démo : ${error.message}';
    }
    return 'Mode démo indisponible. Vérifiez que Supabase local est démarré '
        'et que supabase/seed.sql a été appliqué.';
  }
}

/// Modale bloquante affichant l'étape en cours.
class _DemoProgressDialog extends StatelessWidget {
  const _DemoProgressDialog({required this.progress});

  final ValueNotifier<String> progress;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ValueListenableBuilder<String>(
                valueListenable: progress,
                builder: (context, value, _) => Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
