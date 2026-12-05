-- 164: What Vinster already knows about the wines on a scanned list.
--
-- A long list is cut to a shortlist before the picking step, and the picking
-- step had no idea which wines Vinster could vouch for. This answers, for each
-- list wine, whether its producer is in Vinster's catalogue and the best stored
-- critic score for that producer and vintage — from Vinster's own tables, with
-- no Wine-Searcher calls. Called by scan-start (service role).
--
-- Each producer name is simplified once and stored with an index, so a list of
-- hundreds of wines is a few hundred index look-ups, not a scan of the catalogue.

-- Folded, punctuation-free, without a leading house word: "Domaine Méo-Camuzet"
-- and "Meo Camuzet" both become "meo camuzet". (unaccent is called with its
-- dictionary named, which makes it safe to mark immutable for an index.)
create or replace function public.norm_producer(p text)
returns text
language sql
immutable
parallel safe
set search_path = public
as $$
  select nullif(trim(regexp_replace(
    regexp_replace(lower(public.unaccent('public.unaccent'::regdictionary, coalesce(p, ''))), '[^a-z0-9]+', ' ', 'g'),
    '^\s*(domaine|domaines|dom|chateau|ch|maison|bodegas|bodega|tenuta|azienda agricola|azienda|weingut|cantina|the)\s+', '')), '');
$$;

alter table public.wines_catalog
  add column if not exists producer_norm text generated always as (public.norm_producer(producer)) stored;
create index if not exists wines_catalog_producer_norm_idx on public.wines_catalog (producer_norm);
create index if not exists wines_catalog_producer_norm_trgm_idx on public.wines_catalog using gin (producer_norm public.gin_trgm_ops);

alter table public.wine_vintage_facts
  add column if not exists producer_norm text generated always as (public.norm_producer(producer)) stored;
create index if not exists wine_vintage_facts_producer_vintage_idx on public.wine_vintage_facts (producer_norm, vintage);

-- p_wines: [{ "producer": "...", "name": "...", "vintage": "2019" }, ...]
-- One row back per list wine, in order.
create or replace function public.list_wine_knowledge(p_wines jsonb)
returns table (idx int, known_producer boolean, critic_score int)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  -- A surname on the list ("Thevenet") finds the full name in the catalogue
  -- ("Jean-Paul Thevenet"): whole-word similarity, for names of 6+ letters.
  perform set_config('pg_trgm.word_similarity_threshold', '0.9', true);
  return query
  with list as (
    select (e.ordinality - 1)::int as i,
           public.norm_producer(e.value->>'producer') as producer,
           lower(public.unaccent('public.unaccent'::regdictionary, coalesce(e.value->>'name', e.value->>'wineName', ''))) as wine,
           substring(coalesce(e.value->>'vintage', '') from '(19|20)[0-9]{2}') as vintage
      from jsonb_array_elements(p_wines) with ordinality e
  )
  select l.i,
         l.producer is not null and (
           exists (select 1 from public.wines_catalog c where c.producer_norm = l.producer and coalesce(c.verification_status, '') <> 'implausible')
           or (length(l.producer) >= 6 and exists (select 1 from public.wines_catalog c where l.producer <% c.producer_norm and coalesce(c.verification_status, '') <> 'implausible'))
         ),
         (select max(f.critic_score)::int
            from public.wine_vintage_facts f
           where f.producer_norm = l.producer
             and f.vintage = l.vintage
             and f.critic_score between 50 and 100
             and (f.wine_name is null
                  or l.wine like ('%' || lower(public.unaccent('public.unaccent'::regdictionary, f.wine_name)) || '%')
                  or lower(public.unaccent('public.unaccent'::regdictionary, f.wine_name)) like ('%' || l.wine || '%')))
    from list l
   order by l.i;
end;
$$;

revoke all on function public.list_wine_knowledge(jsonb) from public, anon, authenticated;
grant execute on function public.list_wine_knowledge(jsonb) to service_role;
