import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../beta/beta_banner.dart';
import '../demo/demo_tools_card.dart';
import '../family/family_repository.dart';
import '../family/invitations_screen.dart';
import '../notifications/notifications_screen.dart';
import '../onboarding/onboarding_intro.dart';
import '../premium/premium_read_only_banner.dart';
import '../tours/guided_tour.dart';
import '../transmission/legacy_admin_repository.dart';

/// Écran d'accueil : tableau de bord chaleureux de la famille.
///
/// Route : `/` (branche 1 du shell de navigation — c'est le point
/// d'atterrissage après connexion, voir la redirection du routeur).
///
/// Ce fichier est un AGREGATEUR : il ne fait aucune requête lui-même,
/// il assemble les providers des autres modules pour afficher :
/// - la salutation + avatar ([displayNameProvider], [profileAvatarUrlProvider],
///   [currentUserProvider]) ;
/// - les compteurs : cercles, invitations en attente, notifications non lues ;
/// - 5 tuiles de navigation vers les autres écrans.
///
/// Si un compteur semble faux, le problème vient du provider correspondant
/// (family_repository.dart ou notifications_screen.dart), pas d'ici.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(displayNameProvider);
    ref.invalidate(profileAvatarUrlProvider);
    ref.invalidate(myCirclesProvider);
    ref.invalidate(pendingInvitationsProvider);
    ref.invalidate(unreadNotificationsCountProvider);
    await Future<void>.delayed(const Duration(milliseconds: 420));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final l10n = AppLocalizations.of(context)!;
    final displayName = ref.watch(displayNameProvider).value;
    final avatarUrl = ref.watch(profileAvatarUrlProvider).value;
    final circlesAsync = ref.watch(myCirclesProvider);
    final circleCount = circlesAsync.value?.length ?? 0;
    final pendingCount =
        ref.watch(pendingInvitationsProvider).value?.length ?? 0;
    final unreadNotifs = ref.watch(unreadNotificationsCountProvider).value ?? 0;

    final firstName = _firstName(displayName, user?.email);
    final now = DateTime.now();

    return OnboardingGate(
      child: Scaffold(
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: () => _refresh(ref),
            edgeOffset: 10,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 34),
              children: [
                FadeSlideIn(
                  child: TourAnchor(
                    id: 'home_header',
                    child: _HeroHeader(
                    firstName: firstName,
                    avatarUrl: avatarUrl,
                    greeting: now.hour >= 18 ? l10n.homeGoodEvening : l10n.homeGoodMorning,
                    circleCount: circleCount,
                    pendingCount: pendingCount,
                    unreadCount: unreadNotifs,
                    // `go` et non `push` : ces pages sont des branches du
                    // shell de navigation. Les empiler créerait une seconde
                    // coquille (navbar) par-dessus la première.
                    onNotifications: () => context.go('/notifications'),
                    onProfile: () => context.go('/profile'),
                    onSearch: () => context.push('/search'),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const PremiumReadOnlyBanner(),
                const SizedBox(height: 12),
                const BetaBanner(),
                if (circlesAsync.hasValue && circleCount == 0) ...[
                  const SizedBox(height: 18),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 90),
                    child: _FirstCircleCard(
                      onTap: () => context.go('/circles'),
                    ),
                  ),
                ],
                const SizedBox(height: 26),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 120),
                  child: SectionHeader(
                    eyebrow: l10n.homeEyebrow,
                    title: l10n.homeSectionTitle,
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 680;
                    final tiles = <Widget>[
                      _DashboardTile(
                        icon: Icons.groups_outlined,
                        gradient: const [
                          AppColors.terracotta,
                          AppColors.terracottaInk,
                        ],
                        title: l10n.homeMyCircles,
                        subtitle: circleCount == 0
                            ? l10n.homeCreateFirstCircle
                            : l10n.homeMyCirclesSubtitle(circleCount),
                        badge: pendingCount > 0
                            ? '$pendingCount invitation${pendingCount > 1 ? 's' : ''}'
                            : null,
                        onTap: () => context.go('/circles'),
                      ),
                      _DashboardTile(
                        icon: Icons.forum_outlined,
                        gradient: const [
                          Color(0xFF3E6B5F),
                          AppColors.greenDeep,
                        ],
                        title: l10n.homeDiscussions,
                        subtitle: l10n.homeDiscussionsSubtitle,
                        onTap: () => context.go('/conversations'),
                      ),
                      _DashboardTile(
                        icon: Icons.mail_outline_rounded,
                        gradient: const [
                          AppColors.sage,
                          Color(0xFFA9C0AB),
                        ],
                        title: l10n.homeInvitations,
                        subtitle: pendingCount > 0
                            ? l10n.homeInvitationsPending(pendingCount)
                            : l10n.homeNoInvitations,
                        badge: pendingCount > 0 ? '$pendingCount' : null,
                        onTap: () => context.go('/invitations'),
                      ),
                      _DashboardTile(
                        icon: Icons.notifications_outlined,
                        gradient: const [
                          AppColors.terracottaSoft,
                          AppColors.terracotta,
                        ],
                        title: l10n.homeNotifications,
                        subtitle: unreadNotifs > 0
                            ? l10n.homeNewCount(unreadNotifs)
                            : l10n.homeAllUpToDate,
                        badge: unreadNotifs > 0 ? '$unreadNotifs' : null,
                        onTap: () => context.go('/notifications'),
                      ),
                      _DashboardTile(
                        icon: Icons.person_outline_rounded,
                        gradient: const [
                          Color(0xFF7C8F85),
                          AppColors.green,
                        ],
                        title: l10n.homeMyProfile,
                        subtitle: l10n.homeMyProfileSubtitle,
                        onTap: () => context.go('/profile'),
                      ),
                    ];

                    if (!wide) {
                      return Column(
                        children: [
                          for (var i = 0; i < tiles.length; i++) ...[
                            FadeSlideIn(
                              delay: Duration(milliseconds: 160 + i * 55),
                              child: tiles[i],
                            ),
                            if (i != tiles.length - 1)
                              const SizedBox(height: 12),
                          ],
                        ],
                      );
                    }

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (var i = 0; i < tiles.length; i++)
                          SizedBox(
                            width: (constraints.maxWidth - 12) / 2,
                            child: FadeSlideIn(
                              delay: Duration(milliseconds: 160 + i * 55),
                              child: tiles[i],
                            ),
                          ),
                      ],
                    );
                  },
                ),
                if (ref.watch(isAdminProvider).value ?? false) ...[
                  const SizedBox(height: 22),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 460),
                    child: const TourAnchor(
                      id: 'home_demo',
                      child: DemoToolsCard(),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 480),
                  child: const _PrivacyNote(),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  static String _firstName(String? displayName, String? email) {
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty) {
      return _titleCase(name.split(RegExp(r'\s+')).first);
    }
    final local = email?.split('@').first.replaceAll(RegExp(r'[._-]+'), ' ');
    if (local == null || local.trim().isEmpty) return 'à vous';
    return _titleCase(local.trim().split(RegExp(r'\s+')).first);
  }

  static String _titleCase(String value) {
    if (value.isEmpty) return value;
    return '${value.characters.first.toUpperCase()}'
        '${value.substring(1).toLowerCase()}';
  }

}

