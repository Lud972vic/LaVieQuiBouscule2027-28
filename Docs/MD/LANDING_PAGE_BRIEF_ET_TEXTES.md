# BRIEF ET TEXTES — LANDING PAGE

**Projet :** La vie qui bouscule
**Document :** brief de conception, de contenu et de discours public
**Version :** 0.10
**Date :** 1er décembre 2026
**Statut :** proposition à valider — phase de pré-lancement retenue, choix éditoriaux, techniques et domaine validés, vitrine statique sans collecte réalisée (D-35), collecte et liste d'attente suspendues (D-34) ; fonds de dotation supprimé et kit de continuité révisé (D-38, D-39)
**Périmètre :** page publique, site vitrine, centre de confiance, pages légales associées
**Source de vérité :** `DECISIONS.md` version 0.23, `AUDIT_ARCHITECTURAL_V0.1.md`, cahier des charges, design system

> **Révision 0.9 — 1er décembre 2026 (D-35).** La vitrine effectivement réalisée est une version statique **sans collecte** : aucun formulaire, aucune liste d'attente, aucun compte, aucun analytics. Les sections de ce brief qui décrivent la liste d'attente, les formulaires et le CMS sont conservées pour la phase suivante ; elles ne s'appliquent pas à la publication actuelle. Voir `DECISIONS.md` D-35 et `landing/README.md`.

> **Révision 0.10 — 1er décembre 2026 (D-36 à D-39).** Le fonds de dotation est supprimé (D-39) ; le kit de continuité est détenu par les deux contacts de confiance avec libération automatique après fermeture (D-38) ; le plancher de conservation des messages différés passe de 30 à 5 ans (D-37) ; la transmission est simplifiée : date de remise obligatoire, 4 relances, option « au décès » avec acte et grâce de 14 jours, bouton « En vie » (D-36). Tous les textes mentionnant le fonds, l'avocat ou les 30 ans ont été corrigés.

---

## 0. Résumé exécutif

La landing page doit faire trois choses, dans cet ordre :

1. **Faire comprendre** ce qu’est La vie qui bouscule : un espace familial privé pour conserver les souvenirs, raconter l’histoire d’une famille et transmettre des messages différés.
2. **Rassurer** sur la confidentialité, la sécurité et la transmission, sans promettre l’impossible.
3. **Informer** : permettre de comprendre l’avancement et d’écrire à l’équipe. La liste d’attente reste prévue pour une phase ultérieure (D-30, D-34).

La promesse centrale :

> **Un espace privé pour les souvenirs et les mots de votre famille.**

La signature de marque reste :

> **Les liens d’aujourd’hui. Les mots pour demain.**

**Phase retenue : pré-lancement sans collecte.** La page ne promet pas de compte immédiat et ne collecte aucune donnée. Elle présente le projet et invite à écrire par e-mail. La liste d’attente sera rouverte après décision juridique.

Le différenciateur n’est pas le stockage. C’est la **confiance sur plusieurs décennies** : des cercles fermés, aucun administrateur qui parcourt les contenus, un export exceptionnel encadré, des messages différés protégés et un kit de continuité détenu par les contacts de confiance.

La page doit vendre cette confiance avec des mots simples, des preuves vérifiables et une honnêteté sur les limites. Elle ne doit jamais utiliser les formulations « zéro connaissance », « chiffrement de bout en bout » ou « même nous ne pouvons pas lire » tant que les audits ne les ont pas confirmées.

---

## 1. Objectifs et critères de succès

### 1.1 Objectifs business

| Objectif | Indicateur | Cible initiale à calibrer |
|---|---|---|
| Faire connaître le projet | Trafic qualifié, inscrits liste d’attente | À définir |
| Mesurer l’intérêt pour l’ouverture | Taux de confirmation après double opt-in | À définir |
| Mesurer l’intérêt Premium | Clics « Être prévenu à l’ouverture », demandes d’information | À définir |
| Crédibiliser la sécurité | Consultation du centre de confiance, compréhension du modèle | 70 % des testeurs savent expliquer « qui peut voir quoi » |
| Référencement | Positions sur les requêtes cœur | À définir après recherche de mots-clés |
| Accessibilité | Conformité WCAG 2.2 AA | Audit avant lancement |

### 1.2 Objectifs de compréhension

À la fin de la page, le visiteur doit pouvoir répondre sans hésiter :

- Ce que fait La vie qui bouscule.
- Ce qu’elle ne fait pas : réseau social public, cloud banal, notaire, service funéraire.
- Qui peut voir ses contenus.
- Ce qu’un administrateur peut ou ne peut pas faire.
- Ce qui se passe après un décès.
- Ce qui se passe s’il arrête son abonnement.
- Ce qui se passe si la plateforme disparaît.
- Combien ça coûte et pourquoi.

### 1.3 Objectifs de conversion

Trois phases possibles, à décider avant le design :

| Phase | Objectif principal | CTA principal |
|---|---|---|
| **Pré-lancement — retenu** | Constituer une liste d’attente | « Rejoindre la liste d’attente » |
| Bêta privée | Recruter des testeurs | « Demander un accès » |
| Lancement | Créer un compte gratuit, puis Premium | « Créer mon espace familial » |

**Phase retenue : pré-lancement.** La première landing page ne promet pas encore de compte immédiat. Tous les CTA de conversion renvoient à la liste d’attente. Les CTA « Se connecter », « Créer un compte » et « Choisir Premium » sont réservés au lancement.

**Écart assumé par rapport au CDC §12.7 :** la page de pré-lancement ne comporte ni bouton de création de compte ni bouton de connexion. Ils seront ajoutés à l’ouverture, avec les CTA de lancement.

La page doit pouvoir fonctionner dans les trois phases avec un seul jeu de sections et des CTA configurables.

---

## 2. Audiences et intentions

### 2.1 Personas de référence

| Persona | Profil | Ce qu’il cherche | Objection principale | Message clé |
|---|---|---|---|---|
| Henri, 78 ans | Grand-père, utilise surtout la voix | Laisser des mots à ses petits-enfants, sans technique | « C’est trop compliqué pour moi » | « Parlez. Nous nous occupons du reste. » |
| Marie, 75 ans | Grand-mère, albums photos | Retrouver et partager les souvenirs | « Mes photos sont déjà dans mon téléphone » | « Un endroit sûr, où toute la famille les retrouve. » |
| Sophie, 48 ans | Mère, organisatrice, payeuse | Réunir la famille, organiser, transmettre | « Encore une application de plus » | « Un seul espace privé, pas un réseau social de plus. » |
| Emma, 22 ans | Petite-fille, reçoit des messages | Des mots personnels, au bon moment | « Est-ce que c’est morbide ? » | « Des mots pour la vie, pas pour la peur. » |
| Lucas, 16 ans | Adolescent, profil encadré | Voir les souvenirs autorisés | « Est-ce que mes parents vont tout voir ? » | « Un espace adapté, avec des permissions claires. » |
| Le proche méfiant | Sensible à la vie privée | Savoir qui accède à quoi | « Les employés peuvent-ils lire ? » | « Aucun administrateur ne parcourt vos contenus. » |

### 2.2 Jobs to be done

- **Conserver** : ne pas perdre les photos, vidéos, voix et récits.
- **Organiser** : retrouver facilement un souvenir, une période, une personne.
- **Partager** : donner accès à un cercle choisi, sans exposition publique.
- **Raconter** : construire une histoire familiale à plusieurs.
- **Transmettre** : préparer des mots pour plus tard, avec des règles claires.
- **Rassurer** : savoir qui peut voir quoi, et ce qui se passe après.

