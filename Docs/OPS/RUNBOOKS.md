# Runbooks — La vie qui bouscule

> Un **runbook** est une procédure d’exploitation : quoi faire, dans quel
> ordre, avec quelles commandes, quand une alerte arrive. Il ne remplace pas
> un incident review, mais il évite d’improviser à 2 h du matin.

## 1. Alertes et points de contrôle

| Alerte | Où la voir | Première action |
|---|---|---|
| Rebond / plainte Resend | `/admin/emails` + notification admin | Vérifier l’adresse, suspendre les envois vers ce destinataire, consulter Resend |
| Échec webhook Stripe | Dashboard Stripe → Webhooks | Vérifier `stripe listen`/endpoint, signature `whsec`, relancer l’événement |
| Erreur Edge Function | `supabase functions serve` / logs Supabase | Lire l’erreur, vérifier les secrets, redéployer |
| Supabase indisponible | `/health` / Studio | Vérifier Docker/Supabase, restaurer si nécessaire |
| IA locale down | `/assistant` → carte santé | Vérifier LM Studio sur `:1234`, le modèle chargé, `ai_enabled` |
| Admin compromis | Audit `/admin/audit` | Révoquer la session, retirer `is_admin`, rotation des secrets |

## 2. Stripe : webhook en échec

1. Vérifier que `supabase functions serve --env-file supabase/functions/.env` tourne.
2. Vérifier `STRIPE_WEBHOOK_SECRET` (il change si `stripe listen` est relancé).
3. Dans Stripe → Developers → Events, renvoyer l’événement.
4. Vérifier `subscriptions` :
   ```sql
   select user_id, status, current_period_end, commitment_end
   from public.subscriptions;
   ```
5. Si le statut reste `incomplete`, renvoyer `customer.subscription.updated`.

## 3. Resend : rebond ou plainte

1. Ouvrir `/admin/emails` (admin).
2. Identifier le destinataire et le type (`email.bounced`, `email.complained`, `email.failed`).
3. Si plainte : ne plus envoyer à cette adresse, vérifier le consentement.
4. Si rebond permanent : marquer l’adresse invalide côté support.
5. Vérifier le domaine et la réputation dans Resend.
6. Si le webhook ne reçoit rien : vérifier `RESEND_WEBHOOK_SECRET` et l’URL de l’endpoint.

## 4. Restauration Supabase

### Local
```bash
supabase db dump -f backup.sql
supabase db reset          # ⚠️ efface les données locales
psql "$DB_URL" -f backup.sql
```
Les fichiers Storage ne sont pas dans le dump SQL : sauvegarder aussi le bucket
`legacy-media`, `legacy-certificates`, `media`, `avatars`.

### Production
- Activer les **backups quotidiens + PITR** selon le plan Supabase.
- Tester une restauration sur un projet de staging au moins une fois par trimestre.
- Vault : sauvegarder les secrets séparément, jamais dans le dump applicatif.
- Documenter le RPO/RTO cible dans le registre des traitements.

### NAS auto-hébergé (D-84)
- Sauvegardes : `deploy/nas/scripts/backup-nas.sh` (dump + Storage + `.env`).
- Procédure complète, dépannage et restauration : `Docs/OPS/NAS_SYNOLOGY.md`.
- Le NAS est un point unique de panne : une copie hors site est obligatoire.

## 5. Compromission admin

1. Retirer `is_admin` :
   ```sql
   update public.profiles set is_admin = false where id = '<uuid>';
   ```
2. Révoquer les sessions Supabase de l’utilisateur.
3. Lire `/admin/audit` et `/admin/emails`.
4. Faire tourner `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`,
   `RESEND_WEBHOOK_SECRET`, la clé Vault Resend et les secrets Supabase.
5. Vérifier les abonnements et les dossiers de décès récents.

## 6. IA locale (LM Studio)

1. Lancer LM Studio, charger un modèle de chat.
2. Vérifier l’API OpenAI locale : `http://localhost:1234/v1/models`.
3. Renseigner l’URL et le modèle :
   ```sql
   update public.app_settings set value='http://host.docker.internal:1234/v1'
   where key='lmstudio_url';
   update public.app_settings set value='<id-du-modele>'
   where key='lmstudio_chat_model';
   update public.app_settings set value='true' where key='ai_enabled';
   ```
4. Whisper : lancer un serveur compatible OpenAI et renseigner `whisper_url`.
5. Vérifier `/assistant` et la carte santé.
6. En cas de surcharge : baisser `ai_daily_limit` ou désactiver `ai_enabled`.

## 7. MFA admin (à activer)

1. Dans Supabase Auth, activer TOTP.
2. Enrôler les admins via l’écran de sécurité du compte.
3. Exiger `aal2` pour les RPC admin (`is_admin` + claim `aal`).
4. Tester la perte d’un téléphone : codes de secours, procédure de récupération.

> Tant que ce n’est pas fait, `is_admin` doit rester limité à des comptes
> techniques, jamais à un propriétaire de contenu.

## 8. Rotation des secrets

| Secret | Où | Fréquence |
|---|---|---|
| `STRIPE_SECRET_KEY` | `supabase/functions/.env` | 90 j / incident |
| `STRIPE_WEBHOOK_SECRET` | `supabase/functions/.env` | à chaque redéploiement du webhook |
| `RESEND_WEBHOOK_SECRET` | `supabase/functions/.env` | 90 j / incident |
| `resend_api_key` | Vault | 90 j / incident |
| Clé des messages différés | Vault | sur incident uniquement (impacte le kit) |

## 9. Escalade

- **P1** : fuite de données, libération erronée, paiement massif, admin compromis.
  → bloquer les écritures, prévenir le responsable, consigner dans `audit_logs`.
- **P2** : webhook en échec, e-mails non délivrés, IA down.
  → procédure ci-dessus, communication aux utilisateurs concernés.
- **P3** : bug cosmétique, lenteur ponctuelle.
  → ticket, pas d’intervention d’urgence.

## 10. Après incident

1. Écrire un compte rendu : cause, impact, actions, prévention.
2. Ajouter un test de non-régression.
3. Mettre à jour ce runbook et `AGENTS.md`.
