# Guide complet — beta privée (phase 1)

> Ce guide couvre la génération du code, l’invitation des familles,
> l’administration, les retours, les métriques, la sécurité et la fin de
> la beta. Les conditions juridiques sont dans
> `Docs/JURIDIQUE/BETA.md`. Le runbook court est dans
> `Docs/OPS/BETA_PHASE_1.md`.

## 1. Objectif

Faire tester l’application par **10 à 30 familles**, gratuitement, pendant
environ **180 jours**, avant toute ouverture payante.

La beta sert à vérifier :

- que les familles créent un cercle et y invitent leurs proches ;
- qu’elles déposent des photos, vidéos et souvenirs ;
- qu’elles comprennent les messages différés ;
- que l’application tient la charge et reste simple ;
- que les testeurs seraient prêts à payer ensuite.

## 2. Ce que reçoit un testeur

- **180 jours de Premium offerts** : toutes les fonctionnalités.
- Aucun moyen de paiement, aucun engagement, aucune reconduction.
- Un cercle privé, avec les personnes de son choix.
- Un bouton **« Donner mon avis »** dans l’application.
- La possibilité d’exporter ou supprimer ses données.

## 3. Fonctionnement technique

```text
Testeur
  │  code d'invitation
  ▼
Écran d'inscription (Flutter)
  │  email + mot de passe + code + consentement
  ▼
Edge Function beta-signup
  │  1. vérifie le SHA-256 du code
  │  2. crée le compte (email confirmé)
  │  3. insère un abonnement Premium de 180 jours
  ▼
Application (session ouverte)
```

Le code n’est jamais stocké en clair : seule son empreinte SHA-256 est
dans `app_settings.beta_access_code_hash`.

## 4. Prérequis

- Migrations `20261258000000_beta_program.sql` et
  `20261258000001_beta_feedback_email_cast.sql` appliquées.
- Edge Function `beta-signup` déployée avec `verify_jwt = false`.
- `SUPABASE_SERVICE_ROLE_KEY` disponible dans les fonctions.
- `APP_ORIGIN` configuré.
- `BETA_TRIAL_DAYS=180` (optionnel, 180 par défaut).
- Page vitrine `/beta/` en ligne.
- `Docs/JURIDIQUE/BETA.md` relu.

## 5. Générer un code beta

### Option recommandée : script PowerShell

```powershell
powershell -ExecutionPolicy Bypass -File scripts/beta-code.ps1
```

Le script affiche :

- le **code** à envoyer aux testeurs ;
- le **hash SHA-256** à stocker ;
- la requête SQL prête à copier.

### Option manuelle

```bash
CODE="$(openssl rand -base64 24 | tr -d '/+=' | cut -c1-24)"
HASH="$(printf '%s' "$CODE" | sha256sum | cut -d' ' -f1)"
echo "Code : $CODE"
echo "Hash : $HASH"
```

### Stocker le hash

```sql
insert into public.app_settings (key, value)
values ('beta_access_code_hash', '<HASH>')
on conflict (key) do update set value = excluded.value;
```

> Le code lui-même n’est pas stocké en base. Notez-le dans un canal privé
> (gestionnaire de mots de passe, Signal…). Ne le mettez jamais dans Git.

## 6. Ouvrir ou fermer la beta

**Ouvrir** : la clé `beta_access_code_hash` doit exister.

**Fermer** :

```sql
delete from public.app_settings where key = 'beta_access_code_hash';
```

L’Edge Function renvoie alors :

```json
{ "error": "La beta privée est fermée." }
```

## 7. Déployer la fonction

### En local

```bash
npx supabase functions serve --env-file supabase/functions/.env
```

### Sur le NAS

1. Copier `supabase/functions/beta-signup` dans le volume des fonctions.
2. Vérifier `verify_jwt = false` dans la configuration.
3. Ajouter `APP_ORIGIN` et `BETA_TRIAL_DAYS=180` dans l’environnement.
4. Redémarrer les fonctions.
5. Tester avec un code de recette, puis supprimer le compte.

## 8. Inviter une famille

### Modèle de message

> Bonjour,
>
> Je lance une beta privée de « La vie qui bouscule », un espace familial
> privé pour garder les photos, les histoires et préparer des messages
> pour plus tard.
>
> J’aimerais vous inviter à le tester pendant quelques semaines. C’est
> gratuit, sans engagement, et vous aurez toutes les fonctionnalités
> pendant 180 jours.
>
> Si vous êtes partant(e), je vous envoie un code personnel. Vous pourrez
> créer votre cercle, inviter votre famille, et me dire ce qui vous plaît
> ou ce qui bloque.
>
> Merci beaucoup,
> [Prénom]

### Envoyer le code

- Par un canal privé, jamais dans un groupe public.
- Un code peut être réutilisé par plusieurs testeurs, mais il est
  préférable de le changer entre deux vagues d’invitations.
- En cas de fuite : supprimer la clé, générer un nouveau code, prévenir
  les testeurs.

## 9. Créer le compte du testeur

1. Le testeur ouvre l’application.
2. **Créer un compte**.
3. Prénom, e-mail, mot de passe (8 caractères minimum).
4. **Code d’invitation beta**.
5. Cocher **« J’accepte les conditions de la beta et la politique de
   confidentialité »**.
