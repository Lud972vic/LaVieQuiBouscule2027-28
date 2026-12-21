/// Visites guidées natives (D-63).
///
/// Un overlay Flutter, pas intro.js : il fonctionne sur web et mobile.
/// Les visites s'affichent une fois par page, ou à la demande depuis le profil.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import 'tour_repository.dart';

class TourStep {
  const TourStep({required this.title, required this.text, this.targetId});

  final String title;
  final String text;
  final String? targetId;
}

/// Registre des éléments réels à mettre en lumière.
class TourTargets {
  TourTargets._();

  static final _keys = <String, GlobalKey>{};

  static GlobalKey keyFor(String id) =>
      _keys.putIfAbsent(id, () => GlobalKey(debugLabel: 'tour-$id'));

  static BuildContext? contextFor(String? id) =>
      id == null ? null : _keys[id]?.currentContext;
}

/// Enveloppe un widget pour que la visite puisse le spotlight.
class TourAnchor extends StatelessWidget {
  const TourAnchor({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: TourTargets.keyFor(id), child: child);
  }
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


  /// Traductions anglaises des étapes, indexées par leur titre français.
  static const Map<String, (String, String)> enSteps = {
    'Votre point de départ': (
      'Your starting point',
      'Home brings together your circles, pending invitations and unread notifications.',
    ),
    'Tout est à portée': (
      'Everything within reach',
      'Use the search icon to find a message, document or memory across all your circles.',
    ),
    'Les outils de test': (
      'Test tools',
      'Locally, the Test tools card creates or clears a complete demonstration.',
    ),
    'Un cercle par famille': (
      'One circle per family',
      'Each circle is a private space: members see the circle’s messages, memories and documents.',
    ),
    'Invitez vos proches': (
      'Invite your loved ones',
      'The owner and admins can invite, rename or moderate members.',
    ),
    'Tout le cercle au même endroit': (
      'The whole circle in one place',
      'Open a circle to find the conversation, memories, documents and exports.',
    ),
    'La conversation du cercle': (
      'The circle conversation',
      'Send a message, photo, video, audio or file. Media stays private to the circle.',
    ),
    'Réagir et répondre': (
      'React and reply',
      'One reaction per person per message: choosing another emoji replaces the previous one.',
    ),
    'Écrire un document': (
      'Write a document',
      'The Write a document button opens the rich Quill editor and shares a live reference in the chat.',
    ),
    'Les albums du cercle': (
      'The circle albums',
      'Group photos and videos by moment, trip or season.',
    ),
    'Favoris et commentaires': (
      'Favorites and comments',
      'Like an album and leave a comment: loved ones see the count and the discussion.',
    ),
    'Export': (
      'Export',
      'The archive icon exports the circle’s memories, documents and chat as HTML in a ZIP.',
    ),
    'Une timeline familiale': (
      'A family timeline',
      'Dated memories unfold by year, with a visual line and alternating cards.',
    ),
    'Filtrer et chercher': (
      'Filter and search',
      'Filter by year, favorites or a word in the title and story.',
    ),
    'Faire vivre un souvenir': (
      'Bring a memory to life',
      'Like, comment and open a memory in a modal to read the full story.',
    ),
    'Les écrits de la famille': (
      'The family’s writings',
      'Write rich-text documents attached to the circle.',
    ),
    'Une référence, pas une copie': (
      'A reference, not a copy',
      'Shared in the chat, the document stays editable and opens in a preview.',
    ),
    'Export PDF': (
      'PDF export',
      'From My words for tomorrow, Quill documents are downloaded as readable PDFs.',
    ),
    'Les mots qui vous attendent': (
      'Words waiting for you',
      'Messages released to you appear here, with their author and delivery date.',
    ),
    'Lire et télécharger': (
      'Read and download',
      'The text is decrypted when opened; attachments can be downloaded.',
    ),
    'Un message, pas une notification': (
      'A message, not a notification',
      'A notification alerts you, but the full message stays in this space.',
    ),
    'Écrire aujourd’hui': (
      'Write today',
      'Write a message to be delivered on a chosen date or after your death.',
    ),
    'Chiffré et complet': (
      'Encrypted and complete',
      'Text, photo, video, audio and Quill documents are encrypted before storage.',
    ),
    'Le kit de continuité': (
      'The continuity kit',
      'Your profile lets you generate two PDF shares and an encrypted archive for trusted contacts.',
    ),
    '15 jours offerts': (
      '15 days free',
      'The trial gives access to Premium with no charge. It ends after 15 days.',
    ),
    'Puis 10 €/mois': (
      'Then €10/month',
      'The 12-month commitment starts at the end of the trial.',
    ),
    'Gérer son abonnement': (
      'Manage your subscription',
      'The Stripe portal lets you update your payment method and manage the subscription.',
    ),
    'Votre espace personnel': (
      'Your personal space',
      'Change your name, photo and sign-in address.',
    ),
    'Messages reçus': (
      'Received messages',
      'The large card at the top leads to messages entrusted to you.',
    ),
    'Transmission et préférences': (
      'Transmission and preferences',
      'Trusted contacts, continuity kit, Premium and preferences are grouped in expandable blocks.',
    ),
    'Le hub administrateur': (
      'The admin hub',
      'Counts for members, circles, messages, certificates, email alerts and Premium subscriptions.',
    ),
    'Les outils de confiance': (
      'Trust tools',
      'Users, subscriptions, moderation, alerts, certificates, audit, email and backup.',
    ),
    'Ce qui mérite votre attention': (
      'What deserves your attention',
      'Unread notifications appear first; the filter lets you review history.',
    ),
    'Ouvrir directement': (
      'Open directly',
      'A message notification opens the chat; a released message opens the inbox.',
    ),
    'Chercher partout': (
      'Search everywhere',
      'Search covers messages, documents, memories and albums in your circles.',
    ),
    'Résultats liés': (
      'Linked results',
      'Each result shows its type and circle, and opens the content directly.',
    ),
    'Vérifier un acte': (
      'Review a certificate',
      'Certificates submitted by contacts await human review before any release.',
    ),
    'Valider ou refuser': (
      'Approve or reject',
      'Approval starts a 14-day grace period; rejection cancels the report with a reason.',
    ),
  };

