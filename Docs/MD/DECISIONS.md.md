# REGISTRE DES DÉCISIONS — LA VIE QUI BOUSCULE

**Version :** 0.34
**Date :** 12 décembre 2026
**Statut :** décisions validées par le propriétaire du projet, sauf mention contraire.
**Règle :** une décision validée ne peut être modifiée sans justification écrite et accord explicite du propriétaire.

---

## Synthèse

| ID | Décision | Statut |
|---|---|---|
| D-01 | Coffre 2-de-3 avec part plateforme obligatoire, deux contacts de confiance, secours famille, sans notaire | Validée |
| D-02 | Vérification d'activité à 30 / 60 / 90 jours, sans conclusion automatique de décès | Validée |
| D-03 | Seule une action authentifiée dans l'app compte comme signe de vie | Validée |
| D-04 | Les deux contacts peuvent ouvrir un dossier ; un proche peut le faire avec confirmation d'un contact | Validée — précisée par D-36 |
| D-05 | Acte officiel + vérification d'identité + confirmation d'un contact ; seconde source si risque | Validée — précisée par D-36 |
| D-06 | Délai de grâce de 14 jours avant libération | Validée — précisée par D-36 |
| D-07 | Un message à date fixe est livré à la date prévue, même si l'auteur décède avant | Validée — précisée par D-36 |
| D-08 | Politique protectrice pour mineurs, destinataires décédés, injoignables ou refusant | Validée |
| D-09 | Conservation jusqu'à libération, plancher 5 ans, financée par les revenus | Révisée par D-37 |
| D-10 | 250 Go en usage raisonnable + archivage froid + extensions payantes | Validée |
| D-11 | Accès dès 15 ans, consentement parental sous 15 ans, messages différés réservés aux 18+ | Validée |
| D-12 | Paiement par Stripe + Stripe Tax | Validée |
| D-13 | IA en assistance opt-in, hébergement souverain auto-hébergé, pas d'accès aux messages différés, coûts plafonnés | Validée — précisée par D-27 |
| D-14 | Timeline manuelle au lancement, IA de regroupement ensuite | Validée |
| D-15 | Landing page statique séparée + Supabase Cloud UE ; hébergement de la landing précisé par D-32 | Validée — précisée par D-32 |
| D-16 | Fermeture de compte : 12 mois de récupération + conservation jusqu'à 3 ans | Validée |
| D-17 | Kit de continuité scellé, dépositaire et procédure précisés par D-22 | Validée |
| D-18 | Accès administrateur complet journalisé, révisé par D-18c : capacité d'export sans accès visuel | Validée par le propriétaire — déconseillée par l'architecte, révisée |
| D-18b | Alerte automatique à l'auteur, au payeur et aux deux contacts en cas d'accès admin à un contenu privé | Validée — précisée par D-18c |
| D-18c | Coffre de conformité 3-de-4 : export aveugle vers un destinataire vérifié, sans accès visuel administrateur | Validée |
| D-18d | Export des messages différés uniquement sur obligation légale, avec 4-de-4 et validation juridique externe | Validée |
| D-19 | L'admin de cercle gère les membres, pas les contenus des autres | Validée |
| D-20 | Téléchargement gratuit interdit par défaut, autorisation au cas par cas | Validée |
| D-21 | Fonds de conservation 3 % des revenus nets, fonds de dotation, gouvernance à trois | Remplacée par D-39 |
| D-21b | Fonds de dotation français, comité à trois, décisions à 2 sur 3 | Remplacée par D-39 |
| D-22 | Kit de continuité détenu par l'avocat + copie en coffre bancaire, clé 2-de-2 entre les contacts | Révisée par D-38 |
| D-23 | Notifications à trois niveaux, alertes critiques non désactivables, aucun contenu sensible | Validée |
| D-24 | Export protecteur : ses propres contenus toujours, cercle selon permissions, retrait image sous 30 jours | Validée |
| D-25 | Sauvegardes : RPO 1 h base / 24 h médias, RTO 24 h critique / 72 h complet, 3-2-1 et tests trimestriels | Validée |
| D-26 | Budget juridique, DPIA et audits : reporté | Décision du propriétaire — déconseillée par l'architecte ; seuil avant lancement à fixer |
| D-26b | Seuil de contrôle avant lancement : décision reportée | Reportée par le propriétaire — déconseillée par l'architecte |
| D-27 | IA auto-hébergée sur GPU, modèles open source, aucune donnée envoyée à un fournisseur externe | Validée — périmètre à préciser |
| D-27b | IA progressive : transcription, recherche et résumé au lancement ; rédaction et vision ensuite | Validée |
| D-28 | Assurance cyber + RC pro + plan de continuité, avec direction et hommes-clés si budget | Validée |
| D-29 | Landing page développée en premier ; discours de confiance encadré (confidentialité, export sans lecture admin, livraison famille/autorité) | Validée |
| D-30 | Première landing page en pré-lancement : liste d'attente, engagements opérationnels au futur, bandeau de transparence | Validée |
| D-31 | IA incluse dans Premium avec un quota d'usage raisonnable ; pas de facturation à l'usage au lancement | Validée |
| D-32 | Landing page : Astro + Decap CMS, aucun analytics, GitHub Pages au pré-lancement puis migration européenne | Validée |
| D-33 | Domaine principal : `laviequibouscule.fr` ; `.com` et `.eu` non réservés à ce stade | Validée — réservation à faire |
| D-34 | Publication de la landing page suspendue jusqu'à la structure juridique et aux mentions légales | Révisée par D-35 pour la vitrine sans collecte ; collecte toujours suspendue |
| D-35 | Vitrine statique sans collecte autorisée ; aucun formulaire, compte, liste d'attente, analytics ou cookie de mesure | Validée — déploiement, boîte e-mail et diffusion à finaliser |
| D-36 | Transmission simplifiée : date de remise obligatoire, 4 relances, option « au décès » (acte + grâce 14 j), bouton « En vie » | Validée |
| D-37 | Conservation des legs : jusqu'à libération, plancher 5 ans, financée par les revenus | Validée |
| D-38 | Kit de continuité : parts chez les deux contacts de confiance, libération automatique après fermeture (90 j + document) | Validée |
| D-39 | Fonds de dotation supprimé ; conservation financée par les revenus d'exploitation | Validée |
| D-40 | Documents familiaux texte riche (Quill, Delta JSONB, rattachés au cercle) | Validée |
| D-41 | Partage d'un document dans le chat de son cercle via une carte liée (document vivant, pas une copie) | Validée |
| D-42 | Modération des cercles : quitter un cercle (hors propriétaire) et retirer un membre (owner/admin) | Validée |
| D-43 | Une seule réaction par utilisateur et par message ; une nouvelle réaction remplace la précédente | Validée |
| D-44 | Création d'un document depuis le chat et aperçu en modale depuis la liste des cercles | Validée |
| D-45 | Mode démonstration local (5 familles, invités, médias, notifications) et purge, réservé à localhost | Validée |
| D-46 | Souvenirs de cercle : albums photo/vidéo, « Notre histoire » datée, stockage visible et export ZIP | Validée |
| D-47 | Favoris et commentaires sur les souvenirs de « Notre histoire » | Validée |
| D-48 | Favoris et commentaires sur les albums photo/vidéo | Validée |
| D-49 | Contacts de confiance : désignation par e-mail, acceptation explicite, deux parts A/B | Validée |
| D-50 | Clé des messages différés gérée par la plateforme (Vault), récupération multi-appareils, engagement de non-accès | Validée |
| D-51 | XChaCha20-Poly1305 pour les messages différés et les pièces jointes (nonce 24 octets) | Validée |

---

## D-01 — Contacts de confiance et coffre de libération

**Contexte :** les messages différés doivent rester confidentiels jusqu'à la libération, tout en garantissant qu'ils ne seront pas perdus.

**Décision :** coffre à trois parts : deux contacts de confiance et la plateforme. L'ouverture exige la part de la plateforme **et** celle d'un contact. Les deux contacts ne peuvent pas ouvrir seuls ; la plateforme non plus. Un secours famille est prévu si la plateforme disparaît. Pas de notaire.

**Justification :** simplicité familiale, pas de tiers institutionnel, confidentialité tant que la plateforme et un contact ne coopèrent pas.

**Alternatives étudiées :** notaire custodian ; E2EE strict ; deux contacts seuls ; un seul contact.

**Statut :** validée.

---

## D-02 — Seuils d'activité

**Contexte :** l'inactivité ne doit jamais être une preuve de décès.

**Décision :** à 30 jours, rappel neutre à l'auteur ; à 60 jours, deuxième relance ; à 90 jours, la plateforme contacte les deux contacts pour prendre des nouvelles. Aucun décès n'est déduit. L'auteur peut modifier les seuils.

**Justification :** équilibre entre réactivité et respect de la vie privée.

**Alternatives étudiées :** 60/90/180 ; contact dès 30 jours ; personnalisation totale.

**Statut :** validée.

---

## D-03 — Signe de vie

**Contexte :** une synchronisation en arrière-plan peut donner un faux signe de vie.

**Décision :** seule une action authentifiée dans l'application compte (ouvrir, lire, envoyer, modifier un réglage). La synchronisation en arrière-plan est exclue. Un bouton mensuel « Je suis là » est proposé, jamais obligatoire.

**Justification :** éviter les faux positifs et les fausses alertes.

**Alternatives étudiées :** bouton mensuel obligatoire ; toute activité ; biométrie quotidienne.

**Statut :** validée.

---

## D-04 — Signalement d'un décès

**Contexte :** un seul proche ne doit pas pouvoir déclencher la procédure, mais la famille ne doit pas être bloquée.

**Décision :** les deux contacts peuvent ouvrir un dossier. Un autre membre du cercle peut le faire s'il est confirmé par au moins un contact. La plateforme vérifie ensuite le document officiel.

**Justification :** éviter les faux signalements et les blocages familiaux.

**Alternatives étudiées :** tous les membres ; contacts seuls ; plateforme seule.

**Statut :** validée — précisée par D-36 (signalement simplifié dans le cadre date + option « au décès »).

---

## D-05 — Preuve de décès

**Contexte :** la plateforme ne constate pas juridiquement un décès ; elle valide un dossier.

**Décision :** acte de décès officiel ou document consulaire équivalent, correspondance stricte de l'identité et de la date de naissance, vérification par la plateforme, confirmation d'un contact. Une seconde source est demandée en cas de risque particulier.

**Justification :** preuve suffisante sans notaire, adaptable à l'international.

**Alternatives étudiées :** deux sources systématiques ; déclaration des contacts ; registre automatique.

**Statut :** validée — précisée par D-36 (acte de décès exigé pour la livraison anticipée « au décès »).

---

## D-06 — Délai de grâce

**Contexte :** la libération est irréversible.

**Décision :** 14 jours entre la validation du décès et la libération. L'auteur est alerté par tous les canaux ; une contestation gèle la libération.

**Justification :** dernier rempart contre l'erreur, délai raisonnable pour les destinataires.

**Alternatives étudiées :** 30 jours ; 7 jours ; aucun délai.

**Statut :** validée — précisée par D-36 (grâce de 14 jours maintenue pour le déclenchement « au décès »).

---

## D-07 — Messages à date fixe

**Contexte :** un message peut être programmé pour une date précise, indépendamment du décès.

**Décision :** livraison à la date prévue, même si l'auteur décède avant. Une contestation ou un blocage juridique peut suspendre la livraison.

**Justification :** respect de la volonté explicite de l'auteur.

**Alternatives étudiées :** suspension jusqu'à la fin du dossier ; annulation automatique ; choix par message.

**Statut :** validée — précisée par D-36 (date de remise obligatoire pour tout message).

---

## D-08 — Destinataires particuliers

**Contexte :** un message peut viser un mineur, un défunt, un proche injoignable ou une personne qui refuse.

**Décision :** politique protectrice. Mineur : conservation jusqu'à 18 ans, représentant légal informé sans accès au contenu. Destinataire décédé : pas de transfert automatique, sauf personne de remplacement désignée. Injoignable : relances 30 jours, puis archivage et réémission sur demande. Refus : respecté.

**Justification :** protection des personnes et fidélité à la volonté de l'auteur.

**Alternatives étudiées :** politique familiale souple ; au cas par cas ; transmission automatique.

**Statut :** validée.

---

## D-09 — Conservation après résiliation

**Contexte :** un message scellé peut être libéré des décennies après la fin de l'abonnement.

**Décision :** conservation jusqu'à la libération, avec un plancher garanti de 30 ans après le scellement, même après résiliation. Export garanti.

**Révision du 1er décembre 2026 — D-37 :** le plancher est ramené à **5 ans** et le fonds de conservation dédié est supprimé (D-39). La conservation est financée par les revenus d'exploitation ; en cas de disparition de la plateforme, le kit de continuité (D-38) permet la libération.

**Justification :** préserver la promesse centrale du projet.

**Alternatives étudiées :** purge à 3 ans ; coffre de messages différés payant séparé ; conservation à vie prépayée.

**Statut :** révisée par D-37.

---

## D-10 — Stockage

