-- Selosse + Roses de Jeanne clean-up (owner-approved 2026-12-16).
-- Run AFTER producer_selosse_roses_de_jeanne.sql.
create temp table rdj_map (op text, ow text, tp text, tw text) on commit drop;
insert into rdj_map values
  ('Jacques Selosse', 'Initial Blanc de Blancs', 'Jacques Selosse', 'Initial'),
  ('Cédric Bouchard', 'La Bolorée', 'Cédric Bouchard Roses de Jeanne', 'La Bolorée'),
  ('Cédric Bouchard', 'La Haute-Lemblée', 'Cédric Bouchard Roses de Jeanne', 'La Haute-Lemblée'),
  ('Cédric Bouchard', 'Le Creux d''Enfer', 'Cédric Bouchard Roses de Jeanne', 'Le Creux d''Enfer'),
  ('Cédric Bouchard', 'Le Creux d''Enfer Blanc de Noirs', 'Cédric Bouchard Roses de Jeanne', 'Le Creux d''Enfer Blanc de Noirs'),
  ('Cédric Bouchard', 'Les Ursules', 'Cédric Bouchard Roses de Jeanne', 'Les Ursules'),
  ('Cédric Bouchard', 'Val Vilaine', 'Cédric Bouchard Roses de Jeanne', 'Côte de Val Vilaine'),
  ('Cédric Bouchard', 'Roses de Jeanne BO/R21', 'Cédric Bouchard Roses de Jeanne', 'La Bolorée'),
  ('Cédric Bouchard', 'Roses de Jeanne Côte de Béchalin', 'Cédric Bouchard Roses de Jeanne', 'Côte de Béchalin'),
  ('Cédric Bouchard', 'Roses de Jeanne Côte de Val Vilaine', 'Cédric Bouchard Roses de Jeanne', 'Côte de Val Vilaine'),
  ('Cédric Bouchard', 'Roses de Jeanne La Bolorée', 'Cédric Bouchard Roses de Jeanne', 'La Bolorée'),
  ('Cédric Bouchard', 'Roses de Jeanne La Haute-Lemblée', 'Cédric Bouchard Roses de Jeanne', 'La Haute-Lemblée'),
  ('Cédric Bouchard', 'Roses de Jeanne La Haute-Lemblée (HL/R21)', 'Cédric Bouchard Roses de Jeanne', 'La Haute-Lemblée'),
  ('Cédric Bouchard', 'Roses de Jeanne Le Creux d''Enfer', 'Cédric Bouchard Roses de Jeanne', 'Le Creux d''Enfer'),
  ('Cédric Bouchard', 'Roses de Jeanne Les Ursules', 'Cédric Bouchard Roses de Jeanne', 'Les Ursules'),
  ('Cédric Bouchard', 'Roses de Jeanne Presle', 'Cédric Bouchard Roses de Jeanne', 'Presle'),
  ('Cédric Bouchard', 'Roses de Jeanne Ur/R21', 'Cédric Bouchard Roses de Jeanne', 'Les Ursules'),
  ('Cédric Bouchard (Roses de Jeanne)', 'Côte de Val Vilaine Blanc de Noirs', 'Cédric Bouchard Roses de Jeanne', 'Côte de Val Vilaine'),
  ('Cédric Bouchard (Roses de Jeanne)', 'Côte de Val Vilaine Blanc de Noirs VV/R23', 'Cédric Bouchard Roses de Jeanne', 'Côte de Val Vilaine');
-- Carry vintage facts (scores, drinking windows) over to the correct wine where it has none for that vintage.
update public.wine_vintage_facts f set search_key = t.search_key, producer = t.producer, wine_name = t.wine_name
  from rdj_map m join public.wines_catalog o on o.producer = m.op and o.wine_name = m.ow
  join public.wines_catalog t on t.producer = m.tp and t.wine_name = m.tw
 where f.search_key = o.search_key
   and not exists (select 1 from public.wine_vintage_facts x where x.search_key = t.search_key and x.vintage = f.vintage);
delete from public.wine_vintage_facts f using rdj_map m join public.wines_catalog o on o.producer = m.op and o.wine_name = m.ow
 where f.search_key = o.search_key;
-- Remove the old / duplicate / code-named rows (only where the correct row exists).
delete from public.wines_catalog o using rdj_map m
 where o.producer = m.op and o.wine_name = m.ow
   and exists (select 1 from public.wines_catalog t where t.producer = m.tp and t.wine_name = m.tw);
-- Old label names: recognised on scans, left out of the producer range.
update public.wines_catalog set verification_status = 'verified', verification_notes = case wine_name
    when 'Contraste' then 'Former / alternative label name of Jacques Selosse Lieux-Dits La Côte Faron (owner 2026-12-16)'
    when 'Origine' then 'Former / alternative label name of Jacques Selosse Substance (called Origine until 1998; owner 2026-12-16)' end
 where producer = 'Jacques Selosse' and wine_name in ('Contraste', 'Origine');
-- Rebuild ranges and drop stale intel cards for these houses.
delete from public.producer_range_cache where cache_key ilike '%selosse%' or cache_key ilike '%bouchard%' or cache_key ilike '%roses de jeanne%';
delete from public.wine_intel_cache where cache_key ilike '%roses de jeanne%' or cache_key ilike '%cedric bouchard%' or cache_key ilike '%cédric bouchard%';
