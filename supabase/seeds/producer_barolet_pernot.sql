-- Domaine Barolet-Pernot (Saint-Romain, Côte de Beaune), 2026-12-09, owner request.
-- Sources: https://baroletpernot.fr/vins/ (the domaine's own list) and
-- https://www.flintwines.com/search?q=domaine+barolet+pernot (UK importer stock, 2023–2024 vintages).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on the domaine site and Flint Wines 2026-12-09 (supabase/seeds/producer_barolet_pernot.sql)'
from (values
  ('Domaine Barolet-Pernot', 'Bourgogne Blanc', 'Bourgogne, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Bourgogne Côte d''Or Blanc', 'Bourgogne, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Saint-Romain Blanc', 'Saint-Romain, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Saint-Romain Sous le Château', 'Saint-Romain, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Saint-Romain Sous la Velle', 'Saint-Romain, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Saint-Romain Poillange', 'Saint-Romain, Burgundy, France', NULL, NULL, NULL),
  ('Domaine Barolet-Pernot', 'Saint-Romain Rouge', 'Saint-Romain, Burgundy, France', 'Pinot Noir', 'Red', 'red'),
  ('Domaine Barolet-Pernot', 'Auxey-Duresses Les Clous Blanc', 'Auxey-Duresses, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Auxey-Duresses Les Clous Rouge', 'Auxey-Duresses, Burgundy, France', 'Pinot Noir', 'Red', 'red'),
  ('Domaine Barolet-Pernot', 'Beaune 1er Cru Les Teurons', 'Beaune, Burgundy, France', 'Pinot Noir', 'Red', 'red'),
  ('Domaine Barolet-Pernot', 'Puligny-Montrachet Les Enseignères', 'Puligny-Montrachet, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Puligny-Montrachet La Brelance', 'Puligny-Montrachet, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Puligny-Montrachet 1er Cru Clos de la Garenne', 'Puligny-Montrachet, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Puligny-Montrachet 1er Cru Les Pucelles', 'Puligny-Montrachet, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Bâtard-Montrachet Grand Cru', 'Puligny-Montrachet, Burgundy, France', 'Chardonnay', 'White', 'white'),
  ('Domaine Barolet-Pernot', 'Crémant de Bourgogne', 'Burgundy, France', NULL, 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