**Contexte :** 250 Go inclus à 10 €/mois n'est pas viable si tous les comptes remplissent leur quota.

**Décision :** 250 Go en usage raisonnable, archivage froid des contenus anciens, extensions payantes, surveillance de la consommation par utilisateur.

**Justification :** préserver l'offre commerciale tout en maîtrisant l'egress et le stockage.

**Alternatives étudiées :** 100 Go inclus ; 250 Go strict ; stockage illimité.

**Statut :** validée.

---

## D-11 — Mineurs

**Contexte :** le projet est intergénérationnel, mais les mineurs sont protégés par le RGPD et les stores.

**Décision :** accès dès 15 ans ; consentement parental obligatoire en dessous de 15 ans ; création de messages différés réservée aux 18 ans et plus ; réception d'un message différé à 18 ans.

**Justification :** conformité française et protection des mineurs.

**Alternatives étudiées :** 18 ans pour tout ; 13 ans avec consentement ; aucun mineur.

**Statut :** validée.

---

## D-12 — Paiements

**Contexte :** l'abonnement doit être encaissé, facturé et déclaré correctement.

**Décision :** Stripe + Stripe Tax, avec comptabilité et déclaration de TVA à organiser.

**Justification :** contrôle, coûts raisonnables, standard français.

**Alternatives étudiées :** Merchant of Record ; Stripe + comptable externalisé ; paiement manuel.

**Statut :** validée.

---

## D-13 — Périmètre IA

**Contexte :** l'IA peut aider, mais elle ne doit ni inventer ni exposer les messages différés.

**Décision :** assistance opt-in (rédaction, correction, dictée, transcription, lecture, recherche, résumé), **auto-hébergée sur GPU** (voir D-27), consentement, coûts plafonnés, aucun accès aux messages différés avant libération, aucune publication automatique. Aucun fournisseur IA externe.

**Justification :** utile, maîtrisable et compatible avec la confidentialité.

**Alternatives étudiées :** IA partout ; pas d'IA ; IA uniquement sur l'appareil.

**Statut :** validée.

---

## D-14 — Timeline

**Contexte :** l'automatisation IA de la timeline peut attendre.

**Décision :** MVP manuel avec médias, dates précises ou approximatives, validation par l'utilisateur, timeline personnelle privée, partage à un cercle. L'IA de regroupement viendra ensuite.

**Justification :** valider le modèle et les consentements avant l'automatisation.

**Alternatives étudiées :** timeline automatique ; timeline familiale collaborative ; pas de timeline.

**Statut :** validée.

---

## D-15 — Hébergement

**Contexte :** la landing page doit être bien indexée ; Flutter Web est faible en SEO.

**Décision initiale (précisée par D-32) :** landing page statique distincte de l'application Flutter ; backend Supabase Cloud en région UE. Pour la landing page, D-32 retient Astro + Decap CMS, GitHub Pages au pré-lancement, puis migration vers un hébergeur européen avant l'ouverture. o2switch peut rester pour le domaine et les e-mails.

**Justification :** SEO, performance, sécurité, coûts maîtrisés.

**Alternatives étudiées :** tout Flutter Web ; WordPress + Supabase ; tout Cloudflare.

**Statut :** validée, précisée par D-32.

---

## D-16 — Fermeture de compte

**Contexte :** il faut équilibrer récupération des souvenirs et limitation de conservation.

**Décision :** 12 mois de récupération active avec export et rappels, puis conservation jusqu'à 3 ans après la fin effective, avant purge. Les sauvegardes suivent un calendrier documenté.

**Justification :** protecteur pour les familles, conforme au cahier des charges.

**Alternatives étudiées :** 12 mois puis purge ; 6 mois + 2 ans ; suppression immédiate.

**Statut :** validée.

---

## D-17 — Continuité de la plateforme

**Contexte :** sans notaire, la disparition de la plateforme peut rendre les messages inaccessibles.

**Décision :** kit de continuité scellé. Le dépositaire, la clé 2-de-2 et la procédure de libération sont précisés en D-22 : avocat de la société, copie en coffre bancaire, libération après 90 jours d'indisponibilité, demande des deux contacts et document officiel. Un outil de déchiffrement open source et un test annuel garantissent la procédure.

**Révision du 1er décembre 2026 — D-38 :** le dépositaire n'est plus un avocat ni une banque. Le kit est détenu à parts égales par les deux contacts de confiance et la libération est automatique après fermeture de la plateforme.

**Justification :** préserver l'accès familial même si la plateforme disparaît.

**Alternatives étudiées :** part chez un proche ; archive annuelle ; aucune garantie.

**Statut :** validée. Les détails opérationnels sont fixés en D-22.

---

## D-18 — Accès administrateur

**Contexte :** le cahier des charges interdit l'accès libre aux contenus privés ; le propriétaire a demandé un accès complet journalisé pour tous les administrateurs.

**Décision :** accès complet journalisé pour tous les administrateurs, révisé par D-18c : capacité d'export sans accès visuel. Mesures compensatoires : administrateurs nommés, MFA, double validation pour les messages différés, enregistrement de session, DLP, interdiction d'export en masse, revue trimestrielle, information du DPO.

**Justification du propriétaire :** capacité d'exploitation, de support et de sécurité.

**Avis de l'architecte :** **déconseillée.** Cette décision contredit le cahier des charges et le document Base de données et sécurité, rend le coffre 2-de-3 purement procédural et expose à un risque majeur de fuite interne. La promesse publique devra être reformulée ; elle ne pourra plus affirmer que la plateforme ne peut pas lire les contenus.

**Alternatives étudiées :** break-glass à double validation ; accès complet pour une équipe restreinte ; accès avec consentement utilisateur.

**Statut :** validée par le propriétaire — déconseillée par l'architecte. À réévaluer après l'audit juridique et la DPIA.

**Révision du 30 novembre 2026 — D-18c :** le propriétaire a précisé que les administrateurs ne doivent pas voir le contenu. L'« accès complet » est donc mis en œuvre sous la forme d'une **capacité d'export encadrée, sans accès visuel**. La formulation publique ne doit pas dire que les administrateurs peuvent naviguer dans les contenus ; elle doit dire qu'ils peuvent déclencher un export vers un destinataire vérifié, selon une procédure à quorum, tracée et notifiée.

---

## D-18b — Alerte en cas d'accès administrateur

**Contexte :** le propriétaire a demandé qu'un accès administrateur à un contenu privé déclenche automatiquement une alerte aux proches.

**Décision :** tout accès d'un administrateur à un contenu privé déclenche une alerte automatique à l'auteur, au payeur et aux deux contacts de confiance. L'alerte est générée par le journal d'audit, pas par l'administrateur ; elle ne peut être ni désactivée ni modifiée par lui. Elle ne contient jamais le contenu lu : seulement la date, l'heure, la catégorie de motif et un lien sécurisé vers le journal.

**Garde-fous :**
- L'auteur est alerté en premier s'il est vivant ; le payeur n'est alerté que s'il est autorisé par l'auteur.
- Les contacts peuvent refuser les alertes non critiques, mais pas les alertes de sécurité liées aux messages différés.
- En cas d'incident de sécurité, l'alerte peut être différée jusqu'à 72 heures avec accord du DPO, pour ne pas compromettre l'enquête ; le report est journalisé.
- Une obligation légale peut interdire l'alerte ; la décision est prise par le juriste et tracée.
- Si l'e-mail échoue, l'alerte est réémise et escaladée au DPO ; une notification in-app est toujours créée.
- Les accès aux messages différés restent soumis au coffre 2-de-3 ; un accès exceptionnel déclenche l'alerte et une double validation.

**Justification :** transparence, dissuasion contre les abus et confiance des familles.

**Alternatives étudiées :** alerte uniquement à l'auteur ; alerte après coup sans délai ; pas d'alerte.

**Statut :** validée sur le principe ; modalités de délai, de destinataires et d'exceptions à préciser.

---

## D-18c — Coffre de conformité et export sans accès visuel

**Contexte :** le propriétaire veut que la plateforme puisse fournir un média à la famille ou à une autorité pour une raison légale ou administrative, sans que les administrateurs puissent lire le contenu.

**Décision :** les administrateurs peuvent **demander et exécuter un export** vers un destinataire vérifié (famille ou autorité), sans jamais disposer d'un accès visuel au contenu. L'export est réalisé par un **worker scellé** qui reçoit une clé éphémère du HSM, déchiffre le média, le rechiffre pour le destinataire et produit une archive ou un lien à usage unique. L'administrateur ne voit ni la clé, ni le contenu en clair, ni l'archive finale.

**Conditions obligatoires :**
- **Quorum 3-de-4** : direction, sécurité, DPO/juriste et suppléant. Le demandeur ne peut pas approuver seul.
- **Motif écrit** et **périmètre limité** : un média, un compte, une période.
- **Destinataire vérifié** : identité, lien de parenté, réquisition ou décision de justice.
- **Interdiction d'auto-export** : un administrateur ne peut pas être destinataire.
- **Séparation des rôles** : demandeur, approbateurs, opérateur d'export et vérificateur du destinataire sont distincts.
- **Alerte automatique** à l'auteur, au payeur et aux deux contacts, sauf interdiction légale documentée par le juriste.
- **Journal immuable** : demandeur, approbateurs, motif, périmètre, destinataire, date, résultat.
- **Revue du DPO** après chaque export.
- **Aucun export en masse** ; pas de copie conservée par l'administrateur.

**Chiffrement :** les médias restent chiffrés au repos. L'export produit une copie lisible uniquement pour le destinataire vérifié, dans un environnement scellé. La plateforme ne stocke pas de copie en clair.

**Périmètre :** médias et contenus courants. Le cas des messages différés est traité séparément en D-18d.

**Justification :** répondre aux demandes légitimes de familles et d'autorités sans donner aux administrateurs un droit de lecture quotidien.

**Alternatives étudiées :** accès visuel complet ; break-glass sans export ; refus de tout export.

**Statut :** validée. Le périmètre des messages différés est précisé en D-18d.

---

## D-18d — Messages différés et obligation légale

**Contexte :** les messages différés sont normalement protégés par le coffre 2-de-3 (plateforme + un contact). Une réquisition judiciaire ou une obligation légale peut néanmoins imposer leur production.

**Décision :** un message différé ne peut être exporté par le coffre de conformité que sur **réquisition judiciaire ou obligation légale**. La libération normale reste soumise au coffre 2-de-3. L'export légal exige :
- **4 approbations sur 4** : direction, sécurité, DPO/juriste et suppléant.
- **Validation par un conseil juridique externe** de la réalité et du périmètre de l'obligation.
- **Destinataire autorisé par la décision** : autorité judiciaire, administrative ou personne expressément désignée.
- **Périmètre strictement limité** à ce que la décision impose.
- **Alerte à l'auteur s'il est vivant, puis à la famille** (payeur et deux contacts), sauf interdiction légale documentée par le conseil juridique.
- **Journal immuable** et **revue du DPO**.
- **Aucun accès visuel** pour l'administrateur : même procédure d'export aveugle que D-18c.
- **Aucune conservation d'une copie en clair** par la plateforme au-delà de la remise.

**Justification :** respecter la loi sans transformer le coffre de conformité en droit de lecture permanent des messages différés.

**Alternatives étudiées :** export comme les autres contenus ; refus de tout export légal ; export seulement après décès validé.

**Statut :** validée.

---

## D-19 — Administrateur de cercle

**Contexte :** l'admin de cercle est un rôle familial, pas un modérateur de contenus.

**Décision :** il gère les invitations, les membres, les rôles et les paramètres. Il ne peut ni modifier ni supprimer les contenus des autres. Il peut signaler ou masquer un contenu avec motif et trace. Le contributeur garde le contrôle de ses publications.

**Justification :** protection des contributeurs et prévention des conflits.

**Alternatives étudiées :** modération des contenus ; contrôle total ; aucun admin.

**Statut :** validée.

---

## D-20 — Téléchargement gratuit

**Contexte :** le gratuit est en lecture seule ; le téléchargement est un droit distinct.

**Décision :** téléchargement interdit par défaut. Le contributeur ou le propriétaire de l'album peut autoriser le téléchargement pour un contenu, un album ou un cercle.

**Justification :** protection des droits d'image et de la diffusion.

**Alternatives étudiées :** téléchargement de tout contenu visible ; accord de l'admin de cercle ; aucun téléchargement.

**Statut :** validée.

---

## D-21 — Fonds de conservation

**Contexte :** la promesse de conserver les messages différés jusqu'à leur libération, avec un plancher de 30 ans, exige un financement séparé et durable.

**Décision :** **3 % des revenus encaissés hors TVA, après frais de paiement**, sont versés chaque mois à un fonds juridiquement séparé. Le fonds est placé prudemment et sert exclusivement à couvrir :
- le stockage et l'archivage froid des messages différés scellés ;
- le chiffrement, les clés et les coffres de libération ;
- les procédures de vérification, de grâce et de libération ;
- la continuité et les tests de restauration ;
- les frais juridiques et d'audit directement liés à ces engagements.

