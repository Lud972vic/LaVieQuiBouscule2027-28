# Plan de recette — démonstration complète

> Environnement **local uniquement**. Les comptes et mots de passe ci-dessous
> ne doivent jamais être utilisés en production.
>
> App : `http://127.0.0.1:8092`  
> Supabase : `http://127.0.0.1:55321`  
> Mailpit : `http://127.0.0.1:55324`  
> Studio : `http://127.0.0.1:55323`

## 0. Tests automatiques

### Lancer toute la suite

```powershell
cd C:\Users\Lud972vic\Documents\LaVieQuiBouscule
powershell -ExecutionPolicy Bypass -File scripts/run-demo-tests.ps1
```

Sans rebuild web (plus rapide pendant le développement) :

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run-demo-tests.ps1 -SkipBuild
```

### Ce que le script exécute

1. `flutter analyze`
2. `flutter test` — 23 tests
3. `flutter build web --release` (sauf `-SkipBuild`)
4. `supabase/tests/smoke.sql` :
   - Bob Premium / Alice gratuite ;
   - écriture gratuite bloquée (`42501`) ;
   - quota 250 Go (`54000`) ;
   - libération à date fixe ;
   - auto-review admin bloquée.

Le smoke SQL tourne dans une transaction terminée par `rollback` : il ne modifie
pas la base.

### Résultat attendu

```text
All tests passed!
SMOKE TESTS OK
TOUS LES TESTS AUTOMATIQUES SONT PASSES
```

### Ce qui reste manuel

Caméra/micro, Stripe Checkout réel, MFA TOTP, Resend, LM Studio/Whisper,
sauvegarde/restauration, visuel et accessibilité. Détail :
`Docs/TEST/AUTOMATED_TESTS.md`.

## 1. Comptes de test

| Rôle | E-mail | Mot de passe | Particularité |
|---|---|---|---|
| Admin site | `admin@laviequibouscule.fr` | *voir gestionnaire de secrets* | `is_admin`, MFA à enrôler |
| Premium actif | `bob@local.fr` | `Demo1234!` | abonnement actif, portail Stripe |
| Essai Premium | `demo.camille@laviequibouscule.test` | `Demo1234!` | `trialing`, engagement 12 mois |
| Gratuit | `demo.nina@laviequibouscule.test` | `Demo1234!` | lecture seule |
| Membre démo | `demo.paul@laviequibouscule.test` | `Demo1234!` | cercle Martin |
| Membre démo | `demo.jeanne@laviequibouscule.test` | `Demo1234!` | cercle Dupont |
| Membre démo | `demo.marc@laviequibouscule.test` | `Demo1234!` | cousins |
| Membre démo | `demo.suzanne@laviequibouscule.test` | `Demo1234!` | tribu vacances |
| Membre démo | `demo.hugo@laviequibouscule.test` | `Demo1234!` | famille élargie |
| Bot démo | `demo.bot@laviequibouscule.test` | `Demo1234!` | créateur des cercles |

> Les comptes `demo.*` sont recréés par **Créer la démo**. Le mot de passe
> commun est `Demo1234!`.

## 2. Avant de tester

```bash
supabase start
supabase functions serve --env-file supabase/functions/.env
cd app && flutter run -d chrome
```

- LM Studio : charger `qwen/qwen4-35b-a3b`, API `http://localhost:1234/v1`.
- `ai_enabled = true` dans `app_settings`.
- Stripe : `stripe listen --forward-to http://127.0.0.1:55321/functions/v1/stripe-webhook`.
- Mailpit : `http://127.0.0.1:55324`.

## 3. Démo de base

1. Se connecter avec l’admin.
2. **Accueil → Outils de test → Créer la démo**.
3. Vérifier :
   - 5 cercles ;
   - invitations en attente ;
   - messages, médias, réactions ;
   - documents ;
   - albums, souvenirs, favoris, commentaires ;
   - notifications.
