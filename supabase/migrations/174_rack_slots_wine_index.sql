-- Rack/fridge reorganising was slow (owner, 2026-12-10). rack_slots had no index
-- on cellar_wine_id, so every "where is this wine racked" read and every
-- "take this wine out of its slots" delete scanned the whole table (deletes
-- logged at ~0.6–1.2 s). This index serves both.
create index if not exists rack_slots_cellar_wine_idx on public.rack_slots (cellar_wine_id);
analyze public.rack_slots;
