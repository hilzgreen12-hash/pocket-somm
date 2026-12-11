-- "Other wines from this producer" still took 1–3 s for producers named with a
-- common word ("Domaine René Engel": 8,793 candidate rows share "domaine"
-- trigrams, each scored for similarity). The producer-range function keeps only
-- rows scoring >= 0.4 anyway, so the database now stops at 0.4 too (Postgres's
-- default is 0.3). Owner-approved 2026-12-11 (protected lookup).
-- Dry run, 12 producers: identical kept wines; René Engel 981 → 51 ms,
-- Vega Sicilia 316 → 11 ms, Haut-Brion 278 → 19 ms.
--
-- Supabase refuses "set pg_trgm.similarity_threshold" on a function definition
-- (42501), so the function sets it for its own transaction instead, after a
-- similarity() call has loaded pg_trgm (an unloaded placeholder can't be set).
create or replace function public.catalog_producer_wines(p text, lim integer default 40)
 returns table(producer text, wine_name text, region text, sim real)
 language plpgsql
 stable
as $function$
#variable_conflict use_column
begin
  perform similarity('a', 'b');
  perform set_config('pg_trgm.similarity_threshold', '0.4', true);
  return query
  with q as (select public.f_unaccent(lower(trim(p))) as k)
  select c.producer, c.wine_name, c.region, similarity(c.producer_unaccent, q.k) as sim
  from public.wines_catalog c, q
  where c.producer_unaccent % q.k
     or c.producer_unaccent like '%' || q.k || '%'
  order by 4 desc, c.wine_name
  limit greatest(1, least(lim, 60));
end;
$function$;