Le fonds ne finance ni le marketing, ni les salaires courants, ni les dépenses générales de la société. Un audit annuel vérifie le niveau de couverture. Le taux est révisé après étude actuarielle et peut être augmenté si l'audit révèle un manque. En cas d'insuffisance, la société doit réalimenter le fonds : l'obligation de conservation est contractuelle.

**Justification :** garantir la conservation sur plusieurs décennies sans dépendre de la trésorerie courante.

**Alternatives étudiées :** 5 % ; 1 % + complément annuel ; montant fixe par abonnement.

**Statut :** remplacée par D-39 (fonds de dotation supprimé).

---

## D-21b — Véhicule et gouvernance du fonds

**Décision :** le fonds est un **fonds de dotation français**, à but non lucratif, dédié à la conservation et à la transmission de la mémoire numérique. Les versements sont irrévocables et sortent du patrimoine de la société.

**Gouvernance :**
- un représentant de la plateforme ;
- un représentant des familles, élu par les abonnés Premium ;
- un expert indépendant (finance ou actuariat), nommé pour trois ans, renouvelable une fois.

Les décisions courantes sont prises à **2 sur 3**. Tout changement de mission exige l'**unanimité**. Un audit annuel indépendant est publié. Le fonds peut contractualiser avec la plateforme pour financer la conservation, mais ne peut jamais financer le marketing, les salaires courants ou les dépenses générales. Si la plateforme disparaît, le fonds finance la continuité et le kit prévu en D-22.

**Justification :** séparer juridiquement l'argent de la promesse, donner une voix aux familles et empêcher la société d'utiliser le fonds pour elle-même.

**Alternatives étudiées :** fiducie avec trustee indépendant ; compte séquestre bancaire ; assurance ou garantie financière.

**Statut :** remplacée par D-39 (fonds de dotation supprimé).

---

## D-22 — Kit de continuité

**Contexte :** si la plateforme disparaît, la famille doit pouvoir récupérer la part de la plateforme sans notaire et sans dépendre d'un service qui n'existe plus.

**Décision :** le kit de continuité est détenu par l'**avocat de la société**, avec une **copie en coffre bancaire**. La clé de déchiffrement du kit est partagée entre les **deux contacts de confiance** (2 sur 2) : l'avocat détient une boîte scellée qu'il ne peut pas ouvrir seul.

**Contenu du kit :**
- la part de la plateforme, chiffrée ;
- la procédure de libération et le protocole signé ;
- l'outil de déchiffrement open source et ses checksums ;
- la liste des contacts et les instructions ;
- un test annuel avec des données fictives.

**Libération :** après **90 jours d'indisponibilité** de la plateforme, sur demande des **deux contacts** et présentation d'un **document officiel** (jugement de liquidation, dissolution, ou attestation équivalente), l'avocat remet le kit. Les deux contacts combinent leurs parts et la clé 2 sur 2. Si l'avocat est indisponible, la copie en coffre bancaire suit la même procédure.

**Justification :** garantir l'accès familial sans notaire, tout en empêchant l'avocat de lire le kit seul.

**Révision du 1er décembre 2026 — D-38 :** plus d'avocat ni de coffre bancaire. Les deux contacts de confiance détiennent chacun une part du kit et peuvent libérer automatiquement en cas de fermeture de la plateforme.

**Alternatives étudiées :** deux dépositaires indépendants ; mandataire judiciaire ou liquidateur ; prestataire d'escrow.

**Statut :** révisée par D-38.

---

## D-23 — Politique de notifications

**Contexte :** les alertes critiques doivent être vues, mais aucune notification ne doit exposer un contenu privé.

**Décision :** trois niveaux de notification.

**1. Critique — non désactivable :**
- décès signalé, dossier en grâce, libération d'un message différé ;
- accès administrateur à un contenu privé ;
- faille de sécurité ou incident majeur ;
- obligation légale nécessitant une action.
Canaux : in-app + push + e-mail + SMS si l'utilisateur l'a activé. Si l'e-mail échoue, escalade au contact secondaire et au DPO.

**2. Important :**
- nouveau message, invitation, validation de timeline, quota de stockage à 80 %.
Canaux : in-app + push ; e-mail en synthèse quotidienne ou hebdomadaire.

**3. Courant :**
- activité du cercle, rappels, suggestions.
Canaux : in-app ; push optionnel ; heures calmes de 22 h à 8 h pour tout ce qui n'est pas critique.

**Règle absolue :** aucune notification ne contient le texte d'un message, une photo, une vidéo, un fichier ou le contenu d'un souvenir. Elle contient seulement une formulation générique et un lien sécurisé vers l'application. Les informations identifiantes sont révélées après authentification.

**Justification :** garantir la réactivité sans transformer les notifications en fuite de contenu.

**Alternatives étudiées :** e-mail dominant ; push + in-app uniquement ; tout désactivable.

**Statut :** validée. Restent à définir : formulation exacte des messages, seuils d'escalade et gestion des numéros SMS.

---

## D-24 — Export et droit à l'image

**Contexte :** l'export est un droit, mais il ne doit pas permettre de contourner les permissions ni diffuser l'image d'autrui sans accord.

**Décision :**

**1. Export de ses propres contenus — toujours possible.**
Chaque utilisateur peut exporter son profil, ses contributions, ses messages envoyés, ses métadonnées et ses consentements, dans une archive avec manifeste et checksums. Cela inclut les utilisateurs gratuits.

**2. Export d'un cercle — selon les permissions.**
L'export d'un cercle ou d'un album collectif est soumis aux rôles et aux autorisations des contributeurs. L'administrateur de cercle ne peut pas exporter l'ensemble des contenus privés des autres. Les contenus partagés peuvent être exportés si le contributeur l'a autorisé, ou selon les règles de l'album.

**3. Téléchargement — régi par D-20.**
Le gratuit ne télécharge pas par défaut. Le contributeur ou le propriétaire de l'album peut autoriser le téléchargement au cas par cas.

**4. Droit à l'image et retrait.**
Toute personne identifiable, membre ou non, peut demander le retrait d'une photo ou d'une vidéo. Le contenu est **masqué immédiatement** à titre conservatoire, puis examiné sous **30 jours**. La décision est motivée : suppression, rétablissement ou restriction. En cas d'urgence ou de conflit, le contenu reste masqué jusqu'à la décision juridique. Les représentants légaux des mineurs et les ayants droit d'une personne décédée peuvent agir selon le droit applicable.

**5. Destinataires de messages différés.**
Ils n'exportent que les contenus qu'ils ont reçus. Ils n'ont aucun accès au coffre, aux autres messages ou aux médias non destinés.

**Justification :** concilier droit à la portabilité, contrôle des contributeurs et protection de l'image.

**Alternatives étudiées :** export familial large ; accord unanime des contributeurs ; export libre des contenus visibles.

**Statut :** validée. Restent à définir : formulaire de demande, preuve d'identité, procédure de recours et délais d'urgence.

---

## D-25 — Sauvegardes et restauration

**Contexte :** une sauvegarde non testée ne garantit rien. Les objectifs doivent être chiffrés et vérifiés.

**Décision :**

| Élément | Objectif |
|---|---|
| RPO base de données | 1 heure (PITR) |
| RPO médias | 24 heures |
| RTO service critique | 24 heures |
| RTO restauration complète | 72 heures |

**Méthode :** règle 3-2-1 — trois copies, deux supports ou fournisseurs, une copie hors site chez un prestataire indépendant. Les sauvegardes sont chiffrées, immuables (object lock) et séparées du compte de production. Les clés et enveloppes sont sauvegardées sous quorum, jamais en clair.

**Tests :** restauration partielle trimestrielle, exercice annuel complet avec vérification des checksums, des RLS, des clés et de la procédure de libération. Chaque test produit un rapport et des actions correctives.

**Justification :** garantir la continuité sans promettre une disponibilité impossible à tenir.

**Alternatives étudiées :** renforcé ; économique ; best effort.

**Statut :** validée. Restent à définir : fournisseur de sauvegarde, calendrier de rétention, budget et procédure exacte de bascule.

---

## D-26 — Budget juridique, DPIA et audits

**Contexte :** le projet manipule des données familiales, des messages posthumes et des mineurs. Les CGU, la DPIA, l'audit cryptographique et le test d'intrusion ne sont pas des options de confort.

**Décision du propriétaire :** le budget est **reporté**. Aucune enveloppe dédiée n'est engagée à ce stade.

**Avis de l'architecte :** **déconseillé.** Un report est acceptable pendant la conception et le prototype, mais pas au moment de l'ouverture publique. Sans DPIA, sans revue juridique des CGU et des contrats, sans audit cryptographique du coffre et sans test d'intrusion, la plateforme ne peut pas démontrer qu'elle tient sa promesse. Le risque n'est pas seulement juridique : il porte sur la libération prématurée de messages, la perte de clés et la fuite de souvenirs.

**Points minimum avant toute ouverture publique :**
- DPIA complétée, avec avis du DPO ;
- CGU, politique de confidentialité, contrats de coffre et procédure de décès revus par un avocat ;
- audit cryptographique indépendant du coffre et de la gestion des clés ;
- test d'intrusion de l'application, des API et des fonctions d'export ;
- procédure de notification de violation et exercice d'incident.

**Budget minimal recommandé avant lancement :** 30 000 € à 60 000 €, à confirmer par devis. Ce montant peut être financé après le prototype, mais il doit être sécurisé avant l'ouverture au public.

**Justification :** ne pas transformer une promesse de confiance en déclaration non vérifiée.

**Statut :** reporté par le propriétaire — déconseillé par l'architecte. Le seuil minimal et la date de sécurisation restent à décider (D-26b).

---

## D-26b — Seuil de contrôle avant lancement

**Contexte :** le budget des contrôles est reporté. Il faut néanmoins définir ce qui conditionne une ouverture publique.

**Décision du propriétaire :** la règle est **reportée**. Aucun gate n'est fixé à ce stade.

**Avis de l'architecte :** **déconseillé.** Le report d'un gate laisse le projet sans critère de mise en production. Les quatre contrôles restent recommandés avant toute exposition de familles : DPIA, revue juridique, audit cryptographique indépendant et test d'intrusion. Ils peuvent être planifiés après le prototype, mais doivent être décidés avant le lancement.

**Statut :** reporté par le propriétaire — déconseillé par l'architecte. À reprendre avant la phase de mise en production.

---

## D-27 — Approvisionnement IA

**Contexte :** l'IA peut aider à transcrire, résumer, rechercher et rédiger, mais elle ne doit pas envoyer les contenus familiaux à un fournisseur externe.

**Décision :** l'IA est **auto-hébergée sur GPU dédiés**, avec des modèles open source. Les contenus, les requêtes et les embeddings restent sur l'infrastructure de la plateforme. Aucun fournisseur IA externe ne reçoit les textes, les audios, les images ou les vidéos.

**Exigences :**
- isolation des données et journalisation des inférences ;
- mises à jour de sécurité des modèles et des serveurs ;
- évaluation régulière des hallucinations et de la qualité ;
- plafond de coût et planification de capacité ;
- dégradation gracieuse si le GPU est indisponible : les fonctions IA se mettent en pause, aucun contenu n'est envoyé à un tiers sans consentement explicite ;
- aucun accès aux messages différés avant libération ;
- aucune publication automatique : validation humaine obligatoire.

**Avis de l'architecte :** l'auto-hébergement est cohérent avec la souveraineté, mais lourd pour une équipe de deux développeurs. Il exige des compétences en exploitation GPU, en MLOps et en sécurité des modèles. Je recommande un déploiement progressif, en commençant par la transcription et la recherche.

**Justification :** contrôle maximal des données et indépendance vis-à-vis des fournisseurs.

**Alternatives étudiées :** fournisseur UE principal + secours ; multi-fournisseurs UE ; fournisseur hors UE.

**Statut :** validée sur le principe. Le périmètre exact des fonctions auto-hébergées au lancement reste à préciser (D-27b).

---

## D-27b — Périmètre IA au lancement

**Décision :** déploiement progressif, entièrement auto-hébergé.

**Phase 1 — au lancement :**
- dictée et transcription audio ;
- recherche sémantique dans les contenus autorisés ;
- résumé extractif ;
- aucune donnée envoyée à un tiers.

**Phase 2 — après validation :**
- rédaction assistée ;
- analyse d'images ;
- suggestions de timeline.

Chaque phase est conditionnée à un test de qualité, à un plafond de coût et à une validation de capacité GPU. Les messages différés restent inaccessibles à l'IA avant leur libération. Aucune publication automatique : l'utilisateur valide toujours.

**Justification :** obtenir un service utile dès le lancement sans porter immédiatement toute la complexité de l'IA générative.

**Alternatives étudiées :** tout au lancement ; hybride local + cloud UE ; reporter l'IA.

**Statut :** validée.

---

## D-28 — Assurance et continuité

**Contexte :** un incident grave, une mise en cause ou la disparition du dirigeant ne doit pas interrompre la promesse de conservation.

**Décision :** souscrire une **assurance cyber** et une **responsabilité civile professionnelle**, avec une garantie pour les dirigeants et les hommes-clés si le budget le permet.

**Couverture recherchée :**
- violation de données, rançongiciel, interruption d'activité ;
- frais de notification, de restauration et de communication de crise ;
- défense juridique et recours ;
- erreur de service, retard ou perte de contenu.

