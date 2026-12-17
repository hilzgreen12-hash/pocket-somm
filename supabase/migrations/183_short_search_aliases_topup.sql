-- 183 — fix a regression from 181/182 (bug check, 2026-12-17)
--
-- The fast 3-letter path only matched names STARTING with the letters, so
-- short aliases ("drc" → Romanée-Conti, ~164 such aliases in match_extra) and
-- words inside a name ("ott" → Domaines Ott, used by wine-candidates) stopped
-- matching. Now the fast first-letters rows come first and, when they don't
-- fill the page, the old match-anywhere search (aliases included) tops it up.
-- Common starts ("cha", "dom") still fill the page from the index alone.
-- An empty query returns nothing, as before 181.
create or replace function public.search_wines_catalog(q text, lim integer default 8)
returns table(producer text, wine_name text, region text, grape text, style text, colour text, ws_wine_id text, ws_wine_name text)
language plpgsql
stable
as $function$
declare
  k text := public.f_unaccent(lower(trim(coalesce(q, ''))));
  cap int := greatest(1, least(lim, 20));
  got int := 0;
begin
  if k = '' then return; end if;

  if length(k) <= 3 then
    if length(k) = 3 then
      return query
        select c.producer, c.wine_name, c.region, c.grape, c.style, c.colour, c.ws_wine_id, c.ws_wine_name
        from public.wines_catalog c
        where left(public.f_unaccent(lower(c.display)), 3) = k
          and c.verification_status <> 'implausible'
        order by left(public.f_unaccent(lower(c.display)), 3), c.hit_count desc nulls last, c.display
        limit cap;
    else
      return query
        select c.producer, c.wine_name, c.region, c.grape, c.style, c.colour, c.ws_wine_id, c.ws_wine_name
        from public.wines_catalog c
        where c.verification_status <> 'implausible'
          and public.f_unaccent(lower(c.display)) ~>=~ k
          and public.f_unaccent(lower(c.display)) ~<~ (k || chr(1114111))
        order by c.hit_count desc nulls last, c.display
        limit cap;
    end if;
    get diagnostics got = row_count;
    if got >= cap then return; end if;

    -- Top up: the old match-anywhere search (name + aliases), skipping rows
    -- the first-letters pass already returned.
    return query
      select c.producer, c.wine_name, c.region, c.grape, c.style, c.colour, c.ws_wine_id, c.ws_wine_name
      from public.wines_catalog c
      where c.verification_status <> 'implausible'
        and public.f_unaccent(lower(c.display || ' ' || coalesce(c.match_extra, ''))) like '%' || k || '%'
        and not (public.f_unaccent(lower(c.display)) ~>=~ k and public.f_unaccent(lower(c.display)) ~<~ (k || chr(1114111)))
      order by
        similarity(public.f_unaccent(lower(c.display)), k) desc,
        c.hit_count desc
      limit cap - got;
    return;
  end if;

  return query
    with toks as (
      select public.f_unaccent(t) as tok
      from regexp_split_to_table(lower(trim(q)), '\s+') as t
      where length(t) > 0
    )
    select c.producer, c.wine_name, c.region, c.grape, c.style, c.colour, c.ws_wine_id, c.ws_wine_name
    from public.wines_catalog c
    where
      c.verification_status <> 'implausible'
      and public.f_unaccent(lower(c.display || ' ' || coalesce(c.match_extra, ''))) like '%' || (select tok from toks limit 1) || '%'
      and not exists (
        select 1 from toks
        where public.f_unaccent(lower(c.display || ' ' || coalesce(c.match_extra, ''))) not like '%' || toks.tok || '%'
      )
    order by
      (public.f_unaccent(lower(c.display)) like public.f_unaccent(lower(trim(q))) || '%') desc,
      similarity(public.f_unaccent(lower(c.display)), public.f_unaccent(lower(trim(q)))) desc,
      c.hit_count desc
    limit cap;
end;
$function$;
