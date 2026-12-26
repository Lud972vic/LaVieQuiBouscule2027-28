import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'beta_feedback_dialog.dart';

/// Bandeau fin de la beta, affiché au-dessus de toutes les pages connectées.
class BetaRibbon extends ConsumerWidget {
  const BetaRibbon({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB3352B), Color(0xFF8C1F1A)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 5, 6, 5),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7E7C8),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.betaRibbonTag,
                  style: const TextStyle(
                    color: Color(0xFF7F1D1A),
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.betaRibbonOffer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFFFF8EF),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final sent = await showBetaFeedbackDialog(
                    context,
                    page: 'app',
                  );
                  if (sent && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.betaFeedbackThanks)),
                    );
                  }
                },
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFFFF8EF),
                  minimumSize: const Size(0, 28),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                  ),
                ),
                child: Text(l10n.betaRibbonFeedback),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