4. **Purger** : tout le contenu de démo doit disparaître sans toucher aux comptes.

## 4. Authentification et profil

- [x] Connexion admin.
- [x] Déconnexion / reconnexion.
- [x] Modifier le nom affiché.
- [x] Changer la photo de profil.
- [x] Vérifier l’e-mail affiché.
- [x] Mot de passe oublié (Mailpit).
- [x] Compte sans MFA : décisions admin bloquées.
- [x] Enrôler TOTP dans **Profil → Sécurité admin**.
- [x] Après TOTP, une décision admin demande `aal2`.

> **Recette du 16/12/2026** : 9/9 validés.
> « Mot de passe oublié » livré et testé : lien sur la connexion, e-mail
> Mailpit, écran de nouveau mot de passe (code PKCE ou jetons), et étape
> TOTP si la MFA est activée (élévation `aal2` avant la mise à jour).
> TOTP testé sur un compte admin temporaire (le compte admin de recette a
> déjà un facteur vérifié) : enrôlement, QR/secret, passage `aal2` et
> blocage sans MFA confirmés (`42501 Double authentification admin requise`).

## 5. Onboarding et visites

- [x] Nouveau compte : onboarding 3 écrans.
- [x] « Passer » ne bloque pas l’accueil.
- [x] Visite automatique à la première page.
- [x] Spotlight sur l’élément réel.
- [x] Suivant / Précédent / Passer.
- [x] Désactiver « Visites automatiques ».
- [x] Rejouer une visite depuis **Profil → Visites guidées**.
- [x] Réinitialiser `tour_seen_pages` pour revoir l’auto.

> **Recette du 16/12/2026** : 8/8 validés sur un compte neuf.
> L'onboarding et les visites s'affichent correctement (textes sur canvas,
> non exposés en accessibilité) ; le rejeu se fait depuis la carte
> « Visites guidées » de l'écran Préférences (chips = cases à cocher
> sémantiques).

## 6. Cercles et rôles

- [x] Créer un cercle (Premium).
- [x] Créer un cercle avec un compte gratuit → upsell Premium.
- [x] Inviter un membre.
- [x] Accepter une invitation.
- [x] Refuser une invitation.
- [x] Renommer un cercle (owner/admin).
- [x] Quitter un cercle (membre).
- [x] Retirer un membre (owner/admin).
- [x] Vérifier qu’un membre retiré perd l’accès au chat.
- [x] Tester les rôles owner / admin / member / guest.

> **Recette du 16/12/2026** : 10/10 validés.
> Précisions (validées, D-86) : le renommage par un **admin gratuit** est
> bloqué par le verrou Premium (D-65) hors période d’essai ; un admin
> Premium renomme bien. Un membre ou un invité qui tente de renommer reçoit
> `200` mais **0 ligne modifiée** (RLS). Le rôle `guest` peut écrire dans le
> chat : aucune restriction lecture seule n’est appliquée en base.
> Le retrait coupe bien l’accès au salon (0 conversation, message `403`).

## 7. Discussion

- [x] Envoyer un texte.
- [x] Répondre à un message.
- [x] Envoyer une photo.
- [x] Envoyer une vidéo.
- [x] Envoyer un fichier.
- [x] Enregistrer un vocal (micro).
- [x] Annuler un vocal.
- [x] Réagir avec un emoji.
- [x] Changer d’emoji : une seule réaction conservée.
- [x] Retirer sa réaction.
- [x] Créer un document depuis le chat.
- [x] Ouvrir une carte document en modale.
- [x] Compte gratuit : envoi/réaction bloqués avec upsell.
- [x] Rafraîchir et vérifier la pagination des anciens messages.