### 2.3 Objections à traiter

| Objection | Réponse courte | Où |
|---|---|---|
| « C’est un réseau social de plus ? » | Non. Cercles fermés, pas de fil public, pas d’algorithme. | Hero, section « Ce que nous ne faisons pas » |
| « Les administrateurs peuvent lire ? » | Pas d’accès quotidien. Export exceptionnel encadré, sans lecture à l’écran. | Section confidentialité, FAQ |
| « C’est morbide ? » | Non. On parle de vie, de liens et de mots pour demain. | Ton, hero, section transmission |
| « Que se passe-t-il si j’arrête ? » | 12 mois pour récupérer, conservation 3 ans pour les contenus courants, messages différés conservés jusqu’à libération. | FAQ, tarifs |
| « Et si vous disparaissez ? » | Fonds de conservation + kit de continuité. | Section continuité |
| « Pourquoi 10 € ? » | Stockage, sauvegardes, sécurité, conservation longue durée, fonds dédié. | Tarifs, transparence |
| « Puis-je exporter mes données ? » | Oui, toujours pour vos propres contenus. | FAQ, centre de confiance |
| « Est-ce un testament ? » | Non. Aucune valeur successorale. | FAQ, mentions légales |

---

## 3. Positionnement

### 3.1 Catégorie

**Un espace familial privé de mémoire et de transmission.**

Ce n’est pas :

- un réseau social public ;
- un simple cloud de stockage ;
- un service funéraire ;
- un notaire ou un testament ;
- un coffre-fort numérique sans âme.

### 3.2 Promesse

> **Vos souvenirs restent dans votre famille.**
> **Vos mots arrivent au bon moment.**

### 3.3 Raisons de croire

- Cercles fermés et permissions indépendantes de l’abonnement.
- Aucun administrateur ne parcourt les contenus dans l’interface.
- Export exceptionnel vers un destinataire vérifié, sans lecture administrateur, avec quorum, alerte et journal.
- Messages différés scellés, libérés après un décès documenté et 14 jours de grâce.
- L’inactivité ne déclenche jamais un décès.
- Kit de continuité détenu par les contacts de confiance.
- Hébergement européen prévu pour vos données, chiffrement au repos et en transit.
- Export de ses propres contenus, sans lock-in.
- Aucune publicité, aucune revente de données, aucun entraînement IA sans consentement.

### 3.4 Pitchs

**Pitch 30 secondes :**
> La vie qui bouscule est un espace familial privé pour réunir les photos, les voix, les histoires et les messages que l’on veut transmettre. Les proches consultent gratuitement. Les membres Premium participent, organisent et préparent des messages différés. La plateforme est conçue pour que ces souvenirs restent privés, exportables et transmissibles, même après nous.

**Pitch 100 mots :**
> Nos souvenirs sont dispersés entre les téléphones, les clouds et les applications. La vie qui bouscule les réunit dans un espace familial privé : photos, vidéos, audios, récits, albums et timeline. Chaque cercle a ses règles. Les messages différés restent scellés jusqu’à la date choisie ou après un décès documenté, avec une période de grâce de 14 jours. Aucun administrateur ne parcourt les contenus. Un export exceptionnel vers une famille ou une autorité reste possible, sans lecture à l’écran, avec quorum, alerte et journal. Un kit de continuité, détenu par les contacts de confiance, protège la promesse sur le long terme.

---

## 4. Architecture narrative de la page

### 4.1 Ordre des sections

| # | Section | Objectif | CTA |
|---|---|---|---|
| 1 | Header | Navigation, réassurance, inscription | Liste d’attente / Nous écrire |
| 2 | Hero | Comprendre la promesse en 5 secondes | Découvrir / Liste d’attente |
| 3 | Bandeau de confiance | Poser les preuves immédiates | — |
| 4 | Le constat | Créer l’identification émotionnelle | — |
| 5 | La réponse | Présenter les quatre piliers | Découvrir |
| 6 | Comment ça marche | Rendre le parcours concret | Liste d’attente |
| 7 | Confidentialité | Répondre à l’objection principale | Lire le centre de confiance |
| 8 | Transmission | Expliquer la livraison et l’export | Comprendre |
| 9 | Continuité | Prouver la promesse longue durée | Voir le fonds |
| 10 | Pour qui | Permettre à chacun de se reconnaître | Liste d’attente |
| 11 | Ce que nous ne ferons jamais | Créer la confiance par les limites | — |
| 12 | Tarifs | Clarifier gratuit/Premium | Être prévenu |
| 13 | Exemple de parcours | Rendre la promesse tangible | Liste d’attente |
| 14 | FAQ | Lever les dernières objections | — |
| 15 | CTA final | Convertir | Liste d’attente |
| 16 | Footer | Informations, légal, contact | — |

**Lecture pré-lancement :** aucun compte n’est ouvert. Les CTA de conversion invitent à la liste d’attente ; les CTA d’information restent inchangés.

### 4.2 Navigation

**Navigation principale :**
- Pourquoi ?
- Comment ça marche
- Confidentialité
- Tarifs
- FAQ

**Navigation secondaire :**
- Nous écrire
- Rejoindre la liste d’attente

**Footer :**
- Manifeste
- Sécurité
- Centre de confiance
- Tarifs
- FAQ
- Blog
- Contact
- CGU
- CGV
- Confidentialité
- Cookies
- Accessibilité
- Mentions légales

---

## 5. Textes complets

> Les textes ci-dessous sont une proposition éditoriale. Ils doivent être relus par un avocat avant publication, notamment pour les mentions de sécurité, de conservation, d’abonnement et de transmission.

### 5.1 Header

**Bandeau de pré-lancement (au-dessus du header) :**
> **Le projet prépare son ouverture.**
> Les engagements de sécurité, de conservation et de continuité décrits ici seront mis en œuvre à l’ouverture. Les preuves seront publiées au fur et à mesure : statuts du fonds, protocole de continuité, hébergement, résultats des audits réalisés.

**Logo :** La vie qui bouscule

**Navigation :**
Pourquoi ? · Comment ça marche · Confidentialité · Tarifs · FAQ

**Boutons :**
- Secondaire : « Nous écrire »
- Principal : « Rejoindre la liste d’attente »

**Microtexte sous le bouton :**
> Ouverture prochaine. Inscription sans engagement. Sans publicité.

---

### 5.2 Hero

**Sur-titre :**
> Les liens d’aujourd’hui. Les mots pour demain.

**Titre principal (H1) :**
> L’espace privé des souvenirs de famille.

**Sous-titre :**
> Réunissez les photos, les voix, les histoires et les messages de votre famille dans un espace privé, pensé pour durer et pour être transmis.

**Bouton principal :**
> Rejoindre la liste d’attente

**Bouton secondaire :**
> Découvrir comment ça marche

**Microtexte :**
> Ouverture prochaine. Gratuit pour consulter, Premium pour participer. Hébergement européen prévu pour vos données.

**Pré-lancement :** le bouton principal inscrit à la liste d’attente ; il n’ouvre pas de compte.

**Visuel :**
Une scène chaleureuse, lumineuse, sans esthétique funéraire : un album ouvert, une main qui tient un téléphone, une waveform audio discrète, plusieurs générations autour d’une table. Éviter les clichés de deuil, les bougies, les cimetières, les tons noirs.

**Variante retenue :**
- Sur-titre : « Les liens d’aujourd’hui. Les mots pour demain. »
- H1 : « L’espace privé des souvenirs de famille. »