6. **Créer mon compte**.

Le compte est immédiatement actif, sans e-mail de confirmation.

## 10. Vérifier un compte

```sql
select u.email, p.display_name, s.status, s.grant_reason,
       s.current_period_start::date, s.current_period_end::date
from auth.users u
join public.profiles p on p.id = u.id
left join public.subscriptions s on s.user_id = u.id
where u.email = '<EMAIL>';
```

Attendu :

- `status = active`
- `grant_reason = beta`
- `current_period_end` à environ 180 jours

## 11. Admin beta

Écran : **`/admin/beta`** (admin avec AAL2).

Il affiche :

- comptes, comptes beta, cercles, messages, souvenirs, médias ;
- actifs sur 7 jours ;
- retours à lire ;
- boutons **Marquer lu** / **Traité**.

RPC :

- `admin_beta_metrics()`
- `admin_beta_feedback(p_limit)`
- `admin_beta_feedback_set_status(p_id, p_status)`

## 12. Retours testeurs

Le bouton **« Donner mon avis »** est sur l’accueil.

Catégories : `bug`, `idea`, `other`.

Traitement :

| Statut | Signification |
|---|---|
| `new` | à lire |
| `read` | lu, en cours |
| `done` | traité ou réponse envoyée |

Bonnes pratiques :

- répondre personnellement aux bugs bloquants ;
- regrouper les idées récurrentes ;
- ne pas promettre une date ;
- remercier chaque testeur.

## 13. Métriques à suivre

| Métrique | Cible indicative |
|---|---|
| Familles actives | 10 minimum |
| Comptes beta | 10–30 |
| Retours reçus | 20 |
| Activation : premier cercle | > 80 % |
| Activation : premier souvenir | > 60 % |
| Rétention à 30 jours | > 40 % |
| Bugs critiques ouverts | 0 |

## 14. Données et confidentialité

- Les contenus restent privés.
- Les retours sont visibles par leur auteur et les admins.
- Ne pas lire les contenus des familles sans nécessité.
- Ne pas utiliser de captures contenant des données réelles.
- Permettre l’export et la suppression.
- Conserver les consentements.
- En cas d’incident : prévenir les testeurs concernés.

## 15. Sécurité

- Code beta dans un gestionnaire de secrets, jamais dans Git.
- `DISABLE_SIGNUP=true` en production : seule la fonction beta crée des
  comptes.
- `APP_ORIGIN` limité à l’origine de l’application.
- Rate-limit Nginx sur `/sb/auth/v1/` et les fonctions.
- Comptes admin avec TOTP.
- Sauvegardes chiffrées avant l’ouverture.
- Supprimer les comptes de test après la beta.

## 16. Dépannage

| Problème | Cause probable | Solution |
|---|---|---|
| « Code beta invalide » | Hash différent ou code mal copié | Régénérer, vérifier le hash |
| « La beta privée est fermée » | Clé absente | Insérer `beta_access_code_hash` |
| « Un compte existe déjà » | E-mail déjà utilisé | Se connecter ou réinitialiser |
| Compte créé mais pas Premium | Échec d’insertion d’abonnement | Vérifier `subscriptions`, recréer |
| Fonction 401 | `verify_jwt` mal configuré | Passer `verify_jwt = false` |
| Fonction 503 | Service role absent | Vérifier l’environnement |
| Le bouton feedback échoue | RLS ou session | Vérifier `beta_feedback` et la session |

## 17. Fin de la beta

Pour chaque testeur :

1. Proposer l’offre gratuite ou Premium payante.
2. Ne jamais activer un paiement sans accord explicite.
3. Proposer l’export des contenus.
4. Supprimer le compte si demandé.
5. Archiver les retours et décisions.

Décision de passage en phase 2 :

- [ ] 10 familles actives minimum.
- [ ] 20 retours traités.
- [ ] Aucun bug critique ouvert.
- [ ] CGV et rétractation validées.
- [ ] Assurance RC pro/cyber souscrite.
- [ ] Audit externe planifié.
- [ ] Sauvegardes chiffrées et testées.
- [ ] Capacité de support définie.

## 18. Checklist avant la première invitation

- [ ] Migrations appliquées.
- [ ] Fonction `beta-signup` déployée.
- [ ] Code beta généré et hash stocké.
- [ ] `DISABLE_SIGNUP=true` en production.
- [ ] `APP_ORIGIN` configuré.
- [ ] Page `/beta/` en ligne.
- [ ] Conditions beta relues.
- [ ] Admin TOTP activé.
- [ ] Test complet avec un compte de recette.
- [ ] Compte de recette supprimé.
- [ ] Sauvegarde récente.

## 19. Fichiers utiles

- `Docs/JURIDIQUE/BETA.md` — conditions de la beta.
- `Docs/OPS/BETA_PHASE_1.md` — runbook court.
- `Docs/OPS/GUIDE_BETA.md` — ce guide.
- `scripts/beta-code.ps1` — génération du code.
- `Docs/TEST/COMPTES_DEMO.local.md` — comptes locaux (ignoré par Git).
