/// Coquille de navigation de l'application (barre du bas + rail desktop).
///
/// C'est le widget qui entoure les 5 écrans principaux (Accueil, Cercles,
/// Discussions, Notifications, Profil). Le routeur ([StatefulShellRoute])
/// garde chaque onglet « vivant » : quand tu changes d'onglet puis reviens,
/// la page est là où tu l'avais laissée (scroll conservé, etc.).
///
/// Deux présentations selon la largeur de l'écran :
/// - mobile (< 1000 px) : `NavigationBar` en bas de l'écran ;
/// - desktop (≥ 1000 px) : rail latéral `_DesktopRail` de 244 px.
///
/// Les badges de messages/notifications non lus sont alimentés par
/// [navUnreadMessagesProvider] et `unreadNotificationsCountProvider`.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/family/family_repository.dart';
import '../features/family/invitations_screen.dart';
import '../features/messaging/messaging_repository.dart';
import '../l10n/app_localizations.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/beta/beta_ribbon.dart';
import '../features/tours/guided_tour.dart';
import '../features/transmission/legacy_admin_repository.dart';
import '../features/transmission/legacy_messages_repository.dart';
import '../theme/app_theme.dart';
import 'app_motion.dart';
import 'brand.dart';
import 'lively_icon.dart';

/// Total des messages non lus, tous salons confondus.
final navUnreadMessagesProvider = FutureProvider.autoDispose<int>((ref) async {
  final conversations = await ref
      .watch(messagingRepositoryProvider)
      .fetchConversations();
  return conversations.fold<int>(0, (sum, c) => sum + c.unreadCount);
});