**Variantes pour test A/B :**
- A : « L’espace privé des souvenirs de famille. » (variante retenue)
- B : « Les liens d’aujourd’hui. Les mots pour demain. » (signature en H1)
- C : « Vos souvenirs restent dans votre famille. »

---

### 5.3 Bandeau de confiance

**Libellé :** « Nos engagements de conception. »

Quatre promesses courtes, avec icônes discrètes :

> **Sans publicité.**
> **Sans revente de données.**
> **Sans entraînement IA sur vos contenus.**
> **Hébergement européen prévu pour vos données.**

Deuxième ligne :

> **Chiffré au repos et en transit.**
> **Aucun administrateur ne parcourt vos contenus.**
> **Export garanti de vos propres données.**

**Précision pré-lancement :** le site vitrine est hébergé par GitHub Pages, aux États-Unis. Les données de la liste d’attente sont stockées dans l’Union européenne. La migration vers un hébergeur européen est prévue avant l’ouverture des comptes.

---

### 5.4 Le constat

**Titre :**
> Nos souvenirs sont partout. Et parfois nulle part.

**Texte :**
> Combien de photos de famille dorment dans un téléphone ?
> Combien d’histoires n’ont jamais été racontées ?
> Combien de voix n’ont jamais été enregistrées ?
>
> Nos souvenirs sont dispersés entre les applications, les clouds et les appareils. Un jour, un compte ferme, un téléphone casse, une mémoire s’efface.
>
> La vie qui bouscule est née d’une idée simple : ce qui compte le plus mérite un endroit à part, privé et durable.

**Ton :** mélancolique mais pas sombre. On parle de vie, pas de mort.

---

### 5.5 La réponse

**Titre :**
> Un espace à part, pour ce qui compte le plus.

**Sous-titre :**
> Ni réseau social, ni simple cloud. Un espace familial privé qui réunit vos liens, vos souvenirs et vos mots.

**Quatre cartes :**

#### Communiquer
> Des échanges simples, dans un cercle fermé.
> Pas de fil public. Pas d’algorithme. Pas d’inconnus.

#### Conserver
> Photos, vidéos, audios et documents.
> Vos souvenirs restent organisés, exportables et sous votre contrôle.

#### Raconter
> Albums, histoires et timeline.
> La mémoire familiale se construit au fil des années, à plusieurs.

#### Transmettre
> Des messages scellés, remis un jour à ceux que vous aimez.
> Vous choisissez les destinataires, la date et les conditions.

**CTA :**
> Voir comment ça marche

---

### 5.6 Comment ça marche

**Titre :**
> Comment ça marche ?

**Sous-titre :**
> Quatre étapes, sans technique et sans engagement caché.

#### 1. Créez votre cercle
> Invitez vos proches. Choisissez les rôles et les permissions.
> Chaque famille garde ses règles.

#### 2. Rassemblez vos souvenirs
> Déposez vos photos, vidéos, audios et récits.
> Chaque contributeur garde le contrôle de ce qu’il partage.

#### 3. Préparez vos mots
> Écrivez, enregistrez, choisissez les destinataires.
> Vous décidez ce qui doit être transmis, et quand.

#### 4. Transmettez
> À la date choisie, ou après un décès documenté et 14 jours de grâce.
> Vos proches sont accompagnés, jamais laissés seuls.

**CTA :**
> Rejoindre la liste d’attente

---

### 5.7 Confidentialité et sécurité

**Titre :**
> Vos souvenirs restent privés.

**Sous-titre :**
> Pas de fil public. Pas d’accès administrateur pour parcourir vos contenus. Des règles claires, vérifiables, et des limites assumées.

#### Bloc 1 — Aucun accès quotidien
> Les administrateurs ne disposent pas d’un écran pour parcourir vos photos, vidéos ou messages.
> Ils voient les métadonnées nécessaires au support, jamais le contenu.

#### Bloc 2 — Un export encadré, pas un droit de lecture
> Si la loi ou une demande légitime l’exige, un contenu peut être exporté vers un destinataire vérifié : une famille ou une autorité.
> Trois approbations sur quatre. Un traitement automatisé scellé. Aucune lecture à l’écran. Une alerte. Un journal.
>
> **Un administrateur peut faire fournir un contenu. Il ne peut pas le regarder.**

#### Bloc 3 — Des traces vérifiables
> Chaque accès exceptionnel est journalisé, notifié lorsque la loi le permet, et revu par le DPO.

**Encadré « Ce que nous ne promettons pas : une sécurité magique » :**
> La plateforme détient une part du coffre de libération. La garantie est technique et procédurale : quorum, séparation des rôles, journal, alerte et audit.
> Les détails et les limites sont dans le centre de confiance.

**CTA :**
> Lire le centre de confiance

---

### 5.8 Transmission

**Titre :**
> Des mots pour plus tard, pas des messages perdus.

**Sous-titre :**
> Vous choisissez qui reçoit quoi, quand et dans quelles conditions.

#### Carte 1 — La livraison que vous choisissez
> À une date précise, ou après votre décès.
> Le message reste scellé jusque-là.
> Vous pouvez le modifier tant qu’il n’est pas libéré.

#### Carte 2 — Un cadre clair
> Un décès est documenté, vérifié, puis confirmé.
> Une période de grâce de 14 jours permet d’annuler ou de contester.
> Aucun message n’est libéré sur une simple inactivité.

#### Bloc « Et si une famille ou une autorité a besoin d’un contenu ? »
> Un export exceptionnel est possible, sans qu’un administrateur le lise.
> Il est encadré, tracé et notifié.
> Pour les messages différés, cet export n’est possible que sur obligation légale, avec une validation juridique renforcée.

**CTA :**
> Comprendre le coffre de libération

---

### 5.9 Continuité

**Titre :**
> Une promesse qui ne dépend pas d’une seule entreprise.

**Sous-titre :**
> Nous avons prévu la suite, même si nous ne sommes plus là.

#### Carte 1 — La conservation
> Vos messages différés restent scellés jusqu’à leur libération, avec un plancher de 5 ans.
> Ils sont financés par les revenus de la plateforme, sans frais caché.

#### Carte 2 — Le kit de continuité
> Les deux contacts de confiance que vous désignez détiennent chacun une part du kit de continuité.
> Si la plateforme venait à fermer, après 90 jours d’indisponibilité et sur présentation d’un document officiel, les deux contacts peuvent agir ensemble pour libérer vos messages.
> Pas d’avocat, pas de frais : la continuité repose sur vos proches.

**Phrase de clôture :**
> Ce n’est pas une garantie éternelle. C’est une architecture conçue pour durer.

---

### 5.10 Pour qui

**Titre :**
> Pour les familles qui veulent garder le lien.

**Sous-titre :**
> De la voix des grands-parents aux souvenirs des plus jeunes.

#### Les grands-parents
> Une voix, une histoire, un message.
> Parler suffit. L’application fait le reste.

#### Les parents
> Organiser, transmettre, sans tout porter.
> Un espace commun pour les souvenirs et les mots.

#### Les jeunes adultes
> Retrouver les souvenirs et recevoir les mots.
> Au bon moment, pas dans une notification oubliable.

#### Les familles éloignées
> Un espace commun, où que l’on soit.
> Les liens ne dépendent plus de la distance.

#### Les familles recomposées
> Des cercles distincts, des permissions claires.
> Chacun voit ce qui le concerne.

**CTA :**
> Rejoindre la liste d’attente

---

### 5.11 Ce que nous ne ferons jamais

**Titre :**
> Ce que nous ne ferons jamais.

