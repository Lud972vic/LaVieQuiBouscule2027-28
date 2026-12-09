/// Sécurité admin : enrôlement TOTP et état MFA (D-74).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../ui/brand.dart';
import '../transmission/legacy_admin_repository.dart';
import 'admin_ui.dart';

class AdminSecurityScreen extends ConsumerStatefulWidget {
  const AdminSecurityScreen({super.key});

  @override
  ConsumerState<AdminSecurityScreen> createState() => _AdminSecurityScreenState();
}

class _AdminSecurityScreenState extends ConsumerState<AdminSecurityScreen> {
  String? _factorId;
  String? _qrCode;
  String? _secret;
  String _code = '';
  bool _busy = false;
  bool _aal2 = false;

  @override
  void initState() {
    super.initState();
    _refreshLevel();
  }

  Future<void> _refreshLevel() async {
    try {
      final level = Supabase.instance.client.auth.mfa
          .getAuthenticatorAssuranceLevel();
      if (!mounted) return;
      setState(() {
        _aal2 = level.currentLevel.toString().contains('aal2');
      });
    } catch (_) {
      // L'écran reste utilisable même si le niveau est indisponible.
    }
  }

  Future<void> _showSessionExpired() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Session expirée'),
        content: const Text(
          'La session Supabase n’est plus valide. Reconnecte-toi pour '
          'enrôler la MFA.',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await Supabase.instance.client.auth.signOut();
              if (mounted) context.go('/login');
            },
            child: const Text('Se reconnecter'),
          ),
        ],
      ),
    );
  }

  Future<void> _enroll() async {
    setState(() => _busy = true);
    try {
      final response = await Supabase.instance.client.auth.mfa.enroll(
        factorType: FactorType.totp,
      );
      if (!mounted) return;
      setState(() {
        _factorId = response.id;
        _qrCode = response.totp?.qrCode;
        _secret = response.totp?.secret;
      });
    } catch (error) {
      final message = error.toString();
      if (message.contains('Session not found') ||
          message.contains('session_not_found')) {
        await _showSessionExpired();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Enrôlement impossible : $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    if (_factorId == null || _code.trim().length < 6) return;
    setState(() => _busy = true);
    try {
      final challenge = await Supabase.instance.client.auth.mfa.challenge(
        factorId: _factorId!,
      );
      await Supabase.instance.client.auth.mfa.verify(
        factorId: _factorId!,
        challengeId: challenge.id,
        code: _code.trim(),
      );
      await _refreshLevel();
      ref.invalidate(adminAal2Provider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Double authentification activée.')),
        );
      }
    } catch (error) {
      final message = error.toString();
      if (message.contains('Session not found') ||
          message.contains('session_not_found')) {
        await _showSessionExpired();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Code invalide.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = ref.watch(isAdminProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/profile'),
        ),
        leadingWidth: 64,
        title: const Text('Sécurité admin'),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              PageIntro(
                eyebrow: 'Administration',
                title: 'Double\nauthentification',
                subtitle: admin
                    ? 'Protégez les décisions de transmission par un code TOTP.'
                    : 'Cette page est réservée aux administrateurs.',
              ),
              const SizedBox(height: 18),
              if (!admin)
                const SurfaceCard(
                  padding: EdgeInsets.all(18),
                  child: Text('Votre compte n’est pas administrateur.'),
                )
              else if (_aal2)
                const SurfaceCard(
                  padding: EdgeInsets.all(18),
                  child: Text(
                    'MFA active. Les décisions d’acte nécessitent un code '
                    'TOTP à chaque session.',
                  ),
                )
              else ...[
                SurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        '1. Installez une application d’authentification '
                        '(Aegis, 1Password, Google Authenticator…).',
                      ),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        onPressed: _busy ? null : _enroll,
                        icon: const Icon(Icons.qr_code_2_rounded),
                        label: const Text('Générer le QR code'),
                      ),
                      if (_qrCode != null) ...[
                        const SizedBox(height: 16),
                        Center(
                          child: SvgPicture.string(
                            _qrCode!,
                            height: 190,
                            width: 190,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SelectableText(
                          'Clé manuelle : ${_secret ?? ''}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          onChanged: (value) => _code = value,
                          decoration: const InputDecoration(
                            labelText: 'Code à 6 chiffres',
                            prefixIcon: Icon(Icons.pin_outlined),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: _busy ? null : _verify,
                          child: const Text('Vérifier et activer'),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const SurfaceCard(
                  padding: EdgeInsets.all(18),
                  child: Text(
                    '⚠️ Sans MFA, les décisions de validation/refus d’un acte '
                    'sont bloquées. Gardez un code de secours hors ligne.',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AdminSecurityCard extends ConsumerWidget {
  const AdminSecurityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(isAdminProvider).value ?? false;
    if (!admin) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.tertiaryContainer,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.security_outlined,
              color: colors.onTertiaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sécurité admin',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  'Double authentification TOTP',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push('/admin/security'),
            child: const Text('Configurer'),
          ),
        ],
      ),
    );
  }
}
