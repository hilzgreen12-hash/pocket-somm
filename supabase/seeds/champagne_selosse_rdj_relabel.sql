-- Selosse + Roses de Jeanne relabel (owner-approved 2026-12-16). Run BEFORE producer_selosse_roses_de_jeanne.sql.
-- Rows whose lookup key already equals the correct wine's key (e.g. "Cédric Bouchard" + "Roses de Jeanne Les Ursules")
-- are relabelled in place, so their history stays and the seed doesn't merge into the old label.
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
update public.wines_catalog o set producer = m.tp, wine_name = m.tw, display = m.tp || ' ' || m.tw
  from rdj_map m
 where o.producer = m.op and o.wine_name = m.ow
   and o.search_key = public._catalog_merge_key(m.tp, m.tw)
   and not exists (select 1 from public.wines_catalog t where t.producer = m.tp and t.wine_name = m.tw);
