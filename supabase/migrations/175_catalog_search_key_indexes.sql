-- Slow adds/scans (owner, 2026-12-10). Wine Intel's vintage-facts lookups read
-- wines_catalog by search_key with LIKE 'producer%' and LIKE '%brand%'. The
-- unique btree on search_key can't serve LIKE, so each lookup read all ~53k
-- rows (3.7 s measured under load) and dragged down every other request,
-- photo uploads and rack writes included. Dry run: 3,677 ms → 4 ms.
create index if not exists wines_catalog_search_key_prefix on public.wines_catalog (search_key text_pattern_ops);
create index if not exists wines_catalog_search_key_trgm on public.wines_catalog using gin (search_key gin_trgm_ops);
analyze public.wines_catalog;