  static const Map<String, String> enLabels = {
    'Accueil': 'Home',
    'Cercles': 'Circles',
    'Discussion': 'Chat',
    'Albums': 'Albums',
    'Notre histoire': 'Our story',
    'Documents': 'Documents',
    'Messages reçus': 'Received messages',
    'Mes mots pour demain': 'My words for tomorrow',
    'Premium': 'Premium',
    'Profil': 'Profile',
    'Administration': 'Administration',
    'Notifications': 'Notifications',
    'Recherche': 'Search',
  };

  static final pages = <TourPage>[
    TourPage(
      key: 'home',
      label: 'Accueil',
      icon: Icons.home_outlined,
      matches: (path) => path == '/',
      steps: const [
        TourStep(
          title: 'Votre point de départ',
          targetId: 'home_header',
          text: 'L’accueil rassemble vos cercles, les invitations en attente '
              'et les notifications non lues.',
        ),
        TourStep(
          title: 'Tout est à portée',
          targetId: 'home_search',
          text: 'Utilisez la loupe pour chercher un message, un document ou '
              'un souvenir dans tous vos cercles.',
        ),
        TourStep(
          title: 'Les outils de test',
          targetId: 'home_demo',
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
          targetId: 'circles_create',
          text: 'Chaque cercle est un espace privé : les membres voient les '
              'messages, souvenirs et documents du cercle.',
        ),
        TourStep(
          title: 'Invitez vos proches',
          targetId: 'circles_list',
          text: 'Le propriétaire et les admins peuvent inviter, renommer ou '
              'modérer les membres.',
        ),
        TourStep(
          title: 'Tout le cercle au même endroit',
          targetId: 'circles_list',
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
          targetId: 'chat_composer',
          text: 'Envoyez un message, une photo, une vidéo, un audio ou un '
              'fichier. Les médias restent privés au cercle.',
        ),
        TourStep(
          title: 'Réagir et répondre',
          targetId: 'chat_composer',
          text: 'Une seule réaction par personne et par message : choisir un '
              'autre emoji remplace le précédent.',
        ),
        TourStep(
          title: 'Écrire un document',
          targetId: 'chat_composer',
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
          targetId: 'albums_create',
          text: 'Regroupez les photos et vidéos par moment, voyage ou saison.',
        ),
        TourStep(
          title: 'Favoris et commentaires',
          targetId: 'albums_list',
          text: 'Aimez un album et laissez un commentaire : les proches voient '
              'le compteur et la discussion.',
        ),
        TourStep(
          title: 'Export',
          targetId: 'albums_export',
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
          targetId: 'story_timeline',
          text: 'Les souvenirs datés se déroulent par année, avec une ligne '
              'visuelle et des cartes alternées.',
        ),
        TourStep(
          title: 'Filtrer et chercher',
          targetId: 'story_filters',
          text: 'Filtrez par année, par favoris ou par mot dans le titre et '
              'le récit.',
        ),
        TourStep(
          title: 'Faire vivre un souvenir',
          targetId: 'story_timeline',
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
          targetId: 'legacy_write',
          text: 'Rédigez un message qui sera remis à une date choisie ou '
              'après votre décès.',
        ),
        TourStep(
          title: 'Chiffré et complet',
          targetId: 'legacy_list',
          text: 'Texte, photo, vidéo, audio et document Quill sont chiffrés '
              'avant stockage.',
        ),
        TourStep(
          title: 'Le kit de continuité',
          targetId: 'legacy_list',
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
          targetId: 'premium_cta',
          text: 'L’essai donne accès à Premium sans débit. Il se termine au '
              'bout de 15 jours.',
        ),
        TourStep(
          title: 'Puis 10 €/mois',
          targetId: 'premium_cta',
          text: 'L’engagement de 12 mois commence à la fin de l’essai.',
        ),
        TourStep(
          title: 'Gérer son abonnement',
          targetId: 'premium_manage',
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
          targetId: 'profile_header',
          text: 'Modifiez votre nom, votre photo et votre adresse de connexion.',
        ),
        TourStep(
          title: 'Messages reçus',
          targetId: 'profile_inbox',
          text: 'La grande carte en haut mène aux messages qui vous ont été '
              'confiés.',
        ),
        TourStep(
          title: 'Transmission et préférences',
          targetId: 'profile_groups',
          text: 'Contacts de confiance, kit de continuité, Premium et '
              'préférences sont regroupés en blocs dépliables.',
        ),
      ],
    ),
    TourPage(
      key: 'admin',
      label: 'Administration',
      icon: Icons.admin_panel_settings_outlined,
      matches: (path) => path == '/admin',
      steps: const [
        TourStep(
          title: 'Le hub administrateur',
          targetId: 'admin_stats',
          text: 'Compteurs des membres, cercles, messages, actes, e-mails '
              'en alerte et abonnements Premium.',
        ),
        TourStep(
          title: 'Les outils de confiance',
          targetId: 'admin_tools',
          text: 'Utilisateurs, abonnements, modération, alertes, actes, '
              'audit, e-mails et sauvegarde.',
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
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (_, _, _) => DynamicTourOverlay(page: page),
  );
}

/// Tutoriel dynamique : le scrim perce un trou autour de l'élément réel
/// et la carte se déplace d'étape en étape.
class DynamicTourOverlay extends StatefulWidget {
  const DynamicTourOverlay({super.key, required this.page});

  final TourPage page;

  @override
  State<DynamicTourOverlay> createState() => _DynamicTourOverlayState();
}

class _DynamicTourOverlayState extends State<DynamicTourOverlay> {
  int _step = 0;

  Rect? _targetRect() {
    final targetContext = TourTargets.contextFor(
      widget.page.steps[_step].targetId,
    );
    final box = targetContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final rect = _targetRect();
    final step = widget.page.steps[_step];
    final last = _step == widget.page.steps.length - 1;
    final width = size.width < 420 ? size.width - 32 : 380.0;
    final below = rect == null || rect.bottom + 250 < size.height;
    final rawTop = rect == null
        ? (size.height - 250) / 2
        : below
        ? rect.bottom + 14
        : rect.top - 230;
    final top = rawTop.clamp(
      16.0,
      size.height > 360 ? size.height - 320 : 16.0,
    );
    final left = rect == null
        ? (size.width - width) / 2
        : (rect.center.dx - width / 2).clamp(16.0, size.width - width - 16);

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SpotlightPainter(rect),
            ),
          ),
          Positioned(
            left: left,
            top: top,
            width: width,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: size.height - top - 16,
              ),
              child: SingleChildScrollView(
                child: _TourCard(
                  page: widget.page,
                  step: step,
                  index: _step,
                  last: last,
                  onNext: () {
                    if (last) {
                      Navigator.pop(context);
                    } else {
                      setState(() => _step++);
                    }
                  },
                  onPrevious: _step == 0
                      ? null
                      : () => setState(() => _step--),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    required this.page,
    required this.step,
    required this.index,
    required this.last,
    required this.onNext,
    required this.onPrevious,
  });

  final TourPage page;
  final TourStep step;
  final int index;
  final bool last;
  final VoidCallback onNext;
  final VoidCallback? onPrevious;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final translation = isEnglish ? TourCatalog.enSteps[step.title] : null;
    final title = translation?.$1 ?? step.title;
    final text = translation?.$2 ?? step.text;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.ivoryStrong,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.tourGuided.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.terracottaInk,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.tourSkip),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.sage,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(page.icon, size: 20, color: AppColors.green),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.muted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < page.steps.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  margin: const EdgeInsets.only(right: 4),
                  width: i == index ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == index
                        ? AppColors.terracottaInk
                        : AppColors.sand,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              const Spacer(),
              Text(
                '${index + 1}/${page.steps.length}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (onPrevious != null)
                TextButton(
                  onPressed: onPrevious,
                  child: Text(l10n.tourPrevious),
                ),
              const Spacer(),
              FilledButton(
                onPressed: onNext,
                child: Text(last ? l10n.tourFinish : l10n.tourNext),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter(this.hole);

  final Rect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Path()..addRect(Offset.zero & size);
    Path path = outer;
    if (hole != null) {
      final inner = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            hole!.inflate(8),
            const Radius.circular(16),
          ),
        );
      path = Path.combine(PathOperation.difference, outer, inner);
    }
    canvas.drawPath(
      path,
      Paint()..color = Colors.black.withValues(alpha: 0.62),
    );
    if (hole != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(hole!.inflate(8), const Radius.circular(16)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = AppColors.terracottaSoft,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) =>
      oldDelegate.hole != hole;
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
