-- ---- DRAPPIER (Urville) ----
-- https://www.champagne-drappier.com/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Drappier', 'Carte d''Or', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-drappier.com/en/ -- upgrade
  ('Drappier', 'Brut Nature', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-drappier.com/en/
  ('Drappier', 'Brut Nature Sans Soufre', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-drappier.com/en/ -- upgrade
  ('Drappier', 'Clarevallis', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-drappier.com/en/
  ('Drappier', 'Rosé de Saignée', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://www.champagne-drappier.com/en/
  ('Drappier', 'Brut Nature Rosé', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://www.champagne-drappier.com/en/
  ('Drappier', 'Blanc de Blancs', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-drappier.com/en/ -- upgrade
  ('Drappier', 'Quattuor', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-drappier.com/en/ -- upgrade
  ('Drappier', 'Charles de Gaulle', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-drappier.com/en/ -- upgrade
  ('Drappier', 'Millésime Exception', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-drappier.com/en/ -- upgrade
  ('Drappier', 'Grande Sendrée', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-drappier.com/en/ -- upgrade
  ('Drappier', 'Grande Sendrée Rosé', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://www.champagne-drappier.com/en/ -- upgrade
  ('Drappier', 'Blanc de Blancs Grand Cru', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white')  -- https://www.champagne-drappier.com/en/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FLEURY PÈRE ET FILS (Courteron) ----
-- https://www.champagne-fleury.fr/en/cuvees
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Fleury Père et Fils', 'Blanc de Noirs', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-fleury.fr/en/cuvees -- upgrade
  ('Fleury Père et Fils', 'Fleur de l''Europe', 'Côte des Bar, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-fleury.fr/en/cuvees -- upgrade
  ('Fleury Père et Fils', 'Rosé de Saignée', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.champagne-fleury.fr/en/cuvees -- upgrade
  ('Fleury Père et Fils', 'Cépages Blancs', 'Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-fleury.fr/en/cuvees -- upgrade
  ('Fleury Père et Fils', 'Notes Blanches', 'Côte des Bar, Champagne, France', 'Pinot Blanc', 'Sparkling', 'white'),  -- https://www.champagne-fleury.fr/en/cuvees
  ('Fleury Père et Fils', 'Robert Fleury', 'Côte des Bar, Champagne, France', 'Pinot Noir, Chardonnay, Pinot Blanc, Pinot Meunier', 'Sparkling', 'white'),  -- https://www.champagne-fleury.fr/en/cuvees
  ('Fleury Père et Fils', 'Boléro', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-fleury.fr/en/cuvees -- upgrade
  ('Fleury Père et Fils', 'Sonate', 'Côte des Bar, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-fleury.fr/en/cuvees
  ('Fleury Père et Fils', 'Variation', 'Côte des Bar, Champagne, France', 'Pinot Gris', 'Sparkling', 'white'),  -- https://www.champagne-fleury.fr/en/cuvees
  ('Fleury Père et Fils', 'Coteaux Champenois Blanc', 'Côte des Bar, Champagne, France', 'Pinot Blanc', 'White', 'white'),  -- https://www.champagne-fleury.fr/en/cuvees
  ('Fleury Père et Fils', 'Coteaux Champenois Rouge', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.champagne-fleury.fr/en/cuvees
  ('Fleury Père et Fils', 'Coteaux Champenois Rosé', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Rosé', 'rosé')  -- https://www.champagne-fleury.fr/en/cuvees
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LAHERTE FRÈRES (Chavot) ----
-- https://www.champagne-laherte.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Laherte Frères', 'Extra Brut Ultradition', 'Chavot, Champagne, France', 'Meunier, Chardonnay, Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com/
  ('Laherte Frères', 'Blanc de Blancs Brut Nature', 'Chavot, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com/
  ('Laherte Frères', 'Rosé de Meunier', 'Chavot, Champagne, France', 'Meunier', 'Sparkling', 'rosé'),  -- https://www.champagne-laherte.com/ -- upgrade
  ('Laherte Frères', 'Les Empreintes', 'Chavot, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com/ -- upgrade
  ('Laherte Frères', 'Ultradition Brut', 'Chavot, Champagne, France', 'Meunier, Chardonnay, Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com/ -- upgrade
  ('Laherte Frères', 'Ultradition Brut Blanc de Blancs', 'Chavot, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com/
  ('Laherte Frères', 'Les Vignes d''Autrefois', 'Chavot, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com/ -- upgrade
  ('Laherte Frères', 'Les Grandes Crayères', 'Chavot, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.champagne-laherte.com/ -- upgrade from implausible
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LECLERC BRIANT (Épernay) ----
-- https://www.leclercbriant.fr/en/vins
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Leclerc Briant', 'Rosé de Saignée Extra Brut', 'Épernay, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://www.leclercbriant.fr/en/vins
  ('Leclerc Briant', 'Blanc de Blancs', 'Épernay, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.leclercbriant.fr/en/vins -- upgrade
  ('Leclerc Briant', 'Avize Grand Cru', 'Épernay, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.leclercbriant.fr/en/vins
  ('Leclerc Briant', 'Les Chapottes', 'Épernay, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.leclercbriant.fr/en/vins
  ('Leclerc Briant', 'Les Monts Ferrés', 'Épernay, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.leclercbriant.fr/en/vins
  ('Leclerc Briant', 'La Croisette Gold', 'Épernay, Champagne, France', NULL, 'Sparkling', 'white')  -- https://www.leclercbriant.fr/en/vins
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TARLANT (Oeuilly) ----
-- https://fr.gaultmillau.com/en/wineries/tarlant
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Tarlant', 'Argilité', 'Oeuilly, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant -- upgrade
  ('Tarlant', 'L''Enclume', 'Oeuilly, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant -- upgrade
  ('Tarlant', 'La Vigne d''Or', 'Oeuilly, Champagne, France', 'Pinot Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant -- upgrade
  ('Tarlant', 'BAM!', 'Oeuilly, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant -- upgrade
  ('Tarlant', 'Saignée des Tempêtées', 'Oeuilly, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/tarlant -- upgrade
  ('Tarlant', 'Rosé Zéro', 'Oeuilly, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/tarlant -- upgrade
  ('Tarlant', 'La Vigne Royale', 'Oeuilly, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant -- upgrade
  ('Tarlant', 'La Vigne d''Antan', 'Oeuilly, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant -- upgrade
  ('Tarlant', 'Cuvée Louis', 'Oeuilly, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant -- upgrade
  ('Tarlant', 'Zéro Brut Nature', 'Oeuilly, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant -- upgrade
  ('Tarlant', 'Triumvirat', 'Oeuilly, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant
  ('Tarlant', 'L''Aérienne', 'Oeuilly, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant
  ('Tarlant', 'L''Aérienne Rosé', 'Oeuilly, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/tarlant
  ('Tarlant', 'La Lutécienne', 'Oeuilly, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/tarlant
  ('Tarlant', 'Grand Picou Rouge', 'Oeuilly, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://fr.gaultmillau.com/en/wineries/tarlant
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARIE-COURTIN (Polisot) ----
-- https://fr.gaultmillau.com/en/wineries/marie-courtin
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Marie-Courtin', 'Concordance', 'Polisot, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marie-courtin -- upgrade
  ('Marie-Courtin', 'Le Blanc du Tremble', 'Polisot, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marie-courtin -- upgrade
  ('Marie-Courtin', 'Efflorescence', 'Polisot, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marie-courtin -- upgrade
  ('Marie-Courtin', 'Éloquence', 'Polisot, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marie-courtin -- upgrade
  ('Marie-Courtin', 'Indulgence', 'Polisot, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/marie-courtin -- upgrade
  ('Marie-Courtin', 'Résonance', 'Polisot, Champagne, France', 'Pinot Noir', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/marie-courtin -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- OLIVIER HORIOT (Les Riceys) ----
-- https://fr.gaultmillau.com/en/wineries/olivier-horiot
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Olivier Horiot', 'Sève', 'Les Riceys, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/olivier-horiot -- upgrade
  ('Olivier Horiot', 'Métisse', 'Les Riceys, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/olivier-horiot -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- RUPPERT-LEROY (Essoyes) ----
-- https://fr.gaultmillau.com/en/wineries/ruppert-leroy
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Ruppert-Leroy', 'Papillon', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/ruppert-leroy -- upgrade
  ('Ruppert-Leroy', '11, 12, 13 ...', 'Côte des Bar, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/ruppert-leroy
  ('Ruppert-Leroy', 'Les Cognaux', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/ruppert-leroy
  ('Ruppert-Leroy', 'Fosse-Grely', 'Côte des Bar, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/ruppert-leroy -- upgrade
  ('Ruppert-Leroy', 'Martin Fontaine', 'Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/ruppert-leroy -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PIERRE GERBAIS (Celles-sur-Ource) ----
-- https://fr.gaultmillau.com/en/wineries/pierre-gerbais
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Pierre Gerbais', 'Les Grandes Côtes', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gerbais
  ('Pierre Gerbais', 'Champ Viole', 'Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gerbais
  ('Pierre Gerbais', 'La Loge', 'Côte des Bar, Champagne, France', 'Pinot Blanc', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gerbais
  ('Pierre Gerbais', 'Bochot', 'Côte des Bar, Champagne, France', 'Pinot Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gerbais
  ('Pierre Gerbais', 'Grains de Celles', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gerbais -- upgrade
  ('Pierre Gerbais', 'L''Originale', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gerbais -- upgrade
  ('Pierre Gerbais', 'L''Audace', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gerbais
  ('Pierre Gerbais', 'Rosé de Saignée', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gerbais
  ('Pierre Gerbais', 'Grains de Celles Rosé', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gerbais
  ('Pierre Gerbais', 'L''Osmose', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/pierre-gerbais
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VOUETTE ET SORBÉE (Buxières-sur-Arce) ----
-- https://fr.gaultmillau.com/en/wineries/vouette-et-sorbee
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Vouette et Sorbée', 'Extrait', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/vouette-et-sorbee -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GASTON CHIQUET (Dizy) ----
-- https://fr.gaultmillau.com/en/wineries/gaston-chiquet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Gaston Chiquet', 'Special Club', 'Dizy, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gaston-chiquet -- upgrade
  ('Gaston Chiquet', 'Or', 'Dizy, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gaston-chiquet
  ('Gaston Chiquet', 'Rosé Brut', 'Dizy, Champagne, France', NULL, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/gaston-chiquet -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GEORGES LAVAL (Cumières) ----
-- https://fr.gaultmillau.com/en/wineries/georges-laval
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Georges Laval', 'Les Hautes Chèvres', 'Cumières, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/georges-laval -- upgrade
  ('Champagne Georges Laval', 'Garennes', 'Montagne de Reims, Champagne', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/georges-laval
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- EMMANUEL BROCHET (Villers-aux-Nœuds) ----
-- https://fr.gaultmillau.com/en/wineries/emmanuel-brochet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Emmanuel Brochet', 'Rosé de Saignée Premier Cru', 'Villers-aux-Nœuds, Champagne, France', NULL, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/emmanuel-brochet -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JÉRÔME PRÉVOST (Gueux) ----
-- https://www.bbr.com/producer-1135-champagne-prevost
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Jérôme Prévost', 'La Closerie Les Béguines', 'Gueux, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.bbr.com/producer-1135-champagne-prevost -- upgrade
  ('Jérôme Prévost', 'La Closerie Fac-Simile', 'Gueux, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://www.bbr.com/producer-1135-champagne-prevost -- upgrade
  ('Jérôme Prévost', 'La Closerie &', 'Gueux, Champagne, France', NULL, 'Sparkling', 'white')  -- https://www.bbr.com/producer-1135-champagne-prevost
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MOUSSÉ FILS (Cuisles) ----
-- https://www.skurnik.com/producer/mousse-fils/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Moussé Fils', 'Eugène Longue Garde', 'Cuisles, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.skurnik.com/producer/mousse-fils/ -- upgrade
  ('Moussé Fils', 'L''Orage Blanc de Blancs', 'Cuisles, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.skurnik.com/producer/mousse-fils/ -- upgrade
  ('Moussé Fils', 'La Confiance de Mon Père Rosé de Saignée', 'Cuisles, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://www.skurnik.com/producer/mousse-fils/ -- upgrade
  ('Moussé Fils', 'Les Vignes de Mon Village', 'Cuisles, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.skurnik.com/producer/mousse-fils/ -- upgrade
  ('Moussé Fils', 'Les Vignes de Mon Village Longue Garde', 'Cuisles, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.skurnik.com/producer/mousse-fils/
  ('Moussé Fils', 'Terre d''Illite', 'Cuisles, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.skurnik.com/producer/mousse-fils/ -- upgrade
  ('Moussé Fils', 'Un Enfant de la Champagne', 'Cuisles, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.skurnik.com/producer/mousse-fils/ -- upgrade
  ('Moussé Fils', 'Les Fortes Terres', 'Cuisles, Champagne, France', NULL, 'Sparkling', 'white')  -- https://www.skurnik.com/producer/mousse-fils/ -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- COESSENS (Ville-sur-Arce) ----
-- https://fr.gaultmillau.com/en/wineries/coessens
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Coessens', 'Extra Brut Largillier Blanc de Noirs', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/coessens -- upgrade
  ('Coessens', 'Largillier Millésime', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/coessens
  ('Coessens', 'Largillier Rosé', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/coessens
  ('Coessens', 'Largillier Exogyre', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/coessens
  ('Coessens', 'Largillier Brut Nature', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/coessens
  ('Coessens', 'Largillier Les Sens Boisés', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/coessens
  ('Coessens', 'Largillier Caresse d''Automne', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/coessens
  ('Coessens', 'Coteaux Champenois Vendange Entière', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://champagne-coessens.com/produit/vendange-entiere/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ULYSSE COLLIN (Congy) ----
-- https://fr.gaultmillau.com/en/wineries/ulysse-collin
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Ulysse Collin', 'Les Maillons Rosé de Saignée', 'Coteaux du Petit Morin, Champagne, France', NULL, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/ulysse-collin -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BOURGEOIS-DIAZ (Crouttes-sur-Marne) ----
-- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Bourgeois-Diaz', 'BD''3CC', 'Crouttes-sur-Marne, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz -- upgrade
  ('Bourgeois-Diaz', 'BD''3C Brut Nature', 'Crouttes-sur-Marne, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz -- upgrade
  ('Bourgeois-Diaz', 'BD''M Brut Nature', 'Crouttes-sur-Marne, Champagne, France', 'Pinot Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz -- upgrade
  ('Bourgeois-Diaz', 'BD''N Blanc de Noirs', 'Crouttes-sur-Marne, Champagne, France', 'Pinot Noir, Pinot Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz -- upgrade
  ('Bourgeois-Diaz', 'B Le Temple Blanc de Blancs', 'Crouttes-sur-Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz -- upgrade
  ('Bourgeois-Diaz', 'RS Rosé', 'Crouttes-sur-Marne, Champagne, France', 'Pinot Meunier', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz -- upgrade
  ('Bourgeois-Diaz', '3C Collection', 'Crouttes-sur-Marne, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VAL FRISON (Ville-sur-Arce) ----
-- https://fr.gaultmillau.com/en/wineries/val-frison
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Val Frison', 'Goustan', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/val-frison -- upgrade
  ('Val Frison', 'Portlandia', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/val-frison -- upgrade
  ('Val Frison', 'Lalore', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/val-frison -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHARTOGNE-TAILLET (Merfy) ----
-- https://fr.gaultmillau.com/en/wineries/chartogne-taillet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Chartogne-Taillet', 'Heurtebise', 'Merfy, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet -- upgrade
  ('Chartogne-Taillet', 'Chemin de Reims', 'Merfy, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet -- upgrade from implausible
  ('Chartogne-Taillet', 'Saint-Thierry', 'Merfy, Champagne, France', 'Chardonnay, Pinot Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet -- upgrade
  ('Chartogne-Taillet', 'Les Couarres', 'Merfy, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet -- upgrade
  ('Chartogne-Taillet', 'Couarres Château', 'Merfy, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet -- upgrade
  ('Chartogne-Taillet', 'Beaux Sens', 'Merfy, Champagne, France', 'Pinot Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet -- upgrade
  ('Chartogne-Taillet', 'Les Barres', 'Merfy, Champagne, France', 'Pinot Meunier', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- NATHALIE FALMET (Rouvres-les-Vignes) ----
-- https://fr.gaultmillau.com/en/wineries/nathalie-falmet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Nathalie Falmet', 'Brut', 'Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/nathalie-falmet
  ('Nathalie Falmet', 'Oeil de Perdrix', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/nathalie-falmet
  ('Nathalie Falmet', 'Tentation Rosée', 'Champagne, France', 'Pinot Noir, Pinot Meunier', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/nathalie-falmet
  ('Nathalie Falmet', 'Le Val Cornet', 'Champagne, France', 'Pinot Meunier, Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/nathalie-falmet
  ('Nathalie Falmet', 'Brut Nature', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/nathalie-falmet
  ('Nathalie Falmet', 'Terra', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/nathalie-falmet
  ('Nathalie Falmet', 'Solera', 'Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/nathalie-falmet
  ('Nathalie Falmet', 'ZH 318', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/nathalie-falmet -- upgrade
  ('Nathalie Falmet', 'Parcelle ZH 302', 'Champagne, France', 'Pinot Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/nathalie-falmet
  ('Nathalie Falmet', 'Parcelle ZH 303', 'Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/nathalie-falmet
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- AURÉLIEN LURQUIN (Romery) ----
-- https://fr.gaultmillau.com/en/wineries/aurelien-lurquin
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_b.sql)'
from (values
  ('Aurélien Lurquin', '100% Meunier', 'Romery, Champagne, France', 'Meunier', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/aurelien-lurquin
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
