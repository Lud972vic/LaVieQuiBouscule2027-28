# Phase 1 — beta privée : runbook

> Guide complet : `Docs/OPS/GUIDE_BETA.md` (génération du code, invitations,
> support, métriques, fin de beta).

Objectif : faire tester l’application par **10 à 30 familles**, gratuitement,
pendant environ **180 jours**, et décider ensuite si la phase payante peut
être lancée.

## 1. Prérequis

- Migrations à jour (`20261258000000_beta_program.sql`).
- Edge Function `beta-signup` déployée (`verify_jwt = false`).
- `SUPABASE_SERVICE_ROLE_KEY` disponible dans l’environnement des fonctions.
- Page vitrine `/beta/` en ligne.
- CGV/confidentialité/conditions beta relues.

## 2. Code d’accès beta

Le code n’est jamais stocké en clair : seule son empreinte SHA-256 est
dans `app_settings.beta_access_code_hash`.

Générer un code aléatoire et son empreinte :

```bash
CODE="$(openssl rand -base64 24 | tr -d '/+=' | cut -c1-24)"
HASH="$(printf '%s' "$CODE" | sha256sum | cut -d' ' -f1)"
echo "Code à envoyer : $CODE"
echo "Hash à stocker : $HASH"
```

Stocker le hash :

```sql
insert into public.app_settings (key, value)
values ('beta_access_code_hash', '<HASH>')
on conflict (key) do update set value = excluded.value;
```

Pour fermer la beta :

```sql
delete from public.app_settings where key = 'beta_access_code_hash';
```

L’Edge Function renvoie alors `503 La beta privée est fermée.`

## 3. Inscription d’un testeur

1. Envoyer le code par un canal privé (Signal, e-mail personnel).
2. Le testeur ouvre l’application → **Créer un compte**.
3. Il renseigne prénom, e-mail, mot de passe, code beta et accepte les
   conditions.
4. Le compte est créé avec **180 jours Premium offerts** (`grant_reason =
   'beta'`).
5. Vérifier dans l’admin : `/admin/beta`.

## 4. Vérifications

```sql
select u.email, p.display_name, s.status, s.grant_reason,
       s.current_period_end::date
from auth.users u
join public.profiles p on p.id = u.id
left join public.subscriptions s on s.user_id = u.id
where s.grant_reason = 'beta'
order by u.created_at desc;
```

- [ ] Le compte existe et l’e-mail est confirmé.
- [ ] L’abonnement est `active`, `grant_reason = 'beta'`.
- [ ] L’échéance est à ~180 jours.
- [ ] Le testeur peut créer un cercle, inviter, publier une photo.
- [ ] Le bandeau « Beta privée » et le bouton « Donner mon avis » sont visibles.

## 5. Retours testeurs

- Bouton **« Donner mon avis »** sur l’accueil.
- Table `beta_feedback` : catégorie, message, page, statut.
- Écran admin `/admin/beta` : métriques + file de retours.
- Marquer « Lu » puis « Traité ».
- Répondre personnellement aux bugs bloquants.

## 6. Métriques à suivre

| Métrique | Source |
|---|---|
| Comptes beta | `admin_beta_metrics` |
| Comptes actifs 7 jours | `auth.users.last_sign_in_at` |
| Cercles créés | `circles` |
| Souvenirs publiés | `memories` |
| Messages envoyés | `messages` |
| Médias déposés | `media_assets` |
| Retours à lire | `beta_feedback` |

Objectif : au moins **10 familles actives**, **20 retours**, et une
rétention à 30 jours significative.

## 7. Support

- Canal : e-mail `contact@laviequibouscule.fr`.
- Réponse sous 48 h ouvrées.
- Bug bloquant : corriger ou fournir un contournement sous 72 h.
- Incident de sécurité : suivre la procédure d’incident, prévenir les
  testeurs si leurs données sont concernées.

## 8. Fin de beta

Pour chaque testeur :
- proposer le passage à l’offre gratuite ou Premium payante ;
- ne jamais activer un paiement sans accord explicite ;
- permettre l’export et la suppression.

Décision de passage en phase 2 :
- [ ] 10 familles actives minimum.
- [ ] 20 retours traités.
- [ ] Aucun bug critique ouvert.
- [ ] Taux d’activation satisfaisant (premier cercle + premier souvenir).
- [ ] CGV et rétractation validées.
- [ ] Assurance RC pro/cyber souscrite.
- [ ] Audit externe planifié.

## 9. Sécurité

- Ne pas partager le code beta publiquement.
- Ne pas créer de compte beta sans accord du testeur.
- Ne pas lire les contenus des familles sans nécessité.
- Ne pas utiliser de données réelles dans les captures.
- Supprimer les comptes de test après la beta.
