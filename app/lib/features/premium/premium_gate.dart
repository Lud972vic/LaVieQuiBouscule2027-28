/// Vérification Premium côté UI (la sécurité reste en base, D-65).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'premium_repository.dart';

/// Retourne `true` si l'utilisateur peut écrire. Sinon, affiche l'upsell
/// et propose d'ouvrir l'écran Premium.
Future<bool> ensurePremium(BuildContext context, WidgetRef ref) async {
  try {
    final status = await ref.read(premiumStatusProvider.future);
    if (status.isPremium) return true;
  } catch (_) {
    // Si le statut est indisponible, la base refusera l'écriture.
    return true;
  }
  if (!context.mounted) return false;

  final open = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.workspace_premium_outlined, size: 34),
      title: const Text('Premium requis'),
      content: const Text(
        'La consultation reste gratuite. Pour créer des cercles, écrire, '
        'publier des souvenirs ou préparer la transmission, un abonnement '
        'Premium est nécessaire.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Plus tard'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Découvrir Premium'),
        ),
      ],
    ),
  );
  if (open == true && context.mounted) {
    context.push('/premium');
  }
  return false;
}
