-- Your Full Cellar List: user-made filters (owner, 2026-12-16). They live in
-- library_filters like the review / lineup folders, under a new scope
-- 'cellar' (items = cellar_wines ids). Only the allowed-scope list changes.
alter table public.library_filters drop constraint if exists library_filters_scope_check;
alter table public.library_filters add constraint library_filters_scope_check
  check (scope = any (array['label'::text, 'lineup'::text, 'wine-review'::text, 'restaurant-review'::text, 'cellar'::text]));