> **Recette du 16/12/2026** : 14/14 validés.
> Photo, vidéo et fichier : envoi via le chemin média (upload Storage +
> message) et affichage dans le chat ; le sélecteur de fichiers du
> navigateur n’a pas été automatisé. Vocal : enregistrement, annulation et
> envoi (avec légende) validés au micro simulé. Réactions : ❤️, remplacement
> par 👍 (une seule conservée), retrait. Document créé depuis le chat
> (titre) et carte ouverte en modale. Compte gratuit : envoi bloqué avec
> upsell, réaction refusée par le serveur (`42501`). Pagination : 40
> messages, remontée jusqu’à « Message 1 sur 40 ».

## 8. Documents

- [x] Créer un document Quill.
- [x] Mettre en forme : titre, gras, italique, liste, citation, lien.
- [x] Modifier et enregistrer.
- [x] Partager dans le chat.
- [x] Vérifier que le message contient une référence, pas une copie.
- [x] Télécharger en PDF.
- [x] Vérifier le rendu PDF (accents, titres, listes).

> **Recette du 16/12/2026** : 7/7 validés.
> Delta vérifié : gras, italique, liste à puces, citation (`blockquote`)
> et lien. Partage : message avec `document_id`, `body` NULL (référence,
> pas copie).
> **Export PDF livré** : bouton « Télécharger en PDF » dans l’éditeur,
> polices Lato embarquées (`assets/fonts`) pour les accents et les puces,
> nom de fichier conservant les accents (`Rapport_été_2026.pdf`). Rendu
> visuel contrôlé : titre, accents, puces, citation, lien. Limite connue :
> le texte extrait par `pdftotext` reste mal encodé (copier-coller et
> recherche), sans impact sur le rendu — à améliorer plus tard.
> Note technique : la saisie automatisée de l’éditeur Quill nécessite
> d’ouvrir l’éditeur hors couche d’accessibilité Flutter (particularité
> de l’automatisation, sans impact utilisateur).
> Correctif : un lien direct vers un album charge désormais son titre par
> l’ID (plus de « Album » générique).

## 9. Souvenirs / albums

- [x] Créer un album.
- [x] Ajouter photo/vidéo.
- [x] Ouvrir un média.
- [x] Retirer un média.
- [x] Aimer un album.
- [x] Commenter un album.
- [x] Supprimer son commentaire.
- [x] Rechercher un album.
- [x] Filtrer « Favoris ».
- [x] Exporter un album en ZIP.
- [x] Exporter le cercle complet (albums, souvenirs, documents, chat HTML).
- [x] Vérifier les vidéos/audios intégrés dans le HTML.
- [x] Créer un souvenir daté.
- [x] Vérifier la timeline par année.
- [x] Filtrer par année / favoris / recherche.
- [x] Aimer et commenter un souvenir.
- [x] Compte gratuit : création/commentaire/favori bloqués.

> **Recette du 16/12/2026** : 17/17 validés.
> Album créé via l’UI, 2 photos + 1 vidéo ajoutées par le sélecteur de
> fichiers ; visionneuse (suivant/précédent, diaporama) et retrait d’un
> média. Like, commentaire et suppression du commentaire. Recherche et
> filtre « Favoris ». Exports : album ZIP (médias + `album.json`) et
> cercle complet (albums, souvenirs, documents, `chat/chat.html`), avec
> `<video>`/`<audio>` qui se chargent (`readyState` 4). Timeline par année
> (2024/2025/2026) et filtres année/favoris/recherche. Compte gratuit :
> upsell à la création, et refus `42501` pour album, commentaire, favori,
> souvenir et leurs actions sociales.
> Correctif de recette : les noms de médias du ZIP du cercle conservent
> désormais leur extension (`04-note.wav`, `05-clip.mp4`) pour la lecture
> du HTML hors Chrome.

## 10. Recherche globale

- [x] Chercher un message.
- [x] Chercher un document.
- [x] Chercher un souvenir.
- [x] Chercher un album.
- [x] Vérifier qu’un non-membre ne voit pas les résultats.
- [x] Vérifier le lien direct vers le contenu.