**Plan de continuité :**
- succession du dirigeant et des personnes clés ;
- procédures documentées et accessibles hors ligne ;
- communication de crise et information des familles ;
- articulation avec le fonds de dotation (D-21) et le kit de continuité (D-22) ;
- test annuel complet et revue des couvertures.

**Points de vigilance :** vérifier les exclusions (guerre, attaque étatique, données non chiffrées, sanctions, amendes), les plafonds, les franchises et les délais d'indemnisation. Les amendes réglementaires ne sont généralement pas assurables.

**Justification :** protéger la continuité financière et opérationnelle sans remplacer les mesures de sécurité.

**Alternatives étudiées :** RC pro + plan de continuité ; cyber + plan de continuité ; plan de continuité seul.

**Statut :** validée. Restent à définir : assureur, plafonds, franchises, exclusions et date de souscription.

---

## D-29 — Landing page et discours de confiance

**Contexte :** la landing page doit vendre autre chose qu'une messagerie : elle doit rendre crédible la promesse de confidentialité, de sécurité et de transmission. Elle doit aussi expliquer, sans la caricaturer, la possibilité de fournir un contenu à une famille ou à une autorité sans qu'un administrateur le lise à l'écran.

**Décision :**

**1. Ordre de développement.** La landing page est le **premier livrable codé**, avant l'application. Elle reste statique, séparée et optimisée pour le référencement.

**2. Promesse centrale.** « Un espace privé pour les souvenirs et les mots de votre famille. »

**3. Messages autorisés :**
- « Aucun administrateur ne parcourt vos contenus dans l'interface. »
- « Les exports vers la famille ou une autorité passent par un coffre de conformité : trois approbations sur quatre, destinataire vérifié, alerte et journal. »
- « Les messages différés sont scellés et libérés après un décès documenté, une vérification et quatorze jours de grâce. »
- « Si la plateforme disparaît, un kit de continuité permet à vos proches de récupérer la part nécessaire. »
- « Chiffrement au repos, TLS, RLS, MFA, sauvegardes testées, hébergement UE. »

**4. Formulations interdites :**
- « zéro connaissance », « même nous ne pouvons pas lire », « chiffrement de bout en bout » tant que l'audit ne le confirme pas ;
- « 100 % sécurisé », « infaillible », « impossible à pirater » ;
- « certifié RGPD », « ISO 27001 », « SOC 2 » sans certification obtenue ;
- « l'admin ne peut jamais accéder » : il peut déclencher un export sous quorum, sans lire le contenu à l'écran.

**5. Structure de page :**
- hero et promesse ;
- quatre piliers : communiquer, conserver, raconter, transmettre ;
- « comment ça marche » ;
- page sécurité et centre de confiance ;
- distinction entre **livraison normale** aux destinataires choisis et **export exceptionnel** vers une famille ou une autorité ;
- tarifs, FAQ, mentions légales, CTA.

**6. Preuves.** Schémas, captures, journal d'audit anonymisé, résultats d'audit à venir. Aucun badge, logo ou certification inventé. Les affirmations de sécurité doivent être vérifiables.

**7. Direction artistique.** Palette du design system. Typographie **Fraunces + Inter**. Photos de familles sous licence avec autorisations écrites, illustrations originales, exemple de parcours fictif clairement identifié. Aucun faux témoignage au lancement.

**Justification :** la crédibilité est l'actif principal du projet. Une promesse exagérée détruirait la confiance plus vite qu'un manque de fonctionnalité.

**Alternatives étudiées :** landing page centrée sur les fonctionnalités ; page unique minimaliste ; report de la landing page après l'application.

**Statut :** validée sur l'ordre et les principes. Le copy exact, le design et les preuves à publier restent à produire et à valider.

---

## D-30 — Phase de pré-lancement de la landing page

**Contexte :** la landing page est le premier livrable, mais l'application, le fonds de dotation, le kit de continuité et l'hébergement applicatif ne sont pas encore opérationnels. Publier des affirmations au présent donnerait l'impression que ces engagements sont déjà réalisés.

**Décision :**

1. La première landing page est en **pré-lancement** : liste d'attente, pas de compte, pas d'abonnement.
2. Tous les CTA de conversion renvoient à la liste d'attente. « Se connecter », « Créer un compte » et « Choisir Premium » sont réservés au lancement.
3. Les engagements opérationnels non encore réalisés sont formulés au futur : fonds de dotation, kit de continuité, hébergement, audits.
4. Un bandeau de transparence indique que les engagements seront mis en œuvre à l'ouverture et que les preuves seront publiées au fur et à mesure.
5. L'export des messages différés est présenté sur la landing page avec la formule simple « validation juridique renforcée ». Le quorum 4-de-4 et la validation juridique externe restent détaillés dans le centre de confiance.
6. Le présent factuel est réservé aux éléments réellement opérationnels. Les affirmations de sécurité restent soumises au registre des preuves.

**Justification :** éviter les affirmations non prouvées, tout en conservant une promesse crédible et vérifiable.

**Alternatives étudiées :** page de lancement avec comptes ouverts ; bêta privée ; page manifeste sans liste d'attente.

**Statut :** validée. Le copy exact et le design restent à valider.

**Révision du 1er décembre 2026 :** le fonds de dotation est supprimé (D-39) et le kit de continuité est révisé (D-38). Les textes de la landing page correspondants sont mis à jour.

---

## D-31 — IA incluse dans Premium avec quotas

**Contexte :** D-27b prévoit la transcription, la recherche et le résumé au lancement, puis la rédaction et la vision. Le modèle économique de l'IA n'était pas fixé : option payante, facturation à l'usage ou inclusion dans l'abonnement.

**Décision :**

1. L'IA est **incluse dans Premium**, sans surcoût au lancement.
2. Un **quota d'usage raisonnable** s'applique par compte Premium. Il est mesuré et documenté.
3. Au-delà du quota, la plateforme limite ou met en file d'attente ; elle ne facture pas à l'usage au lancement.
4. Les fonctions disponibles au lancement sont la **transcription, la recherche et le résumé**. La rédaction et la vision arrivent ensuite, selon la capacité GPU.
5. L'IA reste **auto-hébergée**, sans envoi de contenu à un fournisseur externe, sans entraînement sur les contenus et sans accès aux messages différés avant leur libération.
6. Les coûts GPU sont surveillés ; le modèle pourra être révisé après mesures, avec une nouvelle décision.

**Justification :** simplicité pour l'utilisateur, différenciation du Premium et maîtrise des coûts par les quotas et l'auto-hébergement.

**Alternatives étudiées :** option payante dès le départ ; inclusion puis facturation au-delà du quota ; report de l'IA après le lancement.

**Statut :** validée. Les quotas exacts et les coûts seront fixés après les tests de charge.

---

## D-32 — Stack technique de la landing page

**Contexte :** la landing page doit être statique, rapide, éditable sans intervention technique lourde et cohérente avec la promesse de confidentialité. La phase retenue est le pré-lancement (D-30).

**Décision :**

1. **Astro** en génération statique, séparé de l'application Flutter.
2. **Decap CMS** Git-based : contenus en Markdown versionnés, rôles éditeur et administrateur via GitHub, prévisualisation et historique des versions.
3. **GitHub Pages** pour le pré-lancement, puis migration vers un hébergeur européen (Infomaniak ou o2switch) avant l'ouverture publique. Le choix final de l'hébergeur européen reste à faire.
4. **Aucun analytics pour le pré-lancement** : pas de script de mesure, pas de cookie de mesure, pas de bannière publicitaire. Seuls les cookies strictement nécessaires sont utilisés.
5. Les formulaires sont traités par une fonction Edge Supabase ou un service européen ; les données de la liste d'attente sont stockées dans l'Union européenne.
6. Les limites de GitHub Pages sont assumées et documentées : hébergement américain, absence d'en-têtes de sécurité personnalisés (HSTS, CSP complète) et proxy OAuth nécessaire pour Decap.

**Justification :** simplicité, coût nul au pré-lancement, contenu versionné et souverain, aucune mesure d'audience contraire au discours de confidentialité.

**Alternatives étudiées :** Astro + Sanity ; Astro + MDX seul ; Next.js + CMS headless ; Plausible ou Matomo ; Cloudflare Pages ; Infomaniak ou o2switch dès le départ.

**Statut :** validée pour le pré-lancement. La migration européenne et le choix final de l'hébergeur sont requis avant l'ouverture des comptes.

---

## D-33 — Nom de domaine principal

**Contexte :** trois domaines étaient envisagés. Au 1er décembre 2026, `laviequibouscule.fr`, `.com` et `.eu` ne présentent pas d'enregistrement actif ; la disponibilité doit être confirmée au moment de la réservation.

**Décision :**

1. Domaine principal : **`laviequibouscule.fr`**.
2. Il sert d'adresse canonique pour la landing page, le centre de confiance et les e-mails professionnels.
3. Les `.com` et `.eu` ne sont pas réservés à ce stade. Ils pourront l'être plus tard en défense, avec redirection vers le `.fr`.
4. La réservation et le choix du registrar restent à faire. o2switch est une option pour le domaine et les e-mails ; le site reste sur GitHub Pages au pré-lancement.

**Justification :** lisibilité, confiance auprès d'un public familial français, cohérence avec la langue et le marché initial.

**Alternatives étudiées :** `.com` ; `.eu` ; réservation des trois en défense.

**Statut :** validée. Réservation non effectuée ; vérifier la disponibilité chez le registrar avant achat.

---

## D-34 — Publication suspendue jusqu'au cadre juridique

**Contexte :** les choix éditoriaux, techniques et le domaine sont fixés, mais aucune structure juridique n'est encore définie. Les mentions légales, la politique de confidentialité et la collecte d'e-mails ne peuvent pas être publiées sans responsable de traitement identifié.

**Décision :**

1. La **publication de la landing page est repoussée** jusqu'à ce que la structure juridique soit choisie et les mentions légales complétées.
2. **Aucune collecte d'e-mails, aucun formulaire et aucun déploiement public** avant cette étape.
3. Les maquettes, le design et le code peuvent être préparés **en local**, sans mise en ligne.
4. La page de pré-lancement ne sera publiée qu'après validation des mentions légales, de la politique de confidentialité et du sort des données de la liste d'attente.
5. Le choix de la structure (société, particulier, autre) reste ouvert.

**Justification :** ne pas collecter de données personnelles sans responsable de traitement clairement identifié et sans informations légales vérifiables.

**Alternatives étudiées :** publier en tant que particulier avec une adresse de domiciliation ; créer la structure avant publication ; repousser la publication.

**Statut :** validée. La date de publication dépend de la structure juridique.

**Révision du 1er décembre 2026 — D-35 :** la publication d'une vitrine statique sans collecte est autorisée. L'interdiction de toute collecte, de tout formulaire et de toute liste d'attente reste en vigueur jusqu'à la structure juridique et aux mentions légales complètes.

---

## D-35 — Vitrine statique sans collecte autorisée

**Contexte :** D-34 suspendait toute publication jusqu'à la structure juridique. Le propriétaire a choisi de publier une vitrine strictement informative pour annoncer le projet et l'ouverture prévue en 2027, sans liste d'attente ni formulaire. Une telle vitrine ne collecte aucune donnée personnelle et ne dépend donc pas du sort des données de la liste d'attente.

**Décision :**

1. La publication d'une **vitrine statique sans collecte** est autorisée avant la structuration juridique.
2. Elle ne contient **aucun formulaire, aucun compte, aucune liste d'attente, aucun analytics, aucun cookie de mesure et aucune collecte de données personnelles**.
3. Le contact se fait uniquement par e-mail à `contact@laviequibouscule.fr`. Le propriétaire a choisi de publier avec cette adresse prévue ; la boîte doit être créée avant toute diffusion publique. Tant qu'elle n'existe pas, le lien peut être inactif.
4. Les mentions légales et la politique de confidentialité sont publiées dans une version provisoire honnête : elles indiquent que l'éditeur est un projet en cours de structuration et que les informations complètes seront publiées avant l'ouverture commerciale et avant toute collecte.
5. L'hébergement de pré-lancement reste GitHub Pages (États-Unis), avec migration vers un hébergeur européen avant l'ouverture. Cette limite est documentée.
6. **D-34 reste en vigueur pour toute collecte** : liste d'attente, formulaire, compte, analytics et données personnelles restent interdits jusqu'à la structure juridique et aux mentions légales complètes.
7. Le déploiement est préparé par GitHub Actions vers `https://lud972vic.github.io/LaVieQuiBouscule/`. La diffusion publique de l'URL reste subordonnée à l'activation de GitHub Pages, à la création de la boîte et à la validation des mentions légales.

**Justification :** une vitrine sans collecte ne traite aucune donnée personnelle ; elle permet d'annoncer le projet et de valider le discours public sans engager les promesses de l'application. La transparence sur les limites et l'absence de formulaires réduit le risque.

**Alternatives étudiées :** attendre la structure juridique (D-34) ; publier sans lien de contact ; utiliser une adresse existante ; publier une page unique sans pages légales.

