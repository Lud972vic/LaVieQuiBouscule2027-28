import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_motion.dart';
import '../../ui/hover_shine.dart';
import '../../ui/lively_icon.dart';
import 'auth_controller.dart';
import 'auth_shell.dart';

/// Écran de connexion — email + mot de passe via Supabase Auth.
///
/// Déroulé : l'utilisateur remplit le formulaire → [_submit] appelle
/// `AuthController.signIn` → Supabase valide les identifiants → le stream
/// `authStateProvider` se met à jour → le routeur redirige automatiquement
/// vers '/' (pas besoin de navigation manuelle ici).
///
/// `mounted` est vérifié après chaque `await` : si l'utilisateur quitte
/// l'écran pendant la requête, on ne doit pas appeler `setState` sur un
/// widget détruit (crash Flutter classique).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Les TextEditingController doivent TOUJOURS être libérés dans dispose()
  // pour éviter les fuites mémoire — ne pas les supprimer.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  /// Envoie la connexion. `_loading` bloque le double-clic ; `_error`
  /// affiche le message renvoyé par Supabase (ex. « Invalid login credentials »).
  Future<void> _submit() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context)!.loginError);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> _forgotPassword() async {
    var email = _emailController.text.trim();
    final send = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.forgotPasswordTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context)!.forgotPasswordBody),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: email,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-mail'),
              onChanged: (value) => email = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              AppLocalizations.of(context)!.forgotPasswordSend,
            ),
          ),
        ],
      ),
    );
    if (send != true || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (!_emailPattern.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.forgotPasswordInvalidEmail)),
      );
      return;
    }
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: '${Uri.base.origin}/#/reset-password',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.forgotPasswordSent)),
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Envoi impossible.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AuthShell(
      eyebrow: l10n.loginEyebrow,
      title: l10n.loginTitle,
      subtitle: l10n.loginSubtitle,
      illustration: 'assets/illustrations/walking-together_2u0k.svg',
      footer: TextButton(
        onPressed: () => context.push('/signup'),
        child: Text(l10n.loginNoAccount),
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (_) => _passwordFocus.requestFocus(),
              decoration: InputDecoration(
                labelText: l10n.authEmailLabel,
                hintText: l10n.authEmailHint,
                prefixIcon: const LivelyIcon(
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
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l10n.authPasswordLabel,
                prefixIcon: const LivelyIcon(
                  icon: Icons.lock_outline_rounded,
                  size: 20,
                ),
                suffixIcon: IconButton(
                  tooltip: _obscure ? l10n.authShowPassword : l10n.authHidePassword,
                  icon: LivelyIcon(
                    icon: _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _loading ? null : _forgotPassword,
                child: Text(l10n.loginForgotPassword),
              ),
            ),
            AnimatedSize(
              duration: appMotion(context, const Duration(milliseconds: 220)),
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
              // Largeur explicite : le thème ne force plus le plein largeur
              // et `HoverShine` (Stack) donne des contraintes lâches à son
              // enfant. Sans ce `SizedBox`, le CTA rétrécirait au texte.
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
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Row(
                            key: const ValueKey('label'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(l10n.loginButton),
                              const SizedBox(width: 8),
                              LivelyIcon(
                                icon: Icons.arrow_forward_rounded,
                                size: 18,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.loginSecurity,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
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
