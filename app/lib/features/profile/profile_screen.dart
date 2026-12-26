import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthException, UserAttributes;

import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../auth/auth_controller.dart';
import '../family/family_repository.dart';
import '../admin/admin_backup_screen.dart' show AdminBackupCard;
import '../admin/admin_security_screen.dart' show AdminSecurityCard;
import '../ai/ai_assistant_screen.dart' show AiAssistantCard;
import '../premium/premium_screen.dart' show PremiumCard;
import '../tours/guided_tour.dart';
import '../tours/tours_card.dart';
import 'language_card.dart';
import '../transmission/continuity_kit_card.dart';
import '../transmission/legacy_death_review_screen.dart' show LegacyAdminCard;
import '../transmission/legacy_admin_repository.dart' show isAdminProvider;
import '../transmission/trusted_contacts_card.dart';
import '../transmission/legacy_inbox_screen.dart' show LegacyInboxCard;
import '../transmission/legacy_messages_screen.dart' show LegacyMessagesCard;

/// Profil : identité et nom affiché (éditable, RLS = propriétaire seul).
///
/// Route : `/profile` (branche 5 du shell de navigation).
///
/// Fonctionnalités :
/// - éditer le nom affiché (`display_name` dans `profiles`, via
///   `FamilyRepository.updateDisplayName`) ;
/// - photo de profil : choix caméra/galerie, upload dans le bucket
///   `avatars` puis URL publique enregistrée (`_editAvatar` →
///   `uploadAvatar` + `updateAvatarUrl` dans family_repository.dart) ;
/// - se déconnecter (`AuthController.signOut` → le routeur renvoie
///   automatiquement vers /login).
///
/// ⚠️ `_initialName` sert à détecter si le nom a été modifié (`dirty`)
/// pour n'activer le bouton « Enregistrer » que si nécessaire.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _emailSaving = false;
  bool _loadFailed = false;
  bool _avatarBusy = false;
  String _displayName = '';
  String _initialName = '';
  String _initialEmail = '';
  String? _emailError;
  String? _avatarUrl;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await ref.read(familyRepositoryProvider).fetchProfile();
      if (!mounted) return;
      final email = ref.read(currentUserProvider)?.email ?? '';
      _nameController.text = profile.displayName;
      _emailController.text = email;
      setState(() {
        _displayName = profile.displayName;
        _initialName = profile.displayName;
        _initialEmail = email;
        _avatarUrl = profile.avatarUrl;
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
        SnackBar(content: Text(AppLocalizations.of(context)!.profileNameMissing)),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(familyRepositoryProvider).updateDisplayName(name);
      if (!mounted) return;
      ref.invalidate(displayNameProvider);
      setState(() {
        _displayName = name;
        _initialName = name;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.profileNameUpdated)),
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

  Future<void> _saveEmail() async {
    final email = _emailController.text.trim().toLowerCase();
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _emailError = 'Adresse e-mail invalide.');
      return;
    }
    if (email == _initialEmail.toLowerCase()) return;
    setState(() {
      _emailSaving = true;
      _emailError = null;
    });
    try {
      await ref
          .read(supabaseClientProvider)
          .auth
          .updateUser(UserAttributes(email: email));
      if (!mounted) return;
      setState(() => _initialEmail = email);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Demande enregistrée. Un e-mail de confirmation peut être '
            'nécessaire pour finaliser le changement d’adresse.',
          ),
        ),
      );
    } on AuthException catch (error) {
      if (mounted) setState(() => _emailError = error.message);
    } catch (_) {
      if (mounted) setState(() => _emailError = 'Modification impossible.');
    } finally {
      if (mounted) setState(() => _emailSaving = false);
    }
  }

  // ---------- Photo de profil ----------

  static const _avatarMimes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'heic': 'image/heic',
    'gif': 'image/gif',
  };

  /// Propose de prendre ou importer une photo, ou de la retirer.
  /// Flux : bottom sheet (choix source) → ImagePicker → upload Storage
  /// → mise à jour de `avatar_url` en base → invalidation du provider
  /// pour que le nouvel avatar apparaisse partout (chat, cercles…).
  Future<void> _editAvatar() async {
    if (_avatarBusy) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;
        Widget tile(IconData icon, String label, String value, {bool danger = false}) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            leading: Icon(
              icon,
              color: danger ? colors.error : colors.primary,
            ),
            title: Text(
              label,
              style: danger
                  ? TextStyle(color: colors.error)
                  : null,
            ),
            onTap: () => Navigator.pop(sheetContext, value),
          );
        }

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SheetHandle(),
                Text(
                  'Votre photo de profil',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Elle sera visible par les membres de vos cercles.',
                  style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                tile(
                  Icons.photo_camera_outlined,
                  'Prendre une photo',
                  'camera',
                ),
                tile(
                  Icons.photo_library_outlined,
                  'Choisir dans la galerie',
                  'gallery',
                ),
                if (_avatarUrl != null) ...[
                  const SizedBox(height: 6),
                  tile(
                    Icons.person_off_outlined,
                    'Supprimer la photo',
                    'remove',
                    danger: true,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
    if (action == null || !mounted) return;

    if (action == 'remove') {
      await _removeAvatar();
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: action == 'camera' ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 88,
    );
    if (picked == null || !mounted) return;

    setState(() => _avatarBusy = true);
    try {
      final bytes = await picked.readAsBytes();
      final ext = picked.name.contains('.')
          ? picked.name.split('.').last.toLowerCase()
          : 'jpg';
      final mime = _avatarMimes[ext] ?? 'image/jpeg';

      final url = await ref
          .read(familyRepositoryProvider)
          .uploadAvatar(bytes: bytes, extension: ext, mimeType: mime);
      await ref.read(familyRepositoryProvider).updateAvatarUrl(url);
      if (!mounted) return;
      ref.invalidate(profileAvatarUrlProvider);
      setState(() => _avatarUrl = url);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.profileAvatarUpdated)),
      );
    } catch (e) {
      debugPrint('Upload avatar impossible : $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Envoi de la photo impossible : $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _avatarBusy = false);
    }
  }

  Future<void> _removeAvatar() async {
    setState(() => _avatarBusy = true);
    try {
      await ref.read(familyRepositoryProvider).updateAvatarUrl(null);
      if (!mounted) return;
      ref.invalidate(profileAvatarUrlProvider);
      setState(() => _avatarUrl = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.profileAvatarRemoved)),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    } finally {
      if (mounted) setState(() => _avatarBusy = false);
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
        title: Text(AppLocalizations.of(context)!.profileSignOutTitle),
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
            child: Text(AppLocalizations.of(context)!.profileSignOut),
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
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final colors = Theme.of(context).colorScheme;
    final isAdmin = ref.watch(isAdminProvider).value ?? false;
    final l10n = AppLocalizations.of(context)!;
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
                      child: TourAnchor(
                        id: 'profile_header',
                        child: _ProfileHero(
                        name: avatarName,
                        email: user?.email ?? '',
                        avatarUrl: _avatarUrl,
                        avatarBusy: _avatarBusy,
                        onEditAvatar: _editAvatar,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const FadeSlideIn(
                      delay: Duration(milliseconds: 60),
                      child: TourAnchor(
                        id: 'profile_inbox',
                        child: LegacyInboxCard(),
                      ),
                    ),
                    const SizedBox(height: 26),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 70),
                      child: SectionHeader(
                        eyebrow: l10n.profileIdentityEyebrow,
                        title: l10n.profileIdentityTitle,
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
                              decoration: InputDecoration(
                                labelText: l10n.profileDisplayNameLabel,
                                hintText: l10n.profileDisplayNameHint,
                                prefixIcon: const Icon(
                                  Icons.badge_outlined,
                                ),
                              ),
                            ),
                            if (_loadFailed) ...[
                              const SizedBox(height: 10),
                              Text(
                                AppLocalizations.of(context)!.profileNameLoadError,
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
                                    : Text(
                                        l10n.profileSave,
                                        key: const ValueKey('idle'),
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
                      child: SectionHeader(
                        eyebrow: l10n.profileAccountEyebrow,
                        title: l10n.profileAccountTitle,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 200),
                      child: SurfaceCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              onChanged: (_) =>
                                  setState(() => _emailError = null),
                              decoration: InputDecoration(
                                labelText: l10n.profileAccountTitle,
                                prefixIcon: const Icon(
                                  Icons.mail_outline_rounded,
                                ),
                                errorText: _emailError,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.profileEmailPrivate,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: _emailSaving ||
                                      _emailController.text
                                              .trim()
                                              .toLowerCase() ==
                                          _initialEmail.toLowerCase()
                                  ? null
                                  : _saveEmail,
                              child: _emailSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Enregistrer l’adresse'),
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
                    const SizedBox(height: 26),
                    TourAnchor(
                      id: 'profile_groups',
                      child: Column(
                        children: [
                          _ProfileGroup(
                            icon: Icons.family_restroom_rounded,
                            title: l10n.profileGroupTransmission,
                            subtitle: l10n.profileGroupTransmissionSubtitle,
                            children: const [
                              TrustedContactsCard(),
                              SizedBox(height: 12),
                              ContinuityKitCard(),
                              SizedBox(height: 12),
                              LegacyMessagesCard(),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _ProfileGroup(
                            icon: Icons.tune_rounded,
                            title: l10n.profileGroupPreferences,
                            subtitle: l10n.profileGroupPreferencesSubtitle,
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
                          if (isAdmin) ...[
                            const SizedBox(height: 12),
                            _ProfileGroup(
                              icon: Icons.admin_panel_settings_outlined,
                              title: l10n.profileGroupAdmin,
                              subtitle: l10n.profileGroupAdminSubtitle,
                              children: const [
                                LegacyAdminCard(),
                                SizedBox(height: 12),
                                AdminSecurityCard(),
                                SizedBox(height: 12),
                                AdminBackupCard(),
                              ],
                            ),
                          ],
                        ],
                      ),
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
                        label: Text(l10n.profileLogout),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ProfileGroup extends StatelessWidget {
  const _ProfileGroup({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          maintainState: true,
          tilePadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: colors.onPrimaryContainer),
          ),
          title: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          children: children,
        ),
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.avatarBusy,
    required this.onEditAvatar,
  });

  final String name;
  final String email;
  final String? avatarUrl;
  final bool avatarBusy;
  final VoidCallback onEditAvatar;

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
            Color(0xFF3D4F3D),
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
              StatusPill(
                label: AppLocalizations.of(context)!.profilePrivateAccount,
                icon: Icons.lock_outline_rounded,
                tone: PillTone.onDark,
              ),
            ],
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  UserAvatar(
                    name: name,
                    imageUrl: avatarUrl,
                    size: 74,
                    onDark: true,
                    circular: true,
                  ),
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Material(
                      color: AppColors.terracotta,
                      shape: const CircleBorder(),
                      elevation: 3,
                      shadowColor: AppColors.greenDeep.withValues(alpha: 0.4),
                      child: Semantics(
                        button: true,
                        label: 'Changer la photo de profil',
                        child: InkWell(
                          onTap: avatarBusy ? null : onEditAvatar,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 30,
                            height: 30,
                            child: avatarBusy
                                ? const Padding(
                                    padding: EdgeInsets.all(7),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.photo_camera_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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
            AppLocalizations.of(context)!.profileHeroSubtitle,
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
                  AppLocalizations.of(context)!.profilePrivacyTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context)!.profilePrivacyBody,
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