> **Recette du 16/12/2026** : 6/6 validés.
> Un terme unique remonte les quatre types (message, document, souvenir,
> album). Un non-membre obtient « Aucun résultat ». Chaque résultat ouvre
> le bon contenu : chat, éditeur de document, Notre histoire, album.
> Correctif : la navigation utilise désormais `context.go` ; l’URL devient
> `/chat/...`, `/documents/...`, `/story` ou `/albums/...` et le lien est
> partageable/rechargeable.
> Correctif d’accessibilité : `PressableScale` expose désormais `onTap`
> à la sémantique, les cartes sont activables par un lecteur d’écran.

## 11. Contacts de confiance et kit

- [x] Désigner un contact A (compte existant).
- [x] Désigner un contact B.
- [x] Accepter l’invitation côté contact.
- [x] Refuser une désignation.
- [x] Remplacer un contact.
- [x] Générer le kit : 2 PDF + 1 ZIP.
- [x] Vérifier que les deux parts sont différentes.
- [x] Tester le kit avec les codes A/B.
- [x] Vérifier le compteur et la date du dernier test.
- [x] Régénérer : ancienne version révoquée.
- [x] Vérifier le rappel annuel (`legacy_kit_test_due`).

> **Recette du 20/12/2026** : 11/11 validés.
> Contacts A/B désignés puis acceptés ; contact C refusé (`declined`,
> inactif) ; remplacement d’une part puis restauration. Kit généré :
> 2 PDF (mêmes tailles, **SHA différents**) + ZIP (`manifest.enc` +
> `LISEZ-MOI.txt`, aucun contenu en clair). Test avec les codes Base64
> A/B : succès, `test_count = 1` et `last_tested_at` renseigné.
> Régénération : version 1 `revoked`, version 2 `active`. Rappel annuel :
> `check_continuity_kit_tests()` crée une notification
> `legacy_kit_test_due` et renseigne `last_test_reminder_at` ; un second
> passage immédiat ne crée pas de doublon.

## 12. Messages différés

- [x] Créer un message à date fixe.
- [x] Créer un message « au décès ».
- [x] Ajouter un fichier, une photo, une vidéo, un audio, un document Quill.
- [x] Vérifier le chiffrement XChaCha20.
- [x] Supprimer définitivement un message.
- [x] Vérifier que la suppression nettoie les pièces jointes.
- [x] Libérer un message à date fixe (`release_due_legacy_messages`).
- [x] Vérifier la boîte **Messages reçus**.
- [x] Vérifier le refus pour un non-destinataire.

> **Recette du 20/12/2026** : 9/9 validés.
> Messages à date fixe et « au décès » scellés ; pièces jointes fichier,
> photo, vidéo, audio et document Quill (`.quill.json`). Chiffrement
> **XChaCha20-Poly1305** : enveloppes `alg`, `nonce`, `cipher`, `mac` ;
> aucun texte en clair dans `content_envelope` ni dans le bucket
> `legacy-media`. Suppression définitive : message et pièces jointes à 0,
> fichier Storage supprimé. Libération : `release_due_legacy_messages()`
> → `released`, notifications aux deux destinataires ; la boîte
> « Messages reçus » de R1 déchiffre le contenu ; R3 (non-destinataire)
> ne voit rien et reçoit `400 Message non accessible`.

## 13. Décès, revue et audit

- [x] Un contact dépose un acte (PDF/JPG/PNG) + autorité/référence/date.
- [x] Vérifier le statut `pending`.
- [x] Vérifier la notification propriétaire.
- [x] Admin sans MFA : décision bloquée.
- [x] Admin avec TOTP : peut ouvrir l’acte.
- [x] Vérifier l’audit `legacy_certificate.view`.
- [x] Valider → `grace` 14 jours.
- [x] Refuser → `cancelled` + motif.
- [x] Propriétaire « Je suis en vie » → dossiers annulés.
- [x] Simuler la fin de grâce → messages libérés.
- [x] Vérifier les notifications et e-mails.
- [x] Vérifier qu’un admin ne peut pas traiter son propre dossier.

