-- 182 — 3-letter typeahead, properly fast (owner speed sweep, 2026-12-17)
--
-- 181's prefix index still had to fetch and sort every wine starting with
-- common letters ("cha" ≈ 3,000 rows, "dom" more): 0.5–0.9s. This index keeps
-- wines grouped by their first three letters and already in most-looked-up
-- order, so a 3-letter search reads just the top rows. Same results, same order.
create index if not exists wines_catalog_first3_hits_idx
  on public.wines_catalog (left(public.f_unaccent(lower(display)), 3), hit_count desc nulls last, display);

create or replace function public.search_wines_catalog(q text, lim integer default 8)
returns table(producer text, wine_name text, region text, grape text, style text, colour text, ws_wine_id text, ws_wine_name text)
language plpgsql
stable
as $function$
declare
  k text := public.f_unaccent(lower(trim(q)));
begin
  if length(k) = 3 then
    return query
      select c.producer, c.wine_name, c.region, c.grape, c.style, c.colour, c.ws_wine_id, c.ws_wine_name
      from public.wines_catalog c
      where left(public.f_unaccent(lower(c.display)), 3) = k
        and c.verification_status <> 'implausible'
      order by left(public.f_unaccent(lower(c.display)), 3), c.hit_count desc nulls last, c.display
      limit greatest(1, least(lim, 20));
    return;
  end if;

  if length(k) < 3 then
    return query
      select c.producer, c.wine_name, c.region, c.grape, c.style, c.colour, c.ws_wine_id, c.ws_wine_name
      from public.wines_catalog c
      where c.verification_status <> 'implausible'
        and public.f_unaccent(lower(c.display)) ~>=~ k
        and public.f_unaccent(lower(c.display)) ~<~ (k || chr(1114111))
      order by c.hit_count desc nulls last, c.display
      limit greatest(1, least(lim, 20));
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
    limit greatest(1, least(lim, 20));
end;
$function$;
