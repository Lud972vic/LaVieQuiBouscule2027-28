import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../auth/auth_controller.dart';
import '../family/family_repository.dart';

/// Profil : identité et nom affiché (éditable, RLS = propriétaire seul).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _loadFailed = false;
  String _displayName = '';
  String _initialName = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final name = await ref.read(familyRepositoryProvider).fetchDisplayName();
      if (!mounted) return;
      _nameController.text = name;
      setState(() {
        _displayName = name;
        _initialName = name;
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisissez un nom à afficher.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(familyRepositoryProvider).updateDisplayName(name);
      ref.invalidate(displayNameProvider);
      if (!mounted) return;
      setState(() {
        _displayName = name;
        _initialName = name;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Votre nom est à jour.')),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enregistrement impossible.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.logout_rounded,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: const Text('Se déconnecter ?'),
        content: const Text(
          'Vous devrez saisir votre adresse e-mail et votre mot de passe '
          'pour retrouver vos cercles.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await ref.read(authControllerProvider.notifier).signOut();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final colors = Theme.of(context).colorScheme;
    final avatarName = _displayName.trim().isEmpty
        ? (user?.email ?? '?')
        : _displayName.trim();
    final dirty = _nameController.text.trim() != _initialName;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(),
        ),
        leadingWidth: 64,
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: _loading
              ? const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
                  child: SkeletonList(count: 3, height: 90, padding: EdgeInsets.zero),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                  children: [
                    FadeSlideIn(
                      child: _ProfileHero(
                        name: avatarName,
                        email: user?.email ?? '',
                      ),
                    ),
                    const SizedBox(height: 26),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 70),
                      child: const SectionHeader(
                        eyebrow: 'Votre identité',
                        title: 'Comment vous appelle-t-on ?',
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 110),
                      child: SurfaceCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.done,
                              onChanged: (value) =>
                                  setState(() => _displayName = value),
                              onSubmitted: (_) => _save(),
                              decoration: const InputDecoration(
                                labelText: 'Nom affiché',
                                hintText: 'Le prénom que voient vos proches',
                                prefixIcon: Icon(
                                  Icons.badge_outlined,
                                ),
                              ),
                            ),
                            if (_loadFailed) ...[
                              const SizedBox(height: 10),
                              Text(
                                'Votre nom n’a pas pu être chargé. '
                                'Vous pouvez le saisir à nouveau.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.error),
                              ),
                            ],
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _saving || !dirty ? null : _save,
                              child: AnimatedSwitcher(
                                duration: appMotion(
                                  context,
                                  const Duration(milliseconds: 180),
                                ),
                                child: _saving
                                    ? const SizedBox(
                                        key: ValueKey('saving'),
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
                                        'Enregistrer',
                                        key: ValueKey('idle'),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
                      child: const SectionHeader(
                        eyebrow: 'Votre compte',
                        title: 'Adresse de connexion',
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 200),
                      child: SurfaceCard(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.mail_outline_rounded,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.email ?? 'Adresse inconnue',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Visible uniquement par vous',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 18,
                              color: colors.outline,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 240),
                      child: _PrivacyCard(),
                    ),
                    const SizedBox(height: 28),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 280),
                      child: OutlinedButton.icon(
                        onPressed: _signOut,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(
                            color: colors.error.withValues(alpha: 0.28),
                          ),
                        ),
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text('Se déconnecter'),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.greenDeep,
            AppColors.green,
            Color(0xFF31594E),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenDeep.withValues(alpha: 0.2),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: BrandWordmark(
                  onDark: true,
                  markSize: 38,
                  showTagline: true,
                ),
              ),
              const StatusPill(
                label: 'Compte privé',
                icon: Icons.lock_outline_rounded,
                tone: PillTone.onDark,
              ),
            ],
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              InitialsAvatar(name: name, size: 74, onDark: true),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: AppColors.ivoryStrong),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      email,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.ivoryStrong.withValues(alpha: 0.65),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Votre présence rassure, vos mots font du bien. '
            'Merci de faire vivre ce cercle.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.ivoryStrong.withValues(alpha: 0.62),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.primary.withValues(alpha: 0.10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, size: 21, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vos données restent les vôtres',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Aucune publicité, aucun revendeur. Vos informations '
                  'servent uniquement à faire vivre vos cercles familiaux.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
