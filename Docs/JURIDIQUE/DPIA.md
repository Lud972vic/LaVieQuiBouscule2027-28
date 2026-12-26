# Analyse d’impact relative à la protection des données (DPIA)

**Service :** La vie qui bouscule — espace familial privé de souvenirs et
de messages différés.

> **BROUILLON DE TRAVAIL — à valider par un DPO ou un avocat.**
> Dernière mise à jour : 26 décembre 2026.
> Cette DPIA doit être revue avant l’ouverture commerciale, puis à chaque
> évolution majeure (nouveau sous-traitant, IA, transfert, nouvelle
> catégorie de données).

## 1. Contexte et nécessité de la DPIA

Le service traite des données intimes et à grande échelle : photos et
vidéos de famille, voix, récits personnels, liens familiaux, messages
destinés à être lus après un décès, actes de décès et coordonnées de
proches. Il combine :

- une collecte importante de données de la vie privée ;
- des personnes vulnérables (enfants, personnes en deuil, personnes
  âgées) ;
- des données relatives à des personnes décédées ;
- une technologie de chiffrement et de transmission différée ;
- une IA locale traitant des contenus personnels ;
- un hébergement auto-hébergé sur un NAS.

Ces éléments justifient une **DPIA** au titre de l’article 35 du RGPD et
des lignes directrices de la CNIL (risque élevé, échelle, vulnérabilité,
innovation).

## 2. Responsable de traitement et contacts

- **Responsable** : [RAISON SOCIALE], [ADRESSE]
- **Représentant** : [NOM]
- **Contact données personnelles** : contact@laviequibouscule.fr
- **DPO** : [NOM / EXTERNE / « non désigné — à vérifier »]
- **Sous-traitants principaux** : [HÉBERGEUR NAS], Stripe, Resend,
  GitHub Pages, FormSubmit (formulaire de contact), fournisseur IA local
  (Ollama/Whisper/Kokoro, auto-hébergé).

## 3. Description des traitements

### 3.1. Finalités

| Finalité | Base légale | Détail |
|---|---|---|
| Créer et gérer un compte | Contrat | Identité, e-mail, mot de passe haché |
| Héberger et partager des souvenirs | Contrat | Photos, vidéos, audios, documents, récits |
| Messagerie familiale | Contrat | Messages, réactions, médias |
| Messages différés | Contrat + consentement explicite | Contenu chiffré, destinataires, date ou décès |
| Contacts de confiance et kit | Contrat | Nom, e-mail, parts du kit |
| Gestion des décès | Contrat + obligation légale | Acte de décès, revue humaine, grâce |
| Paiement Premium | Contrat | Données gérées par Stripe, statut d’abonnement |
| E-mails transactionnels | Contrat / intérêt légitime | Invitations, alertes, activité |
| Sécurité et audit | Intérêt légitime | Journaux, adresses IP, événements |
| IA locale | Consentement / contrat | Requêtes, transcriptions, synthèses |
| Vitrine et contact | Consentement | E-mail, message via FormSubmit |

### 3.2. Catégories de données

- **Identité** : nom, prénom, e-mail, photo de profil, date de naissance,
  langue, mineur ou majeur.
- **Vie familiale** : cercles, rôles, invitations, liens, commentaires.
- **Contenus** : photos, vidéos, audios, documents, récits, messages,
  réactions, favoris.
- **Transmission** : messages différés chiffrés, destinataires, contacts
  de confiance, kit de continuité, actes de décès, motifs de refus.
- **Paiement** : identifiant client Stripe, statut d’abonnement, factures.
  Les données de carte ne sont pas stockées par le service.
- **Technique** : logs, adresse IP, user-agent, horodatages, événements
  d’audit, erreurs.
- **IA** : texte soumis à l’assistant, transcriptions audio, synthèses.

### 3.3. Personnes concernées

- Clients et membres des cercles ;
- destinataires de messages ;
- contacts de confiance ;
- personnes apparaissant sur les photos/vidéos/audios ;
- personnes décédées (données traitées avec respect, droits des héritiers
  selon la loi) ;
- mineurs ;
- prospects et visiteurs de la vitrine.

### 3.4. Durées de conservation

| Donnée | Durée |
|---|---|
| Compte actif | Pendant la durée du contrat |
| Contenus après fermeture | 12 mois pour récupérer, puis jusqu’à 3 ans |
| Messages différés scellés | Jusqu’à libération, plancher 5 ans |
| Actes de décès | Durée de la revue + [3 ans] |
| Journaux d’audit | [1 an] |
| Factures et comptabilité | 10 ans |
| Prospects / contact | 12 mois après le dernier échange |
| Sauvegardes | [14/30] jours glissants |
| IA (requêtes) | [durée à définir, minimale] |

### 3.5. Destinataires et transferts

- Membres du même cercle, selon les permissions.
- Destinataires explicitement choisis pour un message.
- Administrateurs techniques, uniquement pour la maintenance et la
  sécurité, avec journalisation.
- Stripe (paiement), Resend (e-mail), GitHub Pages (vitrine),
  FormSubmit (contact), hébergeur du NAS.
- Transferts hors UE : Stripe, Resend, GitHub, FormSubmit. Vérifier les
  clauses contractuelles types, le Data Privacy Framework et les mesures
  complémentaires.

## 4. Nécessité et proportionnalité