class _LiveDateLabel extends StatefulWidget {
  const _LiveDateLabel();

  @override
  State<_LiveDateLabel> createState() => _LiveDateLabelState();
}

class _LiveDateLabelState extends State<_LiveDateLabel> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _dateLabel() {
    final isEnglish =
        Localizations.localeOf(context).languageCode == 'en';
    const daysFr = [
      'lundi',
      'mardi',
      'mercredi',
      'jeudi',
      'vendredi',
      'samedi',
      'dimanche',
    ];
    const monthsFr = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];
    const daysEn = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const monthsEn = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final days = isEnglish ? daysEn : daysFr;
    final months = isEnglish ? monthsEn : monthsFr;
    return '${days[_now.weekday - 1]} ${_now.day} '
        '${months[_now.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final time = '${_now.hour.toString().padLeft(2, '0')}:'
        '${_now.minute.toString().padLeft(2, '0')}';
    return Text(
      '${_dateLabel().toUpperCase()} · $time',
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: AppColors.terracottaSoft,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.8,
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.firstName,
    required this.avatarUrl,
    required this.greeting,
    required this.circleCount,
    required this.pendingCount,
    required this.unreadCount,
    required this.onNotifications,
    required this.onProfile,
    required this.onSearch,
  });

  final String firstName;
  final String? avatarUrl;
  final String greeting;
  final int circleCount;
  final int pendingCount;
  final int unreadCount;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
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
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenDeep.withValues(alpha: 0.24),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Positioned(
              top: -70,
              right: -40,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.terracotta.withValues(alpha: 0.32),
                      AppColors.terracotta.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -50,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.sage.withValues(alpha: 0.16),
                      AppColors.sage.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: -22,
              top: 58,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.10,
                  child: SvgPicture.asset(
                    'assets/illustrations/walking-together_2u0k.svg',
                    height: 190,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: BrandWordmark(
                          onDark: true,
                          markSize: 38,
                          showTagline: true,
                          showLabels:
                              MediaQuery.sizeOf(context).width >= 480,
                        ),
                      ),
                      TourAnchor(
                        id: 'home_search',
                        child: _HeroIconButton(
                        icon: Icons.search_rounded,
                        tooltip: 'Rechercher',
                        onTap: onSearch,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _HeroIconButton(
                        icon: Icons.notifications_outlined,
                        tooltip: 'Notifications',
                        badgeCount: unreadCount,
                        onTap: onNotifications,
                      ),
                      const SizedBox(width: 8),
                      PressableScale(
                        onTap: onProfile,
                        borderRadius: BorderRadius.circular(14),
                        semanticLabel: 'Ouvrir mon profil',
                        child: UserAvatar(
                          name: firstName,
                          imageUrl: avatarUrl,
                          size: 42,
                          onDark: true,
                          circular: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const _LiveDateLabel(),
                  const SizedBox(height: 8),
                  Text(
                    '$greeting, $firstName',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppColors.ivoryStrong,
                      fontSize: 34,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.homeHeroSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.ivoryStrong.withValues(alpha: 0.68),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    child: Row(
                      children: [
                        _HeroStat(
                          value: circleCount,
                          label: circleCount > 1 ? 'Cercles' : 'Cercle',
                        ),
                        _HeroDivider(),
                        _HeroStat(
                          value: pendingCount,
                          label: pendingCount > 1
                              ? 'Invitations'
                              : 'Invitation',
                          accent: pendingCount > 0,
                        ),
                        _HeroDivider(),
                        _HeroStat(
                          value: unreadCount,
                          label: unreadCount > 1 ? 'Non lues' : 'Non lue',
                          accent: unreadCount > 0,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.value,
    required this.label,
    this.accent = false,
  });

  final int value;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          AnimatedCount(
            value: value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: accent ? AppColors.terracottaSoft : AppColors.ivoryStrong,
              fontSize: 25,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.ivoryStrong.withValues(alpha: 0.55),
              fontSize: 9.5,
              letterSpacing: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      color: Colors.white.withValues(alpha: 0.12),
    );
  }
}

class _HeroIconButton extends StatelessWidget {
  const _HeroIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: tooltip,
          onPressed: onTap,
          icon: Icon(icon, size: 21),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.09),
            foregroundColor: AppColors.ivoryStrong,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
            minimumSize: const Size(42, 42),
          ),
        ),
        if (badgeCount > 0)
          Positioned(
            top: -2,
            right: -2,
            // Le badge est purement décoratif : sans IgnorePointer, cette
            // pastille au-dessus de l'IconButton avalerait les taps dans
            // son petit coin.
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                constraints: const BoxConstraints(minWidth: 18),
                decoration: BoxDecoration(
                  color: AppColors.terracottaInk,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.greenDeep,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  badgeCount > 9 ? '9+' : '$badgeCount',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FirstCircleCard extends StatelessWidget {
  const _FirstCircleCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      semanticLabel: AppLocalizations.of(context)!.homeCreateFirstCircle,
      child: SurfaceCard(
        padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
        child: Row(
          children: [
            Container(
              width: 74,
              height: 74,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: SvgPicture.asset(
                'assets/illustrations/houses_owky.svg',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Votre premier cercle',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Réunissez vos proches dans un espace privé, '
                    'à vous.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Créer un cercle',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.secondary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: colors.secondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({
    required this.icon,
    required this.gradient,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final List<Color> gradient;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      semanticLabel: title,
      child: SurfaceCard(
        padding: const EdgeInsets.all(16),
        radius: 22,
        child: Row(
          children: [
            GradientIcon(icon: icon, gradient: gradient, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    badge ?? subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: badge != null
                          ? colors.secondary
                          : colors.onSurfaceVariant,
                      fontWeight: badge != null
                          ? FontWeight.w600
                          : FontWeight.normal,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, size: 20, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homePrivacyTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.homePrivacyBody,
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