> **Recette du 20/12/2026** : 12/12 validés.
> Acte déposé par le contact (autorité, référence, date) → dossiers
> `pending` + notification propriétaire. Admin sans MFA : `400` aal2 ;
> admin avec TOTP : liste, ouverture de l’acte (200), audit
> `legacy_certificate.view`, validation → `grace` 14 jours, puis
> libération des messages à la fin de la grâce. Refus → `cancelled` avec
> motif. « Je suis en vie » annule les dossiers **en grâce** (l’UI ne le
> propose que dans ce cas). Auto-revue admin : `400 Un administrateur ne
> peut pas traiter son propre dossier`.
> **Correctif** : migration `20261256000000_email_types_fix.sql` — la
> migration d’invitation avait réduit la liste des types d’e-mails et
> supprimé silencieusement les e-mails « acte déposé », « refusé » et
> « revue ». La liste complète est rétablie et les trois e-mails repartent.

## 14. Activité et e-mails

- [x] Simuler 30 jours → notification + e-mail.
- [x] Simuler 60 jours → second rappel.
- [x] Simuler 90 jours → contact de confiance prévenu.
- [x] Ouvrir l’app remet le compteur à zéro.
- [x] Vérifier Mailpit.
- [x] Passer en Resend et vérifier le webhook.
- [x] Vérifier `/admin/emails` : livrés, rebonds, plaintes.
- [x] Vérifier l’alerte admin sur rebond/plainte.

> **Recette du 20/12/2026** : 8/8 validés.
> 30 j : notification + e-mail « Comment allez-vous ? » ; 60 j :
> « Toujours là ? » ; 90 j : contact prévenu « Prenez des nouvelles de … ».
> Ouvrir l’app remet `last_stage` à 0 et aucun nouveau rappel ne part.
> Mailpit : les trois e-mails sont reçus. Fournisseur basculé en
> `resend` ; webhook signé Svix : livré, rebond et plainte → `200`,
> signature invalide → `400`. `/admin/emails` : total 6 (2 livrés,
> 2 rebonds, 2 plaintes). `admin_alerts()` remonte `email_issues = 4`.
> Note : le secret webhook de test est dans `supabase/functions/.env`
> (ignoré) ; en production, utiliser le secret Resend.

## 15. Premium

- [x] Compte gratuit : lecture seule + bandeau.
- [x] Passer Premium : essai 15 jours.
- [x] Vérifier `trialing` et engagement à la fin de l’essai.
- [x] Payer avec `4242 4242 4242 4242`.
- [x] Vérifier `active` après webhook.
- [x] Vérifier le quota 250 Go (upload dépassant).
- [x] Portail Stripe : moyen de paiement/factures, annulation désactivée.
- [x] Annuler l’essai : actif jusqu’à la fin, pas de débit.
- [x] Résiliation avant 12 mois : refus 403.
- [x] Résiliation après échéance : programmée.
- [x] Vérifier l’accès Premium aux écritures.

> **Recette du 20/12/2026** : 11/11 validés.
> Compte gratuit : bandeau lecture seule. Checkout avec `4242` : essai
> 15 jours, statut `trialing`, `trial_end` au 04/01/2027, engagement
> 12 mois après l’essai. Fin d’essai (Stripe) → webhook → `active`.
> Quota 250 Go : dépassement refusé (`500`, message dédié). Portail :
> Wallet/Historique disponibles, **annulation absente**. Annulation
> d’essai : `trialing` + `cancel_at_period_end`, facture **0 €**.
> Résiliation avant 12 mois : `403` avec la date d’échéance ; après
> échéance : programmée. Écritures Premium : création de cercle `200`.
> Note : Checkout automatisé avec la carte de test 4242 ; les
> abonnements et clients Stripe de test ont été supprimés.

## 16. IA locale

