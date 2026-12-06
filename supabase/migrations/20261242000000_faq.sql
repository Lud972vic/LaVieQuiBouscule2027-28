-- =====================================================================
-- FAQ du projet (D-75) : base de connaissances pour l'assistant local.
-- =====================================================================

create table if not exists public.faq_entries (
  id bigint generated always as identity primary key,
  category text not null,
  question text not null,
  answer text not null,
  keywords text not null default '',
  created_at timestamptz not null default now()
);

alter table public.faq_entries enable row level security;

drop policy if exists faq_entries_select on public.faq_entries;
create policy faq_entries_select on public.faq_entries
  for select to authenticated
  using (true);

insert into public.faq_entries (category, question, answer, keywords) values
('Projet', 'Qu’est-ce que La vie qui bouscule ?',
 'Une application familiale privée pour conserver les souvenirs et transmettre des messages. La promesse : transmettre les souvenirs, pas les perdre.',
 'projet vision application famille souvenirs transmission'),
('Projet', 'À qui s’adresse l’application ?',
 'Aux familles et proches qui veulent un espace privé pour partager messages, photos, documents et préparer la transmission.',
 'famille proches privé'),
('Projet', 'Gratuit ou Premium ?',
 'La consultation est gratuite. Premium (10 €/mois, 15 jours offerts, engagement 12 mois) permet de créer, publier et préparer la transmission.',
 'gratuit premium prix abonnement'),
('Projet', 'Où sont stockées les données ?',
 'En local : Supabase sur votre machine. En production, l’hébergement européen reste à finaliser. Les médias sont dans des buckets privés.',
 'données stockage supabase europe'),
('Compte', 'Comment créer un compte ?',
 'Depuis l’écran de connexion, choisissez « Créer un compte », renseignez nom, e-mail et mot de passe.',
 'compte inscription créer'),
('Compte', 'J’ai oublié mon mot de passe',
 'Utilisez « Mot de passe oublié ». En local, l’e-mail arrive dans Mailpit (http://127.0.0.1:55324).',
 'mot de passe oublié mailpit'),
('Compte', 'Comment changer mon nom ou ma photo ?',
 'Profil → Votre identité. Le nom est modifiable et la photo passe par le bucket avatars.',
 'profil nom photo avatar'),
('Compte', 'Qu’est-ce que la MFA admin ?',
 'Une double authentification TOTP obligatoire pour valider ou refuser un acte de décès. Elle s’enrôle dans Profil → Sécurité admin.',
 'mfa totp admin sécurité'),
('Cercles', 'Comment créer un cercle ?',
 'Cercles → Nouveau cercle. La création est réservée aux comptes Premium.',
 'cercle créer premium'),
('Cercles', 'Quels sont les rôles dans un cercle ?',
 'Owner, admin, member et guest. Le propriétaire et les admins modèrent ; un membre peut quitter ; un admin ne peut pas retirer le propriétaire.',
 'rôle owner admin member guest'),
('Cercles', 'Comment inviter un proche ?',
 'Dans le cercle, ouvrez les membres puis « Inviter ». L’invitation expire après 14 jours ; elle peut être renvoyée.',
 'invitation inviter membre'),
('Cercles', 'Que se passe-t-il si je quitte un cercle ?',
 'Vous perdez l’accès aux messages, documents et souvenirs du cercle. Vos contenus restent visibles pour les autres membres.',
 'quitter cercle accès'),
('Discussion', 'Quels médias puis-je envoyer ?',
 'Texte, photo, vidéo, fichier, message vocal et document Quill. Les médias sont privés au cercle.',
 'message média photo vidéo audio fichier'),
('Discussion', 'Combien de réactions par message ?',
 'Une seule par personne et par message. Choisir un autre emoji remplace le précédent ; recliquer retire la réaction.',
 'réaction emoji'),
('Discussion', 'Comment créer un document depuis le chat ?',
 'Utilisez le bouton « Écrire un document » du composeur. Le message partagé contient une référence vivante au document.',
 'document chat quill'),
('Souvenirs', 'Qu’est-ce que « Notre histoire » ?',
 'Une timeline datée des souvenirs du cercle, avec filtres par année, favoris et recherche.',
 'timeline notre histoire souvenir'),
('Souvenirs', 'Puis-je exporter les souvenirs ?',
 'Oui : export d’un album en ZIP, ou export complet du cercle avec albums, souvenirs, documents et chat HTML.',
 'export zip album chat html'),
('Souvenirs', 'Les vidéos sont-elles dans l’export HTML ?',
 'Oui, elles sont intégrées avec un lecteur vidéo, comme les audios.',
 'export vidéo audio html'),
('Documents', 'Quel format pour les documents ?',
 'Les documents sont écrits en Quill (Delta JSON) et téléchargés en PDF pour la lecture.',
 'document quill pdf'),
('Transmission', 'Qu’est-ce qu’un contact de confiance ?',
 'Une personne de confiance qui détient une part du kit et peut signaler un décès. Deux parts A et B sont nécessaires.',
 'contact confiance part a b kit'),
('Transmission', 'Comment fonctionne le kit de continuité ?',
 'Deux PDF de parts A/B et une archive chiffrée. Les deux parts se combinent par XOR pour retrouver la clé. La plateforme ne stocke pas les parts.',
 'kit continuité part pdf archive xor'),
('Transmission', 'Comment tester le kit ?',
 'Profil → Kit de continuité → Tester le kit, puis collez les codes Base64 des parts A et B. Le test compare la clé reconstituée à la clé actuelle.',
 'test kit part code'),
