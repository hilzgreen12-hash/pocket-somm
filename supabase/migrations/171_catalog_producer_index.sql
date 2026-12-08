-- Speed up "other wines from this producer" (producer-range → catalog_producer_wines).
-- The function matches on f_unaccent(lower(producer)), but the only trigram
-- index was on the raw producer column, so every call read and un-accented all
-- ~52,000 catalogue rows: ~3 seconds on average, and 20 seconds (a statement
-- timeout) on 2026-12-08, which held up label-scan results. An index on the
-- same expression lets both the similarity (%) and the LIKE match use it.
create index if not exists wines_catalog_producer_norm_trgm
  on public.wines_catalog using gin (public.f_unaccent(lower(producer)) gin_trgm_ops);

analyze public.wines_catalog;