- [x] LM Studio chargé, `/v1/models` répond.
- [x] `/assistant` : carte santé « LM Studio prêt ».
- [x] Poser une question simple.
- [x] Vérifier qu’aucune requête cloud n’est faite.
- [x] Quota IA : 50 requêtes/jour.
- [x] Whisper non configuré : transcription indisponible.
- [x] Désactiver `ai_enabled` : message clair.

> **Recette du 20/12/2026** : 7/7 validés.
> Le fournisseur local est **Ollama** (`qwen2.5:7b`) et non LM Studio :
> `/api/tags` répond, la carte santé affiche « Ollama répond · Whisper
> prêt ». Question simple répondue. Aucune requête cloud : l’assistant
> n’appelle que l’URL Ollama locale et l’UI indique « sans cloud ».
> Quota 50/jour : `429 Quota IA quotidien atteint` (après correctif).
> Whisper non configuré : `503 Whisper local n’est pas configuré`.
> `ai_enabled=false` : santé `enabled:false` et assistant
> `503 L’IA locale est désactivée`.
> **Correctif** : `consume_ai_quota` était appelé sans vérifier l’erreur
> retournée par supabase-js (qui ne lève pas), donc le quota n’était pas
> appliqué dans `ai-assistant` et `ai-transcribe`. L’erreur est désormais
> contrôlée et renvoyée en `429`.

## 17. Sauvegarde / restauration

- [x] Lancer `scripts/backup-local.ps1`.
- [x] Vérifier le ZIP : `database.sql` + `storage/`.
- [x] Vérifier les `INSERT INTO`.
- [x] Restaurer dans `restore_test`.
- [x] Vérifier les compteurs.
- [x] Supprimer `restore_test`.
- [x] Vérifier `/admin/backup`.
- [x] Planifier Task Scheduler.

> **Recette du 20/12/2026** : 8/8 validés.
> Script corrigé : repli `npx` si le CLI n’est pas dans le PATH, et dump
> **schéma + données** (`--data-only --schema public,auth`) ; sans cela
> le ZIP ne contenait que le schéma et l’auth. Le ZIP contient
> `database.sql` + `storage/`, avec les données en `INSERT INTO`
> (`"public"."profiles"`, etc.). Restauration dans `restore_test` :
> profils 17, cercles 10, messages 51, messages différés 2, médias 18,
> identiques à la source ; base supprimée. `/admin/backup` et
> `admin_alerts` : `last_backup_at` renseigné, `backup_stale=false`.
> Task Scheduler : tâche créée (03:30), exécutée à la demande (dernier
> résultat 0), nouveau ZIP + ligne `backup_runs`, puis supprimée.
> Correctif : le script copie la racine réelle du Storage ; le ZIP contient
> désormais `storage/media/`, `storage/legacy-media/`, etc. (plus de
> `stub/stub`).

## 18. Sécurité / RLS

- [x] Non-membre : pas d’accès au cercle/chat/documents.
- [x] Non-destinataire : pas d’accès aux messages reçus.
- [x] Non-admin : pas d’accès à `/admin/*`.
- [x] Gratuit : écritures refusées côté base.
- [x] Admin non MFA : décision refusée.
- [x] Admin propriétaire : auto-review refusée.
- [x] Tester les URL signées expirées.
- [x] Vérifier `audit_logs` immuable.
- [x] Vérifier qu’aucun secret n’est dans le dépôt.

> **Recette du 20/12/2026** : 9/9 validés.
> Non-membre : 0 ligne sur circles, messages, documents, albums,
> souvenirs et médias. Destinataire 200 / non-destinataire 400. Non-admin
> 403. Compte gratuit : lecture 200, écritures 403 (`42501`). Admin sans
> MFA : 403/400. Auto-revue : 400. URL signée : 200 puis **400 après
> expiration**. `audit_logs` : UPDATE/DELETE refusés (append-only) et
> lecture limitée à `actor_id = auth.uid()`. Secrets : aucun `.env` suivi
> (seulement `.env.example`), fichiers sensibles ignorés, aucun
> `sk_live`/`sk_test`/`whsec`/`re_` dans le code suivi.

