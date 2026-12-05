-- 167: Stored Wine-Searcher scores reach the picking step, and "known" means
-- a checked catalogue entry (includes 166).
--
-- Wine-Searcher's critic scores are saved by every lookup (pricing_cache and
-- wine_facts, keyed "producer name_vintage") but list_wine_knowledge only read
-- wine_vintage_facts, so a wine like Occhipinti SP68 2024 (92 points, looked up
-- this morning) reached the picking step with no score. Rows still awaiting
-- review in the catalogue don't count as known (they stay searchable).
--
-- Also fixes the vintage: substring(... from '(19|20)[0-9]{2}') returns only
-- the bracketed "20", so the stored-score look-up never matched a vintage.

create or replace function public.list_wine_knowledge(p_wines jsonb)
returns table (idx int, known_producer boolean, critic_score int)
language sql
stable
security definer
set search_path = public
as $$
  with list as (
    select (e.ordinality - 1)::int as i,
           public.norm_producer(e.value->>'producer') as producer,
           lower(public.unaccent('public.unaccent'::regdictionary, coalesce(e.value->>'name', e.value->>'wineName', ''))) as wine,
           substring(coalesce(e.value->>'vintage', '') from '(?:19|20)[0-9]{2}') as vintage,
           -- The key Wine-Searcher's results are stored under (see
           -- wine-searcher-proxy cacheName): "producer name", lower case, no
           -- accents, years dropped, single spaces, then _vintage.
           lower(public.unaccent('public.unaccent'::regdictionary, trim(regexp_replace(regexp_replace(
             trim(coalesce(e.value->>'producer', '') || ' ' || coalesce(e.value->>'name', e.value->>'wineName', '')),
             '\m(19|20)[0-9]{2}\M', ' ', 'g'), '\s+', ' ', 'g'))))
             || '_' || coalesce(substring(coalesce(e.value->>'vintage', '') from '(?:19|20)[0-9]{2}'), 'NV') as ws_key
      from jsonb_array_elements(p_wines) with ordinality e
  )
  select l.i,
         l.producer is not null and (
           -- Same name, after folding and dropping a leading house word.
           exists (select 1 from public.wines_catalog c
                    where c.producer_norm = l.producer
                      and coalesce(c.verification_status, '') not in ('implausible', 'needs_review'))
           -- The list gives fewer words ("Thevenet", "Vieux Telegraphe"): a
           -- catalogue producer with the same last word that contains them all.
           or (length(l.producer) >= 6 and exists (
                select 1 from public.wines_catalog c
                 where c.producer_tail = regexp_replace(l.producer, '^.* ', '')
                   and (' ' || c.producer_norm || ' ') like ('% ' || l.producer || ' %')
                   and coalesce(c.verification_status, '') not in ('implausible', 'needs_review')))
         ),
         coalesce(
           -- Wine-Searcher's score for this exact wine and vintage, from an
           -- earlier lookup (a price row for this vintage, or its facts row).
           (select p.critic_score::int from public.pricing_cache p
             where p.wine_key = l.ws_key and p.price_scope = 'vintage' and p.critic_score between 50 and 100),
           (select w.critic_score::int from public.wine_facts w
             where w.wine_key = l.ws_key and l.vintage is not null and w.critic_score between 50 and 100),
         (select max(f.critic_score)::int
            from public.wine_vintage_facts f
           where f.producer_norm = l.producer
             and f.vintage = l.vintage
             and f.critic_score between 50 and 100
             and (f.wine_name is null
                  or l.wine like ('%' || lower(public.unaccent('public.unaccent'::regdictionary, f.wine_name)) || '%')
                  or lower(public.unaccent('public.unaccent'::regdictionary, f.wine_name)) like ('%' || l.wine || '%'))))
    from list l
   order by l.i;
$$;

revoke all on function public.list_wine_knowledge(jsonb) from public, anon, authenticated;
grant execute on function public.list_wine_knowledge(jsonb) to service_role;
