/// Bibliothèque de composants visuels réutilisables (« design system »).
///
/// Tout ce qui concerne l'apparence de l'app et réutilisé par plusieurs
/// écrans se trouve ici : fond de page avec halos et particules, logo
/// [BrandMark], cartes [SurfaceCard], badges [StatusPill], avatars, états
/// vides [EmptyState] / erreurs [ErrorState], etc.
///
/// Règle d'or : ne pas dupliquer ces styles dans les écrans. Si un écran
/// a besoin d'une carte ou d'un avatar, importer ce fichier et utiliser le
/// widget correspondant — tout le projet reste visuellement cohérent.
library;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'app_motion.dart';
import 'particles.dart';

/// Fond commun : ivoire chaud et halos très doux.
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.showGlow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tint = colors.primary.withValues(alpha: 0.035);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.surface, Color.alphaBlend(tint, colors.surface)],
        ),
      ),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: IgnorePointer(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (showGlow) ...[
                        Positioned(
                          top: -130,
                          right: -100,
                          child: _Glow(
                            size: 320,
                            color:
                                colors.secondary.withValues(alpha: 0.12),
                          ),
                        ),
                        Positioned(
                          bottom: -150,
                          left: -120,
                          child: _Glow(
                            size: 360,
                            color: colors.primary.withValues(alpha: 0.09),
                          ),
                        ),
                      ],
                      // Particules discrètes aux couleurs du thème,
                      // derrière le contenu et sans intercepter les gestes.
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: ParticlesField(
                            count: 22,
                            color: colors.primary,
                            maxDistance: 72,
                            opacity: 0.30,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

/// Monogramme de marque dessiné (deux anneaux reliés).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 42, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final ink = onDark ? AppColors.ivoryStrong : AppColors.ivoryStrong;
    final background = onDark
        ? Colors.white.withValues(alpha: 0.10)
        : AppColors.green;

    return Semantics(
      label: 'La vie qui bouscule',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(size * 0.34),
          border: Border.all(
            color: onDark
                ? Colors.white.withValues(alpha: 0.18)
                : Colors.transparent,
          ),
          boxShadow: onDark
              ? null
              : [
                  BoxShadow(
                    color: AppColors.green.withValues(alpha: 0.22),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: CustomPaint(
          painter: _BrandMarkPainter(
            ink: ink,
            accent: onDark ? AppColors.terracottaSoft : AppColors.terracotta,
          ),
        ),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({required this.ink, required this.accent});

  final Color ink;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.07;
    final paint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(
      Offset(size.width * 0.36, size.height * 0.47),
      size.width * 0.185,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.64, size.height * 0.47),
      size.width * 0.185,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.68, size.height * 0.72),
      size.width * 0.075,
      Paint()..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) {
    return oldDelegate.ink != ink || oldDelegate.accent != accent;
  }
}

/// Marque + nom, pour les en-têtes et les écrans d'authentification.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({
    super.key,
    this.onDark = false,
    this.markSize = 40,
    this.showTagline = false,
    this.showLabels = true,
    this.onTap,
  });

  final bool onDark;
  final double markSize;
  final bool showTagline;
  final bool showLabels;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final titleColor = onDark ? AppColors.ivoryStrong : colors.onSurface;
    final taglineColor = onDark
        ? AppColors.ivoryStrong.withValues(alpha: 0.65)
        : colors.onSurfaceVariant;

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final labels = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'La vie qui bouscule',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: titleColor,
                fontSize: 16,
                letterSpacing: -0.2,
              ),
            ),
            if (showTagline)
              Text(
                AppLocalizations.of(context)!.brandTagline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: taglineColor),
              ),
          ],
        );
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(size: markSize, onDark: onDark),
            if (showLabels) ...[
              const SizedBox(width: 12),
              if (constraints.hasBoundedWidth)
                Flexible(child: labels)
              else
                labels,
            ],
          ],
        );
      },
    );

    if (onTap == null) return content;

    return Semantics(
      button: true,
      label: 'Retour à l’accueil',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Carte de surface cohérente : rayon, bord et ombre douce.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 24,
    this.color,
    this.gradient,
    this.borderColor,
    this.elevated = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final surface = color ?? colors.surfaceContainerLowest;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? surface : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color:
              borderColor ??
              (gradient != null
                  ? Colors.white.withValues(alpha: 0.10)
                  : colors.outlineVariant.withValues(alpha: 0.55)),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: elevated ? 0.07 : 0.035),
            blurRadius: elevated ? 24 : 16,
            offset: Offset(0, elevated ? 10 : 6),
          ),
        ],
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// Petite étiquette arrondie (rôle, statut, compteur).
enum PillTone { neutral, accent, success, onDark }

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.icon,
    this.tone = PillTone.neutral,
  });

  final String label;
  final IconData? icon;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (tone) {
      PillTone.accent => (colors.secondaryContainer, colors.onSecondaryContainer),
      PillTone.success => (colors.primaryContainer, colors.onPrimaryContainer),
      PillTone.onDark => (
        Colors.white.withValues(alpha: 0.13),
        AppColors.ivoryStrong,
      ),
      PillTone.neutral => (
        colors.surfaceContainerHigh,
        colors.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: foreground.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Titre de section avec action facultative.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.trailing,
  });

  final String title;
  final String? eyebrow;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.secondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// En-tête éditorial des pages secondaires.
