import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _code = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  bool _ready = false;
  bool _invalid = false;
  bool _done = false;
  bool _needMfa = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _consumeLink());
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _consumeLink() async {
    final client = Supabase.instance.client;
    try {
      final uri = Uri.base;
      final fragment = uri.fragment;
      String? code = uri.queryParameters['code'];
      if (code == null && fragment.contains('?')) {
        final query = fragment.substring(fragment.indexOf('?') + 1);
        code = Uri.splitQueryString(query)['code'];
      }
      if (code != null && code.isNotEmpty) {
        await client.auth.exchangeCodeForSession(code);
      } else if (fragment.contains('access_token=')) {
        final params = Uri.splitQueryString(
          fragment.substring(fragment.indexOf('access_token=')),
        );
        final refresh = params['refresh_token'];
        if (refresh != null && refresh.isNotEmpty) {
          await client.auth.setSession(refresh);
        }
      }
      if (!mounted) return;
      final hasSession = client.auth.currentSession != null;
      setState(() {
        _ready = hasSession;
        _invalid = !hasSession;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _ready = false;
          _invalid = true;
        });
      }
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final password = _password.text;
    if (password.length < 8) {
      setState(() => _error = l10n.resetPasswordTooShort);
      return;
    }
    if (password != _confirm.text) {
      setState(() => _error = l10n.resetPasswordMismatch);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: password),
      );
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        setState(() {
          _done = true;
          _busy = false;
        });
      }
    } on AuthException catch (e) {
      if (mounted) {
        final needsMfa = e.message.toLowerCase().contains('aal2') ||
            e.message.toLowerCase().contains('mfa');
        setState(() {
          _busy = false;
          _needMfa = needsMfa;
          _error = needsMfa
              ? 'Double authentification activée : saisissez le code TOTP '
                  'de votre application.'
              : e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Modification impossible.';
          _busy = false;
        });
      }
    }
  }

  Future<void> _saveWithMfa() async {
    final code = _code.text.trim();
    if (code.length < 6) {
      setState(() => _error = 'Code à 6 chiffres.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final client = Supabase.instance.client;
    try {
      final factors = await client.auth.mfa.listFactors();
      final totp = factors.totp
          .where((f) => f.status == FactorStatus.verified)
          .toList();
      if (totp.isEmpty) {
        throw const AuthException('Aucun facteur TOTP vérifié.');
      }
      final challenge = await client.auth.mfa.challenge(
        factorId: totp.first.id,
      );
      await client.auth.mfa.verify(
        factorId: totp.first.id,
        challengeId: challenge.id,
        code: code,
      );
      await client.auth.updateUser(
        UserAttributes(password: _password.text),
      );
      await client.auth.signOut();
      if (mounted) {
        setState(() {
          _done = true;
          _busy = false;
        });
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _busy = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Modification impossible.';
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SurfaceCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.resetPasswordTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      if (_done) ...[
                        Text(l10n.resetPasswordSuccess),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: () => context.go('/login'),
                          child: Text(l10n.resetPasswordBackToLogin),
                        ),
                      ] else if (_invalid) ...[
                        Text(
                          l10n.resetPasswordInvalidLink,
                          style: TextStyle(color: colors.error),
                        ),
                        const SizedBox(height: 18),
                        OutlinedButton(
                          onPressed: () => context.go('/login'),
                          child: Text(l10n.resetPasswordBackToLogin),
                        ),
                      ] else if (!_ready) ...[
                        const SizedBox(height: 20),
                        const Center(child: CircularProgressIndicator()),
                      ] else ...[
                        Text(l10n.resetPasswordIntro),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _password,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: l10n.resetPasswordNew,
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _confirm,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: l10n.resetPasswordConfirm,
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                          ),
                        ),
                        if (_needMfa) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: _code,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Code de double authentification',
                              prefixIcon: Icon(Icons.shield_outlined),
                            ),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _error!,
                            style: TextStyle(color: colors.error),
                          ),
                        ],
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: _busy
                              ? null
                              : (_needMfa ? _saveWithMfa : _save),
                          child: _busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _needMfa
                                      ? 'Valider le code'
                                      : l10n.resetPasswordSave,
                                ),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: () => context.go('/login'),
                          child: Text(l10n.resetPasswordBackToLogin),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