('Transmission', 'Qu’est-ce que « Mes mots pour demain » ?',
 'Des messages différés, remis à une date choisie ou après un décès. Le contenu et les pièces jointes sont chiffrés en XChaCha20-Poly1305.',
 'message différé date décès chiffrement'),
('Transmission', 'Que se passe-t-il au décès ?',
 'Un contact dépose un acte. Après revue admin, une grâce de 14 jours permet au propriétaire de répondre « Je suis en vie ». Sans réponse, les messages sont libérés.',
 'décès acte grâce 14 jours en vie'),
('Transmission', 'Qui peut voir un acte de décès ?',
 'L’admin en revue, le propriétaire et le contact concerné. Chaque consultation admin est auditée.',
 'acte décès admin audit'),
('Premium', 'Combien coûte Premium ?',
 '10 €/mois avec 15 jours offerts, puis engagement de 12 mois à partir de la fin de l’essai.',
 'premium prix essai 15 jours engagement'),
('Premium', 'Puis-je annuler pendant l’essai ?',
 'Oui, l’accès reste actif jusqu’à la fin de l’essai, sans débit. Après l’essai, la résiliation est possible à la fin des 12 mois.',
 'annuler essai résiliation engagement'),
('Premium', 'Quel est le quota de stockage ?',
 '250 Go par compte Premium, appliqué côté base sur les médias et pièces jointes différées.',
 'quota stockage 250 go'),
('Premium', 'Comment gérer mon abonnement ?',
 'Premium → Gérer mon abonnement ouvre le portail Stripe (moyen de paiement, factures). L’annulation libre y est désactivée.',
 'stripe portail abonnement facture'),
('IA', 'L’IA envoie-t-elle mes données dans le cloud ?',
 'Non. L’assistant utilise LM Studio en local. Whisper est optionnel pour la transcription.',
 'ia locale lm studio cloud confidentialité'),
('IA', 'Pourquoi l’assistant ne répond pas ?',
 'Vérifiez que LM Studio tourne sur le port 1234, que le modèle est chargé, que `ai_enabled=true` et que les Edge Functions sont servies.',
 'ia ne répond pas lm studio'),
('IA', 'Y a-t-il un quota IA ?',
 'Oui, 50 requêtes par jour et par utilisateur (`ai_daily_limit`).',
 'quota ia 50'),
('Sécurité', 'Qui peut voir mes contenus ?',
 'Les membres du cercle pour les contenus de cercle, les destinataires pour les messages libérés, et vous. Les RLS décident en base.',
 'qui voit rls confidentialité'),
('Sécurité', 'Un admin peut-il lire mes messages différés ?',
 'La clé est gérée par la plateforme (Vault), donc un accès technique est possible. La politique interdit la lecture et aucun écran admin ne l’expose. Ce n’est pas du chiffrement de bout en bout.',
 'admin lire messages clé vault e2e'),
('Sécurité', 'Que faire en cas de compte admin compromis ?',
 'Retirer `is_admin`, révoquer les sessions, consulter `/admin/audit`, puis faire tourner les secrets. Procédure dans Docs/OPS/RUNBOOKS.md.',
 'admin compromis incident sécurité'),
('Exploitation', 'Comment sauvegarder les données locales ?',
 'Lancer scripts/backup-local.ps1 : dump Postgres + Storage dans un ZIP, rétention 7 jours. Écran admin `/admin/backup`.',
 'sauvegarde backup restauration'),
('Exploitation', 'Comment tester une restauration ?',
 'Restaurer dans une base `restore_test`, jamais sur la base de travail, puis vérifier les compteurs et supprimer la base de test.',
 'restauration restore_test'),
('Dépannage', 'L’app affiche une page blanche',
 'Vérifiez que `supabase start` tourne, que l’app pointe vers le port 55321 et rechargez avec Ctrl+Shift+R.',
 'page blanche supabase'),
('Dépannage', '« Paiement indisponible »',
 'Les Edge Functions ne tournent pas ou les secrets Stripe manquent. Lancez `supabase functions serve --env-file supabase/functions/.env`.',
 'paiement indisponible stripe functions'),
('Dépannage', 'Les e-mails n’arrivent pas',
 'En local, ouvrez Mailpit sur 55324. En production, vérifiez Resend, le domaine et `RESEND_WEBHOOK_SECRET`.',
 'email mailpit resend'),
('Dépannage', 'Comment purger la démo ?',
 'Accueil → Outils de test → Purger. La purge retire les cercles, messages, médias et notifications de démonstration.',
 'purger démo')
on conflict do nothing;

create or replace function public.search_faq(p_query text, p_limit int default 4)
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_result jsonb;
begin
  if p_query is null or length(trim(p_query)) < 2 then
    return '[]'::jsonb;
  end if;

  select coalesce(jsonb_agg(jsonb_build_object(
    'category', category,
    'question', question,
    'answer', answer
  ) order by rank desc), '[]'::jsonb)
  into v_result
  from (
    select category, question, answer,
           ts_rank(
             to_tsvector('french', question || ' ' || answer || ' ' || keywords),
             websearch_to_tsquery('french', p_query)
           ) as rank
    from public.faq_entries
    where to_tsvector('french', question || ' ' || answer || ' ' || keywords)
          @@ websearch_to_tsquery('french', p_query)
    order by rank desc
    limit greatest(1, least(p_limit, 8))
  ) s;

  return v_result;
end;
$$;

revoke all on function public.search_faq(text, int) from public;
grant execute on function public.search_faq(text, int) to authenticated;
