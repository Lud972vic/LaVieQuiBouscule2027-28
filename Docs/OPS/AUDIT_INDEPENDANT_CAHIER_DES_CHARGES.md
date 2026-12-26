# Audit de sécurité indépendant — cahier des charges

**Projet :** La vie qui bouscule
**Version :** 1.0 — 26 décembre 2026
**Objet :** cadre du test d’intrusion et de la revue de sécurité indépendante
avant ouverture aux familles.

> Ce document prépare la consultation d’un prestataire externe. L’audit
> interne du 21 décembre 2026 (`AUDIT_SECURITE_2026-12-21.md`) a déjà
> corrigé deux failles critiques ; il ne remplace pas un regard
> indépendant.

## 1. Contexte

Application familiale privée : photos, vidéos, audios, documents,
histoires et messages différés. Les données sont intimes, parfois
relatives à des personnes décédées ou à des mineurs. L’application est
auto-hébergée sur un NAS Synology, avec Supabase, des Edge Functions,
Stripe et Resend.

L’audit doit vérifier la solidité réelle du service avant l’ouverture,
puis fournir un rapport priorisé et un test de remédiation.

## 2. Objectifs

1. Identifier les vulnérabilités exploitables (critiques, élevées,
   moyennes).
2. Vérifier l’isolation des cercles et des messages différés.
3. Vérifier la robustesse de l’authentification et des accès admin.
4. Vérifier la sécurité du stockage, des sauvegardes et des secrets.
5. Vérifier la sécurité des paiements et des webhooks.
6. Évaluer la résistance à une charge raisonnable.
7. Fournir des recommandations concrètes et un plan de remédiation.

## 3. Périmètre

### 3.1. Inclus

- Application web (Flutter web) : authentification, cercles, messagerie,
  albums, souvenirs, documents, transmission, profil, Premium.
- API Supabase : REST/PostgREST, RPC, Realtime, Storage, Auth.
- Politiques RLS et fonctions `security definer`.
- Edge Functions : Stripe, Resend, IA locale, administration.
- Stockage : buckets `media`, `avatars`, `legacy-media`,
  `legacy-certificates`.
- NAS : Nginx, TLS, en-têtes, exposition des ports, conteneurs,
  sauvegardes, permissions.
- Flux de paiement Stripe en mode test (puis vérification live encadrée).
- E-mails transactionnels et webhooks.
- Sauvegardes et restauration.
- Configuration des secrets et du dépôt Git.

### 3.2. Exclu (sauf accord)

- Tests destructifs sur les données de production.
- Ingénierie sociale sur les proches.
- Audit physique du NAS.
- Audit du code Stripe/Resend/Supabase en tant que produits.
- Tests de déni de service à grande échelle.
- Audit juridique ou fiscal.

## 4. Règles d’engagement

- Autorisation écrite du responsable avant le début.
- Fenêtre de test convenue, avec contact d’urgence.
- **Aucun test destructif** sur la production sans accord écrit.
- Comptes de test dédiés, créés pour l’audit, supprimés après.
- Pas d’accès aux données réelles des familles ; utiliser des données
  fictives ou anonymisées.
- Limiter la charge pour ne pas interrompre le service.
- Signalement immédiat de toute faille critique.
- Confidentialité et non-divulgation.
- Conservation des preuves limitée et sécurisée.
- Respect du RGPD et du secret des correspondances.

## 5. Méthodologie attendue

- Revue de code ciblée (Dart, SQL, TypeScript/Deno, Nginx).
- Tests boîte grise avec comptes de rôles différents.
- Référentiels : OWASP ASVS 4.0/5.0, OWASP WSTG, OWASP API Security
  Top 10, CIS Benchmarks.
- Tests d’authentification, de session, d’IDOR, d’élévation de
  privilèges, d’injection, de stockage, de upload, de webhooks.
- Revue des policies RLS et des fonctions `security definer`.
- Revue de la configuration TLS, des en-têtes, du rate-limit.
- Test de charge contrôlé (k6/autocannon) sur les parcours critiques.
- Restitution avec preuves, captures, requêtes, impact et remédiation.

## 6. Scénarios prioritaires

1. Un non-membre ne voit aucun cercle, message, document, album, média.
2. Un non-destinataire ne peut pas lire un message différé libéré.
3. Un utilisateur ne peut pas devenir admin ni modifier son abonnement.
4. Un admin sans MFA ne peut pas prendre de décision sensible.
5. Un admin ne peut pas traiter son propre dossier de décès.
6. Les URL signées expirent et ne sont pas réutilisables.
7. Les sauvegardes ne sont pas accessibles sans autorisation.
8. Les secrets ne sont pas dans le dépôt, le bundle ou les logs.
9. Les webhooks Stripe/Resend rejettent les signatures invalides.
10. Les quotas et limites ne peuvent pas être contournés.
11. Les uploads ne permettent pas de traversée de chemin ni d’écrasement.
12. Les exports PDF/ZIP n’exposent pas de données d’un autre cercle.

## 7. Livrables

- Rapport exécutif (1–2 pages).
- Rapport détaillé : vulnérabilités, criticité CVSS, preuves, impact,
  remédiation, références.
- Liste des points forts.
- Plan de remédiation priorisé.
- Test de remédiation après corrections (option).
- Attestation de fin de test.
- Export des données de test supprimées.

## 8. Critères de gravité

| Niveau | Définition |
|---|---|
| Critique | Accès direct aux données d’autrui, prise de contrôle admin, perte de données |
| Élevée | Contournement d’une barrière majeure, fuite limitée, déni de service |
| Moyenne | Défaut exploitable avec conditions, information sensible |
| Faible | Durcissement, bonne pratique, information |

## 9. Planning indicatif

1. Cadrage et signatures : 1 semaine.
2. Préparation des comptes et de l’environnement : 1 semaine.
3. Tests : 1 à 2 semaines.
4. Rapport préliminaire : 3 jours.
5. Remédiation : selon findings.
6. Retest : 2 à 3 jours.

## 10. Prestataire attendu

- Expérience Web/API/Cloud et applications de santé ou de données
  sensibles.
- Références vérifiables.
- Assurance responsabilité civile professionnelle.
- Engagement de confidentialité.
- Capacité à tester du Flutter web, du PostgreSQL/RLS et du Deno.
- Restitution en français.
- Prix et délai fermes.

## 11. Informations à fournir au prestataire

- URL de production et de préproduction.
- Comptes de test (owner, admin, membre, non-membre, gratuit, Premium).
- Documentation d’architecture et migrations.
- Accès en lecture aux logs et aux sauvegardes (sans données réelles).
- Contacts techniques et d’urgence.
- Fenêtre de maintenance.
- Politique de divulgation.

## 12. Critères d’acceptation

- Tous les scénarios prioritaires testés.
- Aucune vulnérabilité critique non traitée avant ouverture.
- Les vulnérabilités élevées ont une remédiation planifiée.
- Le retest confirme les corrections.
- Le rapport est exploitable par un développeur.

## 13. Après l’audit

- Corriger les findings.
- Mettre à jour la DPIA et le registre.
- Mettre à jour les CGV et la politique de confidentialité si nécessaire.
- Archiver le rapport et les preuves.
- Planifier un audit annuel ou après un changement majeur.
