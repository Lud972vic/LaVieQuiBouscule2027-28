import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/locale_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';

class LanguageCard extends ConsumerWidget {
  const LanguageCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider).value ?? const Locale('fr');
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.translate_rounded, size: 20),
              const SizedBox(width: 10),
              Text(
                l10n.languageTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.languageSubtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'fr',
                label: Text(l10n.languageFrench),
              ),
              ButtonSegment(
                value: 'en',
                label: Text(l10n.languageEnglish),
              ),
            ],
            selected: {locale.languageCode},
            onSelectionChanged: (selection) async {
              await ref
                  .read(localeProvider.notifier)
                  .setLocale(Locale(selection.first));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.languageSaved)),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
