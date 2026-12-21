-- =====================================================================
-- Outils de DÉMONSTRATION — LOCAL UNIQUEMENT
--
-- Ce fichier n'est PAS une migration : il est chargé par `supabase db reset`
-- (config.jsonc → db.seed.sql_paths) et n'est jamais déployé en production.
-- Les fonctions refusent de s'exécuter si l'hôte de la requête n'est pas
-- localhost / 127.0.0.1.
--
-- Utilisation depuis l'application : boutons « Générer la démo » et
-- « Purger » (écran d'accueil, section Outils de test).
-- =====================================================================

-- Garde-fou : authentification + hôte local.
create or replace function public.demo_assert_local()
returns void
language plpgsql
stable
set search_path = public
as $$
declare
  v_headers jsonb;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise';
  end if;

  begin
    v_headers := current_setting('request.headers', true)::jsonb;
  exception when others then
    v_headers := null;
  end;

  if v_headers is not null then
    -- Les clés d'en-tête peuvent varier selon PostgREST : on cherche
    -- l'hôte local dans l'ensemble des en-têtes plutôt que sur une clé
    -- unique, pour rester robuste.
    if v_headers::text not ilike '%127.0.0.1%'
       and v_headers::text not ilike '%localhost%'
       and v_headers::text not ilike '%0.0.0.0%' then
      raise exception 'Le mode démo est réservé au développement local';
    end if;
  end if;
end;
$$;

-- Identifiant déterministe des profils de démonstration (index 1..11).
create or replace function public.demo_user_id(p_index int)
returns uuid
language sql
immutable
as $$
  select ('d0000000-0000-4000-8000-0000000000' || lpad(p_index::text, 2, '0'))::uuid;
$$;

-- Crée (ou met à jour) les comptes de démonstration. Ils servent à
-- apparaître comme auteurs/membres des familles de test.
create or replace function public.demo_ensure_users()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user record;
begin
  if current_user not in ('postgres', 'supabase_admin') then
    perform public.demo_assert_local();
  end if;
  for v_user in
    select * from (values
      (1,  'demo.bot@laviequibouscule.test',      'Démo Bot'),
      (2,  'demo.camille@laviequibouscule.test',  'Camille Martin'),
      (3,  'demo.paul@laviequibouscule.test',     'Paul Martin'),
      (4,  'demo.jeanne@laviequibouscule.test',   'Jeanne Dupont'),
      (5,  'demo.luc@laviequibouscule.test',      'Luc Dupont'),
      (6,  'demo.elodie@laviequibouscule.test',   'Élodie Moreau'),
      (7,  'demo.marc@laviequibouscule.test',     'Marc Moreau'),
      (8,  'demo.suzanne@laviequibouscule.test',  'Suzanne Le Gall'),
      (9,  'demo.antoine@laviequibouscule.test',  'Antoine Le Gall'),
      (10, 'demo.nina@laviequibouscule.test',     'Nina Bernard'),
      (11, 'demo.hugo@laviequibouscule.test',     'Hugo Bernard'),
      (12, 'demo.emma@laviequibouscule.test',     'Emma Martin'),
      (13, 'demo.henri@laviequibouscule.test',    'Henri Martin')
    ) as t(idx, email, display_name)
  loop
    insert into auth.users (
      id, instance_id, aud, role, email, encrypted_password,
      email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
      created_at, updated_at, is_sso_user, is_anonymous,
      confirmation_token, recovery_token, email_change_token_new,
      email_change, email_change_token_current, phone_change,
      phone_change_token, reauthentication_token
    ) values (
      public.demo_user_id(v_user.idx),
      '00000000-0000-0000-0000-000000000000',
      'authenticated',
      'authenticated',
      v_user.email,
      extensions.crypt('Demo1234!', extensions.gen_salt('bf')),
      now(),
      '{"provider":"email","providers":["email"]}'::jsonb,
      jsonb_build_object('display_name', v_user.display_name),
      now(),
      now(),
      false,
      false,
      '', '', '', '', '', '', '', ''
    )
    on conflict (id) do nothing;

    insert into public.profiles (id, display_name)
    values (public.demo_user_id(v_user.idx), v_user.display_name)
    on conflict (id) do update set display_name = excluded.display_name;

    insert into auth.identities (
      provider_id, user_id, identity_data, provider,
      last_sign_in_at, created_at, updated_at
    ) values (
      public.demo_user_id(v_user.idx)::text,
      public.demo_user_id(v_user.idx),
      jsonb_build_object(
        'sub', public.demo_user_id(v_user.idx)::text,
        'email', v_user.email,
        'email_verified', true,
        'phone_verified', false
      ),
      'email', now(), now(), now()
    )
    on conflict do nothing;
  end loop;
end;
$$;

-- Supprime toutes les données de démonstration du compte courant.
-- Les fichiers Storage sont supprimés côté application (bucket privé).
create or replace function public.demo_purge()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_bot uuid := public.demo_user_id(1);
  v_notifications int := 0;
  v_demo_notifications int := 0;
  v_media int := 0;
  v_direct int := 0;
  v_circles int := 0;
begin
  perform public.demo_assert_local();

  delete from public.notifications n
  where n.user_id = v_uid
    and (
      n.payload ->> 'demo' = 'true'
      -- Notification orpheline : son message n'existe plus (ancienne démo).
      or (
        n.payload ? 'message_id'
        and not exists (
          select 1 from public.messages m
          where m.id::text = n.payload ->> 'message_id'
        )
      )
      or exists (
        select 1
        from public.conversations c
        left join public.circles ci on ci.id = c.circle_id
        where c.id::text = n.payload ->> 'conversation_id'
          and (
            (c.kind = 'circle' and ci.created_by = v_bot)
            or (
              c.kind = 'direct'
              and exists (
                select 1
                from public.conversation_members cm
                join auth.users u on u.id = cm.user_id
                where cm.conversation_id = c.id
                  and u.email like 'demo.%@laviequibouscule.test'
              )
            )
          )
      )
    );
  get diagnostics v_notifications = row_count;

  -- Notifications reçues par les profils de démonstration eux-mêmes.
  delete from public.notifications
  where user_id in (
    select id from auth.users
    where email like 'demo.%@laviequibouscule.test'
  );
  get diagnostics v_demo_notifications = row_count;
  v_notifications := v_notifications + v_demo_notifications;

  -- Conversations privées avec les profils de démonstration.
  delete from public.conversations c
  where c.kind = 'direct'
    and exists (
      select 1 from public.conversation_members cm
      where cm.conversation_id = c.id and cm.user_id = v_uid
    )
    and exists (
      select 1
      from public.conversation_members cm
      join auth.users u on u.id = cm.user_id
      where cm.conversation_id = c.id
        and u.email like 'demo.%@laviequibouscule.test'
    );
  get diagnostics v_direct = row_count;

  -- Messages différés de démonstration (dont le message délivré d'Henri).
  delete from public.legacy_messages
  where author_id in (
    select id from auth.users
    where email like 'demo.%@laviequibouscule.test'
  );

  delete from public.circles where created_by = v_bot;
  get diagnostics v_circles = row_count;

  -- Les médias en dernier : les messages qui les référencent ont été
  -- supprimés avec les cercles et les conversations ci-dessus.
  delete from public.media_assets
  where owner_id = v_uid
    and storage_path like v_uid::text || '/demo/%';
  get diagnostics v_media = row_count;

  -- Données avancées de démonstration.
  delete from public.notifications where payload ->> 'demo_scenario' = 'true';
  delete from public.email_delivery_events where payload ->> 'demo_scenario' = 'true';
  delete from public.continuity_kits where owner_id = v_uid;
  delete from public.trusted_contacts
  where owner_id = v_uid
    and email like 'demo.%@laviequibouscule.test';
  delete from public.subscriptions
  where user_id in (public.demo_user_id(2), public.demo_user_id(3));

  return jsonb_build_object(
    'circles', v_circles,
    'direct_conversations', v_direct,
    'media', v_media,
    'notifications', v_notifications
  );
end;
$$;

-- Génère 5 familles complètes + 2 invitations + contenus, médias,
-- documents, réactions et notifications pour le compte courant.
--
-- p_media : [{path, kind, mime, file_name, size}] déjà envoyés dans Storage.
-- p_texts : [{title, content}] où content est un Delta Quill JSONB.
create or replace function public.demo_seed(
  p_media jsonb default '[]'::jsonb,
  p_texts jsonb default '[]'::jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_email text;
  v_bot uuid := public.demo_user_id(1);

  v_media_item jsonb;
  v_text_item jsonb;
  v_asset_id uuid;
  v_asset_ids uuid[] := '{}';

  v_circle record;
  v_invite record;
  v_circle_id uuid;
  v_martin_id uuid;
  v_conv_id uuid;
  v_doc_id uuid;
  v_doc_ids uuid[];
  v_msg_id uuid;
  v_reply_to uuid;
  v_member uuid;
  v_author uuid;
  v_author_name text;
  v_body text;
  v_bodies text[];

  v_i int;
  v_j int;
  v_messages int := 0;
  v_documents int := 0;
  v_notifications int := 0;
  v_invitations int := 0;
  v_circles_created int := 0;

  v_media_count int;
  v_photo_ids uuid[] := '{}';
  v_video_ids uuid[] := '{}';
  v_photo_count int;
  v_doc_count int;
  v_album_id uuid;
  v_memory_id uuid;
  v_albums int := 0;
  v_memories int := 0;
begin
  perform public.demo_assert_local();
  -- La démo locale peut créer du contenu même pour un compte gratuit.
  perform set_config('app.bypass_premium', 'on', true);
  perform public.demo_purge();
  perform public.demo_ensure_users();

  select email into v_email from auth.users where id = v_uid;

  -- ---------- Médias déjà envoyés dans Storage ----------
  for v_media_item in select * from jsonb_array_elements(coalesce(p_media, '[]'::jsonb))
  loop
    insert into public.media_assets (
      owner_id, storage_path, kind, mime_type, size_bytes, file_name
    ) values (
      v_uid,
      v_media_item ->> 'path',
      coalesce(v_media_item ->> 'kind', 'file'),
      coalesce(v_media_item ->> 'mime', 'application/octet-stream'),
      coalesce((v_media_item ->> 'size')::bigint, 0),
      coalesce(v_media_item ->> 'file_name', 'fichier')
    )
    returning id into v_asset_id;
    v_asset_ids := array_append(v_asset_ids, v_asset_id);
    if coalesce(v_media_item ->> 'kind', '') = 'video' then
      v_video_ids := array_append(v_video_ids, v_asset_id);
    else
      v_photo_ids := array_append(v_photo_ids, v_asset_id);
    end if;
  end loop;
  v_media_count := coalesce(array_length(v_asset_ids, 1), 0);
  v_photo_count := coalesce(array_length(v_photo_ids, 1), 0);

  v_bodies := array[
    'Bonjour à tous, heureux de vous retrouver ici !',
    'Qui se souvient de la recette du gâteau du dimanche ?',
    'J''ai retrouvé cette photo, elle date de l''été dernier.',
    'Merci pour ce partage, ça me touche beaucoup.',
    'Je vous embrasse, à très vite.',
    'Le document de famille est en ligne, n''hésitez pas à le compléter.',
    'Quelqu''un a des nouvelles de tante Jeanne ?',
    'Bonne semaine à tous !'
  ];

  -- ---------- 5 familles complètes ----------
  for v_circle in
    select * from (values
      (1, 'Famille Martin',       'owner',  array[2,3,12,4,13]::int[],  array[0,1]::int[],  array[0,10]::int[]),
      (2, 'Les Dupont',           'admin',  array[4,5]::int[],          array[2,3]::int[],  array[1,5]::int[]),
      (3, 'Cousins de Bretagne',  'member', array[6,7,8]::int[],        array[4,5]::int[],  array[2,11]::int[]),
      (4, 'La tribu des vacances','admin',  array[9,10]::int[],         array[6,7]::int[],  array[3,10]::int[]),
      (5, 'Famille élargie',      'member', array[2,4,6,8,10]::int[],   array[8,9]::int[],  array[8,9]::int[]),
      (6, 'Les Martin de Bretagne','member', array[12,2]::int[],         array[0,1]::int[],  array[0,1]::int[]),
      (7, 'Noël chez mamie',      'member', array[3,12,4]::int[],       array[2,3]::int[],  array[4,5]::int[])
    ) as t(idx, name, my_role, member_idxs, text_idxs, media_idxs)
  loop
    insert into public.circles (name, created_by)
    values (v_circle.name, v_bot)
    returning id into v_circle_id;
    v_circles_created := v_circles_created + 1;

    insert into public.circle_members (circle_id, user_id, role)
    values (v_circle_id, v_uid, v_circle.my_role)
    on conflict (circle_id, user_id) do update set role = excluded.role;

    for v_i in 1..array_length(v_circle.member_idxs, 1) loop
      v_member := public.demo_user_id(v_circle.member_idxs[v_i]);
      insert into public.circle_members (circle_id, user_id, role)
      values (
        v_circle_id,
        v_member,
        case
          when v_i = 1 then 'admin'
          when v_i = array_length(v_circle.member_idxs, 1) then 'guest'
          else 'member'
        end
      )
      on conflict (circle_id, user_id) do nothing;
    end loop;

    insert into public.conversations (kind, circle_id, created_by, title)
    values ('circle', v_circle_id, v_bot, v_circle.name)
    returning id into v_conv_id;

    -- Documents du cercle (textes fournis par l'application).
    v_doc_ids := '{}';
    for v_i in 1..array_length(v_circle.text_idxs, 1) loop
      v_text_item := p_texts -> v_circle.text_idxs[v_i];
      if v_text_item is not null then
        insert into public.documents (circle_id, title, content, created_by)
        values (
          v_circle_id,
          coalesce(v_text_item ->> 'title', 'Sans titre'),
          coalesce(
            v_text_item -> 'content',
            '{"ops":[{"insert":"\n"}]}'::jsonb
          ),
          public.demo_user_id(v_circle.member_idxs[1])
        )
        returning id into v_doc_id;
        v_doc_ids := array_append(v_doc_ids, v_doc_id);
        v_documents := v_documents + 1;
      end if;
    end loop;
    v_doc_count := coalesce(array_length(v_doc_ids, 1), 0);

    -- Album de démonstration + quelques médias.
    insert into public.albums (circle_id, title, description, created_by)
    values (
      v_circle_id,
      'Souvenirs de ' || v_circle.name,
      'Photos et vidéos partagées dans le cercle.',
      public.demo_user_id(v_circle.member_idxs[1])
    )
    returning id into v_album_id;
    v_albums := v_albums + 1;

    if v_media_count > 0 then
      for v_i in 1..least(2, v_media_count) loop
        insert into public.album_items (album_id, media_asset_id, added_by)
        values (
          v_album_id,
          v_asset_ids[1 + ((v_i + v_circle.idx) % v_media_count)],
          v_uid
        )
        on conflict do nothing;
      end loop;
    end if;

    -- Un favori et un commentaire sur l'album.
    insert into public.album_favorites (album_id, user_id)
    values (v_album_id, v_uid)
    on conflict do nothing;
    insert into public.album_comments (album_id, author_id, body)
    values (
      v_album_id,
      public.demo_user_id(v_circle.member_idxs[1]),
      'Merci pour ces souvenirs, ils sont magnifiques !'
    );

    -- Deux souvenirs datés dans « Notre histoire ».
    -- La famille Martin a ses cinq souvenirs scriptés plus bas.
    if v_circle.idx <> 1 then
    for v_i in 1..2 loop
      insert into public.memories (
        circle_id, title, story, memory_date, media_asset_id, created_by
      ) values (
        v_circle_id,
        case v_i
          when 1 then 'Les étés chez mamie'
          else 'Le grand repas de famille'
        end,
        case v_i
          when 1 then 'Les rires, les tartes et les photos au jardin. Un souvenir que tout le monde raconte encore.'
          else 'Tout le monde était là, autour de la grande table. On a ressorti les albums et les vieilles histoires.'
        end,
        current_date - ((v_circle.idx * 40 + v_i * 15) * interval '1 day'),
        case
          when v_media_count > 0
            then v_asset_ids[1 + ((v_i + v_circle.idx) % v_media_count)]
          else null
        end,
        v_uid
      )
      returning id into v_memory_id;
      v_memories := v_memories + 1;
      -- Un favori et un commentaire pour animer la timeline.
      insert into public.memory_favorites (memory_id, user_id)
      values (v_memory_id, v_uid)
      on conflict do nothing;
      insert into public.memory_comments (memory_id, author_id, body)
      values (
        v_memory_id,
        public.demo_user_id(v_circle.member_idxs[1]),
        'Quel beau souvenir, merci pour le partage !'
      );
    end loop;
    end if;

    -- Messages : texte, un média, un document partagé, réactions.
    for v_i in 1..8 loop
      v_member := public.demo_user_id(
        v_circle.member_idxs[
          1 + ((v_i + v_circle.idx) % array_length(v_circle.member_idxs, 1))
        ]
      );
      v_author := case when v_i % 4 = 0 then v_uid else v_member end;
      v_body := v_bodies[v_i];

      if v_i = 3 and v_media_count > 0 then
        v_asset_id := v_asset_ids[
          1 + ((v_i + v_circle.idx) % v_media_count)
        ];
        insert into public.messages (
          conversation_id, author_id, kind, body, media_asset_id, created_at
        ) values (
          v_conv_id, v_author, 'media', v_body, v_asset_id,
          now() - ((v_circle.idx * 24 + (9 - v_i) * 3) * interval '1 hour')
        )
        returning id into v_msg_id;
      elsif v_i = 6 and v_doc_count > 0 then
        v_doc_id := v_doc_ids[
          1 + ((v_i + v_circle.idx) % v_doc_count)
        ];
        insert into public.messages (
          conversation_id, author_id, kind, document_id, created_at
        ) values (
          v_conv_id, v_author, 'document', v_doc_id,
          now() - ((v_circle.idx * 24 + (9 - v_i) * 3) * interval '1 hour')
        )
        returning id into v_msg_id;
      else
        insert into public.messages (
          conversation_id, author_id, kind, body, created_at
        ) values (
          v_conv_id, v_author, 'text', v_body,
          now() - ((v_circle.idx * 24 + (9 - v_i) * 3) * interval '1 hour')
        )
        returning id into v_msg_id;
      end if;
      v_messages := v_messages + 1;

      -- Une seule réaction par utilisateur et par message (D-43).
      if v_i % 3 = 0 then
        insert into public.message_reactions (message_id, user_id, emoji)
        values (v_msg_id, v_uid, '❤️')
        on conflict (message_id, user_id) do nothing;
      end if;
      if v_i % 2 = 0 then
        insert into public.message_reactions (message_id, user_id, emoji)
        values (
          v_msg_id,
          public.demo_user_id(v_circle.member_idxs[1]),
          '👍'
        )
        on conflict (message_id, user_id) do nothing;
      end if;

      -- Notifications sur les premières familles.
      if v_circle.idx <= 3 and v_i in (3, 6) then
        select display_name into v_author_name
        from public.profiles where id = v_author;

        insert into public.notifications (
          user_id, type, title, body, payload, created_at
        ) values (
          v_uid,
          case when v_i = 6 then 'document' else 'message' end,
          coalesce(v_author_name, 'Un proche'),
          v_body,
          jsonb_build_object(
            'demo', true,
            'conversation_id', v_conv_id,
            'message_id', v_msg_id,
            'circle_name', v_circle.name
          ),
          now() - ((v_circle.idx + (9 - v_i)) * interval '1 hour')
        );
        v_notifications := v_notifications + 1;
      end if;
    end loop;

    -- ---------- Histoire phare : la famille Martin ----------
    -- Un fil émotionnel sur trois générations, avec photos, vidéo,
    -- réactions et réponses. C'est la vitrine du mode démonstration.
    if v_circle.idx = 1 then
      v_reply_to := null;

      insert into public.messages (conversation_id, author_id, kind, body, created_at)
      values (
        v_conv_id, public.demo_user_id(12), 'text',
        'Ce matin, j''ai retrouvé une photo de papy Henri dans le tiroir de la cuisine. Il avait ce sourire quand il préparait le café.',
        now() - interval '5 hours'
      ) returning id into v_msg_id;
      v_reply_to := v_msg_id;

      insert into public.messages (conversation_id, author_id, kind, body, reply_to_id, created_at)
      values (
        v_conv_id, public.demo_user_id(2), 'text',
        'Oh… celle avec son vieux pull bleu ? Je l''aimais tellement.',
        v_reply_to, now() - interval '4 hours 50 minutes'
      ) returning id into v_msg_id;
      insert into public.message_reactions (message_id, user_id, emoji)
      values (v_msg_id, public.demo_user_id(12), '❤️')
      on conflict do nothing;

      insert into public.messages (conversation_id, author_id, kind, body, created_at)
      values (
        v_conv_id, public.demo_user_id(12), 'text',
        'Oui. J''ai eu un pincement au cœur. On pourrait la mettre dans l''album « Les étés chez mamie » ?',
        now() - interval '4 hours 40 minutes'
      ) returning id into v_msg_id;

      insert into public.messages (conversation_id, author_id, kind, body, media_asset_id, created_at)
      values (
        v_conv_id, public.demo_user_id(2),
        case when coalesce(array_length(v_photo_ids, 1), 0) > 0 then 'media' else 'text' end,
        'Déjà fait. J''ai ajouté la photo de l''album de famille.',
        case when coalesce(array_length(v_photo_ids, 1), 0) > 0 then v_photo_ids[1] else null end,
        now() - interval '4 hours 30 minutes'
      ) returning id into v_msg_id;
      insert into public.message_reactions (message_id, user_id, emoji)
      values (v_msg_id, public.demo_user_id(12), '🥲')
      on conflict do nothing;

      insert into public.messages (conversation_id, author_id, kind, body, created_at)
      values (
        v_conv_id, public.demo_user_id(3), 'text',
        'Vous vous souvenez de la tarte aux pommes ? Il disait toujours qu''il en avait fait une « pour la route ».',
        now() - interval '4 hours 20 minutes'
      ) returning id into v_msg_id;

      insert into public.messages (conversation_id, author_id, kind, body, created_at)
      values (
        v_conv_id, public.demo_user_id(4), 'text',
        'Il en faisait trois. Une pour la route, une pour le retour, et une pour le chien.',
        now() - interval '4 hours 10 minutes'
      ) returning id into v_msg_id;
      insert into public.message_reactions (message_id, user_id, emoji)
      values (v_msg_id, public.demo_user_id(3), '😂')
      on conflict do nothing;
      insert into public.message_reactions (message_id, user_id, emoji)
      values (v_msg_id, public.demo_user_id(12), '😂')
      on conflict do nothing;

      insert into public.messages (conversation_id, author_id, kind, body, created_at)
      values (
        v_conv_id, public.demo_user_id(2), 'text',
        'Je propose qu''on refasse sa tarte dimanche. Emma, tu viens avec les enfants ?',
        now() - interval '3 hours'
      ) returning id into v_msg_id;

      insert into public.messages (conversation_id, author_id, kind, body, created_at)
      values (
        v_conv_id, public.demo_user_id(12), 'text',
        'Oui. Et je lirai la lettre qu''il m''a laissée. C''est encore difficile, mais ça me fait du bien.',
        now() - interval '2 hours 45 minutes'
      ) returning id into v_msg_id;
      insert into public.message_reactions (message_id, user_id, emoji)
      values (v_msg_id, public.demo_user_id(2), '🙏')
      on conflict do nothing;
      insert into public.message_reactions (message_id, user_id, emoji)
      values (v_msg_id, public.demo_user_id(3), '❤️')
      on conflict do nothing;

      insert into public.messages (conversation_id, author_id, kind, body, created_at)
      values (
        v_conv_id, public.demo_user_id(4), 'text',
        'On ne le perd pas tant qu''on en parle. Il serait fier de vous voir réunis.',
        now() - interval '2 hours 30 minutes'
      ) returning id into v_msg_id;

      insert into public.messages (conversation_id, author_id, kind, body, media_asset_id, created_at)
      values (
        v_conv_id, public.demo_user_id(12),
        case when coalesce(array_length(v_video_ids, 1), 0) > 0 then 'media' else 'text' end,
        'La vidéo du dernier Noël. On entend encore son rire au fond.',
        case when coalesce(array_length(v_video_ids, 1), 0) > 0 then v_video_ids[1] else null end,
        now() - interval '2 hours'
      ) returning id into v_msg_id;
      insert into public.message_reactions (message_id, user_id, emoji)
      values (v_msg_id, public.demo_user_id(2), '❤️')
      on conflict do nothing;

      v_messages := v_messages + 11;
      v_notifications := v_notifications + 1;
      insert into public.notifications (user_id, type, title, body, payload, created_at)
      values (
        v_uid, 'message', 'Emma Martin',
        'La vidéo du dernier Noël. On entend encore son rire au fond.',
        jsonb_build_object('demo', true, 'conversation_id', v_conv_id,
          'message_id', v_msg_id, 'circle_name', v_circle.name),
        now() - interval '2 hours'
      );
    end if;

    -- Une conversation privée de démonstration avec deux profils.
    if v_circle.idx in (1, 2) then
      v_member := public.demo_user_id(v_circle.member_idxs[1]);
      v_conv_id := public.get_or_create_direct_conversation(v_member);

      for v_i in 1..3 loop
        v_author := case when v_i % 2 = 0 then v_uid else v_member end;
        insert into public.messages (
          conversation_id, author_id, kind, body, created_at
        ) values (
          v_conv_id,
          v_author,
          'text',
          case v_i
            when 1 then 'Salut ! Tu as vu les nouvelles photos du cercle ?'
            when 2 then 'Oui, elles sont magnifiques. Merci pour le partage !'
            else 'À très vite autour d''un café.'
          end,
          now() - ((v_circle.idx * 24 + (4 - v_i) * 5) * interval '1 hour')
        );
        v_messages := v_messages + 1;
      end loop;
    end if;
  end loop;

  -- ---------- La famille Martin : albums, histoire, documents ----------
  select id into v_martin_id
  from public.circles
  where name = 'Famille Martin' and created_by = v_bot
  limit 1;

  if v_martin_id is not null then
    -- Deux albums supplémentaires, avec photos et vidéos.
    for v_i in 1..2 loop
      insert into public.albums (circle_id, title, description, created_by)
      values (
        v_martin_id,
        case v_i when 1 then 'Les étés chez mamie' else 'Le mariage de Camille' end,
        case v_i
          when 1 then 'Le jardin, les tartes, les rires. Les photos que l''on ressort chaque été.'
          else 'Un grand jour, toute la famille réunie autour de Camille et Paul.'
        end,
        public.demo_user_id(2)
      ) returning id into v_album_id;
      v_albums := v_albums + 1;

      if v_photo_count > 0 then
        for v_j in 1..least(4, v_photo_count) loop
          insert into public.album_items (album_id, media_asset_id, added_by)
          values (
            v_album_id,
            v_photo_ids[1 + ((v_j + v_i) % v_photo_count)],
            public.demo_user_id(2)
          )
          on conflict do nothing;
        end loop;
      end if;

      insert into public.album_comments (album_id, author_id, body)
      values (
        v_album_id,
        public.demo_user_id(12),
        case v_i
          when 1 then 'La photo de papy Henri avec son pull bleu est dans cet album. ❤️'
          else 'Je me souviens de la robe de Camille, et du discours de Paul.'
        end
      );
    end loop;

    -- Cinq souvenirs qui racontent trois générations.
    for v_i in 1..5 loop
      insert into public.memories (
        circle_id, title, story, memory_date, media_asset_id, created_by
      ) values (
        v_martin_id,
        case v_i
          when 1 then 'Le premier café de papy Henri'
          when 2 then 'Les étés au jardin'
          when 3 then 'La tarte « pour la route »'
          when 4 then 'Le mariage de Camille et Paul'
          else 'Le Noël où tout le monde était là'
        end,
        case v_i
          when 1 then 'Henri se levait avant tout le monde. Il préparait le café, ouvrait la fenêtre et regardait le jardin. « Le jour est à nous », disait-il.'
          when 2 then 'Les enfants couraient entre les tomates et les framboisiers. Mamie Jeanne sortait les tartes, et personne ne pensait à l''heure.'
          when 3 then 'Il en faisait toujours trois : une pour la route, une pour le retour, et une pour le chien. On riait avant même de la goûter.'
          when 4 then 'Camille et Paul se sont dit oui sous le grand chêne. Henri a pleuré en cachette, puis il a dansé jusqu''au bout de la nuit.'
          else 'La table était trop petite, alors on a ajouté une table dans le couloir. Personne ne s''est plaint. On a chanté jusqu''à minuit.'
        end,
        case v_i
          when 1 then date '1978-05-14'
          when 2 then date '1998-07-21'
          when 3 then date '2004-10-03'
          when 4 then date '2019-06-15'
          else date '2024-12-24'
        end,
        case when v_photo_count > 0
          then v_photo_ids[1 + (v_i % v_photo_count)] else null end,
        public.demo_user_id(2)
      ) returning id into v_memory_id;
      v_memories := v_memories + 1;

      insert into public.memory_favorites (memory_id, user_id)
      values (v_memory_id, public.demo_user_id(12))
      on conflict do nothing;
      insert into public.memory_comments (memory_id, author_id, body)
      values (
        v_memory_id,
        public.demo_user_id(12),
        'Merci de garder ces histoires. C''est notre mémoire à tous.'
      );
    end loop;

    -- Deux documents phares.
    insert into public.documents (circle_id, title, content, created_by)
    values (
      v_martin_id,
      'La tarte aux pommes de papy Henri',
      jsonb_build_object('ops', jsonb_build_array(
        jsonb_build_object('insert', 'La tarte « pour la route »'),
        jsonb_build_object('insert', E'\n', 'attributes', jsonb_build_object('header', 1)),
        jsonb_build_object('insert', 'Ingrédients : 4 pommes, une pâte, un peu de cannelle, et beaucoup de patience.'),
        jsonb_build_object('insert', E'\n'),
        jsonb_build_object('insert', 'Henri la préparait le dimanche, avant que tout le monde se lève.')
      )),
      public.demo_user_id(2)
    );

    insert into public.documents (circle_id, title, content, created_by)
    values (
      v_martin_id,
      'Le livre de famille',
      jsonb_build_object('ops', jsonb_build_array(
        jsonb_build_object('insert', 'Ce que nous voulons transmettre'),
        jsonb_build_object('insert', E'\n', 'attributes', jsonb_build_object('header', 1)),
        jsonb_build_object('insert', 'Les recettes, les photos, les mots de Henri, et la façon dont on raconte nos étés.'),
        jsonb_build_object('insert', E'\n'),
        jsonb_build_object('insert', 'À compléter par chacun, au fil des saisons.')
      )),
      public.demo_user_id(3)
    );

    -- Message délivré : Henri a écrit à Emma avant de partir.
    -- La clé Vault est fixe pour que l'enveloppe AES-GCM de démo soit lisible.
    delete from vault.secrets
    where name = 'legacy_key_' || public.demo_user_id(13)::text;
    perform vault.create_secret(
      'MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=',
      'legacy_key_' || public.demo_user_id(13)::text,
      'Clé de démonstration — Henri Martin'
    );

    insert into public.legacy_messages (
      id, author_id, circle_id, title, content_envelope,
      delivery_mode, delivery_date, status, sealed_at, released_at
    ) values (
      'e1000000-0000-4000-8000-000000000001',
      public.demo_user_id(13),
      v_martin_id,
      'Pour Emma, le jour venu',
      $env${"v":1,"alg":"AES-GCM","nonce":"JorIZpl0XPJHKPUP","cipher":"ySIuyCidcv3EY8WL3I3izgpSw2dHmPJkmDRvnzwt84qgoc6T1tuU1qzDcQk005mM/EilSsXTJQCItSL8CRYi1dmizvEhb7Rv31ZyFqUtN4czMXD116bM4D3oxjeYq+eqs50+knPGjTasOZDIsTvWaYI2/1LJIHptdbEtRAX/Wt5wIQChkE6egEzFuX1BPwygVHHo961DeaeSuYRdxWPzgsufY/eL/GFLB66lMOvBCxUtWdRozecraRg6JLhA5YdTN8DEt3cXWalI6Mz/2MJyizXaGzRf1UbttgsswHqG+d9Z2p+PtNDjUUHYE5SWySc3IAlQNYbhusXv6PDqkvrX6ZBlhY2K","mac":"ZL7V4sbqxhBq93i7AGDecQ=="}$env$::jsonb,
      'on_death',
      current_date - 1,
      'released',
      now() - interval '2 years',
      now() - interval '1 day'
    );

    insert into public.legacy_recipients (
      message_id, user_id, release_order, delivery_status,
      notified_at, delivered_at
    ) values
      ('e1000000-0000-4000-8000-000000000001', public.demo_user_id(12), 1, 'delivered', now() - interval '1 day', now() - interval '1 day'),
      ('e1000000-0000-4000-8000-000000000001', public.demo_user_id(2), 2, 'delivered', now() - interval '1 day', now() - interval '1 day'),
      ('e1000000-0000-4000-8000-000000000001', public.demo_user_id(3), 3, 'delivered', now() - interval '1 day', now() - interval '1 day')
    on conflict do nothing;

    v_notifications := v_notifications + 1;
    insert into public.notifications (user_id, type, title, body, payload, created_at)
    values (
      v_uid, 'legacy_released', 'Un message pour vous',
      'Henri Martin vous a laissé un message. Il est dans « Messages reçus ».',
      jsonb_build_object('demo', true, 'message_id', 'e1000000-0000-4000-8000-000000000001'),
      now() - interval '1 day'
    );
  end if;

  -- ---------- 2 invitations en attente ----------
  for v_invite in
    select * from (values
      (1, 'Famille Moreau',        array[6,7]::int[]),
      (2, 'Les amis de toujours',  array[8,9,10,11]::int[])
    ) as t(idx, name, member_idxs)
  loop
    insert into public.circles (name, created_by)
    values (v_invite.name, v_bot)
    returning id into v_circle_id;

    for v_i in 1..array_length(v_invite.member_idxs, 1) loop
      insert into public.circle_members (circle_id, user_id, role)
      values (
        v_circle_id,
        public.demo_user_id(v_invite.member_idxs[v_i]),
        case when v_i = 1 then 'owner' else 'member' end
      )
      on conflict (circle_id, user_id) do nothing;
    end loop;

    insert into public.invitations (
      circle_id, email, role, invited_by, status, expires_at
    ) values (
      v_circle_id, v_email, 'member', v_bot, 'pending',
      now() + interval '14 days'
    );
    v_invitations := v_invitations + 1;

    insert into public.notifications (
      user_id, type, title, body, payload, created_at
    ) values (
      v_uid,
      'invitation',
      'Nouvelle invitation',
      'Vous avez été invité à rejoindre « ' || v_invite.name || ' ».',
      jsonb_build_object(
        'demo', true,
        'circle_name', v_invite.name
      ),
      now() - (v_invite.idx * interval '2 hours')
    );
    v_notifications := v_notifications + 1;
  end loop;

  -- Les inserts de messages déclenchent `notify_new_message`. On supprime
  -- ces notifications automatiques liées aux conversations de démonstration
  -- pour ne garder que les notifications explicites (payload demo=true).
  delete from public.notifications n
  using public.conversations c
  left join public.circles ci on ci.id = c.circle_id
  where n.user_id = v_uid
    and c.id::text = n.payload ->> 'conversation_id'
    and coalesce(n.payload ->> 'demo', 'false') <> 'true'
    and (
      (c.kind = 'circle' and ci.created_by = v_bot)
      or (
        c.kind = 'direct'
        and exists (
          select 1
          from public.conversation_members cm
          join auth.users u on u.id = cm.user_id
          where cm.conversation_id = c.id
            and u.email like 'demo.%@laviequibouscule.test'
        )
      )
    );

  -- ---------- Scénarios avancés ----------
  insert into public.subscriptions (
    user_id, status, plan, current_period_end, commitment_end
  ) values
    (public.demo_user_id(2), 'trialing', 'premium',
     now() + interval '15 days', now() + interval '1 year 15 days'),
    (public.demo_user_id(3), 'active', 'premium',
     now() + interval '1 month', now() + interval '1 year')
  on conflict (user_id) do update set
    status = excluded.status,
    plan = excluded.plan,
    current_period_end = excluded.current_period_end,
    commitment_end = excluded.commitment_end,
    updated_at = now();

  insert into public.trusted_contacts (
    owner_id, contact_user_id, display_name, email,
    kit_share, status, accepted_at, active
  ) values
    (v_uid, public.demo_user_id(2), 'Camille Martin',
     'demo.camille@laviequibouscule.test', 'a', 'accepted', now(), true),
    (v_uid, public.demo_user_id(3), 'Paul Martin',
     'demo.paul@laviequibouscule.test', 'b', 'accepted', now(), true)
  on conflict (owner_id, kit_share) do update set
    contact_user_id = excluded.contact_user_id,
    display_name = excluded.display_name,
    email = excluded.email,
    status = 'accepted',
    accepted_at = now(),
    active = true;

  if not exists (
    select 1 from public.continuity_kits
    where owner_id = v_uid and status = 'active'
  ) then
    insert into public.continuity_kits (
      owner_id, version, status, contact_a_id, contact_b_id
    )
    select v_uid, 1, 'active', a.id, b.id
    from public.trusted_contacts a
    join public.trusted_contacts b
      on b.owner_id = a.owner_id and b.kit_share = 'b'
    where a.owner_id = v_uid and a.kit_share = 'a';
  end if;

  insert into public.notifications (user_id, type, title, body, payload)
  values
    (v_uid, 'legacy_message', 'Démo — message libéré',
     'Un message de démonstration vient d’être libéré.',
     '{"demo_scenario":true}'::jsonb),
    (v_uid, 'legacy_activity_30', 'Démo — rappel 30 jours',
     'Cela fait 30 jours sans connexion (scénario de démonstration).',
     '{"demo_scenario":true}'::jsonb),
    (v_uid, 'legacy_kit_test_due', 'Démo — test du kit',
     'Le kit de continuité doit être testé (scénario de démonstration).',
     '{"demo_scenario":true}'::jsonb),
    (v_uid, 'email_delivery_issue', 'Démo — rebond e-mail',
     'Un e-mail de démonstration a rebondi.',
     '{"demo_scenario":true}'::jsonb);

  insert into public.email_delivery_events (
    event_type, email_id, recipient, subject, occurred_at, payload
  ) values
    ('email.delivered', 'demo_delivered', v_email,
     'Démo — message libéré', now(), '{"demo_scenario":true}'::jsonb),
    ('email.bounced', 'demo_bounced', 'invalide@example.test',
     'Démo — rebond', now(), '{"demo_scenario":true}'::jsonb),
    ('email.complained', 'demo_complained', 'plainte@example.test',
     'Démo — plainte', now(), '{"demo_scenario":true}'::jsonb);

  perform set_config('app.bypass_premium', 'off', true);

  return jsonb_build_object(
    'circles', v_circles_created,
    'messages', v_messages,
    'documents', v_documents,
    'albums', v_albums,
    'memories', v_memories,
    'media', v_media_count,
    'invitations', v_invitations,
    'notifications', v_notifications
  );
end;
$$;

revoke all on function public.demo_seed(jsonb, jsonb) from public;
grant execute on function public.demo_seed(jsonb, jsonb) to authenticated;

revoke all on function public.demo_purge() from public;
grant execute on function public.demo_purge() to authenticated;

revoke all on function public.demo_ensure_users() from public, anon, authenticated;
revoke all on function public.demo_user_id(int) from public;
revoke all on function public.demo_assert_local() from public;

-- Compte administrateur local demandé pour la recette.
-- ⚠️ LOCAL UNIQUEMENT : ne jamais charger ce seed en production.
create or replace function public.demo_ensure_admin()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid := 'a0000000-0000-4000-8000-000000000001';
  v_email text := 'admin@laviequibouscule.fr';
begin
  if current_user not in ('postgres', 'supabase_admin') then
    perform public.demo_assert_local();
  end if;
  insert into auth.users (
    id, instance_id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at, is_sso_user, is_anonymous,
    confirmation_token, recovery_token, email_change_token_new,
    email_change, email_change_token_current, phone_change,
    phone_change_token, reauthentication_token
  ) values (
    v_id, '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', v_email,
    extensions.crypt('@dmin123', extensions.gen_salt('bf')),
    now(), '{"provider":"email","providers":["email"]}'::jsonb,
    jsonb_build_object('display_name', 'Admin La Vie Qui Bouscule'),
    now(), now(), false, false, '', '', '', '', '', '', '', ''
  )
  on conflict (id) do update set
    email = excluded.email,
    encrypted_password = excluded.encrypted_password,
    email_confirmed_at = coalesce(auth.users.email_confirmed_at, now()),
    updated_at = now();

  insert into public.profiles (id, display_name, is_admin)
  values (v_id, 'Admin La Vie Qui Bouscule', true)
  on conflict (id) do update set
    display_name = excluded.display_name,
    is_admin = true;

  insert into auth.identities (
    provider_id, user_id, identity_data, provider,
    last_sign_in_at, created_at, updated_at
  ) values (
    v_id::text, v_id,
    jsonb_build_object(
      'sub', v_id::text, 'email', v_email,
      'email_verified', true, 'phone_verified', false
    ),
    'email', now(), now(), now()
  )
  on conflict do nothing;
end;
$$;

revoke all on function public.demo_ensure_admin() from public, anon, authenticated;

-- Comptes de recette demandés : Admin, Ludovic, Aurore.
-- ⚠️ LOCAL UNIQUEMENT.
create or replace function public.demo_ensure_accounts()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user record;
begin
  if current_user not in ('postgres', 'supabase_admin') then
    perform public.demo_assert_local();
  end if;
  for v_user in
    select * from (values
      ('a0000000-0000-4000-8000-000000000001'::uuid,
       'admin@laviequibouscule.fr', 'LAvIEQuibouscUk-*e²972',
       'Admin La Vie Qui Bouscule', true),
      ('a0000000-0000-4000-8000-000000000002'::uuid,
       'ludovic@local.fr', 'Test1234!', 'Ludovic', false),
      ('a0000000-0000-4000-8000-000000000003'::uuid,
       'aurore@local.fr', ',Vgd5e~PV*tG38{6)', 'Aurore', false)
    ) as t(id, email, password, display_name, is_admin)
  loop
    insert into auth.users (
      id, instance_id, aud, role, email, encrypted_password,
      email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
      created_at, updated_at, is_sso_user, is_anonymous,
      confirmation_token, recovery_token, email_change_token_new,
      email_change, email_change_token_current, phone_change,
      phone_change_token, reauthentication_token
    ) values (
      v_user.id, '00000000-0000-0000-0000-000000000000',
      'authenticated', 'authenticated', v_user.email,
      extensions.crypt(v_user.password, extensions.gen_salt('bf')),
      now(), '{"provider":"email","providers":["email"]}'::jsonb,
      jsonb_build_object('display_name', v_user.display_name),
      now(), now(), false, false, '', '', '', '', '', '', '', ''
    )
    on conflict (id) do update set
      email = excluded.email,
      encrypted_password = excluded.encrypted_password,
      email_confirmed_at = coalesce(auth.users.email_confirmed_at, now()),
      updated_at = now();

    insert into public.profiles (id, display_name, is_admin)
    values (v_user.id, v_user.display_name, v_user.is_admin)
    on conflict (id) do update set
      display_name = excluded.display_name,
      is_admin = excluded.is_admin;

    insert into auth.identities (
      provider_id, user_id, identity_data, provider,
      last_sign_in_at, created_at, updated_at
    ) values (
      v_user.id::text, v_user.id,
      jsonb_build_object(
        'sub', v_user.id::text, 'email', v_user.email,
        'email_verified', true, 'phone_verified', false
      ),
      'email', now(), now(), now()
    )
    on conflict do nothing;
  end loop;
end;
$$;

revoke all on function public.demo_ensure_accounts() from public, anon, authenticated;
select public.demo_ensure_accounts();


-- Configuration IA locale de recette (Ollama + Speaches + Kokoro).
update public.app_settings set value = 'true' where key = 'ai_enabled';
update public.app_settings set value = 'ollama' where key = 'ai_provider';
update public.app_settings set value = 'http://ollama:11434' where key = 'ollama_url';
update public.app_settings set value = 'qwen2.5:7b' where key = 'ollama_chat_model';
update public.app_settings
set value = 'http://speaches:8000/v1/audio/transcriptions'
where key = 'whisper_url';