**Liste :**
- **Vendre vos données.**
- **Afficher de la publicité.**
- **Entraîner une IA sur vos contenus sans votre accord.**
- **Laisser un administrateur parcourir vos souvenirs.**
- **Libérer un message parce que vous ne vous êtes pas connecté.**
- **Promettre une sécurité absolue.**

**Précision :** la distinction entre message différé et testament est expliquée dans la FAQ et les mentions légales.

**Phrase de clôture :**
> La confiance ne se décrète pas. Elle se prouve, et elle se limite.

---

### 5.12 Tarifs

**Titre :**
> Un abonnement simple, pour une promesse durable.

**Sous-titre :**
> Le gratuit permet de consulter. Le Premium permet de participer et de préparer la transmission.

**Note de phase :**
> Les comptes et les abonnements ouvriront après la bêta. Les tarifs ci-dessous sont ceux prévus au lancement. La liste d’attente est gratuite et sans engagement.

#### Carte Gratuit

**Prix :** 0 €

**Pour :** consulter et recevoir.

- Voir les photos, vidéos et audios partagés.
- Lire les messages et les histoires.
- Consulter les albums et les timelines accessibles.
- Recevoir les messages qui vous sont destinés.

**CTA :**
> Rejoindre la liste d’attente

**Mention :**
> Aucune publication, aucun envoi, aucun stockage personnel.

#### Carte Premium

**Prix :** 10 € / mois

**Engagement initial :** 12 mois.

**Pour :** participer, organiser et transmettre.

- Tout ce que permet le compte gratuit.
- Publier, commenter et réagir.
- Créer des albums, des souvenirs et des histoires.
- Préparer des messages différés.
- 250 Go inclus, dans le cadre d’un usage familial raisonnable.
- Assistance IA incluse avec un quota d’usage raisonnable : transcription, recherche et résumé.
- Nouvelles fonctions IA ajoutées progressivement.
- Des messages différés conservés jusqu’à leur libération.

**CTA :**
> Être prévenu à l’ouverture

**Mention :**
> Paiement sécurisé par Stripe à l’ouverture. Résiliation depuis votre compte. Les proches invités consulteront gratuitement.

#### Encadré « Pourquoi 10 € ? »
> 10 € par mois, ce n’est pas seulement un accès à une application.
> C’est du stockage, des sauvegardes, de la sécurité, de la maintenance, des audits, l’IA auto-hébergée et un fonds dédié à la conservation des messages différés.
> Nous ne vendons pas vos données. Nous ne diffusons pas de publicité. Votre abonnement finance la durée.

**Note de transparence :**
> Le tarif et l’engagement de 12 mois seront confirmés dans les CGV après revue juridique. Aucun frais caché.

---

### 5.13 Exemple de parcours

**Titre :**
> Une lettre pour plus tard.

**Texte :**
> Henri a 78 ans. Il enregistre une lettre audio pour Emma, sa petite-fille.
> Il ne veut pas qu’elle l’écoute maintenant. Il choisit une date. Ou peut-être après sa mort, quand le moment sera venu.
>
> Le message reste scellé. Emma est prévenue. Les contacts de confiance veillent. Le jour venu, elle reçoit un lien personnel et découvre la voix de son grand-père.
>
> Ce n’est pas un testament. C’est un mot pour la vie.

**Mention :**
> Exemple de parcours. Famille fictive.

**CTA :**
> Rejoindre la liste d’attente

---

### 5.14 FAQ

**Titre :**
> Questions fréquentes.

#### 1. Qu’est-ce que La vie qui bouscule ?
> Un espace familial privé pour conserver les photos, vidéos, audios et histoires d’une famille, et pour préparer des messages différés destinés à ses proches.

#### 2. Est-ce un réseau social ?
> Non. Il n’y a pas de fil public, pas de recommandation, pas d’inconnus. Les contenus sont partagés dans des cercles fermés, avec des permissions choisies.

#### 3. Qui peut voir mes contenus ?
> Vous décidez, cercle par cercle, album par album. Les permissions sont indépendantes de l’abonnement. Un administrateur de cercle gère les membres, pas les contenus des autres.

#### 4. Un administrateur peut-il lire mes messages ?
> Non, pas dans l’interface. Les administrateurs n’ont pas d’écran pour parcourir vos contenus.
> Pour une demande légale ou administrative, un export peut être préparé vers un destinataire vérifié, sans qu’un administrateur le lise à l’écran. L’opération passe par un coffre de conformité, avec trois approbations sur quatre, une alerte et un journal.
> Pour les messages différés, cet export n’est possible que sur obligation légale, avec une validation juridique renforcée. Le détail de la procédure est dans le centre de confiance.

#### 5. Que se passe-t-il si je décède ?
> Vos contacts de confiance peuvent ouvrir un dossier. Un acte officiel est demandé, l’identité est vérifiée, et un contact de confiance confirme le décès. Une période de grâce de 14 jours permet d’annuler ou de contester. Ensuite, les messages sont libérés aux destinataires que vous avez choisis.

#### 6. Que se passe-t-il si je ne me connecte pas pendant longtemps ?
> À 30 jours, nous vous envoyons un rappel neutre. À 60 jours, une deuxième relance. À 90 jours, nous contactons vos contacts de confiance pour prendre de vos nouvelles.
> Nous ne concluons jamais à un décès à partir d’une inactivité.

#### 7. Puis-je choisir qui reçoit quoi ?
> Oui. Vous choisissez les destinataires, la date ou les conditions, et une personne de remplacement si le destinataire est décédé ou injoignable. Les mineurs reçoivent leur message à 18 ans.

#### 8. Que deviennent mes messages si j’arrête l’abonnement ?
> Les messages différés déjà scellés sont conservés jusqu’à leur libération, avec un plancher de 5 ans. Les autres contenus suivent la procédure de fermeture : 12 mois pour récupérer, puis conservation jusqu’à 3 ans avant purge, sous réserve des obligations légales.

#### 9. Puis-je exporter mes données ?
> Oui. Vous pouvez toujours exporter vos propres contenus. L’export d’un cercle dépend des permissions et des contributions. Les destinataires d’un message différé n’exportent que ce qu’ils ont reçu.

#### 10. Où sont hébergées mes données ?
> Les données de la liste d’attente sont stockées dans l’Union européenne. À l’ouverture, les données de l’application seront hébergées chez un prestataire cloud situé dans l’Union européenne. Les sauvegardes seront chiffrées et conservées chez un prestataire indépendant.
> Le site de pré-lancement, lui, est hébergé par GitHub Pages ; il ne contient aucune donnée de compte.

#### 11. Utilisez-vous l’IA ?
> Oui. L’IA est auto-hébergée et incluse dans Premium avec un quota d’usage raisonnable. Elle peut aider à transcrire, rechercher ou résumer. Elle n’a pas accès aux messages différés avant leur libération. Elle n’entraîne pas de modèle sur vos contenus. Aucune publication automatique.

#### 12. Mes enfants peuvent-ils utiliser la plateforme ?
> L’accès est possible dès 15 ans. En dessous de 15 ans, un consentement parental est obligatoire. La création de messages différés est réservée aux 18 ans et plus. La réception d’un message différé attend 18 ans.

#### 13. Comment êtes-vous financés ?
> À l’ouverture, le financement reposera sur l’abonnement Premium à 10 € par mois. Pas de publicité, pas de revente de données. Les abonnements financent directement le stockage, la sécurité et la conservation des souvenirs.