class _Destination {
  const _Destination({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  String labelFor(AppLocalizations l10n) => switch (path) {
    '/' => l10n.navHome,
    '/circles' => l10n.navCircles,
    '/invitations' => l10n.navInvitations,
    '/invite' => l10n.navInvite,
    '/conversations' => l10n.navDiscussions,
    '/notifications' => l10n.navNotifications,
    '/profile' => l10n.navProfile,
    '/admin' => l10n.navAdmin,
    _ => label,
  };
}

const _destinations = <_Destination>[
  _Destination(
    path: '/',
    label: 'Accueil',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  _Destination(
    path: '/circles',
    label: 'Cercles',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups_rounded,
  ),
  _Destination(
    path: '/invitations',
    label: 'Invitations',
    icon: Icons.mail_outline_rounded,
    selectedIcon: Icons.mail_rounded,
  ),
  _Destination(
    path: '/invite',
    label: 'Inviter',
    icon: Icons.person_add_alt_1_outlined,
    selectedIcon: Icons.person_add_alt_1_rounded,
  ),
  _Destination(
    path: '/conversations',
    label: 'Discussions',
    icon: Icons.forum_outlined,
    selectedIcon: Icons.forum_rounded,
  ),
  _Destination(
    path: '/notifications',
    label: 'Notifications',
    icon: Icons.notifications_none_rounded,
    selectedIcon: Icons.notifications_rounded,
  ),
  _Destination(
    path: '/profile',
    label: 'Profil',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
  ),
];

const _adminDestination = _Destination(
  path: '/admin',
  label: 'Admin',
  icon: Icons.admin_panel_settings_outlined,
  selectedIcon: Icons.admin_panel_settings_rounded,
);

String? _firstName(String? displayName) {
  final name = displayName?.trim();
  if (name == null || name.isEmpty) return null;
  final first = name.split(RegExp(r'\s+')).first;
  return '${first.characters.first.toUpperCase()}'
      '${first.substring(1).toLowerCase()}';
}

String _navLabel(
  BuildContext context,
  _Destination destination, {
  String? firstName,
}) {
  final label = destination.labelFor(AppLocalizations.of(context)!);
  if (destination.path == '/profile' &&
      firstName != null &&
      firstName.isNotEmpty) {
    return firstName;
  }
  return label;
}

/// Navigation persistante : barre basse sur mobile, rail sur desktop.
/// Les pages principales vivent dans un [StatefulShellRoute] : leur
/// état de défilement est conservé en changeant d'onglet. Le chat et
/// les écrans d'authentification restent hors coque, pleine hauteur.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell, required this.path});

  final StatefulNavigationShell shell;
  final String path;

  void _goTo(BuildContext context, int index) {
    shell.goBranch(
      index,
      // Retouche sur l'onglet actif : retour à la racine de la branche.
      initialLocation: index == shell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Une ouverture de l'application vaut signal d'activité : les rappels
    // 30/60/90 jours repartent de zéro (D-56).
    ref.watch(legacyActivityTouchProvider);
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final index = shell.currentIndex;
    final unreadMessages = ref.watch(navUnreadMessagesProvider).value ?? 0;
    final unreadNotifications =
        ref.watch(unreadNotificationsCountProvider).value ?? 0;
    final pendingInvitations =
        ref.watch(pendingInvitationsProvider).value?.length ?? 0;
    final isAdmin = ref.watch(isAdminProvider).value ?? false;
    final firstName = _firstName(ref.watch(displayNameProvider).value);
    final destinations = [..._destinations, if (isAdmin) _adminDestination];

    if (wide) {
      return GuidedTourHost(
        path: path,
        child: Scaffold(
          body: Column(
            children: [
              const BetaRibbon(),
              Expanded(
                child: Row(
                  children: [
                    _DesktopRail(
                      selectedIndex: index,
                      unreadMessages: unreadMessages,
                      unreadNotifications: unreadNotifications,
                      pendingInvitations: pendingInvitations,
                      isAdmin: isAdmin,
                      firstName: firstName,
                      onSelect: (i) => _goTo(context, i),
                    ),
                    Expanded(child: shell),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GuidedTourHost(
      path: path,
      child: Scaffold(
        body: Column(
          children: [
            const BetaRibbon(),
            Expanded(child: shell),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant
                    .withValues(alpha: 0.55),
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (value) {
              if (value == _destinations.length) {
                context.push('/admin');
                return;
              }
              _goTo(context, value);
            },
            height: 70,
            backgroundColor: Theme.of(context)
                .colorScheme
                .surfaceContainerLowest,
            surfaceTintColor: Colors.transparent,
            indicatorColor: Theme.of(context).colorScheme.primaryContainer,
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            destinations: [
              for (var i = 0; i < destinations.length; i++)
                NavigationDestination(
                  icon: _NavIcon(
                    icon: destinations[i].icon,
                    selected: i == index,
                    count: switch (i) {
                      2 => pendingInvitations,
                      4 => unreadMessages,
                      5 => unreadNotifications,
                      _ => 0,
                    },
                  ),
                  selectedIcon: _NavIcon(
                    icon: destinations[i].selectedIcon,
                    selected: i == index,
                    count: switch (i) {
                      2 => pendingInvitations,
                      4 => unreadMessages,
                      5 => unreadNotifications,
                      _ => 0,
                    },
                  ),
                  label: _navLabel(
                    context,
                    destinations[i],
                    firstName: firstName,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.icon,
    required this.count,
    this.selected = false,
  });

  final IconData icon;
  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 1, end: selected ? 1.14 : 1),
          duration: appMotion(context, const Duration(milliseconds: 220)),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: LivelyIcon(icon: icon, size: 23),
        ),
        if (count > 0)
          Positioned(
            top: -5,
            right: -8,
            // Badge décoratif : ne pas bloquer le tap de la destination.
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                key: ValueKey(count),
                tween: Tween(begin: 0.65, end: 1),
                duration: appMotion(context, const Duration(milliseconds: 260)),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  constraints: const BoxConstraints(minWidth: 17),
                  decoration: BoxDecoration(
                    color: AppColors.terracottaInk,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerLowest,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    count > 9 ? '9+' : '$count',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DesktopRail extends StatelessWidget {
  const _DesktopRail({
    required this.selectedIndex,
    required this.unreadMessages,
    required this.unreadNotifications,
    required this.pendingInvitations,
    required this.isAdmin,
    required this.firstName,
    required this.onSelect,
  });

  final int selectedIndex;
  final int unreadMessages;
  final int unreadNotifications;
  final int pendingInvitations;
  final bool isAdmin;
  final String? firstName;
  final void Function(int index) onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 244,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        border: Border(
          right: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
      ),
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrandWordmark(
                markSize: 40,
                showTagline: true,
                onTap: () => context.go('/'),
              ),
              const SizedBox(height: 30),
              Text(
                'NAVIGATION',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.secondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < _destinations.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: _RailTile(
                    destination: _destinations[i],
                    selected: i == selectedIndex,
                    firstName: firstName,
                    count: switch (i) {
                      2 => pendingInvitations,
                      4 => unreadMessages,
                      5 => unreadNotifications,
                      _ => 0,
                    },
                    onTap: () => onSelect(i),
                  ),
                ),
              const SizedBox(height: 10),
              Divider(
                height: 1,
                color: colors.outlineVariant.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 10),
              _RailSubLink(
                icon: Icons.mark_email_unread_outlined,
                title: 'Transmission',
                subtitle: 'Contacts, kit et messages pour demain',
                onTap: () => context.go('/transmission'),
              ),
              const SizedBox(height: 4),
              _RailSubLink(
                icon: Icons.tune_rounded,
                title: 'Préférences',
                subtitle: 'Compte, Premium, langue',
                onTap: () => context.go('/preferences'),
              ),
              const SizedBox(height: 10),
              if (isAdmin)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: _RailTile(
                    destination: _adminDestination,
                    selected: false,
                    count: 0,
                    onTap: () => context.push('/admin'),
                  ),
                ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colors.primaryContainer.withValues(alpha: 0.7),
                      colors.surfaceContainerLow,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.10),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context)!.shellPrivacyTitle,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      AppLocalizations.of(context)!.shellPrivacyBody,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailSubLink extends StatelessWidget {
  const _RailSubLink({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          child: Row(
            children: [
              Icon(icon, size: 20, color: colors.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.outline),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colors.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailTile extends StatelessWidget {
  const _RailTile({
    required this.destination,
    required this.selected,
    required this.count,
    required this.onTap,
    this.firstName,
  });

  final _Destination destination;
  final bool selected;
  final int count;
  final VoidCallback onTap;
  final String? firstName;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.onPrimary : colors.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(15),
      child: AnimatedContainer(
        duration: appMotion(context, const Duration(milliseconds: 220)),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primary,
                    colors.primary.withValues(alpha: 0.88),
                  ],
                )
              : null,
          color: selected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1, end: selected ? 1.12 : 1),
                  duration: appMotion(
                    context,
                    const Duration(milliseconds: 220),
                  ),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Icon(
                    selected ? destination.selectedIcon : destination.icon,
                    size: 21,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _navLabel(context, destination, firstName: firstName),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                if (count > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? colors.onPrimary.withValues(alpha: 0.16)
                          : colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: AnimatedSwitcher(
                      duration: appMotion(
                        context,
                        const Duration(milliseconds: 220),
                      ),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        key: ValueKey(count),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: selected
                              ? colors.onPrimary
                              : colors.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
