/// Visites guidées natives (D-63).
///
/// Un overlay Flutter, pas intro.js : il fonctionne sur web et mobile.
/// Les visites s'affichent une fois par page, ou à la demande depuis le profil.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'tour_repository.dart';

class TourStep {
  const TourStep({required this.title, required this.text});

  final String title;
  final String text;
}

class TourPage {
  const TourPage({
    required this.key,
    required this.label,
    required this.icon,
    required this.matches,
    required this.steps,
  });

  final String key;
  final String label;
  final IconData icon;
  final bool Function(String path) matches;
  final List<TourStep> steps;
}

class TourCatalog {
  TourCatalog._();

  static final pages = <TourPage>[
    TourPage(
      key: 'home',
      label: 'Accueil',
      icon: Icons.home_outlined,
      matches: (path) => path == '/',
      steps: const [
        TourStep(
          title: 'Votre point de départ',
          text: 'L’accueil rassemble vos cercles, les invitations en attente '
              'et les notifications non lues.',
        ),
        TourStep(
          title: 'Tout est à portée',
          text: 'Utilisez la loupe pour chercher un message, un document ou '
              'un souvenir dans tous vos cercles.',
        ),
        TourStep(
          title: 'Les outils de test',
          text: 'En local, la carte « Outils de test » crée ou purge une '
              'démonstration complète.',
        ),
      ],
    ),
    TourPage(
      key: 'circles',
      label: 'Cercles',
      icon: Icons.diversity_3_outlined,
      matches: (path) =>
          path == '/circles' ||
          (path.startsWith('/circles/') &&
              !path.contains('/albums') &&
              !path.contains('/story') &&
              !path.contains('/documents')),
      steps: const [
        TourStep(
          title: 'Un cercle par famille',
          text: 'Chaque cercle est un espace privé : les membres voient les '
              'messages, souvenirs et documents du cercle.',
        ),
        TourStep(
          title: 'Invitez vos proches',
          text: 'Le propriétaire et les admins peuvent inviter, renommer ou '
              'modérer les membres.',
        ),
        TourStep(
          title: 'Tout le cercle au même endroit',
          text: 'Ouvrez un cercle pour retrouver la discussion, les souvenirs, '
              'les documents et les exports.',
        ),
      ],
    ),
    TourPage(
      key: 'chat',
      label: 'Discussion',
      icon: Icons.forum_outlined,
      matches: (path) => path.startsWith('/chat/'),
      steps: const [
        TourStep(
          title: 'La conversation du cercle',
          text: 'Envoyez un message, une photo, une vidéo, un audio ou un '
              'fichier. Les médias restent privés au cercle.',
        ),
        TourStep(
          title: 'Réagir et répondre',
          text: 'Une seule réaction par personne et par message : choisir un '
              'autre emoji remplace le précédent.',
        ),
        TourStep(
          title: 'Écrire un document',
          text: 'Le bouton « Écrire un document » ouvre l’éditeur riche Quill '
              'et partage une référence vivante dans le chat.',
        ),
      ],
    ),
    TourPage(
      key: 'albums',
      label: 'Albums',
      icon: Icons.photo_library_outlined,
      matches: (path) => path.contains('/albums'),
      steps: const [
        TourStep(
          title: 'Les albums du cercle',
          text: 'Regroupez les photos et vidéos par moment, voyage ou saison.',
        ),
        TourStep(
          title: 'Favoris et commentaires',
          text: 'Aimez un album et laissez un commentaire : les proches voient '
              'le compteur et la discussion.',
        ),
        TourStep(
          title: 'Export',
          text: 'L’icône archive exporte les souvenirs du cercle, les documents '
              'et le chat en HTML dans un ZIP.',
        ),
      ],
    ),
    TourPage(
      key: 'story',
      label: 'Notre histoire',
      icon: Icons.timeline_outlined,
      matches: (path) => path.contains('/story'),
      steps: const [
        TourStep(
          title: 'Une timeline familiale',
          text: 'Les souvenirs datés se déroulent par année, avec une ligne '
              'visuelle et des cartes alternées.',
        ),
        TourStep(
          title: 'Filtrer et chercher',
          text: 'Filtrez par année, par favoris ou par mot dans le titre et '
              'le récit.',
        ),
        TourStep(
          title: 'Faire vivre un souvenir',
          text: 'Aimez, commentez et ouvrez un souvenir en modale pour lire '
              'le récit complet.',
        ),
      ],
    ),
    TourPage(
      key: 'documents',
      label: 'Documents',
      icon: Icons.description_outlined,
      matches: (path) => path.contains('/documents'),
      steps: const [
        TourStep(
          title: 'Les écrits de la famille',
          text: 'Rédigez des documents en texte riche, rattachés au cercle.',
        ),
        TourStep(
          title: 'Une référence, pas une copie',
          text: 'Partagé dans le chat, le document reste modifiable et '
              's’ouvre en aperçu.',
        ),
        TourStep(
          title: 'Export PDF',
          text: 'Depuis « Mes mots pour demain », les documents Quill sont '
              'téléchargés en PDF lisible.',
        ),
      ],
    ),
    TourPage(
      key: 'inbox',
      label: 'Messages reçus',
      icon: Icons.inbox_outlined,
      matches: (path) => path == '/transmission/mots/recus',
      steps: const [
        TourStep(
          title: 'Les mots qui vous attendent',
          text: 'Les messages libérés pour vous apparaissent ici, avec leur '
              'auteur et leur date de remise.',
        ),
        TourStep(
          title: 'Lire et télécharger',
          text: 'Le texte est déchiffré à l’ouverture ; les pièces jointes '
              'peuvent être téléchargées.',
        ),
        TourStep(
          title: 'Un message, pas une notification',
          text: 'Une notification vous prévient, mais le message complet reste '
              'dans cet espace.',
        ),
      ],
    ),
    TourPage(
      key: 'transmission',
      label: 'Mes mots pour demain',
      icon: Icons.mark_email_unread_outlined,
      matches: (path) => path.startsWith('/transmission/mots'),
      steps: const [
        TourStep(
          title: 'Écrire aujourd’hui',
          text: 'Rédigez un message qui sera remis à une date choisie ou '
              'après votre décès.',
        ),
        TourStep(
          title: 'Chiffré et complet',
          text: 'Texte, photo, vidéo, audio et document Quill sont chiffrés '
              'avant stockage.',
        ),
        TourStep(
          title: 'Le kit de continuité',
          text: 'Le profil permet de générer deux parts PDF et une archive '
              'chiffrée pour vos contacts de confiance.',
        ),
      ],
    ),
    TourPage(
      key: 'premium',
      label: 'Premium',
      icon: Icons.workspace_premium_outlined,
      matches: (path) => path == '/premium',
      steps: const [
        TourStep(
          title: '15 jours offerts',
          text: 'L’essai donne accès à Premium sans débit. Il se termine au '
              'bout de 15 jours.',
        ),
        TourStep(
          title: 'Puis 10 €/mois',
          text: 'L’engagement de 12 mois commence à la fin de l’essai.',
        ),
        TourStep(
          title: 'Gérer son abonnement',
          text: 'Le portail Stripe permet de mettre à jour le moyen de '
              'paiement et de gérer l’abonnement.',
        ),
      ],
    ),
    TourPage(
      key: 'profile',
      label: 'Profil',
      icon: Icons.person_outline,
      matches: (path) => path == '/profile',
      steps: const [
        TourStep(
          title: 'Votre espace personnel',
          text: 'Modifiez votre nom, votre photo et votre adresse de connexion.',
        ),
        TourStep(
          title: 'Messages reçus',
          text: 'La grande carte en haut mène aux messages qui vous ont été '
              'confiés.',
        ),
        TourStep(
          title: 'Transmission et kit',
          text: 'Contacts de confiance, kit de continuité et Premium sont '
              'regroupés ici.',
        ),
      ],
    ),
    TourPage(
      key: 'notifications',
      label: 'Notifications',
      icon: Icons.notifications_outlined,
      matches: (path) => path == '/notifications',
      steps: const [
        TourStep(
          title: 'Ce qui mérite votre attention',
          text: 'Les notifications non lues s’affichent en premier ; le filtre '
              'permet de revoir l’historique.',
        ),
        TourStep(
          title: 'Ouvrir directement',
          text: 'Une notification de message ouvre la discussion ; un message '
              'libéré ouvre la boîte de réception.',
        ),
      ],
    ),
    TourPage(
      key: 'search',
      label: 'Recherche',
      icon: Icons.search_rounded,
      matches: (path) => path == '/search',
      steps: const [
        TourStep(
          title: 'Chercher partout',
          text: 'La recherche couvre les messages, documents, souvenirs et '
              'albums de vos cercles.',
        ),
        TourStep(
          title: 'Résultats liés',
          text: 'Chaque résultat indique son type et son cercle, et ouvre '
              'directement le contenu.',
        ),
      ],
    ),
    TourPage(
      key: 'admin',
      label: 'Administration',
      icon: Icons.admin_panel_settings_outlined,
      matches: (path) => path == '/admin/deaths',
      steps: const [
        TourStep(
          title: 'Vérifier un acte',
          text: 'Les actes déposés par les contacts attendent une revue '
              'humaine avant toute libération.',
        ),
        TourStep(
          title: 'Valider ou refuser',
          text: 'La validation ouvre 14 jours de grâce ; le refus annule le '
              'signalement avec un motif.',
        ),
      ],
    ),
  ];

