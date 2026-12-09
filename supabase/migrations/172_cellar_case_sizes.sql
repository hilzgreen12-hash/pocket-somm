-- One cellar line per wine, with its cases recorded (owner 2026-12-09).
-- Two 6-bottle cases of the same wine, vintage and size arriving together are
-- ONE line of 12 bottles with case_sizes = {6,6}, shown as "2 × case of 6".
-- Null = loose bottles / not recorded. The app only shows the split while the
-- line's quantity still equals the cases' total.
alter table public.cellar_wines
  add column if not exists case_sizes smallint[];
