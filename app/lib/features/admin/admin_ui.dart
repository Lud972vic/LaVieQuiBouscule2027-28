/// Composants partagés du back-office admin.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import '../transmission/legacy_admin_repository.dart';

final adminAal2Provider = FutureProvider.autoDispose<bool>((ref) async {
  final level = Supabase.instance.client.auth.mfa
      .getAuthenticatorAssuranceLevel();
  return level.currentLevel.toString().contains('aal2');
});

class AdminMfaBanner extends ConsumerWidget {
  const AdminMfaBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aal2 = ref.watch(adminAal2Provider).value;
    if (aal2 != false) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(Icons.security_outlined, color: colors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.adminMfaRequired,
              ),
            ),
            TextButton(
              onPressed: () => context.push('/admin/security'),
              child: Text(AppLocalizations.of(context)!.adminConfigure),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminPage extends ConsumerWidget {
  const AdminPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.eyebrow,
    required this.child,
  });

  final String title;
  final String subtitle;
  final String eyebrow;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(isAdminProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/admin'),
        ),
        leadingWidth: 64,
        title: Text(title),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: admin
              ? Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: AdminMfaBanner(),
                    ),
                    Expanded(child: child),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    PageIntro(
                      eyebrow: eyebrow,
                      title: title,
                      subtitle: subtitle,
                    ),
                    const SizedBox(height: 16),
                    const SurfaceCard(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        'Cette section est réservée aux administrateurs.',
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class AdminHeader extends StatelessWidget {
  const AdminHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return PageIntro(eyebrow: eyebrow, title: title, subtitle: subtitle);
  }
}

void adminSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String adminError(Object error, [BuildContext? context]) {
  final message = error is PostgrestException
      ? error.message
      : error is StateError
      ? error.message
      : 'Action impossible.';
  if (context != null &&
      Localizations.localeOf(context).languageCode == 'en' &&
      message.contains('Double authentification admin requise')) {
    return AppLocalizations.of(context)!.adminMfaError;
  }
  return message;
}

String adminDate(dynamic value) {
  if (value == null) return '—';
  final date = DateTime.tryParse(value.toString());
  if (date == null) return value.toString();
  final local = date.toLocal();
  return '${local.day.toString().padLeft(2, '0')}/'
      '${local.month.toString().padLeft(2, '0')}/${local.year}';
}

class AdminEmpty extends StatelessWidget {
  const AdminEmpty({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Text(message),
    );
  }
}
