import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../theme/app_theme.dart';
import '../auth/auth_controller.dart';
import '../family/invitations_screen.dart';
import '../notifications/notifications_screen.dart';

/// Écran d'accueil : accès au profil, aux cercles et aux invitations.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final pendingCount =
        ref.watch(pendingInvitationsProvider).value?.length ?? 0;
    final unreadNotifs =
        ref.watch(unreadNotificationsCountProvider).value ?? 0;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // En-tête éditorial
            Container(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
              decoration: const BoxDecoration(
                color: AppColors.ivoryStrong,
                border: Border(
                  bottom: BorderSide(color: AppColors.sand, width: 1.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'La vie qui bouscule',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Se déconnecter',
                        icon: const Icon(Icons.logout, size: 22),
                        color: AppColors.muted,
                        onPressed: () =>
                            ref.read(authControllerProvider.notifier).signOut(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Bonjour, ${user?.email ?? ''}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.muted,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: SvgPicture.asset(
                      'assets/illustrations/walking-together_2u0k.svg',
                      height: 120,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.person_outline,
                    iconColor: AppColors.green,
                    iconBg: AppColors.sage,
                    title: 'Mon profil',
                    subtitle: 'Votre identité et votre nom affiché',
                    onTap: () => context.push('/profile'),
                  ),
                  const SizedBox(height: 12),
                  _MenuTile(
                    icon: Icons.groups_outlined,
                    iconColor: AppColors.terracottaInk,
                    iconBg: AppColors.terracottaSoft.withValues(alpha: 0.35),
                    title: 'Mes cercles',
                    subtitle: 'Vos familles et vos proches',
                    badge: pendingCount > 0 ? '$pendingCount invitation${pendingCount > 1 ? 's' : ''}' : null,
                    onTap: () => context.push('/circles'),
                  ),
                  const SizedBox(height: 12),
                  _MenuTile(
                    icon: Icons.forum_outlined,
                    iconColor: AppColors.green,
                    iconBg: AppColors.sage,
                    title: 'Discussions',
                    subtitle: 'Vos échanges familiaux',
                    onTap: () => context.push('/conversations'),
                  ),
                  const SizedBox(height: 12),
                  _MenuTile(
                    icon: Icons.mail_outline,
                    iconColor: AppColors.greenDeep,
                    iconBg: AppColors.sand,
                    title: 'Invitations',
                    subtitle: pendingCount > 0
                        ? '$pendingCount en attente'
                        : 'Aucune invitation en attente',
                    onTap: () => context.push('/invitations'),
                  ),
                  const SizedBox(height: 12),
                  _MenuTile(
                    icon: Icons.notifications_outlined,
                    iconColor: AppColors.terracottaInk,
                    iconBg: AppColors.terracottaSoft.withValues(alpha: 0.35),
                    title: 'Notifications',
                    subtitle: unreadNotifs > 0
                        ? '$unreadNotifs non lue${unreadNotifs > 1 ? 's' : ''}'
                        : 'Aucune notification',
                    badge: unreadNotifs > 0 ? '$unreadNotifs' : null,
                    onTap: () => context.push('/notifications'),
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

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ivoryStrong,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.green.withValues(alpha: 0.1)),
            boxShadow: [
              BoxShadow(
                color: AppColors.green.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 17,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      badge ?? subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: badge != null
                                ? AppColors.terracottaInk
                                : AppColors.muted,
                            fontWeight: badge != null
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