#### 14. Que se passe-t-il si l’entreprise disparaît ?
> Un kit de continuité est prévu : les deux contacts de confiance détiennent chacun une part. Après 90 jours d’indisponibilité de la plateforme et sur présentation d’un document officiel, ils peuvent agir ensemble pour libérer les messages.

#### 15. Est-ce un testament ?
> Non. La plateforme ne crée aucun droit successoral et ne remplace pas un notaire. Pour organiser votre succession, consultez un professionnel du droit.

#### 16. Pourquoi un engagement de 12 mois ?
> Parce que la conservation, les sauvegardes et la sécurité ont un coût permanent. L’engagement permet de financer la durée. Les modalités exactes, le droit de rétractation et la résiliation seront précisés dans les CGV.

#### 17. Le site est-il accessible ?
> L’objectif est WCAG 2.2 AA : contrastes, navigation clavier, lecteurs d’écran, réduction des animations et interfaces simplifiées. Un audit d’accessibilité est prévu avant lancement.

#### 18. Comment signaler un contenu ?
> Toute personne identifiable peut demander le retrait d’une photo ou d’une vidéo. Le contenu est masqué immédiatement, puis examiné sous 30 jours. Une procédure de recours est prévue.

---

### 5.15 CTA final

**Titre :**
> Commencez par un souvenir.

**Texte :**
> À l’ouverture, créez votre espace familial. Invitez un proche. Déposez une photo, une voix, une histoire.
> Vous verrez ensuite ce que la mémoire familiale peut devenir.

**Bouton principal :**
> Rejoindre la liste d’attente

**Bouton secondaire :**
> Parler à un humain

**Microtexte :**
> Ouverture prochaine. Inscription sans engagement. Sans publicité.

---

### 5.16 Footer

**Colonne 1 — La vie qui bouscule**
> Les liens d’aujourd’hui. Les mots pour demain.
> Un espace privé pour les souvenirs et les mots de votre famille.

**Colonne 2 — Découvrir**
- Pourquoi ?
- Comment ça marche
- Confidentialité
- Tarifs
- FAQ

**Colonne 3 — Confiance**
- Centre de confiance
- Sécurité
- Accessibilité
- Export et droits
- Contact

**Colonne 4 — Légal**
- CGU
- CGV
- Politique de confidentialité
- Cookies
- Mentions légales
- Gestion des cookies

**Bas de page :**
> © 2026 La vie qui bouscule. Tous droits réservés.
> Site de pré-lancement hébergé par GitHub Pages. Connexion chiffrée. Migration européenne prévue avant l’ouverture.
> [Nom de la société, adresse, contact à compléter]

**Pré-lancement :** ne lier que les pages réellement publiées. Les CGU, CGV et la gestion des cookies sont ajoutées avant l’ouverture des comptes.

---

## 6. Microcopy

### 6.1 Boutons

| Contexte | Texte |
|---|---|
| CTA principal pré-lancement | Rejoindre la liste d’attente |
| CTA secondaire pré-lancement | Découvrir comment ça marche |
| Contact pré-lancement | Nous écrire |
| Tarifs pré-lancement | Être prévenu à l’ouverture |
| CTA principal lancement | Créer mon espace familial |
| Connexion (lancement) | Se connecter |
| Tarifs (lancement) | Choisir Premium |
| Gratuit (lancement) | Créer un compte gratuit |
| Contact | Parler à un humain |
| Centre de confiance | Lire le centre de confiance |
| Transmission | Comprendre le coffre de libération |

### 6.2 Formulaire liste d’attente

**Titre :**
> Recevez les nouvelles de La vie qui bouscule.

**Texte :**
> Nous vous écrirons quand l’espace sera prêt. Pas de spam, pas de partage d’adresse.

**Champs :**
- Prénom (optionnel)
- Adresse e-mail
- Consentement : « J’accepte de recevoir des nouvelles du projet. Je peux me désinscrire à tout moment. »

**Bouton :**
> Je rejoins la liste

**Confirmation :**
> Merci. Vous êtes sur la liste. Nous vous écrirons quand l’espace sera prêt.

**Erreur e-mail :**
> Cette adresse e-mail semble incomplète. Vérifiez-la et réessayez.

**Erreur consentement :**
> Pour recevoir nos nouvelles, nous avons besoin de votre accord.

### 6.3 Bandeau cookies

**Version minimale :**
> Nous utilisons uniquement les cookies nécessaires au fonctionnement du site. Vous pouvez accepter une mesure d’audience anonyme pour nous aider à améliorer les pages.

**Boutons :**
- Tout accepter
- Refuser
- Personnaliser

**Lien :**
> En savoir plus

### 6.4 Contact

**Titre :**
> Une question ?

**Texte :**
> Écrivez-nous. Un humain vous répondra.

**Champs :**
- Nom
- Adresse e-mail
- Sujet
- Message
- Consentement RGPD

**Bouton :**
> Envoyer le message

**Confirmation :**
> Message reçu. Nous vous répondrons dès que possible.

---

## 7. SEO et contenu éditorial

### 7.1 Titles et meta descriptions

| Page | Title | Meta description |
|---|---|---|
| Accueil | La vie qui bouscule — L’espace privé des souvenirs de famille | Réunissez photos, vidéos, histoires et messages différés dans un espace familial privé. Hébergement européen prévu pour vos données, sans publicité, avec une transmission contrôlée. |
| Confidentialité | Confidentialité et sécurité — La vie qui bouscule | Découvrez comment vos contenus sont protégés : cercles fermés, chiffrement, export encadré, journal et alertes. |
| Messages différés | Messages différés — Transmettre des mots après sa mort | Préparez des messages pour vos proches, avec des destinataires, une date ou un décès documenté, et 14 jours de grâce. |
| Tarifs | Tarifs — La vie qui bouscule | Compte gratuit pour consulter, Premium à 10 €/mois pour participer, 250 Go inclus et des messages conservés jusqu’à leur libération. |
| FAQ | Questions fréquentes — La vie qui bouscule | Confidentialité, transmission, abonnement, export, mineurs, IA : les réponses claires aux questions des familles. |
| Centre de confiance | Centre de confiance — La vie qui bouscule | Le modèle de sécurité, les accès, les sauvegardes, les audits et les limites de la plateforme. |

**URL canonique :** `https://laviequibouscule.fr` (D-33).

### 7.2 Mots-clés

**Cœur :**
- espace familial privé
- souvenirs de famille
- messages différés
- transmettre des messages après décès
- album photo familial privé
- mémoire familiale
- coffre-fort numérique familial

**Secondaires :**
- arbre familial numérique
- histoire de famille
- transmettre son histoire
- message pour ses enfants après la mort
- stockage photos famille
- timeline familiale
- livre de famille numérique

**À éviter :**
- « réseau social famille » (mauvais positionnement)
- « testament en ligne » (juridiquement faux)
- « héritage numérique » seul (ambigu)
- « cloud familial » seul (banal)

### 7.3 Structure Hn

- H1 unique par page.
- H2 pour les grandes sections.
- H3 pour les cartes et sous-sections.
- Pas de H1 multiple.
- Ancres descriptives.

### 7.4 Données structurées

- `Organization`
- `WebSite`
- `Product` avec `Offer` (10 € / mois)
- `FAQPage`
- `BreadcrumbList`
- `Article` pour le blog

### 7.5 Blog et clusters

**Cluster 1 — Transmettre**
- Comment préparer un message pour après sa mort ?
- Message différé : ce que dit le droit français.
- Comment choisir ses contacts de confiance ?
- Que se passe-t-il si le destinataire est mineur ?
- Message différé et testament : quelles différences ?