  static TourPage? forPath(String path) {
    for (final page in pages) {
      if (page.matches(path)) return page;
    }
    return null;
  }
}

Future<void> showGuidedTour(BuildContext context, TourPage page) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Visite guidée',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, _, _) => GuidedTourDialog(page: page),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class GuidedTourDialog extends StatefulWidget {
  const GuidedTourDialog({super.key, required this.page});

  final TourPage page;

  @override
  State<GuidedTourDialog> createState() => _GuidedTourDialogState();
}

class _GuidedTourDialogState extends State<GuidedTourDialog> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final step = widget.page.steps[_step];
    final last = _step == widget.page.steps.length - 1;
    return Dialog(
      backgroundColor: AppColors.ivoryStrong,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'VISITE GUIDÉE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.terracottaInk,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Passer'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.sage,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(widget.page.icon, color: AppColors.green),
              ),
              const SizedBox(height: 14),
              Text(
                step.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.green,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                step.text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  for (var i = 0; i < widget.page.steps.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(right: 4),
                      width: i == _step ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _step
                            ? AppColors.terracottaInk
                            : AppColors.sand,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    '${_step + 1}/${widget.page.steps.length}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (_step > 0)
                    OutlinedButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('Précédent'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      if (last) {
                        Navigator.pop(context);
                      } else {
                        setState(() => _step++);
                      }
                    },
                    child: Text(last ? 'Terminer' : 'Suivant'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GuidedTourHost extends ConsumerStatefulWidget {
  const GuidedTourHost({
    super.key,
    required this.path,
    required this.child,
  });

  final String path;
  final Widget child;

  @override
  ConsumerState<GuidedTourHost> createState() => _GuidedTourHostState();
}

class _GuidedTourHostState extends ConsumerState<GuidedTourHost> {
  String? _lastPath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShow());
  }

  @override
  void didUpdateWidget(covariant GuidedTourHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _lastPath = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShow());
    }
  }

  Future<void> _maybeShow() async {
    if (!mounted) return;
    final path = widget.path;
    if (_lastPath == path) return;
    _lastPath = path;
    final page = TourCatalog.forPath(path);
    if (page == null) return;

    try {
      final prefs = await ref.read(tourPrefsProvider.future);
      if (!mounted || !prefs.enabled || prefs.seenPages.contains(page.key)) {
        return;
      }
      await showGuidedTour(context, page);
      await ref.read(tourRepositoryProvider).markSeen(page.key);
      ref.invalidate(tourPrefsProvider);
    } catch (_) {
      // Une visite ne doit jamais bloquer la navigation.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
