# Administration — exploitation et sécurité

## Compte admin local

- E-mail : `admin@laviequibouscule.fr`
- Mot de passe : `LAvIEQuibouscUk-*e²972`
- ⚠️ Compte **local uniquement**, créé par `supabase/seed.sql`. Ne jamais le charger en production.

Comptes de recette : `ludovic@local.fr` / `Test1234!` et `aurore@local.fr` / `,Vgd5e~PV*tG38{6)`.

À la première connexion, enrôler la MFA/TOTP depuis **Profil → Sécurité admin**. Le TOTP est activé dans `supabase/config.jsonc` (`auth.mfa.totp.enroll_enabled = true`, `verify_enabled = true`). L’entrée **Admin** apparaît aussi dans la barre de navigation (mobile) et le rail (desktop) pour les profils `is_admin`.
Sans AAL2, les RPC admin refusent l’accès (volontaire).

## Ce que fait le back-office

| Section | Actions |
|---|---|
| Utilisateurs | recherche, suspension, réactivation, reset MFA, promotion admin |
| Abonnements | essai offert, geste commercial, historique, synchronisation Stripe |
| Modération | signalements, masquage, suppression douce |
| Alertes | actes, e-mails, signalements, sauvegardes |
| Audit | journal append-only, export CSV |
| Décès | revue humaine des actes |
| Sauvegarde | commandes locales |

## Synchronisation Stripe

Le bouton **Synchroniser Stripe** appelle `admin-stripe-sync` : vérification AAL2 + `is_admin`, lecture de `stripe_customers`, appel Stripe avec `STRIPE_SECRET_KEY` côté serveur, puis upsert local. La clé secrète ne quitte jamais l’Edge Function.

## Garde-fous

- `is_admin` obligatoire.
- `aal2` obligatoire (TOTP).
- Session admin limitée à **30 minutes** (claim `iat`).
- Rate limit **120 actions/minute** par admin.
- Suspension : `auth.users.banned_until` + trigger d’écriture.
- Aucune clé `service_role` dans l’application Flutter.

## Audit et conservation

- `audit_logs` est **append-only** : `UPDATE` et `DELETE` sont refusés par trigger.
- Export : **Administration → Alertes → Exporter le journal d’audit** (CSV).
- Conservation locale : illimitée.
- Production recommandée : 12 mois en base chaude, puis archive froide 5 ans, avec export trimestriel testé.

## Sauvegardes

Le script `scripts/backup-local.ps1` enregistre chaque succès dans `backup_runs`.
L’alerte « sauvegarde ancienne » se déclenche après **2 jours** sans succès.

## Tests

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run-demo-tests.ps1 -SkipBuild
```

Le smoke SQL vérifie notamment : stats admin, recherche, suspension, MFA reset, promotion, essai offert, historique, signalement, modération, alertes et export audit.