## 19. Responsive / accessibilité

- [x] Mobile étroit (360 px).
- [x] Desktop large (> 1000 px).
- [x] Navigation clavier.
- [x] Contraste des textes.
- [x] Lecteur d’écran sur les boutons principaux.
- [x] Zoom navigateur 200 %.
- [x] Visites guidées sur mobile/desktop.

> **Recette du 21/12/2026** : 7/7 validés.
> **Responsive** : 8 écrans (accueil, cercles, discussion, album,
> histoire, profil, transmission, assistant) sans débordement
> horizontal à **360**, **1440** et **1920 px** (`scrollWidth =
> innerWidth`). Zoom 200 % simulé en 720×450 : aucun débordement.
> **Clavier** : connexion — e-mail → mot de passe → afficher → mot de
> passe oublié → se connecter → créer un compte ; accueil — Tab 11
> atteint « Cercles », Entrée ouvre `/#/circles`.
> **Contraste** : vert 10,33:1 ; texte doux 5,96:1 ; terracotta encre
> 6,57:1 ; charbon 13,14:1 ; ivoire/vert profond 12,72:1 ; blanc sur
> terracotta encre 7,22:1. Le terracotta pur (2,96:1) reste décoratif
> (points, icônes), jamais utilisé pour du texte.
> **Lecteur d’écran** : 0 bouton sans libellé sur l’accueil (24),
> la discussion (23), Premium (2) et la connexion (4).
> **Visites** : 3 étapes à 360 px et 1440 px, « Suivant » avance.

> **Anomalies corrigées pendant la recette** :
> 1. Carte de visite guidée invisible à 360 px : largeur 332 px
>    laissait une plage `clamp(16, 12)` invalide → largeur
>    `size.width - 32` (marge garantie de 16 px).
> 2. Badges de compteur : blanc 9-10 px sur terracotta = 3,25:1
>    (échec AA) → fond `terracottaInk` = 7,22:1 (barre latérale,
>    accueil, cercles, discussions).
> 3. Vignette photo de discussion sans libellé → `Semantics`
>    « Agrandir la photo » (clé `chatOpenPhoto`, FR/EN).

## 20. Fin de recette

- [x] Purger la démo.
- [x] Vérifier que les comptes et réglages restent.
- [x] Vérifier qu’aucune donnée de démo ne subsiste.
- [x] Consigner les anomalies.
- [x] Mettre à jour ce fichier et `CHANGELOG.md`.

> **Recette du 21/12/2026** : 5/5 validés.
> **Purge** : `demo_purge()` exécutée pour `demo.paul` → 7 cercles et
> 84 notifications supprimés. Résidus d’anciennes démos sous le compte
> admin nettoyés : 12 objets Storage + 12 `media_assets` + 8
> notifications.
> **Comptes et réglages** : `auth.users` = 17 et `app_settings` = 21
> avant/après ; `demo.paul` se connecte toujours (200).
> **Aucune donnée de démo** : 0 objet `*/demo/*`, 0 `media_assets` de
> démo, 0 notification de démo, 0 cercle du bot. Les 3 cercles,
> 11 messages, 1 album, 2 souvenirs, 3 documents et 6 médias restants
> appartiennent aux comptes réels (`ludovic`, `aurore`).
> **Anomalies** : consignées ci-dessus (section 19) et dans
> `Docs/MD/CHANGELOG.md.md` (version 1.07).


## Compte admin back-office

- `admin@laviequibouscule.fr` — mot de passe hors dépôt
- `ludovic@local.fr` — mot de passe hors dépôt
- `aurore@local.fr` — mot de passe hors dépôt
- Enrôler la MFA/TOTP avant toute action admin.
- Tester : recherche, suspension, réactivation, reset MFA, promotion, essai offert, geste commercial, historique, signalement, masquage, export audit, alertes.
