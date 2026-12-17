-- 181 — speed sweep (owner, 2026-12-17)
--
-- 1) estimated_value_ws_down: true when a cellar value is a Vinster estimate
--    saved because Wine-Searcher couldn't be asked (outage / suspension). The
--    app treats those as due again after 1 day instead of 30, so a short
--    Wine-Searcher outage doesn't lock a wine out of its real price for a month.
--    Nullable, no default needed: older rows / older builds read as "no".
alter table public.cellar_wines
  add column if not exists estimated_value_ws_down boolean;

-- 2) Short typeahead searches (3 letters or fewer, e.g. "cha", "dom") matched
--    ~9,000 catalogue rows and scored every one — 0.5–1.3s. A plain prefix
--    index on the normalised name lets them read only wines whose name starts
--    with those letters, most-looked-up first.
create index if not exists wines_catalog_display_prefix_idx
  on public.wines_catalog (public.f_unaccent(lower(display)) text_pattern_ops);

-- Same signature and columns as before. Searches of 4+ characters run exactly
-- the query they always did; only 1–3 character searches take the prefix path.
create or replace function public.search_wines_catalog(q text, lim integer default 8)
returns table(producer text, wine_name text, region text, grape text, style text, colour text, ws_wine_id text, ws_wine_name text)
language plpgsql
stable
as $function$
declare
  k text := public.f_unaccent(lower(trim(q)));
begin
  if length(k) <= 3 then
    return query
      select c.producer, c.wine_name, c.region, c.grape, c.style, c.colour, c.ws_wine_id, c.ws_wine_name
      from public.wines_catalog c
      where c.verification_status <> 'implausible'
        and public.f_unaccent(lower(c.display)) like k || '%'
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

-- Keep who can call it as before (create or replace keeps grants; restated
-- for safety).
grant execute on function public.search_wines_catalog(text, integer) to anon, authenticated;