- Minimisation : ne collecter que les données nécessaires au service.
- Les messages différés sont chiffrés côté client ; la clé est conservée
  dans Vault, ce qui permet une récupération multi-appareils mais implique
  que la plateforme peut techniquement déchiffrer. Ce choix doit être
  expliqué clairement (pas d’E2E strict).
- L’IA est locale par défaut ; aucun envoi à un fournisseur cloud sans
  action explicite.
- Les photos et vidéos peuvent contenir des données sensibles (santé,
  religion, opinions) : l’utilisateur est responsable de leur dépôt, mais
  le service doit offrir confidentialité et contrôle d’accès.
- Les mineurs : prévoir une information adaptée et, le cas échéant, le
  consentement du représentant légal.

## 5. Risques et mesures

### 5.1. Accès non autorisé à un cercle

- **Risque** : lecture de photos/messages par un non-membre.
- **Mesures** : RLS PostgreSQL, tests d’IDOR, contrôle d’appartenance,
  URL signées courtes, buckets privés, revue de policies.
- **Risque résiduel** : faible après tests, à rejouer après chaque
  migration.

### 5.2. Compromission d’un compte

- **Risque** : accès aux souvenirs, messages, contacts.
- **Mesures** : mot de passe minimum 8, rotation des jetons, MFA pour les
  admins, rate-limit, journal d’audit, alertes.
- **À renforcer** : MFA optionnel pour tous, détection des connexions
  inhabituelles, liste des sessions actives.

### 5.3. Accès administrateur / insider

- **Risque** : consultation de contenus intimes.
- **Mesures** : séparation admin/propriétaire, AAL2, journalisation,
  principe de moindre privilège, engagement de confidentialité.
- **Limite** : la clé des messages différés est récupérable par la
  plateforme ; aucun écran de lecture n’existe, mais un accès technique
  reste possible. À documenter et à encadrer contractuellement.

### 5.4. Perte de données

- **Risque** : panne NAS, ransomware, erreur humaine.
- **Mesures** : sauvegardes quotidiennes, test de restauration, copies
  hors site, chiffrement des archives, surveillance disque.
- **À faire** : chiffrement effectif, restauration réelle, rétention.

### 5.5. Fuite via les sauvegardes

- **Risque** : archives non chiffrées contenant `.env` et données.
- **Mesures** : `umask 077`, chiffrement age/gpg, clé hors NAS, accès
  restreint.
- **À faire** : exclure `.env` du bundle, rotation des secrets.

### 5.6. Actes de décès et données de santé

- **Risque** : données très sensibles, erreur de revue, accès indu.
- **Mesures** : dépôt par contact de confiance, revue humaine, AAL2,
  grâce de 14 jours, audit des consultations, refus motivé.
- **À faire** : durée de conservation, accès juridique encadré, audit
  externe.

### 5.7. IA locale

- **Risque** : fuite de contenu dans les prompts, journalisation, modèle
  trop permissif.
- **Mesures** : hébergement local, pas de cloud, quota, pas
  d’entraînement, suppression des requêtes.
- **À faire** : politique de rétention, information utilisateur, tests
  d’injection de prompt.

### 5.8. Paiement

- **Risque** : fraude, chargeback, données de carte.
- **Mesures** : Stripe (PCI DSS), aucune donnée carte stockée, webhooks
  signés, contrôle des statuts.
- **À faire** : vérifier les obligations TVA, factures, remboursements.

### 5.9. Mineurs et personnes vulnérables

- **Risque** : contenus inadaptés, consentement insuffisant.
- **Mesures** : mention d’âge, représentant légal, paramétrage de remise
  à 18 ans, signalement.
- **À faire** : vérification d’âge proportionnée, information claire.

### 5.10. Transferts hors UE

- **Risque** : accès gouvernemental, défaut de garanties.
- **Mesures** : clauses contractuelles types, DPF, minimisation.
- **À faire** : inventaire précis, mise à jour du registre.

## 6. Plan d’action

| Action | Priorité | Échéance | Responsable |
|---|---|---|---|
| Compléter l’identité juridique et le DPO | Haute | Avant ouverture | [ ] |
| Chiffrer les sauvegardes et les copier hors NAS | Haute | Avant ouverture | [ ] |
| Changer le mot de passe admin et activer TOTP | Haute | Avant ouverture | [ ] |
| Désactiver l’auto-confirmation e-mail | Haute | Avant ouverture | [ ] |
| Décider du mode d’inscription (fermé/captcha) | Haute | Avant ouverture | [ ] |
| Rédiger la politique de confidentialité complète | Haute | Avant ouverture | [ ] |
| Faire l’audit de sécurité indépendant | Haute | Avant ouverture | [ ] |
| Définir la rétention IA et logs | Moyenne | [ ] | [ ] |
| Vérifier les transferts hors UE | Moyenne | [ ] | [ ] |
| Former les admins à la confidentialité | Moyenne | [ ] | [ ] |
| Tester la restauration réelle | Haute | [ ] | [ ] |

## 7. Conclusion

Le service présente un risque élevé en raison de la nature intime des
données et de la vulnérabilité des personnes. Les mesures techniques
existantes (RLS, chiffrement, MFA admin, audit, sauvegardes) réduisent
fortement les risques, mais plusieurs actions restent indispensables
avant l’ouverture : identité juridique, sauvegardes chiffrées, rotation
des secrets, audit indépendant, information des utilisateurs.

**Avis du responsable** : [À COMPLÉTER]

**Date** : [DATE]

**Signature** : ______________________
