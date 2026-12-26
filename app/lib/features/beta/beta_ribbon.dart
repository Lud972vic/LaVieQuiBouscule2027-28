import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'beta_feedback_dialog.dart';

/// Bandeau fin de la beta, affiché au-dessus de toutes les pages connectées.
class BetaRibbon extends ConsumerWidget {
  const BetaRibbon({super.key, this.showFeedback = true});

  final bool showFeedback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final compact = MediaQuery.sizeOf(context).width < 560;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFC0392B), Color(0xFFA52A22), Color(0xFF861B17)],
        ),
        border: Border(bottom: BorderSide(color: Color(0x33FFF8EF))),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 5, 6, 5),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7E7C8),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.betaRibbonTag,
                  style: const TextStyle(
                    color: Color(0xFF7F1D1A),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  compact ? l10n.betaRibbonOfferShort : l10n.betaRibbonOffer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFFFF8EF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (showFeedback)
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
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  child: Text(
                    compact
                        ? l10n.betaRibbonFeedbackShort
                        : l10n.betaRibbonFeedback,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
