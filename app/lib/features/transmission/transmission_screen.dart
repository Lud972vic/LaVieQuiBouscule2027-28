import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import 'continuity_kit_card.dart';
import 'legacy_messages_screen.dart' show LegacyMessagesCard;
import 'trusted_contacts_card.dart';

class TransmissionScreen extends ConsumerWidget {
  const TransmissionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/profile'),
        ),
        leadingWidth: 64,
        title: Text(l10n.profileGroupTransmission),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
            children: const [
              TrustedContactsCard(),
              SizedBox(height: 12),
              ContinuityKitCard(),
              SizedBox(height: 12),
              LegacyMessagesCard(),
            ],
          ),
        ),
      ),
    );
  }
}