**Statut :** validée par le propriétaire le 1er décembre 2026. Publication de la vitrine autorisée ; déploiement à activer ; collecte toujours suspendue. Boîte e-mail et identité complète de l'éditeur à finaliser avant diffusion.

---

## D-36 — Transmission simplifiée des messages différés

**Contexte :** le propriétaire souhaite une transmission simple et compréhensible : une date de remise par défaut, sans machinerie complexe, tout en évitant qu'un message « pour après la mort » soit délivré des années trop tard si l'auteur décède avant la date.

**Décision :**

1. **Date de remise obligatoire** pour tout message différé. Elle sert de garde-fou : pour le mode « au décès », elle fixe la date butoir (« au décès, et au plus tard le… »).
2. **Quatre relances avant la date** (proposition : J-30, J-14, J-7, J-1). À chaque relance, l'auteur peut confirmer, ajuster ou annuler.
3. **Sans réponse aux relances, le message est livré à la date prévue.** Le silence ne déclenche rien d'autre : il ne prouve jamais un décès.
4. **Option « au décès » par message.** La livraison anticipée n'a lieu que sur :
   - signalement par un contact de confiance habilité (D-04) ;
   - acte de décès ou document équivalent téléversé (D-05) ;
   - **grâce de 14 jours** (D-06) : l'auteur vivant annule en un clic ; un proche peut suspendre via le bouton « En vie ».
5. **Bouton « En vie »** : il **suspend, il ne déclenche jamais**. Il est proposé aux destinataires et aux contacts pendant les relances et la grâce : « Pas de nouvelles de X depuis 14 jours — s'il/elle est en vie, cliquez ici, la remise sera suspendue. »
6. **Jamais de livraison sur le seul silence.** La vérification d'inactivité (D-02) reste un « prendre des nouvelles », pas un déclencheur.

**Justification :** simplicité pour l'utilisateur, rapidité réelle en cas de décès (2 à 4 semaines avec l'acte), et protection contre la transmission prématurée — la faute la plus grave du projet.

**Alternatives étudiées :** livraison sur 14 jours de silence (rejetée : un auteur vivant peut être injoignable) ; suppression du mode « au décès » (rejetée : besoin émotionnel central) ; procédure complète avec officier et relecteur (trop lourde pour le lancement).

**Statut :** validée.

---

## D-37 — Conservation des messages différés

**Contexte :** D-09 promettait un plancher de conservation de 30 ans financé par un fonds de dotation dédié (D-21/D-21b).

**Décision :**

1. Les messages scellés sont **conservés jusqu'à leur libération**, avec un **plancher de 5 ans après le scellement**, y compris après résiliation de l'abonnement.
2. La conservation est **financée par les revenus d'exploitation** de la plateforme ; il n'y a pas de fonds dédié.
3. En cas de disparition de la plateforme, le **kit de continuité (D-38)** permet aux proches de récupérer les éléments nécessaires à la libération.

**Justification :** un message scellé coûte quelques centimes par mois ; le coût réel est dans les procédures, couvertes par l'exploitation. Le kit garantit la continuité sans structure de fonds.

**Alternatives étudiées :** conserver le plancher 30 ans avec fonds (rejeté : complexité) ; réduire à « selon les moyens de la plateforme » (rejeté : moins protecteur).

**Statut :** validée.

---

## D-38 — Kit de continuité automatique

**Contexte :** D-22 prévoyait un avocat dépositaire et une copie en coffre bancaire. Le propriétaire souhaite plus simple, sans tiers payant.

**Décision :**

1. Plus d'avocat ni de coffre bancaire.
2. Les **deux contacts de confiance** détiennent chacun **une part chiffrée du kit** : la part de libération de la plateforme, la procédure et l'outil de déchiffrement open source avec ses checksums.
3. **Libération automatique en cas de fermeture** : après **90 jours d'indisponibilité** de la plateforme et présentation d'un **document officiel** (jugement de liquidation, dissolution, attestation équivalente), les deux contacts combinent leurs parts et peuvent **libérer les messages eux-mêmes** en suivant la procédure écrite dans le kit :
   - messages dont la date de remise est échue → livraison aux destinataires ;
   - messages « au décès » → acte de décès exigé + 14 jours de grâce, comme en fonctionnement normal.
4. L'auteur peut changer ses contacts et régénérer leurs parts à tout moment.
5. Un test annuel avec des données fictives vérifie la procédure.

**Justification :** zéro coût, zéro tiers, cohérence avec le coffre de libération existant ; la promesse de continuité survit à la plateforme elle-même.

**Limite assumée :** si les deux contacts sont en conflit familial ou décédés, la continuité peut coincer ; la clause de remplacement des contacts et le document officiel restent les garde-fous.

**Alternatives étudiées :** dépositaire professionnel (avocat, association) ; séquestre bancaire ; un seul contact détenteur (rejeté : pas de quorum).

**Statut :** validée.

---

## D-39 — Suppression du fonds de dotation

**Contexte :** D-21 et D-21b créaient un fonds de dotation français alimenté à 3 % des revenus nets.

**Décision :** le fonds de dotation est **supprimé**. Aucun versement, aucun comité, aucune gouvernance dédiée.

Les dépenses de conservation des messages différés (stockage, procédures de libération, tests) sont couvertes par les **revenus d'exploitation**. En cas de disparition de la plateforme, le kit de continuité (D-38) prend le relais.

**Justification :** simplicité ; les messages scellés coûtent peu ; le kit couvre le risque de disparition.

**Alternatives étudiées :** compte séquestre simple ; assurance ; conservation prépayée à vie.

**Statut :** validée.

---

## D-40 — Documents familiaux texte riche

**Contexte :** besoin d'un espace d'écriture au sein des cercles (recettes, récits, histoire de famille).

**Décision :** les documents sont **rattachés à un cercle** et **tout membre peut créer, modifier et supprimer**. L'éditeur est **flutter_quill** (texte riche), le contenu est stocké en **JSON Delta** dans une colonne `jsonb` de la table `documents`. L'accès se fait depuis la page détail du cercle.

**Justification :** simplicité (pas de rôles éditeur/lecteur à gérer) ; flutter_quill est natif Flutter, contrairement à CKEditor (JS, nécessite webview) ; le Delta JSON est compact et interopérable.

**Alternatives étudiées :** CKEditor via webview ; documents par utilisateur ; rôles owner/admin uniquement pour l'écriture.

**Statut :** validée.

---

## D-41 — Partage des documents dans le chat du cercle

**Contexte :** les documents familiaux (D-40) vivaient uniquement dans l'espace Documents du cercle ; les membres doivent pouvoir les signaler dans la conversation sans dupliquer le contenu ni créer une version obsolète.

**Décision :** un document peut être partagé dans le **chat de son cercle** via une **carte** (titre + accès). Le message stocke une **référence** (`document_id`) vers le document, pas une copie : le titre et le contenu restent synchronisés, et le document reste modifiable. Le partage est possible depuis l'éditeur et la liste des documents. Le partage dans une conversation privée ou dans le chat d'un autre cercle est interdit en base. Supprimer le document supprime les cartes associées.

**Justification :** évite les doublons et les versions obsolètes ; le chat devient un point d'entrée vers les écrits du cercle sans mélanger stockage fichier et texte riche.

**Alternatives étudiées :** exporter le document en fichier (HTML/PDF) et l'envoyer comme média ; publier automatiquement chaque création/modification ; dupliquer le Delta dans le message.

**Statut :** validée.

---

## D-42 — Modération des cercles

**Contexte :** les membres ne pouvaient ni quitter un cercle ni être retirés ; seul le propriétaire pouvait supprimer le cercle entier.

**Décision :** tout membre **non propriétaire** peut **quitter** un cercle (son accès au salon de discussion est retiré). Le **propriétaire ne peut pas quitter** : il doit supprimer le cercle. Un **owner** peut retirer un admin, un membre ou un invité ; un **admin** peut retirer un membre ou un invité, mais pas un autre admin ni le propriétaire. Le retrait et le départ passent par des RPC qui contrôlent les rôles en base.

**Justification :** permet de gérer les départs sans donner à l'admin le pouvoir de déloger ses pairs ou le propriétaire ; évite les cercles orphelins.

**Alternatives étudiées :** laisser les membres partir par une simple suppression RLS (impossible à contrôler finement) ; transfert de propriété (hors périmètre à ce stade).

**Statut :** validée.

---

## D-43 — Une seule réaction par utilisateur et par message

**Contexte :** un utilisateur pouvait cumuler plusieurs emojis sur le même message, ce qui surchargeait les bulles.

**Décision :** chaque utilisateur ne peut avoir **qu'une seule réaction par message**. Choisir un autre emoji **remplace** la réaction existante ; taper le même emoji la **retire**. La contrainte est portée par la clé primaire `(message_id, user_id)` de `message_reactions`.

**Justification :** lisibilité des conversations et comportement attendu des messageries modernes.

**Alternatives étudiées :** plusieurs réactions par utilisateur (comportement précédent) ; limite à trois.

**Statut :** validée.

---

## D-44 — Création de documents depuis le chat et aperçu depuis les cercles

**Contexte :** créer un document demandait de quitter la discussion ; les documents d'un cercle n'étaient visibles qu'en ouvrant sa fiche.

**Décision :** la modale de pièce jointe du chat propose **« Document familial »** : un éditeur riche (Quill) permet d'écrire un titre et un texte, puis le document est créé dans le cercle et partagé dans le chat en une action. La liste des cercles affiche les documents récents sous chaque cercle ; un appui ouvre un **aperçu en modale** (lecture seule) avec accès à l'éditeur. Le document reste rattaché au cercle, jamais copié dans le message (cohérent avec D-41).

**Justification :** réduit la friction (écrire sans quitter la conversation) et rend les écrits du cercle visibles dès la liste.

**Alternatives étudiées :** rediriger vers l'écran Documents puis revenir ; afficher le contenu complet dans la carte du cercle.

**Statut :** validée.

---

## D-45 — Mode démonstration local

**Contexte :** tester l'application avec des données réalistes (plusieurs familles, invités, messages, médias, documents, notifications) demandait de créer manuellement des comptes et des contenus.

**Décision :** deux boutons locaux, **« Créer la démo »** et **« Purger »**, accessibles depuis l'accueil lorsque l'application pointe vers Supabase local. La démo crée 5 familles complètes (rôles owner/admin/member/guest), 11 profils de démonstration, des messages texte/média/document, des réactions, 2 invitations en attente, des discussions privées et 8 notifications. Les médias fournis par le propriétaire sont allégés et intégrés à l'application. Les fonctions `demo_seed` / `demo_purge` sont définies dans `supabase/seed.sql` (chargé uniquement par `supabase db reset`, jamais en production) et **refusent toute exécution hors localhost**. « Purger » ne supprime que les cercles créés par le profil « Démo Bot », les médias du dossier `{uid}/demo/`, les conversations privées avec les profils de démonstration et les notifications associées : les données personnelles de l'utilisateur restent intactes.

**Justification :** permettre une évaluation rapide de l'expérience complète sans polluer les données réelles ni exposer un outil dangereux en production.

**Alternatives étudiées :** script SQL manuel ; jeu de données de test statique ; Edge Function avec clé `service_role` (écartée : complexité et risque de fuite de clé).

**Statut :** validée.

---

## D-46 — Souvenirs de cercle : albums et « Notre histoire »

**Contexte :** après la messagerie et les documents, la Phase 4 doit permettre de conserver et organiser les souvenirs familiaux (photos, vidéos, récits) et de les exporter.

**Décision :** les souvenirs sont **rattachés au cercle**. Deux espaces :
- **Albums** : un album contient des photos/vidéos avec une légende ; tout membre du cercle peut créer un album et y ajouter des médias. Le stockage réutilise le bucket privé `media` et la table `media_assets`.
- **Notre histoire** : liste chronologique de souvenirs datés (titre, récit, média facultatif, auteur).

Un membre du cercle peut consulter les albums, les souvenirs et leurs médias. La fiche du cercle affiche le **stockage utilisé** (somme des médias distincts du cercle) et donne accès aux deux espaces. Un album peut être **exporté en ZIP** (médias + manifeste JSON) depuis l'application.

**Justification :** réutilise l'infrastructure médias existante, reste simple à modérer et à exporter, et prépare les albums partagés prévus par le cahier des charges.

**Alternatives étudiées :** albums par utilisateur (hors vision familiale) ; arborescence de dossiers ; export uniquement par lien signé (moins pratique).

**Statut :** validée.

---

## D-47 — Favoris et commentaires sur les souvenirs

**Contexte :** la timeline « Notre histoire » est consultée par plusieurs générations ; les familles veulent réagir et discuter d'un souvenir sans créer un message dans le chat.

**Décision :** chaque membre du cercle peut **marquer un souvenir comme favori** (un favori par personne et par souvenir) et **commenter** un souvenir. Les commentaires sont visibles par les membres du cercle ; seul leur auteur peut les supprimer. Les compteurs (favoris, commentaires) apparaissent sur la carte de la timeline et dans la modale de lecture.

**Justification :** garde l'échange au plus près du souvenir, sans polluer le chat, et donne des repères affectifs dans la timeline.