**Cluster 2 — Conserver**
- Comment sauvegarder les photos de famille sur le long terme ?
- Pourquoi un cloud familial ne suffit pas.
- Comment organiser une timeline familiale.
- Comment numériser les voix de ses proches.
- Que faire des comptes numériques d’un proche décédé ?

**Cluster 3 — Protéger**
- Qui peut lire vos photos de famille ?
- Chiffrement, RLS, coffre à quorum : expliqués simplement.
- Pourquoi l’inactivité n’est pas une preuve de décès.
- Comment fonctionne un export sans lecture administrateur ?
- Les limites d’une promesse de sécurité.

**Cluster 4 — Famille**
- Comment impliquer trois générations dans un projet de mémoire familiale.
- Activités pour recueillir les histoires des grands-parents.
- Comment parler de transmission sans parler de mort.
- Familles recomposées : organiser des cercles distincts.

### 7.6 Performance et accessibilité SEO

- LCP < 2,5 s sur mobile.
- CLS < 0,1.
- INP < 200 ms.
- Images en WebP/AVIF, dimensions explicites.
- Pas de vidéo lourde en autoplay.
- Textes alternatifs utiles.
- URLs lisibles, canoniques, sitemap, robots.txt.
- WCAG 2.2 AA.
- Navigation clavier et focus visible.
- Contrastes vérifiés.
- `prefers-reduced-motion`.

---

## 8. Direction artistique et design

### 8.1 Palette

| Rôle | Couleur | Usage |
|---|---|---|
| Ivoire | `#F7F4EE` | Fond principal |
| Vert profond | `#263F39` | Titres, boutons, ancrage |
| Terracotta | `#C47D62` | Accent chaleureux, CTA secondaire |
| Sauge | `#DCE5D9` | Fonds doux, cartes |
| Sable | `#E7DED1` | Textures, séparateurs |
| Anthracite | `#252B29` | Texte courant |

**Règle :** pas de noir funéraire, pas de violet technologique, pas de dégradés froids. La palette doit évoquer la lumière, le papier, le bois clair, la famille.

### 8.2 Typographie

**Paire retenue : Fraunces + Inter.**

- **Titres :** Fraunces, avec repli sur Georgia, serif.
- **Texte :** Inter, avec repli sur `system-ui`, sans-serif.
- **Chiffres et petites capitales :** Inter.
- **Tailles :** base 18 px sur mobile, 20 px sur desktop ; interlignage généreux.
- **Accessibilité :** éviter les titres en capitales longues, les italiques fins, les contrastes faibles.
- **Pourquoi ce duo :** Fraunces apporte la chaleur éditoriale et la personnalité ; Inter garantit la lisibilité, la neutralité et la cohérence avec l’interface.

### 8.3 Imagerie

**Approche retenue :** photos de familles sous licence, avec autorisations écrites, et illustrations originales. L’exemple de parcours Henri/Emma reste fictif et clairement identifié. Aucun témoignage inventé au lancement.

**À montrer :**
- Des familles réelles, multi-générationnelles, diverses.
- Des mains, des albums, des photos imprimées, des téléphones, des voix.
- Des maisons, des tables, des jardins, des objets transmis.
- Des moments de vie, pas des moments de deuil.

**À éviter :**
- Bougies, cimetières, cercueils, fleurs funéraires.
- Padlocks géants, code binaire, hackers en capuche.
- Photos de stock trop parfaites, familles uniformes.
- Esthétique « assurance » ou « banque ».

**Droits :** chaque photo doit avoir une autorisation écrite, y compris pour les personnes reconnaissables. Les images générées doivent être identifiées comme telles.

### 8.4 Mise en page

- Mobile-first.
- Largeur de lecture 65-75 caractères.
- Sections aérées, beaucoup de blanc.
- Cartes avec bordures douces, pas d’ombres lourdes.
- Alternance de fonds ivoire, sauge et sable.
- Un seul CTA principal par écran.
- Barre de navigation collante discrète.
- Footer complet mais lisible.

### 8.5 Mouvement

- Apparitions douces au scroll, 200-300 ms.
- Pas de parallaxe agressive.
- Pas d’autoplay sonore.
- Respect de `prefers-reduced-motion`.
- Micro-interactions sur les boutons, jamais décoratives au détriment de la lisibilité.

### 8.6 Centre de confiance

Page dédiée, structurée comme une documentation transparente :

1. **Qui peut voir quoi** — schéma des cercles et permissions.
2. **Ce que voit un administrateur** — métadonnées, pas de contenu.
3. **Comment fonctionne l’export exceptionnel** — quorum 3-de-4, destinataire vérifié, worker scellé, alerte, journal.
4. **Messages différés** — coffre 2-de-3, décès documenté, 14 jours de grâce, export légal 4-de-4.
5. **Chiffrement** — au repos, en transit, clés, HSM.
6. **Sauvegardes** — RPO/RTO, 3-2-1, tests.
7. **Hébergement et sous-traitants** — UE, liste des prestataires.
8. **IA** — auto-hébergée, opt-in, pas d’entraînement, pas d’accès aux messages différés.
9. **Vos droits** — export, suppression, rectification, retrait d’image.
10. **Nos limites** — ce que nous ne promettons pas.
11. **Audits et certifications** — uniquement ce qui est obtenu, avec date et périmètre.
12. **Contact sécurité** — adresse dédiée, PGP si possible.

---

## 9. Brief technique de la landing page

> Aucun code n’est produit dans cette phase. Ce brief fixe les contraintes pour le futur développement.

### 9.1 Stack

**Choix validés :**

- Site statique séparé de l’application Flutter.
- **Astro** en génération statique.
- **Decap CMS** pour l’édition des contenus en Markdown.
- **GitHub Pages** pour le pré-lancement, puis migration vers un hébergeur européen (Infomaniak ou o2switch) avant l’ouverture publique.
- **Domaine principal :** `laviequibouscule.fr` (D-33), réservation à faire.
- Backend applicatif Supabase Cloud UE, uniquement pour les formulaires et les comptes.
- Aucune dépendance à Flutter Web pour la page publique.

**Limites assumées au pré-lancement :** GitHub Pages est hébergé aux États-Unis, ne permet pas d’en-têtes de sécurité personnalisés et demande un proxy OAuth pour Decap CMS. Ces limites sont documentées dans le centre de confiance et disparaissent avec la migration.

### 9.2 Contenu éditable

**Choix retenu : Decap CMS, Git-based.**

- Contenus en Markdown versionnés dans le dépôt.
- Rôles éditeur et administrateur via GitHub.
- Prévisualisation et historique des versions.
- Aucune base CMS tierce.
- Les pages légales restent versionnées et validées.
- Un proxy OAuth léger est nécessaire pour connecter Decap à GitHub Pages.

Alternatives écartées : CMS headless (Sanity, Contentful, Strapi), plus riche mais dépendant d’un service tiers ; MDX seul, plus simple mais sans interface d’édition.

### 9.3 Formulaires

- Liste d’attente : e-mail, prénom optionnel, consentement, double opt-in.
- Contact : nom, e-mail, sujet, message, consentement.
- Anti-spam : honeypot, limitation de débit, captcha invisible si nécessaire.
- Traitement : fonction Edge Supabase ou service européen ; aucun stockage dans le dépôt.
- Stockage : Supabase UE ou CRM UE.
- Aucune donnée sensible dans le formulaire.
- Politique de conservation des prospects documentée.

### 9.4 Analytics

**Choix retenu : aucun analytics pour le pré-lancement.**

