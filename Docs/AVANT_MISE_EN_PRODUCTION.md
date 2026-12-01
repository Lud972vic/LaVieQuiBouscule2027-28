# CHECKLIST — AVANT MISE EN PRODUCTION

**Projet :** La vie qui bouscule
**Version :** 1.0
**Date :** 1er décembre 2026
**Statut :** à compléter au fur et à mesure de l'avancement
**Source :** `DECISIONS.md` v0.24, `Fichier 09 — 08_ROADMAP_ET_TESTS.md.md`, `LANDING_PAGE_BRIEF_ET_TEXTES.md`

> Aucune mise en production tant que tous les points
> critiques (section A) ne sont pas validés.
> Les points marqués ★ sont bloquants.

---

## A. JURIDIQUE ET CONTRATS — ★ bloquant

- [ ] Choisir la structure juridique (société, forme, statut).
- [ ] Identifier le responsable de traitement (nom, adresse).
- [ ] Faire rédiger et valider par un avocat :
  - [ ] Conditions Générales d'Utilisation (CGU).
  - [ ] Conditions Générales de Vente (CGV) : engagement 12 mois,
        résiliation, rétractation 14 jours, TVA, renouvellement.
  - [ ] Politique de confidentialité (RGPD).
  - [ ] Procédure de décès et contestation.
  - [ ] Mentions légales complètes (éditeur, hébergeur, contact).
- [ ] Prévoir la médiation de la consommation si applicable.
- [ ] Valider les droits des mineurs et le consentement parental.
- [ ] Vérifier la qualification des messages différés
      (pas de testament, pas de legs successoraux).

## B. IDENTITÉ ET HÉBERGEMENT — ★ bloquant

- [ ] Réserver le domaine `laviequibouscule.fr` (vérifier dispo, choisir registrar).
- [ ] Créer la boîte `contact@laviequibouscule.fr`.
- [ ] Activer GitHub Pages et vérifier l'URL publiée.
- [ ] Migrer la landing page vers un hébergeur européen
      (Infomaniak ou o2switch) avant l'ouverture des comptes.
- [ ] Brancher Decap CMS pour l'édition des contenus.
- [ ] Activer la liste d'attente (actuellement suspendue, D-34/D-35).

## C. SÉCURITÉ ET CHIFFREMENT — ★ bloquant

- [ ] Audit cryptographique indépendant du coffre de libération
      et de la gestion des clés.
- [ ] Test d'intrusion de l'application, des API et des exports.
- [ ] DPIA complétée (données familiales, mineurs, messages posthumes).
- [ ] Vérifier toutes les politiques RLS (tests négatifs en CI).
- [ ] Aucune clé secrète dans le code client (vérification automatisée).
- [ ] Procédure de notification de violation et exercice d'incident.
- [ ] Journal d'audit des opérations sensibles opérationnel.

## D. TRANSMISSION POSTHUME — ★ bloquant

- [ ] Procédure de signalement documentée (contacts habilités).
- [ ] Vérification de l'acte de décès implémentée et testée.
- [ ] Grâce de 14 jours + bouton « En vie » testés.
- [ ] Jamais de livraison sur le seul silence : test dédié.
- [ ] Double transmission impossible : contrainte unique + idempotence.
- [ ] Mauvais destinataire : politique de substitution (D-08).
- [ ] Contestation et blocage en cas de doute : procédure testée.
- [ ] **Audit indépendant du module de transmission**
      (exigence du CDC et de la roadmap).

## E. CONTINUITÉ ET CONSERVATION

- [ ] Kit de continuité (D-38) : format du kit, parts des deux contacts,
      document officiel accepté, procédure écrite.
- [ ] Test annuel du kit avec données fictives.
- [ ] Procédure de libération par les contacts après fermeture
      (90 jours + document officiel) : documentée et testée.
- [ ] Prouver la conservation des messages scellés : plancher 5 ans
      financé par les revenus d'exploitation.

## F. PAIEMENTS ET ABONNEMENTS

- [ ] Compte Stripe + Stripe Tax configuré (D-12).
- [ ] TVA et déclarations organisées (comptable).
- [ ] Factures et justificatifs automatiques.
- [ ] Webhooks de paiement idempotents et testés.
- [ ] Gestion des échecs de paiement et relances.
- [ ] Droits Premium vérifiés côté serveur (jamais côté client).
- [ ] Quotas de stockage 250 Go + archivage froid opérationnels.

## G. DONNÉES ET VIE PRIVÉE

- [ ] Registre des traitements (article 30 RGPD).
- [ ] DPA avec chaque sous-traitant (Supabase, Stripe, IA, e-mail, push).
- [ ] Durées de conservation documentées et appliquées
      (12 mois récupération + 3 ans contenus courants ;
      legs : jusqu'à libération, plancher 5 ans).
- [ ] Procédures d'export et d'effacement testées
      (demandes RGPD avec délais).
- [ ] Droit à l'image : masquage immédiat + examen sous 30 jours.
- [ ] Sauvegardes : fournisseur indépendant, 3-2-1, object lock,
      RPO/RTO de D-25, tests de restauration trimestriels.

## H. IA

- [ ] Capacité GPU et modèles open source choisis (D-27).
- [ ] Phase 1 uniquement : transcription, recherche, résumé (D-27b).
- [ ] Quotas d'usage Premium mesurés et plafonnés (D-31).
- [ ] Aucun accès aux messages différés avant libération : vérifié.
- [ ] Évaluation qualité/hallucinations documentée.
- [ ] Dégradation gracieuse si GPU indisponible.

## I. TESTS ET QUALITÉ

- [ ] Environnement de test complet avec données fictives
      (Fichier 11) : 5 familles fictives, scénarios reproductibles.
- [ ] Tous les scénarios positifs, négatifs et limites exécutés.
- [ ] Rapport de tests : réussis, échoués, anomalies, gravité,
      corrections, tests restants.
- [ ] Tests RLS, tests de charge, tests de restauration validés.
- [ ] Accessibilité : audit WCAG 2.2 AA + tests avec profils âgés.
- [ ] Tests d'accessibilité des 3 modes (Classique/Confort/Facilité).

## J. EXPLOITATION

- [ ] Monitoring et alertes (erreurs, files, sauvegardes, coûts).
- [ ] Procédure d'incident et communication de crise.
- [ ] Assurance cyber + RC pro souscrite (D-28).
- [ ] Plan de continuité : succession, procédures hors ligne,
      articulation avec le kit de continuité.
- [ ] Support : canal, délais, procédure de signalement de contenu.
- [ ] Notifications : formulation, escalade, gestion SMS (D-23).

## K. STORES ET DIFFUSION

- [ ] Fiches App Store / Play Store conformes (contenu, âge, données).
- [ ] Politique de contenu des stores respectée.
- [ ] Captures d'écran et visuels réels (aucune fonctionnalité
      non développée présentée comme réelle).
- [ ] CGU/CGV/confidentialité accessibles dans l'application.
- [ ] Landing page migrée en UE + liste d'attente activée.

---

## Rappel des règles absolues

- Aucune fonctionnalité déclarée terminée sans tests.
- Aucune transmission posthume réelle pendant les tests.
- Aucune donnée réelle en développement.
- Une proposition de l'IA n'est pas une décision validée.
- La documentation doit correspondre au code.
