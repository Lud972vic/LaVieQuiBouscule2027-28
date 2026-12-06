/// Bandeau lecture seule pour les comptes gratuits.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'premium_repository.dart';

class PremiumReadOnlyBanner extends ConsumerWidget {
  const PremiumReadOnlyBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(premiumStatusProvider).value;
    if (status == null || status.isPremium) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ivoryStrong,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.terracotta.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.terracottaSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.terracottaInk,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lecture seule',
                  style: TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Premium permet de créer, publier et transmettre.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push('/premium'),
            child: const Text('Découvrir'),
          ),
        ],
      ),
    );
  }
}
