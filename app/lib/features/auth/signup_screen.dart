import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../ui/app_motion.dart';
import '../../ui/hover_shine.dart';
import '../../ui/lively_icon.dart';
import 'auth_controller.dart';
import 'auth_shell.dart';

/// Écran d'inscription — le trigger handle_new_user crée le profil.
///
/// Deux états gérés par `_accountCreated` :
/// - `false` : le formulaire (prénom, email, mot de passe) ;
/// - `true`  : l'écran de confirmation « vérifiez votre boîte mail ».
///
/// ⚠️ La validation « 8 caractères minimum » est faite ICI côté client
/// pour l'UX, mais la vraie règle de sécurité est côté Supabase (config
/// Auth). Ne compte pas sur ce check pour la sécurité.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  // Même règle que login_screen : libérer controllers et FocusNode dans dispose().
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  bool _accountCreated = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final password = _passwordController.text;
    if (password.length < 8) {
      setState(
        () => _error = 'Le mot de passe doit contenir au moins 8 caractères.',
      );
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .signUp(
            email: _emailController.text.trim(),
            password: password,
            displayName: _nameController.text.trim(),
          );
      if (mounted) setState(() => _accountCreated = true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Inscription impossible. Réessayez.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      eyebrow: _accountCreated ? 'Presque là' : 'Bienvenue',
      title: _accountCreated ? 'Vérifiez votre boîte mail' : 'Rejoindre la famille',
      subtitle: _accountCreated
          ? 'Un dernier pas pour activer votre espace privé.'
          : 'Un espace privé pour vos souvenirs, vos nouvelles et vos mots.',
      illustration: 'assets/illustrations/sign-up_qamz.svg',
      footer: _accountCreated
          ? Text(
              'Pensez à regarder dans vos spams.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          : TextButton(
              // `go` et non `pop` : l'écran peut être ouvert directement par
              // URL (web) sans page précédente ; `pop` ferait alors échouer
              // le bouton « Déjà un compte ? ».
              onPressed: () => context.go('/login'),
              child: const Text('Déjà un compte ? Se connecter'),
            ),
      child: AnimatedSwitcher(
        duration: appMotion(context, const Duration(milliseconds: 320)),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: _accountCreated
            ? _buildConfirmation()
            : AutofillGroup(
                key: const ValueKey('form'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      onSubmitted: (_) => _emailFocus.requestFocus(),
                      decoration: const InputDecoration(
                        labelText: 'Votre prénom',
                        hintText: 'Camille',
                        prefixIcon: LivelyIcon(
                          icon: Icons.person_outline_rounded,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _emailController,
                      focusNode: _emailFocus,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      onSubmitted: (_) => _passwordFocus.requestFocus(),
                      decoration: const InputDecoration(
                        labelText: 'Adresse e-mail',
                        hintText: 'prenom@exemple.fr',
                        prefixIcon: LivelyIcon(
                          icon: Icons.mail_outline_rounded,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      onSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        helperText: '8 caractères minimum',
                        prefixIcon: const LivelyIcon(
                          icon: Icons.lock_outline_rounded,
                          size: 20,
                        ),
                        suffixIcon: IconButton(
                          tooltip:
                              _obscure ? 'Afficher le mot de passe' : 'Masquer',
                          icon: LivelyIcon(
                            icon: _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: appMotion(
                        context,
                        const Duration(milliseconds: 220),
                      ),
                      curve: Curves.easeOutCubic,
                      child: _error == null
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: _ErrorBanner(message: _error!),
                            ),
                    ),
                    const SizedBox(height: 22),
                    HoverShine(
                      // Pleine largeur explicite (voir login_screen.dart).
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _loading ? null : _submit,
                          child: AnimatedSwitcher(
                            duration: appMotion(
                              context,
                              const Duration(milliseconds: 180),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    key: ValueKey('loading'),
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Row(
                                    key: const ValueKey('label'),
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text('Créer mon compte'),
                                      const SizedBox(width: 8),
                                      LivelyIcon(
                                        icon: Icons.arrow_forward_rounded,
                                        size: 18,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onPrimary,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'En créant un compte, vous restez maître de qui rejoint '
                      'vos cercles. Aucune publicité, aucun partage extérieur.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildConfirmation() {
    final colors = Theme.of(context).colorScheme;
    final email = _emailController.text.trim();

    return Column(
      key: const ValueKey('confirmation'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Breathing(
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.secondaryContainer,
                    colors.secondary.withValues(alpha: 0.45),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.mark_email_read_outlined,
                size: 34,
                color: colors.onSecondaryContainer,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Un lien vient de partir',
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Ouvrez le message envoyé à',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              email.isEmpty ? 'votre adresse e-mail' : email,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Cliquez sur le lien de confirmation pour activer votre compte, '
          'puis revenez vous connecter.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.55,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.go('/login'),
          child: const Text('Retour à la connexion'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() {
            _accountCreated = false;
            _error = null;
          }),
          child: const Text('Utiliser une autre adresse'),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: colors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onErrorContainer,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