class PageIntro extends StatelessWidget {
  const PageIntro({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Sur écran très étroit, la pastille passe au-dessus du titre et la
    // police descend d'un cran : sinon le titre se coupe lettre par lettre.
    final narrow = MediaQuery.sizeOf(context).width < 360;
    final titleStyle = narrow
        ? Theme.of(context).textTheme.headlineMedium
        : Theme.of(context).textTheme.headlineLarge;

    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  eyebrow.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.secondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: titleStyle),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.secondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 8),
              Text(title, style: titleStyle),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 16), trailing!],
      ],
    );
  }
}

/// Avatar aux initiales avec dégradé de marque.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 48,
    this.seed = 0,
    this.onDark = false,
    this.circular = false,
  });

  final String name;
  final double size;
  final int seed;
  final bool onDark;
  final bool circular;

  static const _gradients = <List<Color>>[
    [AppColors.green, Color(0xFF3E6B5F)],
    [AppColors.terracotta, AppColors.terracottaInk],
    [Color(0xFF5B7C6E), AppColors.greenDeep],
    [Color(0xFFB9926B), Color(0xFF8B5E3C)],
  ];

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.characters.first.toUpperCase();
    }
    return '${parts.first.characters.first}${parts[1].characters.first}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final gradient = onDark
        ? [Colors.white.withValues(alpha: 0.18), Colors.white.withValues(alpha: 0.06)]
        : _gradients[seed % _gradients.length];

    return Semantics(
      label: name,
      image: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          borderRadius: circular
              ? BorderRadius.circular(size / 2)
              : BorderRadius.circular(size * 0.34),
          border: Border.all(
            color: onDark
                ? Colors.white.withValues(alpha: 0.22)
                : colors.surfaceContainerLowest.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: Text(
          _initials,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.ivoryStrong,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.33,
          ),
        ),
      ),
    );
  }
}

/// Avatar utilisateur : photo de profil si disponible, initiales sinon.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 48,
    this.seed = 0,
    this.onDark = false,
    this.circular = false,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final int seed;
  final bool onDark;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final url = imageUrl?.trim();
    final fallback = InitialsAvatar(
      name: name,
      size: size,
      seed: seed,
      onDark: onDark,
      circular: circular,
    );

    if (url == null || url.isEmpty) return fallback;

    return Semantics(
      label: name,
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: circular
              ? BorderRadius.circular(size / 2)
              : BorderRadius.circular(size * 0.34),
          border: Border.all(
            color: onDark
                ? Colors.white.withValues(alpha: 0.24)
                : colors.surfaceContainerLowest.withValues(alpha: 0.7),
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          width: size,
          height: size,
          errorBuilder: (_, _, _) => fallback,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return fallback;
          },
        ),
      ),
    );
  }
}

/// Icône dans une pastille dégradée.
class GradientIcon extends StatelessWidget {
  const GradientIcon({
    super.key,
    required this.icon,
    this.size = 52,
    this.radius = 16,
    this.gradient,
  });

  final IconData icon;
  final double size;
  final double radius;
  final List<Color>? gradient;

  @override
  Widget build(BuildContext context) {
    final colors = gradient ?? [AppColors.green, AppColors.greenDeep];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: AppColors.ivoryStrong, size: size * 0.48),
    );
  }
}

/// État vide illustré, avec action facultative.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.illustration,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? illustration;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (illustration != null)
            SvgPicture.asset(illustration!, height: 132)
          else if (icon != null)
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: colors.onPrimaryContainer),
            ),
          const SizedBox(height: 22),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.55,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 24),
            // Pleine largeur explicite : le thème ne force plus la largeur
            // (app_theme.dart), sinon ce bouton se réduirait à son texte.
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add_rounded),
                label: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// État d'erreur avec réessai.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_rounded, size: 40, color: colors.secondary),
          const SizedBox(height: 14),
          Text(
            'Un petit contretemps',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Réessayer'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Liste de squelettes pour les chargements.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.count = 3,
    this.height = 82,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final int count;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        children: [
          for (var i = 0; i < count; i++) ...[
            SurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  PulseSkeleton(
                    width: height * 0.62,
                    height: height * 0.62,
                    borderRadius: 16,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PulseSkeleton(width: 160, height: 14),
                        const SizedBox(height: 10),
                        PulseSkeleton(width: 100, height: 11),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (i != count - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// Poignée des feuilles modales.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 42,
      height: 5,
      margin: const EdgeInsets.only(top: 10, bottom: 6),
      decoration: BoxDecoration(
        color: colors.outlineVariant,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

/// Bouton de retour discret sur fond clair.
///
/// Sur un écran empilé (détail, chat…), il dépile normalement. Sur la
/// racine d'un onglet du shell, il n'y a rien à dépiler : sans repli, le
/// bouton semblerait cassé. On renvoie alors vers [fallbackLocation].
class SoftBackButton extends StatelessWidget {
  const SoftBackButton({super.key, this.fallbackLocation = '/'});

  final String fallbackLocation;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Retour',
      onPressed: () {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          context.go(fallbackLocation);
        }
      },
      icon: const Icon(Icons.arrow_back_rounded),
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
        side: BorderSide(
          color: Theme.of(
            context,
          ).colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
