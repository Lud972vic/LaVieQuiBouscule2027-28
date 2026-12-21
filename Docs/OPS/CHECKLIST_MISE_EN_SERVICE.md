# Checklist de mise en service — NAS

> À exécuter dans l'ordre avant d'inviter la famille.
> Les secrets ne doivent jamais être copiés dans ce fichier ni dans Git.
> Dernière mise à jour : 21 décembre 2026 (audit sécurité).

## 0. Préparation

- [ ] NAS accessible en SSH **depuis le LAN uniquement**.
- [ ] Sauvegarde manuelle récente et testée.
- [ ] Fenêtre de maintenance choisie (personne n'utilise l'app).
- [ ] Bundle `lvqb-nas` reconstruit après les derniers commits.

## 1. Migrations et schéma

```bash
cd /volume1/docker/laviequibouscule
# Sauvegarde avant migration
./scripts/backup-nas.sh

# Appliquer les migrations (dont 20261257* : garde-fou profils)
cd supabase
docker compose -f docker-compose.yml \
  -f /volume1/docker/laviequibouscule/docker-compose.app.yml \
  exec -T db psql -U postgres -d postgres < /tmp/migrations.sql
```

- [ ] Migrations `20261257000000`, `20261257000001`, `20261257000002`
      appliquées (trigger `profiles_privileges_guard`).
- [ ] Vérifier que les fonctions de démo **n'existent pas** :

```sql
select proname from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public' and proname like 'demo_ensure_%';
-- doit renvoyer 0 ligne
```

- [ ] Si elles existent : les supprimer, révoquer `anon`/`authenticated`,
      puis **changer le mot de passe admin**.

## 2. Authentification

Dans `supabase/.env` :

```dotenv
ENABLE_EMAIL_AUTOCONFIRM=false
DISABLE_SIGNUP=true          # ou false + captcha Turnstile
PASSWORD_MIN_LENGTH=8
```

- [ ] `ENABLE_EMAIL_AUTOCONFIRM=false` (après domaine Resend vérifié).
- [ ] Décision signup : fermé, ou ouvert avec captcha + confirmation.
- [ ] `PASSWORD_MIN_LENGTH=8` (le compose override le transmet à GoTrue).
- [ ] Redémarrer Auth :

```bash
docker compose -f docker-compose.yml \
  -f /volume1/docker/laviequibouscule/docker-compose.app.yml \
  up -d auth
```

- [ ] Tester : mot de passe de 6 caractères refusé par l'API.
- [ ] Tester : inscription sans confirmation impossible (si fermée).

## 3. Compte admin

- [ ] Changer le mot de passe `admin@laviequibouscule.fr` (gestionnaire
      de secrets, jamais dans Git).
- [ ] Enrôler le TOTP et vérifier `aal2`.
- [ ] Vérifier qu'un admin sans MFA est refusé (`42501`).
- [ ] Vérifier qu'un admin ne peut pas traiter son propre dossier.

## 4. Reverse proxy et en-têtes

```bash
docker compose -f docker-compose.yml \
  -f /volume1/docker/laviequibouscule/docker-compose.app.yml \
  exec web nginx -t
```

- [ ] `limit_req` actif sur `/sb/auth/v1/token|signup|recover|otp|verify`.
- [ ] 35 mauvais mots de passe → **429** après la rafale.
- [ ] HSTS, CSP, `X-Frame-Options`, `X-Content-Type-Options`,
      `Referrer-Policy`, `Permissions-Policy` présents.
- [ ] `APP_ORIGIN=https://laviequibouscule.i234.me` dans les fonctions.
- [ ] `wss://` limité à l'hôte (CSP).

## 5. TLS et exposition

- [ ] Certificat Let's Encrypt valide, renouvellement automatique.
- [ ] TLS 1.2/1.3 uniquement, redirection HTTP → HTTPS.
- [ ] Seul le 443 est exposé ; SSH/5432/Studio/Mailpit restent LAN.
- [ ] `https://laviequibouscule.i234.me/sb/rest/v1/` répond avec la clé
      publique, sans exposer Studio.
- [ ] `/sb/` inconnu → 404.

## 6. Sauvegardes

- [ ] `umask 077` actif (archives lisibles par root uniquement).
- [ ] Chiffrer les archives (age ou gpg) avec une clé **hors NAS**.
- [ ] Copie hors site (disque chiffré ou stockage objet).
- [ ] Exclure `.env`/`.env.old` du bundle de déploiement.
- [ ] Tester une restauration complète sur une base temporaire.
- [ ] Planifier la tâche DSM (03:30) et vérifier le code retour 0.
- [ ] Surveiller l'espace disque (250 Go de quota + archives).

Exemple de chiffrement avec age :

```bash
age -r "$BACKUP_AGE_RECIPIENT" -o "db-$STAMP.dump.age" "db-$STAMP.dump"
rm -f "db-$STAMP.dump"
```

## 7. E-mails (Resend)

- [ ] Domaine vérifié (SPF, DKIM, DMARC).
- [ ] Clé `resend_api_key` dans Vault.
- [ ] `legacy_email_provider=resend`, expéditeur correct.
- [ ] `ENABLE_EMAIL_AUTOCONFIRM=false`.
- [ ] Tester inscription, invitation, réinitialisation, décès, activité.
- [ ] Surveiller rebonds/plaintes (`/admin/emails`).

## 8. Stripe live

- [ ] Clés live (`sk_live`, `pk_live`) et prix live.
- [ ] Portail sans annulation libre (`bpc_...`).
- [ ] Webhook `/webhooks/stripe` avec signature live.
- [ ] Rebuild web avec `pk_live_...`.
- [ ] Tester 15 jours d'essai, engagement 12 mois, résiliation encadrée.
- [ ] Vérifier qu'aucune clé de test ne reste dans le bundle.

## 9. Sécurité applicative

- [ ] Matrice d'attaque rejouée : IDOR, admin, Premium, Storage, audit.
- [ ] URL signée expirée → 400.
- [ ] `audit_logs` immuable.
- [ ] Aucun secret dans le bundle web (`service_role`, `sk_live`, `whsec`).
- [ ] `demo_ensure_*` absentes ou révoquées.
- [ ] Rate-limit Auth effectif.

## 10. Charge et surveillance

- [ ] Test k6/autocannon depuis le LAN : 5 → 25 → 50 VU.
- [ ] p95 < 500 ms, erreurs < 1 %, pas de 5xx.
- [ ] CPU/RAM/disque/Postgres surveillés (DSM + logs).
- [ ] Realtime testé séparément (mémoire par websocket).
- [ ] Ollama/Whisper non sollicités pendant la mesure.
- [ ] Alertes disque, sauvegarde, certificat, conteneurs.

## 11. Juridique et clôture

- [ ] CGV, rétractation, mentions légales, politique de confidentialité.
- [ ] DPIA et registre RGPD.
- [ ] Contrats sous-traitants (Stripe, Resend, hébergeur).
- [ ] Audit de sécurité indépendant / test d'intrusion.
- [ ] Procédure d'incident et de restauration documentée.
- [ ] Recette finale (sections 0 à 20) rejouée sur la production.
