/// Carte de gestion des visites guidées (D-63).
///
/// Permet de désactiver les visites automatiques et de rejouer une visite
/// à la demande, page par page.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import 'guided_tour.dart';
import 'tour_repository.dart';

class ToursCard extends ConsumerWidget {
  const ToursCard({super.key});

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    try {
      await ref.read(tourRepositoryProvider).setEnabled(enabled);
      ref.invalidate(tourPrefsProvider);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Préférence non enregistrée.')),
        );
      }
    }
  }

  Future<void> _play(
    BuildContext context,
    WidgetRef ref,
    TourPage page,
  ) async {
    await showGuidedTour(context, page);
    try {
      await ref.read(tourRepositoryProvider).markSeen(page.key);
      ref.invalidate(tourPrefsProvider);
    } catch (_) {
      // La visite reste utile même si la préférence n'est pas enregistrée.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final prefs = ref.watch(tourPrefsProvider).value;
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.tips_and_updates_outlined,
                  color: colors.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.toursCardTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      AppLocalizations.of(context)!.toursCardSubtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs?.enabled ?? true,
            onChanged: prefs == null
                ? null
                : (value) => _toggle(context, ref, value),
            title: Text(AppLocalizations.of(context)!.toursAutoTitle),
            subtitle: Text(
              AppLocalizations.of(context)!.toursAutoSubtitle,
            ),
          ),
          const Divider(height: 20),
          Text(
            AppLocalizations.of(context)!.toursReview,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final page in TourCatalog.pages)
                ActionChip(
                  avatar: Icon(page.icon, size: 17),
                  label: Text(
                    Localizations.localeOf(context).languageCode == 'en'
                        ? (TourCatalog.enLabels[page.label] ?? page.label)
                        : page.label,
                  ),
                  onPressed: () => _play(context, ref, page),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
