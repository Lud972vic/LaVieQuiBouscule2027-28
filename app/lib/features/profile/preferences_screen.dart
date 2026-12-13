import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import '../ai/ai_assistant_screen.dart' show AiAssistantCard;
import '../premium/premium_screen.dart' show PremiumCard;
import '../tours/tours_card.dart';
import 'language_card.dart';

class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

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
        title: Text(l10n.profileGroupPreferences),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
            children: const [
              PremiumCard(),
              SizedBox(height: 12),
              AiAssistantCard(),
              SizedBox(height: 12),
              ToursCard(),
              SizedBox(height: 12),
              LanguageCard(),
            ],
          ),
        ),
      ),
    );
  }
}