- Aucun script de mesure, aucun cookie de mesure.
- Seuls les cookies strictement nécessaires sont utilisés.
- Aucune bannière de consentement publicitaire.
- Si une mesure est ajoutée plus tard, elle devra être respectueuse de la vie privée, sans donnée personnelle, et accompagnée d’une information claire.
- Les événements `cta_click`, `waitlist_submit`, `pricing_view`, `faq_open`, `security_view` et `scroll_depth` sont reportés avec l’outil futur.

### 9.5 Performance

- LCP < 2,5 s.
- CLS < 0,1.
- INP < 200 ms.
- Poids initial < 500 Ko hors images.
- Images optimisées, lazy loading.
- Polices auto-hébergées ou préchargées.
- Pas de bibliothèque JS lourde.

### 9.6 Sécurité

- HTTPS obligatoire ; GitHub Pages le fournit.
- **Limite GitHub Pages :** pas de HSTS ni d’en-têtes personnalisés ; une CSP partielle peut être ajoutée via une balise `meta`.
- En-têtes de sécurité complets après migration vers un hébergeur configurable.
- Formulaires protégés.
- Aucun secret dans le front.
- Dépendances auditées.
- Pas de tracking invasif.

### 9.7 SEO technique

- Sitemap XML.
- robots.txt.
- Canoniques.
- Open Graph et Twitter Cards.
- Images OG par page.
- Données structurées.
- URLs en français, lisibles.
- Redirections 301 si changement d’URL.
- Page 404 utile.

---

## 10. Cadre juridique et registre des affirmations

### 10.1 Principe

La landing page ne doit publier une affirmation de sécurité, de conservation ou de certification que si elle est **vraie, vérifiable et documentée** au moment de la publication.

**Porte de publication (D-34, révisée par D-35) :** la vitrine statique sans collecte peut être publiée. Aucun formulaire, aucune liste d'attente et aucune collecte d'e-mails avant que la structure juridique soit choisie et les mentions légales complétées. Les maquettes et le code peuvent être préparés en local ; la vitrine sans collecte est préparée pour GitHub Pages.

### 10.2 Registre des affirmations

| Affirmation | Statut | Preuve requise avant publication |
|---|---|---|
| « Aucun administrateur ne parcourt vos contenus dans l’interface » | Architecture validée, non implémentée | RBAC, absence d’écran de lecture, tests, audit |
| « Export vers un destinataire vérifié, sans lecture administrateur » | Architecture validée, non implémentée | Procédure 3-de-4, worker scellé, journal, test |
| « Messages différés libérés après décès documenté et 14 jours de grâce » | Décision validée, non implémentée | Procédure, tests, revue juridique |
| « L’inactivité ne déclenche jamais un décès » | Décision validée | Tests, procédure de vérification de bien-être |
| « Chiffrement au repos et en transit » | Architecture validée | Audit cryptographique, configuration |
| « Hébergement européen prévu pour vos données » (pré-lancement) / « Données hébergées en Europe » (lancement) | Décision validée, non contractualisée | Contrat Supabase, région, sous-traitants ; site de pré-lancement sur GitHub Pages documenté à part |
| « Les messages différés sont conservés jusqu’à leur libération, plancher 5 ans » | Décision validée (D-37) | Contrat, revue juridique |
| « Le kit de continuité est détenu par les deux contacts de confiance » | Décision validée (D-38), non opérationnelle | Protocole, test annuel de la procédure |
| « Aucune publicité, aucune revente de données » | Décision validée | Politique, contrats, audit |
| « IA auto-hébergée, pas d’entraînement sur vos contenus » | Décision validée | Architecture, journaux, audit |
| « IA incluse dans Premium avec un quota d’usage raisonnable » | Décision validée, non implémentée | Quotas, mesure des coûts, tests de charge |
| « WCAG 2.2 AA » | Objectif | Audit d’accessibilité |
| « Certifié RGPD / ISO 27001 / SOC 2 » | **Interdit tant que non obtenu** | Certificat, date, périmètre |

### 10.3 Mentions obligatoires

- Identité de l’éditeur : nom, forme juridique, adresse, contact.
- Hébergeur : nom, adresse, contact.
- CGU, CGV, politique de confidentialité, cookies.
- Prix TTC, périodicité, engagement, résiliation, droit de rétractation.
- Informations sur les mineurs et le consentement parental.
- Informations sur l’IA et les droits associés.
- Procédure de retrait pour droit à l’image.
- Procédure de signalement de contenu.
- Accessibilité.
- Médiation de la consommation, si applicable.
- DPA et liste des sous-traitants dans le centre de confiance.

### 10.4 Points à faire relire par un avocat

- Promesse de conservation et kit de continuité.
- Qualification des messages différés : pas de testament, pas de legs.
- Engagement de 12 mois, résiliation, rétractation.
- Responsabilité en cas de libération erronée.
- Traitement des mineurs.
- Transferts hors UE, s’il y en a.
- Mentions de sécurité et de certification.
- Procédure de décès et contestation.
- Droit à l’image et droit à l’effacement.
- Conditions d’export vers une autorité.

---

## 11. Production des assets

### 11.1 À produire

- Logo principal, version monochrome, favicon.
- Image Open Graph par page.
- 6 à 10 photos de famille, sous licence, avec autorisations écrites.
- 3 à 5 illustrations ou schémas :
  - cercles familiaux ;
  - coffre de libération 2-de-3 ;
  - export de conformité 3-de-4 ;
  - continuité et kit ;
  - parcours d’un message différé.
- Captures d’écran réelles de l’application, ou maquettes identifiées comme telles.
- Vidéo de 60 à 90 secondes, sous-titrée, sans autoplay sonore.
- Au pré-lancement : aucun témoignage inventé. Utiliser uniquement l’exemple fictif Henri/Emma, clairement identifié.

### 11.2 Règles

- Aucune capture d’une fonctionnalité non développée présentée comme réelle.
- Aucun faux témoignage.
- Aucun logo de certification non obtenu.
- Aucune photo sans autorisation.
- Les images générées par IA doivent être identifiées.
- Les visages des personnes réelles doivent être floutés si l’autorisation manque.

---

## 12. Mesure et amélioration

### 12.1 Indicateurs

| Indicateur | Pourquoi | Cible initiale |
|---|---|---|
| Taux de clic CTA hero | Comprendre la promesse | À calibrer |
| Taux d’inscription liste d’attente | Intérêt | À calibrer |
| Taux de confirmation après double opt-in | Qualité de l’intérêt | À calibrer |
| Clics « Être prévenu à l’ouverture » | Intérêt Premium | À calibrer |
| Consultation du centre de confiance | Confiance | À calibrer |
| Compréhension du modèle de sécurité | Clarté | 70 % en test utilisateur |
| Taux de rebond mobile | Qualité de page | À calibrer |
| Position sur les requêtes cœur | SEO | À calibrer |

**Mesure au pré-lancement :** sans analytics client, seuls les indicateurs issus des formulaires (inscriptions, confirmations) et des journaux serveur agrégés sont disponibles. Les taux de clic, de rebond, le suivi de position et les A/B tests quantitatifs sont reportés à l’ajout d’une mesure respectueuse de la vie privée, ou évalués en tests qualitatifs.

### 12.2 Tests utilisateurs

- Test de compréhension en 5 secondes : que retient-on du hero ?
- Test d’explication : « Qui peut voir vos contenus ? »
- Test de confiance : « Que pensez-vous de cette phrase : aucun administrateur ne parcourt vos contenus ? »
- Test de crédibilité : « Que pensez-vous de la promesse de conservation ? »
- Test mobile : lisibilité, pouce, formulaires.

