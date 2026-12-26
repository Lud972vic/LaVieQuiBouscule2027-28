import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import '../../ui/lively_icon.dart';
import '../../ui/particles.dart';
import '../beta/beta_ribbon.dart';

/// Coquille commune aux écrans de connexion et d'inscription.
///
/// Sur grand écran, un panneau éditorial sombre accompagne le formulaire.
/// Sur mobile, l'essentiel reste visible sans surcharge.
///
/// Les écrans login/signup passent leur contenu (champs + bouton) en
/// `child`, et les textes d'introduction via `eyebrow`/`title`/`subtitle`.
/// Ne pas dupliquer cette mise en page dans les écrans : tout passe par ici.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.illustration,
    required this.child,
    this.footer,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String illustration;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 940;

    return Column(
      children: [
        const BetaRibbon(showFeedback: false),
        Expanded(child: wide ? _buildWide(context) : _buildNarrow(context)),
      ],
    );
  }

  Widget _buildWide(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          Expanded(flex: 5, child: _BrandPanel(illustration: illustration)),
          Expanded(
            flex: 6,
            child: AppBackground(
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 52,
                      vertical: 48,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: _FormContent(
                        eyebrow: eyebrow,
                        title: title,
                        subtitle: subtitle,
                        illustration: illustration,
                        showIllustration: false,
                        footer: footer,
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNarrow(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 34),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const FadeSlideIn(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Floating(
                          amplitude: 4,
                          child: Breathing(
                            child: BrandWordmark(
                              markSize: 38,
                              showTagline: true,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    _FormContent(
                      eyebrow: eyebrow,
                      title: title,
                      subtitle: subtitle,
                      illustration: illustration,
                      showIllustration: true,
                      footer: footer,
                      child: child,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormContent extends StatelessWidget {
  const _FormContent({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.illustration,
    required this.showIllustration,
    required this.child,
    this.footer,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String illustration;
  final bool showIllustration;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Très petit écran : on masque l'illustration d'en-tête et on réduit
    // le titre, sinon la colonne de texte devient illisible.
    final narrow = MediaQuery.sizeOf(context).width < 360;
    final titleStyle = narrow
        ? Theme.of(context).textTheme.headlineMedium
        : Theme.of(context).textTheme.headlineLarge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FadeSlideIn(
          delay: const Duration(milliseconds: 40),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            eyebrow.toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: colors.secondary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.8,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.terracottaInk,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            AppLocalizations.of(context)!.betaBadgeTag,
                            style: const TextStyle(
                              color: AppColors.ivoryStrong,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(title, style: titleStyle),
                  ],
                ),
              ),
              if (showIllustration && !narrow) ...[
                const SizedBox(width: 12),
                Floating(
                  amplitude: 5,
                  child: SvgPicture.asset(illustration, height: 88),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        FadeSlideIn(
          delay: const Duration(milliseconds: 100),
          child: Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant, height: 1.55),
          ),
        ),
        const SizedBox(height: 28),
        FadeSlideIn(
          delay: const Duration(milliseconds: 160),
          child: SurfaceCard(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
            radius: 28,
            elevated: true,
            child: child,
          ),
        ),
        if (footer != null) ...[
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 220),
            child: Center(child: footer),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LivelyIcon(
              icon: Icons.lock_outline_rounded,
              size: 14,
              color: colors.outline,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Vos échanges restent dans votre cercle familial.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.outline),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({required this.illustration});

  final String illustration;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.greenDeep, AppColors.green, Color(0xFF31594E)],
        ),
      ),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -90,
              child: _Orb(
                size: 340,
                color: AppColors.terracotta.withValues(alpha: 0.22),
              ),
            ),
            Positioned(
              bottom: -120,
              left: -100,
              child: _Orb(
                size: 300,
                color: AppColors.sage.withValues(alpha: 0.10),
              ),
            ),
            const Positioned.fill(child: ParticlesField()),
            Positioned(
              right: -30,
              bottom: 40,
              child: Opacity(
                opacity: 0.16,
                child: SvgPicture.asset(illustration, width: 260),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(48, 44, 48, 42),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FadeSlideIn(
                      child: Floating(
                        amplitude: 5,
                        child: Breathing(
                          child: BrandWordmark(
                            onDark: true,
                            markSize: 44,
                            showTagline: true,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 80),
                      child: Text(
                        'Les mots qui restent,\nles liens qui tiennent.',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              color: AppColors.ivoryStrong,
                              fontSize: 46,
                              height: 1.06,
                            ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 140),
                      child: Text(
                        'Un espace privé pour partager les nouvelles, '
                        'les photos et les petits riens qui font une famille.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.ivoryStrong.withValues(alpha: 0.74),
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 38),
                    const FadeSlideIn(
                      delay: Duration(milliseconds: 200),
                      child: _Feature(
                        icon: Icons.lock_outline_rounded,
                        title: 'Entre vous, vraiment',
                        text:
                            'Chaque cercle reste privé et invite qui il veut.',
                      ),
                    ),
                    const SizedBox(height: 18),
                    const FadeSlideIn(
                      delay: Duration(milliseconds: 250),
                      child: _Feature(
                        icon: Icons.forum_outlined,
                        title: 'Des mots simples',
                        text: 'Messages, photos et vocaux, sans mode d’emploi.',
                      ),
                    ),
                    const SizedBox(height: 18),
                    const FadeSlideIn(
                      delay: Duration(milliseconds: 300),
                      child: _Feature(
                        icon: Icons.favorite_border_rounded,
                        title: 'Les petits riens',
                        text:
                            'Un souvenir, une nouvelle, un clin d’œil du jour.',
                      ),
                    ),
                    const Spacer(),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 340),
                      child: Text(
                        'La vie qui bouscule — 2027',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.ivoryStrong.withValues(alpha: 0.45),
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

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
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Breathing(
            minScale: 0.92,
            maxScale: 1.08,
            duration: const Duration(milliseconds: 2600),
            child: Icon(icon, size: 20, color: AppColors.terracottaSoft),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.ivoryStrong,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.ivoryStrong.withValues(alpha: 0.62),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