**Alternatives étudiées :** réactions emoji comme dans le chat ; commentaires dans le chat uniquement ; favoris au niveau de l'album.

**Statut :** validée.

---

## D-48 — Favoris et commentaires sur les albums

**Contexte :** les albums photo/vidéo se consultent mais ne permettent pas encore de réagir ni d'échanger autour d'un souvenir commun.

**Décision :** un membre du cercle peut **marquer un album comme favori** (un favori par personne et par album) et **commenter l'album**. Les commentaires sont visibles par le cercle ; seul leur auteur peut les supprimer. Les compteurs apparaissent sur la carte de l'album et dans la feuille de commentaires.

**Justification :** cohérence avec les souvenirs de « Notre histoire » et le chat ; les échanges restent attachés au contenu concerné.

**Alternatives étudiées :** commentaires par média (plus lourd) ; réactions emoji ; commentaires uniquement dans le chat.

**Statut :** validée.

---

## D-49 — Contacts de confiance : désignation et acceptation

**Contexte :** la transmission repose sur deux contacts de confiance qui détiennent chacun une part du kit (D-01, D-38). Il manquait le parcours pour les désigner et pour qu'ils acceptent.

**Décision :** chaque utilisateur peut désigner **deux contacts de confiance**, parts **A** et **B**, par nom et e-mail. Si l'e-mail correspond à un compte existant, le contact est rattaché à ce compte et reçoit une notification ; sinon il reste un contact externe (nom + e-mail). La désignation est **en attente** tant que le contact n'a pas accepté ; il peut accepter ou refuser. Une part ne peut être détenue que par une personne à la fois ; désigner un nouveau contact remplace l'ancien sur la même part. Le propriétaire peut retirer un contact.

**Justification :** rendre le consentement explicite et éviter qu'une personne soit désignée sans le savoir, tout en permettant les contacts externes qui n'ont pas encore de compte.

**Alternatives étudiées :** désignation sans acceptation ; contacts limités aux comptes existants ; plus de deux contacts.

**Statut :** validée.

---

## D-50 — Clé des messages différés gérée par la plateforme

**Contexte :** une clé de chiffrement stockée uniquement sur l'appareil rend les messages illisibles après un changement d'appareil ou un nettoyage du navigateur. Ce risque est inacceptable pour des mots destinés à être transmis.

**Décision :** la clé AES-GCM des messages différés est **conservée par la plateforme dans Supabase Vault**, chiffrée au repos, et récupérable par l'utilisateur sur n'importe quel appareil via la RPC `get_legacy_key`. Le contenu reste chiffré dans `content_envelope`.

**Conséquence assumée :** ce n'est **pas** un chiffrement de bout en bout. La plateforme (et un administrateur disposant des accès techniques) peut techniquement déchiffrer. La protection repose sur la **politique d'accès** : aucun écran d'administration ne permet de lire les messages, l'équipe s'interdit de les consulter, et les accès techniques sont réservés à la maintenance. Cette règle morale et opérationnelle doit être rappelée dans la documentation et la vitrine.

