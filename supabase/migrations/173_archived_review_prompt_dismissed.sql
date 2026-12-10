-- "You've archived wines without a review" pop-up: a wine the user takes off
-- the list with its ✕ is never offered again (owner, 2026-12-10). Kept on the
-- row, not the phone, so it survives a reinstall and holds on every device.
-- The wine stays in the archive; this only stops the review nudge.
alter table public.cellar_wines add column if not exists review_prompt_dismissed_at timestamptz;