### 12.3 A/B tests prioritaires

1. Hero : H1 fonctionnel vs signature en H1.
2. CTA : « Rejoindre la liste d’attente » vs « Être prévenu à l’ouverture ».
3. Bandeau de confiance : 3 vs 4 preuves.
4. Tarifs : « 10 € / mois » vs « 10 € / mois, engagement 12 mois ».
5. Section confidentialité : « Aucun administrateur » vs « Vos contenus restent privés ».

**Pré-lancement :** ces variantes sont évaluées en tests utilisateurs qualitatifs, pas en A/B quantitatif, tant qu’aucun analytics n’est installé.

---

## 13. Gouvernance éditoriale

- **Propriétaire :** fondateur.
- **Validation produit :** fondateur + responsable produit.
- **Validation juridique :** avocat, avant publication des pages légales et des affirmations sensibles.
- **Validation sécurité :** responsable sécurité ou auditeur externe, avant publication des affirmations de sécurité.
- **Validation accessibilité :** audit externe avant lancement.
- **Fréquence de revue :** trimestrielle, et après chaque audit, incident ou changement de prix.
- **Registre des affirmations :** mis à jour à chaque publication.
- **Historique :** versionné dans le dépôt documentaire.

---

## 14. Questions ouvertes à trancher

1. **Phase de lancement** : tranchée — vitrine statique sans collecte (D-35) ; liste d’attente conservée pour la phase suivante (D-30, D-34).
2. **Prix et engagement** : validés (10 €/mois, 12 mois), confirmation après revue juridique.
3. **Inclusion IA** : tranchée — incluse dans Premium avec quotas (D-31).
4. **Témoignages** : tranché — aucun faux témoignage, exemple fictif clairement identifié.
5. **CMS** : tranché — Astro + Decap CMS (D-32), branchement après la validation de la vitrine.
6. **Analytics** : tranché — aucun analytics pour le pré-lancement (D-32).
7. **Photos** : tranché — photos sous licence avec autorisations, exemple fictif identifié.
8. **Hébergement** : tranché — GitHub Pages au pré-lancement, migration européenne avant l’ouverture (D-32) ; vitrine préparée pour GitHub Pages (D-35).
9. **Nom de domaine** : tranché — `laviequibouscule.fr` (D-33), réservation à faire.
10. **Entité juridique** : nom, adresse, contact à publier ; mentions légales provisoires en attendant la structure.
11. **Version anglaise** : au lancement ou plus tard ?
12. **Preuves de sécurité** : quels audits seront disponibles avant publication ?
13. **Certifications** : ne rien afficher tant qu’elles ne sont pas obtenues.
14. **Boîte e-mail** : créer `contact@laviequibouscule.fr` avant toute diffusion publique de l’URL.
15. **GitHub Pages** : activer la source GitHub Actions et vérifier l’URL publiée.

---

## 15. Ordre de développement recommandé

> Rappel : la vitrine statique sans collecte est réalisée (D-35) ; toute collecte ou tout formulaire reste bloqué jusqu'à validation juridique.

1. Valider ce brief : positionnement, ton, sections, textes.
2. Choisir la structure juridique, puis valider les affirmations et les mentions légales avec un avocat.
3. Configurer Astro, Decap CMS et GitHub Pages.
4. Produire les assets : logo, photos, schémas, captures.
5. Créer les maquettes desktop et mobile.
6. Développer la landing page en statique.
7. Intégrer les formulaires et le SEO.
8. Tester l’accessibilité, la performance et la compréhension.
9. Relire les pages légales.
10. Mettre en ligne la page de pré-lancement, une fois les mentions légales complètes.
11. Préparer la migration vers un hébergeur européen.
12. Ouvrir les comptes quand l’application est prête.

---

## 16. Checklist avant publication

> **Vitrine sans collecte (D-35) :** les points vérifiés au 1er décembre 2026 sont la structure Astro, l'absence de formulaire et d'analytics, les pages légales provisoires, le contact e-mail, l'accessibilité automatisée et la mention de l'hébergeur. Les cases ci-dessous restent requises avant l'ouverture commerciale et toute collecte.

- [ ] Positionnement validé.
- [ ] Textes relus et approuvés.
- [ ] Structure juridique définie et responsable de traitement identifié.
- [ ] Affirmations de sécurité vérifiées.
- [ ] Mentions légales complètes.
- [ ] CGU, CGV, confidentialité, cookies publiées.
- [ ] Prix, engagement et résiliation clairs.
- [ ] Procédure de décès expliquée sans ambiguïté.
- [ ] Procédure d’export famille/autorité expliquée.
- [ ] Limites de sécurité assumées.
- [ ] Accessibilité testée.
- [ ] Performance testée.
- [ ] SEO technique en place.
- [ ] Aucun analytics au pré-lancement ; information claire si une mesure est ajoutée.
- [ ] Mention de l’hébergeur du site dans le footer et le centre de confiance.
- [ ] Migration européenne planifiée avant l’ouverture des comptes.
- [ ] Formulaires testés.
- [ ] Contact fonctionnel.
- [ ] Photos autorisées.
- [ ] Aucun faux témoignage.
- [ ] Aucune certification inventée.
- [ ] Page 404 et redirections.
- [ ] Sauvegarde du contenu.
- [ ] Responsable de la mise à jour désigné.

---

## 17. Ce que ce document ne fait pas

- Il ne code pas la landing page.
- Il ne valide pas les textes juridiques.
- Il ne remplace pas un avis d’avocat.
- Il ne certifie pas la sécurité.
- Il ne fixe pas encore le design final.
- Il ne configure pas encore le CMS, les formulaires ni l’hébergement.
- Il ne remplace pas les tests utilisateurs.

---

## Annexe — Journal de validation

**Dernière mise à jour :** 30 novembre 2026.

| Élément | Statut | Décision |
|---|---|---|
| Hero | Validé | H1 « L’espace privé des souvenirs de famille », signature en sur-titre. |
| Confidentialité | Validé | Version équilibrée ; « Un administrateur peut faire fournir un contenu. Il ne peut pas le regarder. » |
| Phase de lancement | Validé | Vitrine statique sans collecte (D-35) ; liste d'attente conservée pour la phase suivante (D-30, D-34). |
| Transmission | Validé | Formule simple pour l’export des messages différés ; détail dans le centre de confiance. |
| Continuité | Validé | Engagements au futur ; fonds et kit non opérationnels. |
| Tarifs | Validé | 10 €/mois, engagement 12 mois, 250 Go fair use (CDC, D-10). |
| IA | Validé | Incluse dans Premium avec quotas (D-31). |
| Engagements | Validé | Six lignes ; notaire et testament renvoyés à la FAQ. |
| FAQ | Validé | 18 questions alignées sur les décisions. |
| Direction artistique | Validé | Palette du design system, Fraunces + Inter, photos sous licence + exemple fictif. |
| Technique | Validé | Astro + Decap CMS, aucun analytics, GitHub Pages au pré-lancement puis migration européenne (D-32). |
| Domaine | Validé | `laviequibouscule.fr` (D-33), réservation à faire. |
| Légal | Partiel | Vitrine sans collecte prête à déployer avec mentions légales provisoires (D-35) ; collecte et liste d'attente suspendues (D-34). |

**Prochaine étape :** activer GitHub Pages et vérifier l’URL publiée, créer le domaine et la boîte e-mail, compléter les mentions légales, puis reprendre la liste d'attente après décision juridique.

---

**Fin du document.**