**Alternatives écartées :** clé locale seule (perte au changement d'appareil) ; phrase de récupération (plus sûre mais friction) ; récupération par les contacts de confiance (à envisager plus tard).

**Statut :** validée par le propriétaire.

---

## D-51 — XChaCha20-Poly1305 pour les messages différés et les pièces jointes

**Contexte :** les messages différés doivent pouvoir contenir du texte, un écrit, une image, une vidéo, un audio ou un fichier. AES-GCM impose une gestion stricte du nonce ; un nonce de 96 bits réutilisé avec la même clé casse toute la sécurité.

**Décision :** le chiffrement des messages différés et de leurs pièces jointes utilise **XChaCha20-Poly1305** (clé 256 bits, nonce de 24 octets). Chaque chiffrement génère un nonce aléatoire ; pour les fichiers, une **clé aléatoire par fichier** est générée puis chiffrée par la clé utilisateur (key wrapping), et le contenu est traité en blocs avec un nonce unique par bloc. Les anciens messages chiffrés en AES-GCM restent lisibles (rétrocompatibilité de lecture).

**Justification :** le nonce de 24 octets rend la réutilisation accidentelle négligeable, ce qui simplifie fortement la sécurité des nombreux fichiers et blocs ; XChaCha20-Poly1305 est un AEAD reconnu, disponible dans `cryptography`.

**Alternatives étudiées :** AES-256-GCM chunké (plus rapide sur web, mais gestion de nonce plus délicate) ; AES-GCM une-shot pour les fichiers (écarté : mémoire et nonce).

**Statut :** validée.

---

## D-52 — Moteur de libération à date fixe

**Décision :** les messages scellés dont `delivery_date` est atteinte sont libérés par `release_due_legacy_messages()`, exécutée chaque jour par `pg_cron` (03:15). La fonction passe le message en `released`, crée le dossier `legacy_cases` de type `scheduled`, marque les destinataires `notified`, écrit `legacy_delivery_logs` et crée une notification. Les destinataires peuvent alors lire le message via `get_released_legacy_message()` et récupérer la clé de l'auteur via `get_released_legacy_key()` ; les policies RLS ouvrent le message, ses pièces jointes et les objets `legacy-media` uniquement aux destinataires d'un message réellement libéré.

**Justification :** la libération doit être automatique et vérifiable en base, sans dépendre de l'ouverture de l'application. L'accès à la clé est limité au couple (message libéré, destinataire), ce qui reste cohérent avec D-50 (clé plateforme, pas E2E).

**Limites :** la libération au décès (signalement, acte, grâce de 14 jours, bouton « En vie ») n'est pas encore implémentée ; elle fera l'objet d'une décision dédiée.

**Statut :** validée et implémentée pour la date fixe.

---

## D-53 — Libération au décès : signalement, acte et grâce de 14 jours

**Décision :** un contact de confiance **accepté**, actif et autorisé à signaler un décès (`can_signal_death`) peut déposer un **acte officiel** dans le bucket privé `legacy-certificates` puis appeler `report_legacy_death()`. La fonction crée un dossier `legacy_cases` de type `death` pour chaque message `delivery_mode = 'on_death'` encore scellé, avec un statut `grace` et une échéance à **14 jours**. Le propriétaire reçoit une notification et peut annuler tous les dossiers avec `confirm_legacy_alive()` (« Je suis en vie »). À l’échéance, `release_death_legacy_messages()` libère les messages, notifie les destinataires et journalise la remise. La libération à date fixe ignore désormais les messages `on_death`.

**Justification :** le décès ne peut pas être déduit d’une simple date ; il faut un acte, un délai de sécurité et un droit de démenti. Les 14 jours protègent contre un signalement erroné ou malveillant. L’accès des destinataires réutilise les RPC et RLS de D-52.

**Limites :** l’acte est stocké mais n’est pas vérifié automatiquement par un tiers officiel ; une vérification humaine/juridique reste à définir. Les notifications sont pour l’instant in-app (Mailpit sera branché ensuite). Le signalement reste une responsabilité morale du contact.

**Statut :** validée et implémentée.

---

## D-54 — Kit de continuité 2-de-2 : deux parts PDF

**Décision :** le kit de continuité est matérialisé par **deux PDF distincts**, remis au contact A et au contact B. La clé des messages différés (récupérée via `get_legacy_key`) est divisée en deux parts de 32 octets par **XOR** : la part A est aléatoire, la part B est `clé XOR part A`. Chaque PDF contient sa part, la procédure de libération (90 jours d’indisponibilité + document officiel, acte de décès + 14 jours pour les messages au décès) et les règles de sécurité. Les parts ne sont **pas stockées en clair** sur le serveur ; seule une ligne de métadonnées (`continuity_kits`, version, contacts, date) est conservée. Une régénération révoque la version précédente : les anciennes parts ne permettent plus de reconstituer la clé courante.

**Justification :** le mécanisme 2-de-2 de D-38 devient utilisable sans tiers payant. XOR est simple, vérifiable et permet un outil open source minimal. Ne pas stocker les parts côté plateforme préserve le quorum.

**Limites :** la remise des PDF aux contacts reste manuelle et doit se faire par un canal sûr, chaque part séparément. Le kit ne contient pas l’export chiffré des messages ; il faudra l’ajouter ou documenter l’export à conserver. La détection des 90 jours d’indisponibilité reste une procédure humaine, pas un service automatique.

**Statut :** validée et implémentée.

---

## D-55 — E-mails de transmission via Mailpit et `pg_net`

**Décision :** les notifications in-app restent la source de vérité. Un trigger `AFTER INSERT` sur `notifications` envoie un e-mail pour les types `legacy_message`, `legacy_death_report` et `legacy_alive`, via l’API HTTP de Mailpit et l’extension `pg_net`. L’URL d’envoi et l’URL de base de l’application sont stockées dans `app_settings` (`legacy_mail_endpoint`, `app_base_url`), avec des valeurs locales par défaut ; aucun secret n’est codé dans les fonctions. L’envoi est asynchrone : une panne de Mailpit ne bloque jamais la libération ou la notification en base.

**Justification :** Mailpit est l’outil local de test ; `pg_net` permet d’envoyer depuis les fonctions de libération sans Edge Function ni service supplémentaire. Le trigger évite de dupliquer les appels dans chaque RPC.

**Limites :** `host.docker.internal:55324` est une adresse locale Docker Desktop ; en production, il faudra remplacer l’endpoint par un fournisseur SMTP/API et protéger l’accès. Les e-mails ne contiennent pas le contenu déchiffré : ils notifient et renvoient vers l’application.

**Statut :** validée et implémentée.

---

## D-56 — Vérification d’activité à 30 / 60 / 90 jours

**Décision :** l’activité de l’auteur est suivie dans `legacy_activity` et mise à jour par `touch_legacy_activity()` à l’ouverture de l’application. Un job quotidien `check_legacy_activity()` envoie :
- à **30 jours** sans activité : un rappel neutre au propriétaire ;
- à **60 jours** : un second rappel ;
- à **90 jours** : un message aux **contacts de confiance acceptés** pour prendre des nouvelles.

Aucun décès n’est déduit automatiquement. Un retour d’activité remet le compteur à zéro. Les e-mails suivent D-55.

**Justification :** D-02 prévoit une vérification progressive sans conclusion automatique. Le suivi explicite évite de confondre une simple absence avec un décès, et le 90 jours prépare le kit de continuité sans l’activer.

**Limites :** l’activité est celle de l’application, pas une preuve de vie ; les seuils sont fixes pour l’instant (modifiables plus tard). Les notifications restent in-app + e-mail local.

**Statut :** validée et implémentée.

---

## D-57 — Revue humaine de l’acte de décès

**Décision :** un signalement de décès ne passe plus directement en grâce. Le contact dépose l’acte avec des métadonnées (autorité, référence, date) ; les dossiers sont créés en statut `pending`. Un **administrateur de la plateforme** (`profiles.is_admin`) consulte la file `pending_legacy_deaths()`, ouvre l’acte via une URL signée, puis appelle `review_legacy_death()` :
- **validation** : les dossiers passent en `grace` pour 14 jours et le propriétaire est notifié ;
- **refus** : les dossiers passent en `cancelled` avec un motif, le propriétaire et le contact sont notifiés.

L’acte reste dans le bucket privé `legacy-certificates` ; l’accès admin est ajouté aux policies Storage et `legacy_cases`. La grâce de 14 jours ne commence qu’après validation.

**Justification :** la vérification humaine évite qu’un simple dépôt ou un signalement erroné déclenche une libération. Elle matérialise la promesse de sérieux de la transmission.

**Limites :** la vérification reste humaine et ne consulte pas automatiquement un registre officiel. L’admin local doit être désigné explicitement ; en production, il faudra un rôle d’administration protégé, une journalisation d’audit et une procédure de recours.

**Statut :** validée et implémentée.

---

## D-58 — Archive chiffrée incluse dans le kit de continuité

**Décision :** la génération du kit produit aussi `kit-donnees-chiffrees-vN.zip`, contenant :
- `manifest.enc` : manifeste JSON chiffré en XChaCha20-Poly1305 avec la clé des messages (titres, dates, destinataires, enveloppes de contenu, métadonnées des pièces jointes) ;
- `pieces-jointes/<id>.enc` : les pièces jointes déjà chiffrées, avec un nom opaque ;
- `LISEZ-MOI.txt` : mode d’emploi sans contenu sensible.

Le ZIP ne contient aucun contenu en clair. Les contacts reconstituent la clé avec les deux parts A/B, déchiffrent le manifeste puis les pièces jointes. L’archive peut être remise à l’un ou l’autre contact ; sans les deux parts, elle reste illisible. Une régénération produit une nouvelle archive liée à la nouvelle version.

**Justification :** sans données, les parts ne permettent pas de transmettre les messages si la plateforme disparaît. L’archive donne un support concret au 2-de-2, tout en gardant les métadonnées et les contenus chiffrés.

**Limites :** la génération peut être longue et volumineuse avec de grosses vidéos ; elle télécharge les pièces jointes une par une. Le ZIP n’est pas lui-même chiffré en tant que conteneur : seuls le manifeste et les fichiers le sont. Un outil open source de déchiffrement reste à publier.

**Statut :** validée et implémentée.

---

## D-59 — Test annuel du kit de continuité

**Décision :** le propriétaire peut tester son kit en collant les deux codes Base64 présents dans les PDF A et B. L’application combine les parts par XOR et compare le résultat à la clé courante (`get_legacy_key`). En cas de succès, la RPC `record_continuity_kit_test()` enregistre `last_tested_at` et incrémente `test_count` sur le kit actif. En cas d’échec, rien n’est enregistré et l’utilisateur est invité à régénérer et redistribuer les parts.

**Justification :** D-38 prévoit un test annuel avec des données fictives. Le test réel des parts vérifie que les contacts détiennent bien des parts valides et que la procédure de combinaison fonctionne, sans stocker les parts côté plateforme.

**Limites :** le test est manuel (copier-coller des codes), pas encore planifié automatiquement chaque année. Il ne teste pas le déchiffrement de l’archive complète, seulement la reconstitution de la clé.

**Statut :** validée et implémentée.

---

## D-60 — Introduction (onboarding) une seule fois

**Décision :** une introduction de trois écrans (cercles, souvenirs, transmission) est affichée au premier accueil de chaque utilisateur. Elle est **passable** et son achèvement est stocké dans `profiles.onboarding_completed_at` via `complete_onboarding()`, donc elle ne réapparaît pas sur un autre appareil. Elle ne bloque jamais l’accueil si le chargement échoue.

**Justification :** le produit a plusieurs modules ; une introduction courte aide à comprendre la promesse sans ajouter de friction. Le stockage côté profil évite les drapeaux locaux perdus au changement d’appareil.

**Limites :** pas encore de bouton « revoir l’introduction » ni de visite guidée élément par élément (intro.js). Les textes sont statiques.

**Statut :** validée et implémentée.

---

## D-61 — Premium via Stripe Checkout et webhook

**Décision :** l’abonnement Premium (10 €/mois, engagement 12 mois) passe par **Stripe Checkout** en mode test. L’application appelle une Edge Function `create-checkout-session` ; celle-ci crée ou récupère le client Stripe, ouvre une session avec le `price_…` configuré et renvoie l’URL. Une seconde Edge Function `stripe-webhook` vérifie la signature, puis alimente la table `subscriptions` (`active`, `past_due`, `canceled`, périodes, engagement). Le statut est lu côté app par `my_premium_status()`.

**Sécurité :** la clé publique `pk_test_…` peut vivre côté client ; la clé secrète `sk_test_…`, le `price_…` et le `whsec_…` restent dans les secrets Supabase / un fichier local non versionné. Le webhook est la seule source de vérité pour activer Premium.

**Engagement 12 mois :** Stripe ne porte pas nativement un minimum de 12 mois sur un prix mensuel ; `commitment_start` et `commitment_end` sont stockés en base et le portail client sera configuré pour ne pas permettre une résiliation anticipée. Une résiliation à l’échéance reste possible.

**Limites :** pas encore de portail de gestion ni de facturation TVA ; le mode test ne débite aucune carte. La vérification des droits Premium sur les écritures sera branchée dans une étape dédiée.

**Statut :** validée et implémentée.

---

## D-62 — Essai de 15 jours puis engagement de 12 mois

**Décision :** Checkout crée un abonnement avec `trial_period_days = 15`. La période d’essai donne accès à Premium (`status = trialing`). L’engagement de 12 mois commence à la **fin de l’essai** : `commitment_start = trial_end`, `commitment_end = trial_end + 12 mois`. La table `subscriptions` stocke `trial_end`. Le portail Stripe est configuré pour ne pas laisser annuler avant l’échéance ; une demande de résiliation anticipée devra passer par l’app.

**Justification :** Stripe ne propose pas de champ « minimum 12 mois » sur un prix mensuel. Calculer l’engagement après l’essai évite de facturer ou d’enfermer pendant la période gratuite, tout en gardant une règle vérifiable en base.

**Limites :** la résiliation anticipée est une règle applicative, pas une impossibilité Stripe. Il faudra une page « Résilier » qui vérifie `commitment_end` et le droit de rétractation.

**Statut :** validée et implémentée.

---

## D-63 — Visites guidées natives, automatiques et à la demande

**Décision :** les visites guidées sont des overlays Flutter (pas intro.js, qui est une librairie JavaScript web). Chaque page dispose d’un contenu court (3 à 5 étapes). Une visite s’affiche automatiquement à la première ouverture de la page si `profiles.tours_enabled = true`, puis la page est ajoutée à `tour_seen_pages`. Le profil propose :
- un interrupteur **Visites automatiques** ;
- la liste des visites pour les **rejouer à la demande**.

**Justification :** l’app est Flutter multi-plateforme ; un overlay natif fonctionne sur web et mobile, sans injection JS. Le stockage côté profil évite de revoir les mêmes visites sur un autre appareil.

**Limites :** les visites sont des cartes explicatives, pas un spotlight élément par élément. Le catalogue doit être maintenu quand les écrans changent.

**Statut :** validée et implémentée.

---

## D-64 — Résiliation encadrée de Premium

**Décision :** la résiliation est possible **pendant l’essai** (elle prend effet à la fin de l’essai, sans débit) et **à partir de la fin de l’engagement de 12 mois**. Avant `commitment_end`, l’Edge Function `cancel-subscription` refuse la demande. Le portail Stripe est configuré sans annulation libre ; l’app reste le point d’entrée. La demande programme `cancel_at_period_end` et le webhook met à jour le statut.

**Justification :** Stripe ne bloque pas nativement un engagement ; l’application doit être la source de la règle. Cela évite qu’un client contourne l’engagement via le portail tout en laissant une sortie propre pendant l’essai.

**Limites :** le droit de rétractation légal et les cas exceptionnels (déménagement, décès, etc.) restent à traiter dans les CGV et une procédure de support.

**Statut :** validée et implémentée.

---

## D-65 — Droits Premium sur les écritures

**Décision :** un trigger `enforce_premium_write()` est attaché aux tables de contenu (`circles`, `invitations`, `messages`, `media_assets`, `documents`, `albums`, `album_items`, `album_comments`, `album_favorites`, `memories`, `memory_comments`, `memory_favorites`, `message_reactions`, `legacy_messages`, `legacy_message_attachments`, `legacy_recipients`, `trusted_contacts` en insertion, `continuity_kits`). Il refuse les INSERT/UPDATE si l’utilisateur authentifié n’a pas un abonnement `active` ou `trialing` valide. Les triggers sont contournés pour `service_role`, les seeds sans `auth.uid()` et la démo locale (`app.bypass_premium`).

La lecture, le profil, l’acceptation d’une invitation et la sortie d’un cercle restent accessibles aux comptes gratuits. Les RPC `create_circle`, `designate_trusted_contact`, `create_continuity_kit` et les partages de documents passent par ces triggers.

**Justification :** le modèle « gratuit = lire, Premium = contribuer » doit être appliqué côté base, pas seulement dans l’UI. Un trigger transversal évite de réécrire toutes les policies et couvre aussi les RPC `security definer`.

**Limites :** les messages d’erreur bruts doivent être traduits en upsell dans l’UI ; les suppressions restent autorisées pour permettre le nettoyage. Une politique plus fine (par cercle, par rôle) pourra remplacer le trigger global.

**Statut :** validée et implémentée.

---

## D-66 — Journal d’audit des décisions administratives

**Décision :** chaque validation ou refus d’un acte de décès écrit une ligne dans `audit_logs` (`legacy_death.approve` ou `legacy_death.reject`), avec l’admin, le dossier, le propriétaire et le motif. Un trigger `AFTER UPDATE` sur `legacy_cases` produit la trace, ce qui couvre aussi les évolutions futures. La RPC `admin_audit_logs()` permet aux admins de consulter les dernières entrées ; l’écran `/admin/audit` les affiche.

**Justification :** une décision de libération doit être traçable. Le journal est immuable (trigger existant) et séparé des notifications.

**Limites :** l’audit ne couvre pas encore la consultation d’un acte ni les actions hors `legacy_cases`. La rétention et l’export du journal restent à définir.

**Statut :** validée et implémentée.

---

## D-67 — E-mails de production via Resend, Mailpit en local

**Décision :** `send_legacy_email()` lit `legacy_email_provider` dans `app_settings`. En local, `mailpit` conserve l’API HTTP existante. En production, `resend` envoie à `https://api.resend.com/emails` avec la clé lue dans Supabase Vault (`resend_api_key`), un expéditeur `legacy_email_from` et le même texte. Aucune clé n’est stockée en clair dans le dépôt ni dans `app_settings`.

**Justification :** Resend est une API HTTP simple, compatible avec `pg_net`, sans serveur SMTP à maintenir. Le basculement se fait par une valeur de configuration, sans redéploiement du trigger.

**Limites :** le domaine doit être vérifié chez Resend ; la délivrabilité, les rebonds et les plaintes restent à surveiller. Les e-mails ne contiennent jamais de contenu déchiffré.

**Statut :** validée et implémentée.

---

## D-68 — Surveillance de la délivrabilité Resend

**Décision :** une Edge Function `resend-webhook` reçoit les événements Resend (`email.delivered`, `email.bounced`, `email.complained`, `email.failed`, etc.), vérifie la signature Svix (`svix-id`, `svix-timestamp`, `svix-signature`) avec `RESEND_WEBHOOK_SECRET`, puis insère dans `email_delivery_events`. La RPC `admin_email_events()` renvoie un résumé (livrés, rebonds, plaintes, total) et les derniers événements ; l’écran `/admin/emails` les affiche.

**Justification :** un e-mail silencieusement perdu est un échec de transmission. Le webhook fournit une trace indépendante de l’envoi, et le tableau de bord permet de réagir aux rebonds/plaintes.

**Limites :** il faut configurer l’endpoint dans Resend et vérifier le domaine. Les événements ne sont pas encore reliés à un message différé précis (l’ID Resend n’est pas stocké côté `pg_net`). La rétention du journal reste à définir.

**Statut :** validée et implémentée.

---

## D-69 — Audit des consultations d’actes

**Décision :** l’ouverture d’un acte depuis la file admin appelle `log_legacy_certificate_view(p_case_id)`, qui vérifie `is_admin` et écrit `legacy_certificate.view` dans `audit_logs` avec le dossier et le chemin. L’écran `/admin/audit` affiche cette action comme les validations/refus.

**Justification :** consulter un acte de décès est une action sensible ; elle doit être traçable au même titre qu’une décision.

**Limites :** la consultation directe du bucket Storage n’est pas couverte ; seul le parcours officiel de l’UI est journalisé.

**Statut :** validée et implémentée.

---

## D-70 — Un admin ne traite pas son propre décès

**Décision :** un trigger `guard_self_death_review` sur `legacy_cases` refuse toute transition `pending → grace/cancelled` lorsque l’auteur des messages est l’admin connecté. La file peut afficher le dossier, mais la décision doit être prise par un autre administrateur.

**Justification :** empêche un propriétaire admin de valider son propre faux décès. La séparation des rôles est une exigence de sécurité, pas une commodité.

**Limites :** en local, Alice est admin et propriétaire de ses messages ; elle ne peut donc pas tester la validation sur son propre dossier. Il faut un second admin (par exemple `demo.bot`) pour ce cas.

**Statut :** validée et implémentée.

---

## D-71 — Tutoriel dynamique avec spotlight

**Décision :** les visites guidées ne sont plus des cartes centrées statiques. `DynamicTourOverlay` affiche un scrim percé autour de l’élément réel (`TourAnchor` + `GlobalKey`), une bordure terracotta, et une carte qui se place au-dessus ou en dessous. Les étapes avancent avec « Suivant/Précédent » ; si un élément n’est pas présent (route secondaire, widget conditionnel), la carte se centre.

Les ancres sont posées sur les éléments clés : accueil (en-tête, recherche, démo), profil (en-tête, messages reçus, contacts, kit), chat (composeur), Premium (offre/gestion), albums, histoire et « Mes mots pour demain » (boutons de création).

**Justification :** un tutoriel qui montre l’élément réel est plus utile qu’une carte générique. Le fallback garantit qu’aucune page ne casse si un élément change.

**Limites :** le tutoriel ne déclenche pas encore l’action à la place de l’utilisateur ; il guide le clic. Toutes les pages n’ont pas encore d’ancre sur chaque contrôle.

**Statut :** validée et implémentée.

---

## D-72 — Quota 250 Go et rappel annuel du kit

**Décision :** le quota Premium de 250 Go est appliqué côté base par `enforce_storage_quota()` sur `media_assets` et `legacy_message_attachments` : la somme des médias de l’utilisateur et des pièces jointes de ses messages différés ne peut dépasser `premium_storage_bytes` (250 GiB). Un job quotidien `check_continuity_kit_tests()` notifie le propriétaire si le kit actif n’a pas été testé depuis un an, avec un rappel au plus tous les 30 jours.

**Justification :** le quota ne doit pas être un simple texte marketing ; il est vérifié au moment de l’upload. Le test annuel du kit devient une obligation opérationnelle suivie, pas seulement une case dans la procédure.

**Limites :** le quota additionne les médias et les pièces jointes différées ; les exports ZIP et les fichiers hors `media_assets` ne sont pas comptés. Le rappel est in-app + e-mail, pas encore une tâche annuelle planifiée par utilisateur.

**Statut :** validée et implémentée.

---

## D-73 — IA locale/auto-hébergée

**Décision :** la Phase 5 utilise des modèles **locaux** : LM Studio pour le chat/embeddings et un serveur Whisper compatible OpenAI pour la transcription. Les URL et modèles sont dans `app_settings` ; `ai_enabled` est faux par défaut. Aucun contenu familial n’est envoyé à un fournisseur cloud. L’Edge Function `ai-assistant` vérifie l’utilisateur, consomme un quota quotidien (`ai_usage`) et appelle LM Studio. `ai-transcribe` appelle Whisper. Un écran « Assistant local » et une carte profil exposent la fonctionnalité avec un avertissement de confidentialité.

**Justification :** les souvenirs et messages sont sensibles ; le local préserve la promesse de confidentialité. LM Studio/Whisper sont disponibles sur le poste ou un serveur familial, sans clé API cloud.

**Limites :** qualité et vitesse dépendent du matériel ; il faut installer LM Studio et Whisper, et exposer leurs endpoints au runtime Supabase. La recherche sémantique sur tous les contenus et la dictée temps réel restent à brancher.

**Statut :** socle validé et implémenté.

---

## D-74 — MFA admin obligatoire pour les décisions

**Décision :** l’écran `/admin/security` permet d’enrôler un facteur TOTP Supabase. Le trigger `guard_self_death_review` exige `aal2` pour toute transition `pending → grace/cancelled` : sans MFA, la validation/refus d’un acte est bloquée. La lecture de la file et du journal reste accessible, mais aucune décision ne peut être prise.

**Justification :** une décision de libération est l’action la plus sensible du produit. Le TOTP réduit le risque de session admin volée.

**Limites :** les autres RPC admin (lecture audit/e-mails) ne sont pas encore en `aal2` ; les codes de secours et la procédure de perte de téléphone restent à finaliser. En local, il faut enrôler Alice avant de tester une validation.

**Statut :** validée et implémentée.

---

## D-75 — FAQ et assistance ancrée sur le projet

**Décision :** la FAQ est stockée dans `faq_entries` (catégorie, question, réponse, mots-clés). L’Edge Function `ai-assistant` recherche les 4 entrées les plus pertinentes via `search_faq()` et les injecte dans le prompt système de LM Studio. L’écran `/faq` permet de consulter et filtrer la FAQ ; un bouton mène à l’assistant. La recherche est en OR pour rester tolérante aux questions naturelles.

**Justification :** l’assistant doit répondre sur le projet sans inventer. La FAQ est la source de vérité ; le prompt rappelle de dire clairement quand l’information manque.

**Limites :** la FAQ doit être maintenue à chaque évolution produit. La recherche est lexicale, pas encore sémantique.

**Statut :** validée et implémentée.

---

## Points ouverts

1. Seuil de contrôle avant lancement (D-26b) — reporté.
2. Budget juridique, DPIA et audits (D-26) — reporté.
3. Assurance : assureur, plafonds, franchises et exclusions.
4. Fonds de dotation : **supprimé (D-39)** — plus de statut ni de comité à créer.
5. Kit de continuité : format défini par D-54 (deux parts PDF) ; restent le document officiel accepté, l'export chiffré inclus et le calendrier du test annuel.
6. IA : capacité GPU, choix des modèles, évaluation et plan de montée en charge.
7. Sauvegardes : fournisseur, rétention, calendrier et budget.
8. Notifications : formulation, seuils d'escalade et gestion des SMS.
9. Export et droit à l'image : formulaire, preuve d'identité et recours.
10. Conception détaillée : modèle de données, RLS, parcours, tests.
11. Landing page : vitrine statique sans collecte réalisée dans `landing/` ; mentions légales provisoires à compléter avant l'ouverture.
12. Hébergement européen de la landing page : Infomaniak ou o2switch, avant l'ouverture des comptes.
13. Domaine : réserver `laviequibouscule.fr` et choisir le registrar.
14. Structure juridique et responsable de traitement : nécessaire avant toute collecte ; la vitrine sans collecte est publiée (D-35).
15. Boîte `contact@laviequibouscule.fr` : créer le domaine et la boîte avant toute diffusion publique de l'URL.
16. GitHub Pages : activer la source GitHub Actions et vérifier l'URL publiée.
17. Decap CMS : brancher les contenus éditoriaux après la validation de la vitrine.


## D-79 — Backend admin et extraction PDF (9 décembre 2026)

**Décision :** l’administration passe par des RPC `security definer` qui vérifient `is_admin`, et par les policies RLS existantes. L’application ne reçoit jamais de clé `service_role`. Les compteurs sont agrégés dans `admin_dashboard_stats()`.

**PDF audio :** le PDF est téléchargé par le client, envoyé à `ai-document-text`, extrait avec `unpdf`, puis le texte est lu par Kokoro. Aucun fichier PDF n’est stocké côté Edge Function.

**Pourquoi :** garder une surface d’attaque réduite et éviter de dupliquer les règles d’autorisation dans Flutter.


## D-80 — Back-office admin complet (9 décembre 2026)

**Décision :** toutes les RPC admin vérifient `is_admin`, `aal2` (TOTP), une session de moins de 30 minutes et un rate limit. Le rôle `service_role` est réservé aux tests serveur et aux scripts, jamais à Flutter.

**Suspension :** `profiles.suspended_at` pour l’affichage et `auth.users.banned_until` pour bloquer réellement la connexion. Un trigger bloque aussi les écritures des sessions déjà ouvertes.

**Modération :** les membres signalent via `report_content()` ; l’admin masque (`hidden_at`) ou supprime doucement (`deleted_at`). Les policies de lecture excluent le contenu masqué. Chaque décision est auditée.

**Abonnements :** `admin-stripe-sync` relit l’abonnement chez Stripe avec la clé secrète côté Edge Function, après vérification AAL2 et `is_admin`. Stripe reste la source de vérité. Les essais et gestes commerciaux sont des écritures locales tracées (`granted_by`, `grant_reason`, `subscription_events`).

**Audit :** `audit_logs` reste append-only ; aucune purge applicative. L’export CSV est la voie de conservation externe. En production, prévoir un archivage froid et une politique de rétention documentée.


## D-82 — Internationalisation FR/EN (9 décembre 2026)

**Décision :** l’application utilise `flutter_localizations`, `intl` et des fichiers ARB. La langue est stockée dans `profiles.locale` et appliquée par `localeProvider`. Le français reste la langue de référence ; l’anglais est la première traduction. Les fichiers ES/PT seront ajoutés sans changer l’architecture. Les emails, PDF, notifications, FAQ et visites guidées seront traduits écran par écran.


## D-83 — Pas de WAF auto-hébergé pour l’instant (9 décembre 2026)

**Décision :** BunkerWeb est écarté pour le développement local et la recette. La protection repose sur Cloudflare devant le domaine (TLS, DDoS, règles de base), un reverse proxy simple type Caddy/Traefik si un service est exposé, les limites natives de Supabase (Auth, quotas Storage) et les tests RLS négatifs en CI. La sécurité des données reste en base : un WAF ne remplace ni les policies RLS ni les RPC `security definer`.

**Réévaluation :** le sujet est rouvert uniquement si Supabase est auto-hébergé et exposé publiquement sur un VPS. À ce moment-là : démarrage en détection seule (ModSecurity/CRS), exclusion de `/functions/v1/stripe-webhook`, autorisation des WebSockets Realtime, récupération de l’IP client réelle et relèvement des limites d’upload.

**Pourquoi :** un WAF auto-hébergé coûte 8 Go de RAM et 2 vCPU, ajoute un point de panne devant l’app, le webhook Stripe et les e-mails, et demande une maintenance de faux positifs (JSON français, RPC) sans bénéfice tant que l’API n’est pas exposée par nos propres serveurs. Un WAF mal réglé donne surtout un faux sentiment de sécurité.

**NAS Synology :** utilisable comme environnement de recette (x86_64, Container Manager, 8–16 Go de RAM, SSD pour Postgres), avec TLS des deux côtés et un tunnel public (Cloudflare Tunnel) pour le webhook Stripe. Aucune donnée réelle, conformément à la checklist de mise en production.

## D-84 — Auto-hébergement de production sur NAS Synology (12 décembre 2026)

**Décision :** l'application et son backend Supabase sont auto-hébergés sur le NAS Synology DS218+ (10 Go de RAM, Container Manager, DSM 7.2), derrière le DDNS Synology et un certificat Let's Encrypt. L'app et l'API partagent l'origine `https://<nas>.synology.me` : nginx sert le build Flutter et proxifie Supabase sous `/sb`. Seul le port 443 est exposé. Cette décision remplace D-15 (Supabase Cloud UE) pour l'application et lève la restriction « aucune donnée réelle » de D-83 pour le NAS, sous réserve des conditions ci-dessous.

**Conditions non négociables :**

1. Sauvegardes 3-2-1 : dump PostgreSQL, fichiers Storage et `.env` ; une copie hors du NAS ; test de restauration trimestriel.
2. `JWT_SECRET` et `VAULT_ENC_KEY` sauvegardés hors du NAS (gestionnaire de mots de passe / disque chiffré). Sans eux, les sessions et les messages différés chiffrés sont irrécupérables.
3. Aucun port 5432, 6543, 8000 ou 8080 exposé sur Internet. Seul 443 est redirigé.
4. Images Docker figées et testées ; sauvegarde avant toute montée de version majeure de PostgreSQL.
5. Le NAS est un point unique de panne : RPO/RTO documentés, onduleur recommandé, surveillance de l'espace disque.
6. La validation juridique (CGV, droit de rétractation, DPIA, audit indépendant) reste bloquante avant toute ouverture commerciale.
7. Les e-mails de production passent par Resend avec un domaine vérifié ; Mailpit reste réservé au local.
8. L'IA reste désactivée tant qu'un serveur LM Studio/Whisper n'est pas joignable sur le réseau local.

**Justification :** souveraineté et maîtrise des coûts, cohérentes avec la promesse de confidentialité du produit ; les souvenirs familiaux ne dépendent pas d'un fournisseur cloud.

**Limites :** CPU 2 cœurs, pas de redondance matérielle ni de PITR managé, maintenance et sécurité à la charge du porteur. Le NAS ne remplace ni l'audit de sécurité indépendant ni les tests d'intrusion prévus par la checklist de mise en production.

**Statut :** validée par le porteur de projet le 12 décembre 2026 ; implémentation via `deploy/nas/` et `Docs/OPS/NAS_SYNOLOGY.md`.

## D-85 — Notification et e-mail d'invitation (13 décembre 2026)

**Décision :** une invitation crée une notification in-app de type `invitation` pour l'invité s'il possède déjà un compte, et un e-mail part par le circuit existant (Mailpit en local, Resend en production). Si l'adresse n'a pas encore de compte, seul l'e-mail d'invitation est envoyé, avec un lien vers l'inscription ; l'invitation reste ensuite visible dans « Invitations » (RPC `my_pending_invitations`, correspondance par e-mail). L'acceptation se fait exclusivement dans l'application : le token d'invitation ne part jamais par e-mail.

**Pourquoi :** l'invitation existait en base mais restait invisible pour l'invité (aucune notification, aucun e-mail). Le type `invitation` était déjà prévu côté UI (icône) mais n'était jamais produit.

**Portée :** migration `20261253000000_invitation_notify.sql`, trigger `invitations_notify`, extension de `notify_legacy_email` (chemin `/invitations`), navigation de la notification vers l'écran Invitations. Aucun changement de policy RLS : la notification est créée par une fonction `security definer` et reste lisible par son destinataire uniquement.

**Statut :** implémentée localement, testée avec Mailpit ; à valider en recette.

## D-86 — Gestion des cercles : admin non Premium et rôle invité (16 décembre 2026)

**Décision :** deux comportements observés en recette sont validés tels quels.

1. **Le verrou Premium s'applique aussi à la gestion des cercles.** Un administrateur dont le compte est gratuit (hors période d'essai Premium) ne peut pas renommer un cercle : la mise à jour est refusée par le trigger `premium_write_gate` (D-65). Pendant la période d'essai, l'admin dispose des écritures Premium et peut donc renommer. À la fin de l'essai, un admin doit être Premium pour modérer le cercle.
2. **Le rôle `guest` n'est pas en lecture seule.** Un invité peut écrire dans le chat du cercle (sous réserve du même verrou Premium pour un compte gratuit). Aucune policy de lecture seule n'est ajoutée pour l'instant.

**Pourquoi :** recette du 16 décembre 2026 (section 6) — les deux comportements ont été constatés puis validés par le porteur de projet. Ils découlent des policies et triggers existants, sans changement de code.

**Portée :** aucune migration. Si un invité strictement lecture seule devient nécessaire, ajouter une policy dédiée sur `messages` (et les réactions) plutôt que modifier le rôle `guest` global.

**Statut :** validée le 16 décembre 2026.
