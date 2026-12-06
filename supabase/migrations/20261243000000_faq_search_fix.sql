-- Recherche FAQ plus tolérante : tous les mots en OR, classés par pertinence.
create or replace function public.search_faq(p_query text, p_limit int default 4)
returns jsonb
language plpgsql security definer stable set search_path = public
as $$
declare
  v_tsquery tsquery;
  v_result jsonb;
begin
  if p_query is null or length(trim(p_query)) < 2 then
    return '[]'::jsonb;
  end if;

  v_tsquery := to_tsquery(
    'french',
    array_to_string(
      tsvector_to_array(to_tsvector('french', p_query)),
      ' | '
    )
  );

  if v_tsquery is null then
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
             v_tsquery
           ) as rank
    from public.faq_entries
    where to_tsvector('french', question || ' ' || answer || ' ' || keywords)
          @@ v_tsquery
    order by rank desc
    limit greatest(1, least(p_limit, 8))
  ) s;

  return v_result;
end;
$$;
