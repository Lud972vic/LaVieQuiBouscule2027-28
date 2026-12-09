/// Introduction de bienvenue (onboarding) affichée une seule fois.
///
/// Trois écrans : cercles, souvenirs, transmission. Le choix est enregistré
/// côté profil (`onboarding_completed_at`) pour ne pas réapparaître sur un
/// autre appareil.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import 'onboarding_repository.dart';

class OnboardingGate extends ConsumerStatefulWidget {
  const OnboardingGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends ConsumerState<OnboardingGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShow());
  }

  Future<void> _maybeShow() async {
    if (!mounted || ref.read(currentUserProvider) == null) return;
    try {
      final needs = await ref.read(needsOnboardingProvider.future);
      if (!mounted || !needs) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const OnboardingDialog(),
      );
      await ref.read(onboardingRepositoryProvider).complete();
      ref.invalidate(needsOnboardingProvider);
    } catch (_) {
      // L'introduction ne doit jamais bloquer l'accueil.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class OnboardingDialog extends StatefulWidget {
  const OnboardingDialog({super.key});

  @override
  State<OnboardingDialog> createState() => _OnboardingDialogState();
}

class _OnboardingDialogState extends State<OnboardingDialog> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    _IntroPageData(
      illustration: 'assets/illustrations/houses_owky.svg',
      eyebrow: 'VOS CERCLES',
      title: 'La famille,\nau même endroit',
      text: 'Créez un cercle par famille, invitez vos proches et partagez '
          'messages, photos et documents dans un espace privé.',
    ),
    _IntroPageData(
      illustration: 'assets/illustrations/post-photo_zyh6.svg',
      eyebrow: 'VOS SOUVENIRS',
      title: 'Les histoires\nqui restent',
      text: 'Albums photo, timeline « Notre histoire », favoris et '
          'commentaires : les souvenirs se rangent et se racontent.',
    ),
    _IntroPageData(
      illustration: 'assets/illustrations/mailbox_j5kg.svg',
      eyebrow: 'LA TRANSMISSION',
      title: 'Des mots\npour demain',
      text: 'Contacts de confiance, messages différés et kit de continuité '
          'préparent la transmission, sans jamais la précipiter.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _pages.length - 1) {
      Navigator.pop(context);
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.ivoryStrong,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context)!.onboardingSkip),
                ),
              ),
              SizedBox(
                height: 300,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) {
                    final data = _pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(data.illustration, height: 145),
                        const SizedBox(height: 18),
                        Text(
                          data.eyebrow,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.terracottaInk,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          data.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: AppColors.green,
                                height: 0.98,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          data.text,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.muted,
                                height: 1.45,
                              ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 20 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? AppColors.terracottaInk
                            : AppColors.sand,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(
                    _page == _pages.length - 1 ? 'Commencer' : 'Suivant',
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bienvenue dans votre espace familial.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroPageData {
  const _IntroPageData({
    required this.illustration,
    required this.eyebrow,
    required this.title,
    required this.text,
  });

  final String illustration;
  final String eyebrow;
  final String title;
  final String text;
}
