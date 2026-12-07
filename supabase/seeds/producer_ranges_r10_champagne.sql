-- Producer ranges round 10: Champagne growers and smaller houses (gap audit 2026-12-06).
-- Every row was seen on a real page fetched 2026-12-06; source URL on every row.
-- 'verified' rows: on the producer's own site, or on two independent reputable pages.
-- 'needs_review' rows: seen on one reputable non-producer page only.
-- Vintage-less like the rest of the catalogue. Idempotent.

-- ---- JACQUESSON (Dizy) ----
-- The 700 series began with Cuvée 728 (2000 base) — see corrections section for fake 701-727 rows.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Jacquesson', 'Cuvée 747', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://champagnejacquesson.com/en/oenotheque/2024
  ('Jacquesson', 'Cuvée 748', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://champagnejacquesson.com/en/
  ('Jacquesson', 'Cuvée 742 Dégorgement Tardif', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://champagnejacquesson.com/en/oenotheque/2024
  ('Jacquesson', 'Cuvée 743 Dégorgement Tardif', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://champagnejacquesson.com/en/ ("Cuvée No. 743 Late Disgorgement")
  ('Jacquesson', 'Dizy Terres Rouges', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://champagnejacquesson.com/en/mapping (Pinot Noir; blanc de noirs since 2012, earlier vintages rosé)
  ('Jacquesson', 'Dizy Corne Bautray', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagnejacquesson.com/en/mapping
  ('Jacquesson', 'Avize Champ Caïn', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagnejacquesson.com/en/mapping
  ('Jacquesson', 'Aÿ Vauzelle Terme', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white')  -- https://champagnejacquesson.com/en/mapping
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LACOURTE-GODBILLON (Écueil Premier Cru, Montagne de Reims) ----
-- No rows before. Producer site not reachable; every verified row is on both Gault&Millau and the US importer Skurnik.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Lacourte-Godbillon', 'Terroirs d''Écueil Premier Cru Extra Brut', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/lacourte-godbillon + https://www.skurnik.com/producer/champagne-lacourte-godbillon/
  ('Lacourte-Godbillon', 'Mi-Pentes Blanc de Noirs Premier Cru Extra Brut', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/lacourte-godbillon + https://www.skurnik.com/producer/champagne-lacourte-godbillon/
  ('Lacourte-Godbillon', 'Chaillots Blanc de Noirs Premier Cru Extra Brut', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/lacourte-godbillon + https://www.skurnik.com/producer/champagne-lacourte-godbillon/
  ('Lacourte-Godbillon', 'Chaillots Hautes Vignes Blanc de Blancs Premier Cru Extra Brut', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/lacourte-godbillon + https://www.skurnik.com/producer/champagne-lacourte-godbillon/
  ('Lacourte-Godbillon', 'Rosé Premier Cru Extra Brut', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/fr/wineries/lacourte-godbillon + https://www.skurnik.com/producer/champagne-lacourte-godbillon/
  ('Lacourte-Godbillon', 'Millésime Premier Cru Extra Brut', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/lacourte-godbillon + https://www.skurnik.com/producer/champagne-lacourte-godbillon/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Lacourte-Godbillon', 'Parcellaire Ormes-Les Montées Blanc de Noirs Extra Brut', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.skurnik.com/producer/champagne-lacourte-godbillon/ — Skurnik only'),  -- https://www.skurnik.com/producer/champagne-lacourte-godbillon/
  ('Lacourte-Godbillon', 'Brut Nature Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/lacourte-godbillon — Gault&Millau only')  -- https://fr.gaultmillau.com/fr/wineries/lacourte-godbillon
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- LARMANDIER-BERNIER (Vertus) ----
-- Producer cuvée list https://larmandier.fr/champagnes/ (8 cuvées), cross-checked on Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Larmandier-Bernier', 'Latitude Blanc de Blancs Extra Brut', 'Vertus, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://larmandier.fr/champagnes/
  ('Larmandier-Bernier', 'Longitude Premier Cru', 'Vertus, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://larmandier.fr/champagnes/ + https://fr.gaultmillau.com/en/wineries/larmandier-bernier
  ('Larmandier-Bernier', 'Vieille Vigne du Levant Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://larmandier.fr/champagnes/
  ('Larmandier-Bernier', 'Les Chemins d''Avize Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://larmandier.fr/champagnes/
  ('Larmandier-Bernier', 'Rosé de Saignée', 'Vertus, Côte des Blancs, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://larmandier.fr/champagnes/
  ('Larmandier-Bernier', 'Terre de Vertus Premier Cru Non Dosé', 'Vertus, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://larmandier.fr/champagnes/
  ('Larmandier-Bernier', 'Cramant Nature', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://larmandier.fr/champagnes/
  ('Larmandier-Bernier', 'Coteaux Champenois Vertus Rouge', 'Coteaux Champenois, Vertus, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://larmandier.fr/champagnes/ ("Vertus Rouge")
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SAVART (Écueil) ----
-- Importer Grand Cru Selections https://grandcruselections.com/champagne-savart-new + Gault&Millau https://fr.gaultmillau.com/en/wineries/frederic-savart
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Savart', 'L''Ouverture Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://grandcruselections.com/champagne-savart-new + https://fr.gaultmillau.com/en/wineries/frederic-savart
  ('Savart', 'L''Accomplie Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://grandcruselections.com/champagne-savart-new + https://fr.gaultmillau.com/en/wineries/frederic-savart
  ('Savart', 'L''Année', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://grandcruselections.com/champagne-savart-new + https://fr.gaultmillau.com/en/wineries/frederic-savart
  ('Savart', 'Le Mont Benoît', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://grandcruselections.com/champagne-savart-new + https://fr.gaultmillau.com/en/wineries/frederic-savart
  ('Savart', 'Le Mont des Chrétiens', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://grandcruselections.com/champagne-savart-new + https://fr.gaultmillau.com/en/wineries/frederic-savart
  ('Savart', 'Expression', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://grandcruselections.com/champagne-savart-new + https://fr.gaultmillau.com/en/wineries/frederic-savart
  ('Savart', 'Expression Rosé', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé')  -- https://grandcruselections.com/champagne-savart-new + https://fr.gaultmillau.com/en/wineries/frederic-savart
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Savart', 'Haute Couture', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://grandcruselections.com/champagne-savart-new — importer page only'),  -- https://grandcruselections.com/champagne-savart-new
  ('Savart', 'Les Noues', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/frederic-savart — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/frederic-savart
  ('Savart', 'La Dame de Coeur', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/frederic-savart — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/frederic-savart
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- ULYSSE COLLIN (Congy) ----
-- Importer https://www.bowlerwine.com/producer/collin-ulysse + https://wineanorak.com/champagne/champagne_ulysse_collin.htm
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Ulysse Collin', 'Les Pierrières Blanc de Blancs', 'Coteaux du Petit Morin, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.bowlerwine.com/producer/collin-ulysse + https://wineanorak.com/champagne/champagne_ulysse_collin.htm
  ('Ulysse Collin', 'Les Roises Blanc de Blancs', 'Coteaux du Petit Morin, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.bowlerwine.com/producer/collin-ulysse + https://wineanorak.com/champagne/champagne_ulysse_collin.htm
  ('Ulysse Collin', 'Les Enfers', 'Coteaux du Petit Morin, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.bowlerwine.com/producer/collin-ulysse + https://wineanorak.com/champagne/champagne_ulysse_collin.htm
  ('Ulysse Collin', 'Les Maillons Blanc de Noirs', 'Coteaux du Petit Morin, Champagne, France', 'Pinot Noir', 'Sparkling', 'white')  -- https://www.bowlerwine.com/producer/collin-ulysse + https://wineanorak.com/champagne/champagne_ulysse_collin.htm
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Ulysse Collin', 'Le Jardin d''Ulysse', 'Coteaux du Petit Morin, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.bowlerwine.com/producer/collin-ulysse — importer page only')  -- https://www.bowlerwine.com/producer/collin-ulysse
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- JACQUES SELOSSE (Avize) ----
-- Gault&Millau https://fr.gaultmillau.com/en/wineries/jacques-selosse + Berry Bros https://www.bbr.com/producer-3645-jacques-selosse
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Jacques Selosse', 'Initial Blanc de Blancs', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse + https://www.bbr.com/producer-3645-jacques-selosse
  ('Jacques Selosse', 'Version Originale', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse + https://www.bbr.com/producer-3645-jacques-selosse
  ('Jacques Selosse', 'Substance', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse + https://www.bbr.com/producer-3645-jacques-selosse
  ('Jacques Selosse', 'Millésime', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse + https://www.bbr.com/producer-3645-jacques-selosse
  ('Jacques Selosse', 'Rosé', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse + https://www.bbr.com/producer-3645-jacques-selosse
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PIERRE PÉTERS (Le Mesnil-sur-Oger) ----
-- Importer Grand Cru Selections https://grandcruselections.com/champagne-pierre-peters + Gault&Millau https://fr.gaultmillau.com/en/wineries/pierre-peters
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Pierre Péters', 'Cuvée de Réserve Blanc de Blancs Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://grandcruselections.com/champagne-pierre-peters + https://fr.gaultmillau.com/en/wineries/pierre-peters
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Pierre Péters', 'Réserve Oubliée', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://grandcruselections.com/champagne-pierre-peters — importer page only'),  -- https://grandcruselections.com/champagne-pierre-peters
  ('Pierre Péters', 'Les Montjolys', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://grandcruselections.com/champagne-pierre-peters — importer page only'),  -- https://grandcruselections.com/champagne-pierre-peters
  ('Pierre Péters', 'L''Étonnant Monsieur Victor', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://grandcruselections.com/champagne-pierre-peters — importer page only'),  -- https://grandcruselections.com/champagne-pierre-peters
  ('Pierre Péters', 'La Perle', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/pierre-peters — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/pierre-peters
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- CHARTOGNE-TAILLET (Merfy) ----
-- Gault&Millau https://fr.gaultmillau.com/en/wineries/chartogne-taillet + Flatiron https://flatiron-wines.com/blogs/producers/chartogne-taillet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Chartogne-Taillet', 'Cuvée Sainte-Anne', 'Merfy, Massif de Saint-Thierry, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet + https://flatiron-wines.com/blogs/producers/chartogne-taillet
  ('Chartogne-Taillet', 'Le Rosé', 'Merfy, Massif de Saint-Thierry, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet + https://flatiron-wines.com/blogs/producers/chartogne-taillet
  ('Chartogne-Taillet', 'Hors Série', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet + https://flatiron-wines.com/blogs/producers/chartogne-taillet
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Chartogne-Taillet', 'Saint-Thierry', 'Merfy, Massif de Saint-Thierry, Champagne, France', 'Chardonnay/Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/chartogne-taillet — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet
  ('Chartogne-Taillet', 'Beaux Sens', 'Merfy, Massif de Saint-Thierry, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/chartogne-taillet — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/chartogne-taillet
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- MARIE-COURTIN (Polisot, Côte des Bar) ----
-- Gault&Millau https://fr.gaultmillau.com/en/wineries/marie-courtin (only page readable)
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Marie-Courtin', 'Le Blanc du Tremble', 'Côte des Bar, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/marie-courtin — Gault&Millau only; grape not stated')  -- https://fr.gaultmillau.com/en/wineries/marie-courtin
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- AGRAPART (Avize) ----
-- Producer site reset the connection; importer Polaner https://www.polanerselections.com/?p=24819 only.
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Agrapart & Fils', 'Avenay Blanc de Noirs Brut Nature Premier Cru', 'Avenay-Val-d''Or Premier Cru, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.polanerselections.com/?p=24819 — importer page only'),  -- https://www.polanerselections.com/?p=24819
  ('Agrapart & Fils', 'Coteaux Champenois Pinot d''Avenay', 'Coteaux Champenois, Avenay-Val-d''Or, Champagne, France', 'Pinot Noir', 'Red', 'red', 'Single source 2026-12-06: https://www.polanerselections.com/?p=24819 — importer page only'),  -- https://www.polanerselections.com/?p=24819
  ('Agrapart & Fils', 'Rosé Extra Brut Premier Cru', 'Champagne, France', null, 'Sparkling', 'rosé', 'Single source 2026-12-06: https://www.polanerselections.com/?p=24819 — importer page only; first released 2025')  -- https://www.polanerselections.com/?p=24819
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- PEHU-SIMONET (Verzenay) ----
-- Producer domain does not resolve; Skurnik (importer) + iDealwine / Pépites en Champagne.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Pehu-Simonet', 'Face Nord Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://www.skurnik.com/producer_name/pehu-simonet + https://pepites-en-champagne.fr/en/vignerons/face-nord-Champagne-Pehu-Simonet
  ('Pehu-Simonet', 'Face Nord Extra Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://www.skurnik.com/producer_name/pehu-simonet + https://www.idealwine.com/en/buy-wine/domain-Pehu%20Simonet
  ('Pehu-Simonet', 'Face Nord Rosé Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),  -- https://www.skurnik.com/producer_name/pehu-simonet + https://pepites-en-champagne.fr/en/vignerons/face-nord-Champagne-Pehu-Simonet
  ('Pehu-Simonet', 'Fins Lieux No. 1 Les Perthois Blanc de Noirs Extra Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.skurnik.com/producer_name/pehu-simonet + https://www.idealwine.com/en/buy-wine/domain-Pehu%20Simonet
  ('Pehu-Simonet', 'Fins Lieux No. 2 Les Crayères Blanc de Noirs Extra Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.skurnik.com/producer_name/pehu-simonet + https://www.idealwine.com/en/buy-wine/domain-Pehu%20Simonet
  ('Pehu-Simonet', 'Fins Lieux No. 5 Blanc de Blancs Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.skurnik.com/producer_name/pehu-simonet/page/2 + https://www.idealwine.com/en/buy-wine/domain-Pehu%20Simonet
  ('Pehu-Simonet', 'Fins Lieux No. 6 Les Basses Correttes Blanc de Blancs Extra Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.skurnik.com/producer_name/pehu-simonet/page/2 + https://www.idealwine.com/en/buy-wine/domain-Pehu%20Simonet
  ('Pehu-Simonet', 'Fins Lieux No. 7 Les Chouettes Blanc de Blancs Extra Brut', 'Villers-Marmery Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.skurnik.com/producer_name/pehu-simonet/page/2 + https://www.idealwine.com/en/buy-wine/domain-Pehu%20Simonet
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Pehu-Simonet', 'Face Nord Verzenay Blanc de Noirs Grand Cru Extra Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.skurnik.com/producer_name/pehu-simonet — Skurnik only'),  -- https://www.skurnik.com/producer_name/pehu-simonet
  ('Pehu-Simonet', 'Fins Lieux No. 3 Les Poules Blanc de Noirs Extra Brut', 'Mailly Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.skurnik.com/producer_name/pehu-simonet/page/2 — Skurnik only (2012)'),  -- https://www.skurnik.com/producer_name/pehu-simonet/page/2
  ('Pehu-Simonet', 'Coteaux Champenois Les Longues Raies Blanc', 'Coteaux Champenois, Champagne, France', 'Chardonnay', 'White', 'white', 'Single source 2026-12-06: https://www.skurnik.com/producer_name/pehu-simonet — Skurnik only'),  -- https://www.skurnik.com/producer_name/pehu-simonet
  ('Pehu-Simonet', 'Coteaux Champenois Les Blancs Fossés Rouge', 'Coteaux Champenois, Champagne, France', 'Pinot Noir', 'Red', 'red', 'Single source 2026-12-06: https://www.skurnik.com/producer_name/pehu-simonet — Skurnik only')  -- https://www.skurnik.com/producer_name/pehu-simonet
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- PAUL DÉTHUNE (Ambonnay) ----
-- Producer site https://champagne-dethune.fr/ (range menu), cross-checked on Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Paul Déthune', 'Brut Nature Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Extra Brut Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Brut Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Extra Dry Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Rosé Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Blanc de Noirs Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Cuvée Prestige Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Blanc de Noirs Les Crayères', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Blanc de Noirs Le Haut des Bermonts', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Blanc de Noirs Le Bout du Clos', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Millésime Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-dethune.fr/
  ('Paul Déthune', 'Cuvée à l''Ancienne Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white')  -- https://champagne-dethune.fr/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Paul Déthune', 'Princesse des Thunes', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/paul-dethune — Gault&Millau only; not on producer site (possibly discontinued)')  -- https://fr.gaultmillau.com/en/wineries/paul-dethune
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- A. MARGAINE (Villers-Marmery) ----
-- Producer site https://www.champagnemargaine.com/ + Skurnik https://www.skurnik.com/producer/champagne-a-margaine/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('A. Margaine', 'Le Brut Premier Cru', 'Villers-Marmery Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnemargaine.com/
  ('A. Margaine', 'Le Rosé', 'Villers-Marmery Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagnemargaine.com/
  ('A. Margaine', 'L''Extra Brut Blanc de Blancs Premier Cru', 'Villers-Marmery Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnemargaine.com/
  ('A. Margaine', 'La Cuvée M', 'Villers-Marmery Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnemargaine.com/champagnecuvéem
  ('A. Margaine', 'Le Rosé de Saignée', 'Villers-Marmery Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagnemargaine.com/
  ('A. Margaine', 'Le Spécial Club Blanc de Blancs Premier Cru', 'Villers-Marmery Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.champagnemargaine.com/ + https://www.skurnik.com/producer/champagne-a-margaine/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('A. Margaine', 'Le Demi-Sec', 'Villers-Marmery Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.skurnik.com/producer/champagne-a-margaine/ — Skurnik only')  -- https://www.skurnik.com/producer/champagne-a-margaine/
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- BARNAUT (Bouzy) ----
-- Producer site returns 403; Gault&Millau + Vinepair.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Barnaut', 'Grande Réserve Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/barnaut + https://vinepair.com/review/barnaut-grande-reserve-grand-cru-brut-champagne
  ('Barnaut', 'Authentique Rosé Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/barnaut + vinepair.com
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Barnaut', 'Sélection', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/barnaut — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/barnaut
  ('Barnaut', 'Éclat de Chardonnay', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/barnaut — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/barnaut
  ('Barnaut', 'Douceur', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/barnaut — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/barnaut
  ('Barnaut', 'Pureté du Terroir', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/barnaut — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/barnaut
  ('Barnaut', 'Blanc de Noirs Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/barnaut — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/barnaut
  ('Barnaut', 'Cuvée Edmond', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/barnaut — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/barnaut
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- VINCENT CHARLOT (Mardeuil; also labelled Charlot-Tanneux) ----
-- Producer site refused connection; Gault&Millau + importer The Source / mysa.wine.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Vincent Charlot', 'Le Fruit de ma Passion Extra Brut', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot + https://thesourceimports.com/product-category/vincent-charlot
  ('Vincent Charlot', 'Cuvée Nicolas', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot + https://thesourceimports.com/product-category/vincent-charlot
  ('Vincent Charlot', 'Cuvée Elia Premier Cru', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot + https://thesourceimports.com/product-category/vincent-charlot
  ('Vincent Charlot', '7ème Ciel', 'Mardeuil, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot + https://mysa.wine/pages/producer-profile/champagne-charlot-tanneux
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Vincent Charlot', 'Clos des Futies', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-charlot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot
  ('Vincent Charlot', 'Cuvée Honoré Charlot', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-charlot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot
  ('Vincent Charlot', 'La Dune', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-charlot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot
  ('Vincent Charlot', 'Les Meuniers de Moussy', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-charlot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot
  ('Vincent Charlot', 'L''Or des Basses Ronces', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-charlot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot
  ('Vincent Charlot', 'Cuvée Micheline Tanneux', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-charlot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot
  ('Vincent Charlot', 'En Parure de Roses', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Chardonnay/Meunier', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-charlot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot
  ('Vincent Charlot', 'Le Rubis de la Dune', 'Mardeuil, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-charlot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot
  ('Vincent Charlot', 'L''Extravagant Sans Soufre', 'Mardeuil, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-charlot — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/vincent-charlot
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- LAURENT LEQUART (Passy-Grigny) ----
-- Producer site https://champagne-laurent-lequart.fr/decouverte/, cross-checked on Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Laurent Lequart', 'Réserve', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Réserve Demi-Sec', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Héritière', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Blanc de Blancs', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Blanc de Meunier', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Blanc de Noirs', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Andésyne', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay', 'Sparkling', 'rosé'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Saignée de Meunier', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'rosé'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Prestige', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Millésime', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay', 'Sparkling', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Douceur de Meunier', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Cœur de Cuvée', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Coteaux Champenois Les Clos Moreau', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier', 'White', 'white'),  -- https://champagne-laurent-lequart.fr/decouverte/
  ('Laurent Lequart', 'Coteaux Champenois Le Côteau de Lolo', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Red', 'red')  -- https://champagne-laurent-lequart.fr/decouverte/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Laurent Lequart', 'Parfait de Meunier', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/laurent-lequart — Gault&Millau only; not on current producer page'),  -- https://fr.gaultmillau.com/en/wineries/laurent-lequart
  ('Laurent Lequart', 'Héritage 85', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/laurent-lequart — Gault&Millau only; not on current producer page'),  -- https://fr.gaultmillau.com/en/wineries/laurent-lequart
  ('Laurent Lequart', 'Les Picharmes', 'Passy-Grigny, Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/laurent-lequart — Gault&Millau only; not on current producer page')  -- https://fr.gaultmillau.com/en/wineries/laurent-lequart
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- CHAVOST (Chavot-Courcourt) ----
-- No producer site found; Clos des Millésimes + Bottle of Italy.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Chavost', 'Blanc d''Assemblage Brut Nature', 'Chavot-Courcourt, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.closdesmillesimes.com/366-brands-champagne-chavost.html + https://bottleofitaly.com/en-ch/cantine/chavost
  ('Chavost', 'Blanc de Meunier', 'Chavot-Courcourt, Coteaux Sud d''Épernay, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.closdesmillesimes.com/366-brands-champagne-chavost.html + https://bottleofitaly.com/en-ch/cantine/chavost
  ('Chavost', 'Blanc de Chardonnay', 'Chavot-Courcourt, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.closdesmillesimes.com/366-brands-champagne-chavost.html + https://bottleofitaly.com/en-ch/cantine/chavost
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Chavost', 'Rosé de Saignée Brut Nature', 'Chavot-Courcourt, Coteaux Sud d''Épernay, Champagne, France', null, 'Sparkling', 'rosé', 'Single source 2026-12-06: https://www.closdesmillesimes.com/366-brands-champagne-chavost.html — Clos des Millésimes only'),  -- https://www.closdesmillesimes.com/366-brands-champagne-chavost.html
  ('Chavost', 'Eurêka Brut Nature', 'Chavot-Courcourt, Coteaux Sud d''Épernay, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.closdesmillesimes.com/366-brands-champagne-chavost.html — Clos des Millésimes only')  -- https://www.closdesmillesimes.com/366-brands-champagne-chavost.html
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- LANCELOT-PIENNE (Cramant) ----
-- Producer site https://champagne-lancelot-pienne.fr (7 cuvées), cross-checked on Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Lancelot-Pienne', 'Cuvée Perceval', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://champagne-lancelot-pienne.fr
  ('Lancelot-Pienne', 'Cuvée Marie Lancelot Grand Cru', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-lancelot-pienne.fr
  ('Lancelot-Pienne', 'Table Ronde Grand Cru', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-lancelot-pienne.fr
  ('Lancelot-Pienne', 'Instant Présent', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-lancelot-pienne.fr
  ('Lancelot-Pienne', 'La Dame du Lac Rosé', 'Cramant, Côte des Blancs, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://champagne-lancelot-pienne.fr
  ('Lancelot-Pienne', 'Tradition', 'Cramant, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-lancelot-pienne.fr
  ('Lancelot-Pienne', 'Accord Majeur Extra Brut', 'Cramant, Côte des Blancs, Champagne, France', 'Meunier/Chardonnay/Pinot Noir', 'Sparkling', 'white')  -- https://champagne-lancelot-pienne.fr
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JEAN LALLEMENT ET FILS (Verzenay) ----
-- Producer site https://www.champagne-jean-lallement.fr/, cross-checked on Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Jean Lallement', 'Brut Tradition Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-jean-lallement.fr/
  ('Jean Lallement', 'Brut Réserve Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-jean-lallement.fr/
  ('Jean Lallement', 'Rosé', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.champagne-jean-lallement.fr/
  ('Jean Lallement', 'Millésime', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-jean-lallement.fr/
  ('Jean Lallement', 'Les Perthois Blanc de Noirs', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white')  -- https://www.champagne-jean-lallement.fr/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GUIBORAT (Cramant) ----
-- No producer site found; Gault&Millau + Justerini & Brooks.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Guiborat', 'Téthys', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/guiborat---fils + https://www.justerinis.com/fine-wines/france/champagne/champagne-guiborat (numbered editions .13/.15 etc.)
  ('Guiborat', 'De Caurés à Mont Aigu Grand Cru Extra Brut', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/guiborat---fils + https://www.justerinis.com/fine-wines/france/champagne/champagne-guiborat
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Guiborat', 'Prisme Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/guiborat---fils — Gault&Millau only; numbered editions'),  -- https://fr.gaultmillau.com/en/wineries/guiborat---fils
  ('Guiborat', 'Prohibition Extra Brut', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/guiborat---fils — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/guiborat---fils
  ('Guiborat', 'Le Mont-Aigu', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/guiborat---fils — Gault&Millau only (2008, 2013)')  -- https://fr.gaultmillau.com/en/wineries/guiborat---fils
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- PERTOIS-MORISET (Le Mesnil-sur-Oger) ----
-- Producer site https://www.pertoismoriset.com, cross-checked on Gault&Millau + Premium Grands Crus.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Pertois-Moriset', 'L''Assemblage Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Les Quatre Terroirs Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Édition PM Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Le Rosé Blanc Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Oger Grand Cru', 'Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Cramant Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Chouilly Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Les Jutées', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Les Hauts d''Aillerands', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Les Jeamprins', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Les Hautes Mottes', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pertoismoriset.com
  ('Pertois-Moriset', 'Spécial Club Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.pertoismoriset.com
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DEHOURS & FILS (Cerseuil) ----
-- Producer site https://champagne-dehours.fr (+ /nos-coteaux-champenois), grapes from Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Dehours & Fils', 'Grande Réserve', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'Les Vignes de la Vallée', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'Terre de Meunier', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'Œil de Perdrix', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay', 'Sparkling', 'rosé'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'Le Millésime', 'Cerseuil, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'Terriscope', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'La Croix Joly', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'Les Genevraux', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'La Côte Réserve Perpétuelle', 'Cerseuil, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'Maisoncelle Extra Brut', 'Cerseuil, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'Brisefer Réserve Perpétuelle', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-dehours.fr
  ('Dehours & Fils', 'Coteaux Champenois Les Vignes de Mizy', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Chardonnay', 'White', 'white'),  -- https://champagne-dehours.fr/nos-coteaux-champenois
  ('Dehours & Fils', 'Coteaux Champenois Les Rieux', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Chardonnay', 'White', 'white'),  -- https://champagne-dehours.fr/nos-coteaux-champenois
  ('Dehours & Fils', 'Coteaux Champenois La Croix Joly Rouge', 'Cerseuil, Vallée de la Marne, Champagne, France', 'Meunier', 'Red', 'red')  -- https://champagne-dehours.fr/nos-coteaux-champenois
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BOURGEOIS-DIAZ (Crouttes-sur-Marne) ----
-- No producer site found; Gault&Millau only — all single-source.
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Bourgeois-Diaz', 'BD''3C Brut Nature', 'Crouttes-sur-Marne, Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/bourgeois-diaz — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz
  ('Bourgeois-Diaz', 'BD''3CC', 'Crouttes-sur-Marne, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/bourgeois-diaz — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz
  ('Bourgeois-Diaz', 'BD''M Brut Nature', 'Crouttes-sur-Marne, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/bourgeois-diaz — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz
  ('Bourgeois-Diaz', 'BD''N Blanc de Noirs', 'Crouttes-sur-Marne, Vallée de la Marne, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/bourgeois-diaz — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz
  ('Bourgeois-Diaz', 'B Le Temple Blanc de Blancs', 'Crouttes-sur-Marne, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/bourgeois-diaz — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz
  ('Bourgeois-Diaz', 'RS Rosé', 'Crouttes-sur-Marne, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/bourgeois-diaz — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/bourgeois-diaz
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- ASPASIE (Ariston, Brouillet) ----
-- Producer site https://www.champagneaspasie.com/champagnes/, cross-checked on Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Aspasie', 'Brut Réserve', 'Brouillet, Massif de Saint-Thierry, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagneaspasie.com/champagnes/
  ('Aspasie', 'Brut Rosé', 'Brouillet, Massif de Saint-Thierry, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'rosé'),  -- https://www.champagneaspasie.com/champagnes/
  ('Aspasie', 'Brut Blanc de Blancs', 'Brouillet, Massif de Saint-Thierry, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagneaspasie.com/champagnes/
  ('Aspasie', 'Brut Millésime', 'Brouillet, Massif de Saint-Thierry, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagneaspasie.com/champagnes/
  ('Aspasie', 'Brut Prestige', 'Brouillet, Massif de Saint-Thierry, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagneaspasie.com/champagnes/
  ('Aspasie', 'Brut de Fût', 'Brouillet, Massif de Saint-Thierry, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagneaspasie.com/champagnes/
  ('Aspasie', 'Cépages d''Antan', 'Brouillet, Massif de Saint-Thierry, Champagne, France', 'Petit Meslier/Arbane', 'Sparkling', 'white')  -- https://www.champagneaspasie.com/champagnes/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CLÉMENT PERSEVAL (Chamery) ----
-- No producer site found; Best of Wines only — single-source.
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Clément Perseval', 'Chamery Premier Cru', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://bestofwines.com/champagne-brands/clement-perseval — Best of Wines only'),  -- https://bestofwines.com/champagne-brands/clement-perseval
  ('Clément Perseval', 'Rosé', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé', 'Single source 2026-12-06: https://bestofwines.com/champagne-brands/clement-perseval — Best of Wines only'),  -- https://bestofwines.com/champagne-brands/clement-perseval
  ('Clément Perseval', 'Blanc de Noirs Premier Cru', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://bestofwines.com/champagne-brands/clement-perseval — Best of Wines only'),  -- https://bestofwines.com/champagne-brands/clement-perseval
  ('Clément Perseval', 'Blanc de Blancs Premier Cru', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://bestofwines.com/champagne-brands/clement-perseval — Best of Wines only')  -- https://bestofwines.com/champagne-brands/clement-perseval
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- WARIS-HUBERT (Avize) ----
-- Producer site is JavaScript-only; Gault&Millau + Premium Grands Crus.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Waris-Hubert', 'Lilyale Blanc de Blancs Grand Cru Zéro Dosage', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/waris-hubert + https://www.premiumgrandscrus.com/en/508_champagne-waris-hubert
  ('Waris-Hubert', 'Sophos Blanc de Blancs Grand Cru Extra Brut', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/waris-hubert + https://www.premiumgrandscrus.com/en/508_champagne-waris-hubert
  ('Waris-Hubert', 'Clos de la Corneille Blanc de Blancs Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/waris-hubert + https://www.premiumgrandscrus.com/en/508_champagne-waris-hubert
  ('Waris-Hubert', 'Les Hauts Boquets Blanc de Blancs Premier Cru Extra Brut', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/waris-hubert + https://www.premiumgrandscrus.com/en/508_champagne-waris-hubert
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Waris-Hubert', 'Annexä Blanc de Noirs', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/waris-hubert — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/waris-hubert
  ('Waris-Hubert', 'Blanche Blanc de Blancs Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/waris-hubert — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/waris-hubert
  ('Waris-Hubert', 'Ercanbald Rosé', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/waris-hubert — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/waris-hubert
  ('Waris-Hubert', 'Albescent Blanc de Blancs Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.premiumgrandscrus.com/en/508_champagne-waris-hubert — Premium Grands Crus only'),  -- https://www.premiumgrandscrus.com/en/508_champagne-waris-hubert
  ('Waris-Hubert', 'Estence Premier Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.premiumgrandscrus.com/en/508_champagne-waris-hubert — Premium Grands Crus only'),  -- https://www.premiumgrandscrus.com/en/508_champagne-waris-hubert
  ('Waris-Hubert', 'Succulente Premier Cru Rosé', 'Avize Grand Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'rosé', 'Single source 2026-12-06: https://www.premiumgrandscrus.com/en/508_champagne-waris-hubert — Premium Grands Crus only')  -- https://www.premiumgrandscrus.com/en/508_champagne-waris-hubert
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- GEORGES LAVAL (Cumières) ----
-- Producer site georgeslaval.com refused connections; Gault&Millau + Leon & Son + Berry Bros.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Georges Laval', 'Les Longues Violes', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/georges-laval + https://www.bbr.com/products-20128057448-2012-champagne-georges-laval-les-longues-violes-brut-nature
  ('Georges Laval', 'Les Chênes', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/georges-laval + https://leonandsonwine.com/blogs/news/vincent-lavals-newest-cuvees
  ('Georges Laval', 'Cumières Premier Cru Brut Nature', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Meunier/Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/georges-laval + https://leonandsonwine.com/blogs/news/vincent-lavals-newest-cuvees
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Georges Laval', 'Vignes de Mon Oncle', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Meunier/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://leonandsonwine.com/blogs/news/vincent-lavals-newest-cuvees — Leon & Son only (new cuvée)'),  -- https://leonandsonwine.com/blogs/news/vincent-lavals-newest-cuvees
  ('Georges Laval', 'Coteaux Champenois Cumières Rouge', 'Coteaux Champenois, Cumières, Champagne, France', 'Pinot Noir', 'Red', 'red', 'Single source 2026-12-06: https://leonandsonwine.com/blogs/news/vincent-lavals-newest-cuvees — Leon & Son only')  -- https://leonandsonwine.com/blogs/news/vincent-lavals-newest-cuvees
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- BENOÎT LAHAYE (Bouzy) ----
-- Producer site does not resolve; Gault&Millau (10 cuvées) + cavesa.ch.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Benoît Lahaye', 'Le Jardin de la Grosse Pierre', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/benoit-lahaye + cavesa.ch
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Benoît Lahaye', 'Blanc de Blancs Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/benoit-lahaye — Gault&Millau only')  -- https://fr.gaultmillau.com/fr/wineries/benoit-lahaye
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- EGLY-OURIET (Ambonnay) ----
-- Gault&Millau https://fr.gaultmillau.com/fr/wineries/egly-ouriet + US importer Skurnik https://www.skurnik.com/producer/egly-ouriet/ (both full lists).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Egly-Ouriet', 'Grand Cru Extra Brut', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/egly-ouriet + https://www.skurnik.com/producer/egly-ouriet/
  ('Egly-Ouriet', 'VP Vieillissement Prolongé Extra Brut Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/egly-ouriet + https://www.skurnik.com/producer/egly-ouriet/
  ('Egly-Ouriet', 'Les Crayères Vieilles Vignes Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/egly-ouriet + https://www.skurnik.com/producer/egly-ouriet/
  ('Egly-Ouriet', 'Les Vignes de Vrigny Premier Cru', 'Vrigny Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/egly-ouriet + https://www.skurnik.com/producer/egly-ouriet/
  ('Egly-Ouriet', 'Les Vignes de Bisseuil Premier Cru', 'Bisseuil Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/egly-ouriet + https://www.skurnik.com/producer/egly-ouriet/
  ('Egly-Ouriet', 'Les Prémices', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/egly-ouriet + https://www.skurnik.com/producer/egly-ouriet/
  ('Egly-Ouriet', 'Millésime Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/egly-ouriet + https://www.skurnik.com/producer/egly-ouriet/
  ('Egly-Ouriet', 'Coteaux Champenois Ambonnay Rouge Cuvée des Grands Côtés Vieilles Vignes', 'Coteaux Champenois, Ambonnay, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://fr.gaultmillau.com/fr/wineries/egly-ouriet + https://www.skurnik.com/producer/egly-ouriet/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BÉRÊCHE ET FILS (Ludes) ----
-- Producer site shows only an age gate; Gault&Millau https://fr.gaultmillau.com/en/wineries/bereche---fils + US importer Rare Wine Co. https://rarewineco.com/growers/bereche-et-fils-99/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Bérêche & Fils', 'Brut Réserve', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/bereche---fils + https://rarewineco.com/growers/bereche-et-fils-99/
  ('Bérêche & Fils', 'Les Beaux Regards', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/bereche---fils + https://rarewineco.com/growers/bereche-et-fils-99/
  ('Bérêche & Fils', 'Rive Gauche', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/bereche---fils + https://rarewineco.com/growers/bereche-et-fils-99/
  ('Bérêche & Fils', 'Campania Remensis', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/bereche---fils + https://rarewineco.com/growers/bereche-et-fils-99/
  ('Bérêche & Fils', 'Le Cran Premier Cru', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/bereche---fils + https://rarewineco.com/growers/bereche-et-fils-99/
  ('Bérêche & Fils', 'Reflet d''Antan', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/bereche---fils + https://rarewineco.com/growers/bereche-et-fils-99/
  ('Bérêche & Fils', 'Rilly-la-Montagne Premier Cru', 'Rilly-la-Montagne Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/bereche---fils + https://rarewineco.com/growers/bereche-et-fils-99/ (discontinued after 2020)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Bérêche & Fils', 'Mailly Grand Cru Les Chalois', 'Mailly Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://rarewineco.com/growers/bereche-et-fils-99/ — Rare Wine Co. only'),  -- https://rarewineco.com/growers/bereche-et-fils-99/
  ('Bérêche & Fils', 'Aÿ Grand Cru', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://rarewineco.com/growers/bereche-et-fils-99/ — Rare Wine Co. only'),  -- https://rarewineco.com/growers/bereche-et-fils-99/
  ('Bérêche & Fils', 'Ambonnay Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://rarewineco.com/growers/bereche-et-fils-99/ — Rare Wine Co. only'),  -- https://rarewineco.com/growers/bereche-et-fils-99/
  ('Bérêche & Fils', 'Cramant Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://rarewineco.com/growers/bereche-et-fils-99/ — Rare Wine Co. only')  -- https://rarewineco.com/growers/bereche-et-fils-99/
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- VILMART & CIE (Rilly-la-Montagne) ----
-- Producer site https://champagnevilmart.fr/nos-vins/ (full current range).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Vilmart & Cie', 'Grande Réserve', 'Rilly-la-Montagne Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagnevilmart.fr/nos-vins/
  ('Vilmart & Cie', 'Grand Cellier', 'Rilly-la-Montagne Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://champagnevilmart.fr/vins/grand-cellier-fr/
  ('Vilmart & Cie', 'Grand Cellier d''Or', 'Rilly-la-Montagne Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagnevilmart.fr/nos-vins/
  ('Vilmart & Cie', 'Cœur de Cuvée', 'Rilly-la-Montagne Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagnevilmart.fr/nos-vins/
  ('Vilmart & Cie', 'Blanc de Blancs', 'Rilly-la-Montagne Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagnevilmart.fr/nos-vins/
  ('Vilmart & Cie', 'Blanc de Noirs', 'Rilly-la-Montagne Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://champagnevilmart.fr/nos-vins/
  ('Vilmart & Cie', 'Cuvée Rubis', 'Rilly-la-Montagne Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),  -- https://champagnevilmart.fr/vins/cuvee-rubis-fr/
  ('Vilmart & Cie', 'Emotion', 'Rilly-la-Montagne Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé')  -- https://champagnevilmart.fr/vins/emotion-2016/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- EMMANUEL BROCHET (Villers-aux-Nœuds) ----
-- Gault&Millau https://fr.gaultmillau.com/fr/wineries/emmanuel-brochet + lapassionduvin.com tasting thread.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Emmanuel Brochet', 'Le Mont Benoit', 'Villers-aux-Nœuds Premier Cru, Montagne de Reims, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/emmanuel-brochet + https://www.lapassionduvin.com/champagne/38414-champagne-emmanuel-brochet
  ('Emmanuel Brochet', 'Les Hauts Meuniers', 'Villers-aux-Nœuds Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/emmanuel-brochet + https://www.lapassionduvin.com/champagne/38414-champagne-emmanuel-brochet
  ('Emmanuel Brochet', 'Les Hauts Chardonnays', 'Villers-aux-Nœuds Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/emmanuel-brochet + https://www.lapassionduvin.com/champagne/38414-champagne-emmanuel-brochet
  ('Emmanuel Brochet', 'La Motelle Rosé de Saignée Extra Brut', 'Villers-aux-Nœuds Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/fr/wineries/emmanuel-brochet + https://www.lapassionduvin.com/champagne/38414-champagne-emmanuel-brochet
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VOUETTE ET SORBÉE (Buxières-sur-Arce) ----
-- Importer European Cellars https://europeancellars.com/producer/champagne-vouette-et-sorbee/ + Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Vouette et Sorbée', 'Fidèle', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://europeancellars.com/producer/champagne-vouette-et-sorbee/ + https://fr.gaultmillau.com/fr/wineries/vouette-et-sorbee
  ('Vouette et Sorbée', 'Blanc d''Argile', 'Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://europeancellars.com/producer/champagne-vouette-et-sorbee/ + https://fr.gaultmillau.com/fr/wineries/vouette-et-sorbee
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PANNIER (Château-Thierry) ----
-- Producer site https://www.champagnepannier.com/en/ range pages.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Pannier', 'Sélection Brut', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnepannier.com/en/gamme-great-classics/10
  ('Pannier', 'Exact Extra Brut', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnepannier.com/en/gamme-great-classics/10
  ('Pannier', 'Rosé Brut', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagnepannier.com/en/gamme-great-classics/10
  ('Pannier', 'Séduction Demi-Sec', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnepannier.com/en/gamme-great-classics/10
  ('Pannier', 'Blanc de Blancs', 'Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnepannier.com/en/gamme-great-classics/10
  ('Pannier', 'Vintage', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnepannier.com/en/gamme-vintages/11
  ('Pannier', 'Blanc de Noirs', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnepannier.com/en/gamme-vintages/11
  ('Pannier', 'Blanc Velours', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnepannier.com/en/gamme-velours-collection/12
  ('Pannier', 'Rosé Velours', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagnepannier.com/en/gamme-velours-collection/12
  ('Pannier', 'Rubis Velours', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagnepannier.com/en/gamme-velours-collection/12
  ('Pannier', 'Égérie', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnepannier.com/en/gamme-egerie-collection/13
  ('Pannier', 'Égérie Rosé', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagnepannier.com/en/gamme-egerie-collection/13
  ('Pannier', 'L''Ode au Meunier Leuvrigny', 'Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.champagnepannier.com/en/gamme-l-ode-au-meunier/16
  ('Pannier', 'L''Ode au Meunier Venteuil', 'Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white')  -- https://www.champagnepannier.com/en/gamme-l-ode-au-meunier/16
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MERCIER (Épernay) ----
-- Producer site https://www.champagnemercier.com/en/our-wines
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Mercier', 'Brut', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnemercier.com/en/our-wines/mercier-brut
  ('Mercier', 'Brut Rosé', 'Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagnemercier.com/en/our-wines/mercier-brut-rose
  ('Mercier', 'Blanc de Noirs', 'Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://www.champagnemercier.com/en/our-wines/blanc-de-noirs
  ('Mercier', 'Vintage', 'Champagne, France', null, 'Sparkling', 'white')  -- https://www.champagnemercier.com/en/our-wines
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LALLIER (Aÿ) ----
-- Producer site https://www.champagne-lallier.com/en-us/ (menus + product sitemap).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Lallier', 'Réflexion', 'Aÿ, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-lallier.com/en-us/our-collections/reflexions-r/r-022/ (numbered editions R.016-R.022)
  ('Lallier', 'Réflexion Brut Rosé', 'Aÿ, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagne-lallier.com/en-us/ (R.021 Brut Rosé)
  ('Lallier', 'Blanc de Blancs', 'Aÿ, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-lallier.com/en-us/our-collections/blanc-de-blancs/
  ('Lallier', 'Blanc de Noirs', 'Aÿ, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-lallier.com/products/blanc-de-noirs/
  ('Lallier', 'Millésimé', 'Aÿ, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-lallier.com/en-us/
  ('Lallier', 'Les Sous', 'Aÿ, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-lallier.com/en-us/ (Prestige)
  ('Lallier', 'Loridon', 'Aÿ, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-lallier.com/products/loridon/
  ('Lallier', 'Ouvrage', 'Aÿ, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white')  -- https://www.champagne-lallier.com/products/ouvrage/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DE VENOGE (Épernay) ----
-- Producer site https://champagnedevenoge.com/en/the-cuvees/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('De Venoge', 'Cordon Bleu Brut', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Cordon Bleu Extra Brut', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Cordon Bleu Brut Rosé', 'Champagne, France', null, 'Sparkling', 'rosé'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Cordon Bleu Vintage', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Cordon Bleu Blanc de Noirs', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Princes Blanc de Blancs', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Princes Blanc de Noirs', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Princes Extra Brut', 'Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Princes Rosé', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Princes Brut', 'Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Louis XV Brut', 'Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Louis XV Rosé', 'Champagne, France', null, 'Sparkling', 'rosé'),  -- https://champagnedevenoge.com/en/the-cuvees/
  ('De Venoge', 'Louis d''Or', 'Champagne, France', null, 'Sparkling', 'white')  -- https://champagnedevenoge.com/en/the-cuvees/ (1995 limited edition)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CATTIER (Chigny-les-Roses) ----
-- Producer site https://www.cattier.com/en/ (per-cuvée pages).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Cattier', 'Brut Icône', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.cattier.com/en/brut-icone-en/
  ('Cattier', 'Brut Quartz', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.cattier.com/en/brut-quartz-en/
  ('Cattier', 'Brut', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.cattier.com/en/brut-en/
  ('Cattier', 'Brut Blanc de Blancs', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.cattier.com/en/brut-blanc-de-blancs-en/
  ('Cattier', 'Brut Blanc de Noirs', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.cattier.com/en/brut-blanc-de-noirs-en/
  ('Cattier', 'Brut Rosé', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.cattier.com/en/brut-rose-en/
  ('Cattier', 'Brut Nature', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.cattier.com/en/brut-nature-en/
  ('Cattier', 'Brut Millésime', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.cattier.com/en/brut-millesime-2014-en/
  ('Cattier', 'Saphir', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.cattier.com/en/saphir-en/
  ('Cattier', 'Dry', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.cattier.com/en/dry-en/
  ('Cattier', 'Clos du Moulin', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.cattier.com/en/clos-du-moulin-en/
  ('Cattier', 'Clos du Moulin Rosé', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.cattier.com/en/clos-moulin-rose-en/
  ('Cattier', 'Meunier Millésime Premier Cru', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.cattier.com/en/meunier-millesime-2018-premier-cru/
  ('Cattier', 'Blanc de Blancs Millésime Premier Cru', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.cattier.com/en/519/
  ('Cattier', 'Collection L''Aventure Or Blanc de Blancs Premier Cru', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.cattier.com/en/collection-laventure-or-blanc-de-blancs-brut-premier-cru/
  ('Cattier', 'Collection L''Aventure Argent Blanc de Blancs Premier Cru', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.cattier.com/en/collection-laventure-or-blanc-de-blancs-brut-premier-cru-2/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ARMAND DE BRIGNAC ----
-- Producer site https://armanddebrignac.com/la-collection/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Armand de Brignac', 'Brut Gold', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.armanddebrignac.com/products/brut-gold/
  ('Armand de Brignac', 'Rosé', 'Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.armanddebrignac.com/products/rose/
  ('Armand de Brignac', 'Brut Green', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.armanddebrignac.com/products/brut-gold-limited-edition-green/
  ('Armand de Brignac', 'Demi-Sec', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.armanddebrignac.com/products/demi-sec/
  ('Armand de Brignac', 'Blanc de Blancs', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.armanddebrignac.com/products/blanc-de-blancs/
  ('Armand de Brignac', 'Blanc de Noirs Assemblage No. 4', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.armanddebrignac.com/products/blanc-de-noirs-assemblage-no4/
  ('Armand de Brignac', 'Blanc de Noirs Assemblage No. 5', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.armanddebrignac.com/products/blanc-de-noirsassemblage-no5/
  ('Armand de Brignac', 'Blanc de Noirs Vintage', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white')  -- https://www.armanddebrignac.com/products/blanc-de-noirs-vintage2015/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PALMER & CO. (Reims) ----
-- Producer site returned HTTP 429; Gault&Millau https://fr.gaultmillau.com/en/wineries/palmer---co + Falstaff https://www.falstaff.com/at/winzer/champagne-palmer-co
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Palmer & Co.', 'Brut Réserve', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/palmer---co + https://www.falstaff.com/at/winzer/champagne-palmer-co
  ('Palmer & Co.', 'Blanc de Blancs', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/palmer---co + https://www.falstaff.com/at/winzer/champagne-palmer-co
  ('Palmer & Co.', 'Blanc de Noirs', 'Champagne, France', 'Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/palmer---co + https://www.falstaff.com/at/winzer/champagne-palmer-co
  ('Palmer & Co.', 'Rosé Solera', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/palmer---co + https://www.falstaff.com/at/winzer/champagne-palmer-co
  ('Palmer & Co.', 'Extra Réserve', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/palmer---co + https://www.falstaff.com/at/winzer/champagne-palmer-co
  ('Palmer & Co.', 'Amazone de Palmer', 'Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/palmer---co + https://www.falstaff.com/at/winzer/champagne-palmer-co
  ('Palmer & Co.', 'Grands Terroirs', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/palmer---co + https://www.falstaff.com/at/winzer/champagne-palmer-co
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Palmer & Co.', 'Réserve Nature', 'Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/palmer---co — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/palmer---co
  ('Palmer & Co.', 'Vintage', 'Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/palmer---co — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/palmer---co
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- DE CASTELLANE (Épernay) ----
-- Producer site https://www.castellane.com/fr/nos-champagnes (age-gated menu).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('De Castellane', 'Brut', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://www.castellane.com/fr/champagne/1/brut
  ('De Castellane', 'Brut Rosé', 'Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.castellane.com/fr/champagne/4/brut-rose
  ('De Castellane', 'Demi-Sec', 'Champagne, France', null, 'Sparkling', 'white')  -- https://www.castellane.com/fr/champagne/5/demi-sec
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('De Castellane', 'Cuvée Commodore', 'Champagne, France', 'Pinot Noir/Meunier/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.hachette-vins.com/guide-vins/producteurs/3189/de-castellane — Hachette only; not on current producer site')  -- https://www.hachette-vins.com/guide-vins/producteurs/3189/de-castellane
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- JACQUART (Reims) ----
-- Producer site https://www.champagne-jacquart.com/en/our-champagne/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Jacquart', 'Mosaïque Brut', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-jacquart.com/en/our-champagne/
  ('Jacquart', 'Mosaïque Extra Brut', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-jacquart.com/en/our-champagne/
  ('Jacquart', 'Mosaïque Demi-Sec', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-jacquart.com/en/our-champagne/
  ('Jacquart', 'Signature Brut', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-jacquart.com/en/our-champagne/
  ('Jacquart', 'Signature Rosé', 'Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagne-jacquart.com/en/our-champagne/
  ('Jacquart', 'Blanc de Blancs', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-jacquart.com/en/our-champagne/
  ('Jacquart', 'Cuvée Alpha Brut', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-jacquart.com/en/our-champagne/
  ('Jacquart', 'Cuvée Alpha Rosé', 'Champagne, France', null, 'Sparkling', 'rosé')  -- https://www.champagne-jacquart.com/en/our-champagne/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FREREJEAN FRÈRES (Avize) ----
-- Producer site https://www.frerejeanfreres.com/products/...
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Frerejean Frères', 'Grande Réserve', 'Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.frerejeanfreres.com/products/grande-reserve
  ('Frerejean Frères', 'Brut Premier Cru', 'Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.frerejeanfreres.com/products/brut-premier-cru
  ('Frerejean Frères', 'Extra Brut Premier Cru', 'Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.frerejeanfreres.com/products/extra-brut-premier-cru
  ('Frerejean Frères', 'Blanc de Blancs Premier Cru', 'Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.frerejeanfreres.com/products/blanc-de-blancs-premier-cru
  ('Frerejean Frères', 'Rosé Premier Cru', 'Côte des Blancs, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.frerejeanfreres.com/products/rose-premier-cru
  ('Frerejean Frères', 'Cuvée des Hussards', 'Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.frerejeanfreres.com/products/cuvee-des-hussards
  ('Frerejean Frères', 'VV26 Grand Cru', 'Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.frerejeanfreres.com/products/vv26-grand-cru
  ('Frerejean Frères', 'Blanc de Blancs Grand Cru', 'Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.frerejeanfreres.com/products/blanc-de-blancs-grand-cru-magnum
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VINCENT COUCHE (Buxeuil, Côte des Bar) ----
-- Producer site https://vincent-couche.com/champagne.html; grapes from Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Vincent Couche', 'Élégance', 'Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://vincent-couche.com/champagne.html
  ('Vincent Couche', 'Rosé Désir', 'Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),  -- https://vincent-couche.com/champagne/buxeuil-cote-des-bar/rose-desir.html
  ('Vincent Couche', 'Chloé', 'Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://vincent-couche.com/champagne/chloe.html
  ('Vincent Couche', 'Millésime', 'Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://vincent-couche.com/champagne.html
  ('Vincent Couche', 'Millésime Rosé', 'Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),  -- https://vincent-couche.com/champagne.html
  ('Vincent Couche', 'Sensation', 'Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://vincent-couche.com/champagne.html
  ('Vincent Couche', 'ADN Montgueux', 'Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://vincent-couche.com/champagne.html
  ('Vincent Couche', 'ADN Buxeuil', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white')  -- https://vincent-couche.com/champagne.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Vincent Couche', 'Réserve Intemporelle', 'Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-couche — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/vincent-couche
  ('Vincent Couche', 'Sélection Parcellaire', 'Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/vincent-couche — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/vincent-couche
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- RARE CHAMPAGNE (Reims) ----
-- Producer site https://www.rare-champagne.com/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Rare Champagne', 'Rare Millésime', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.rare-champagne.com/en/millesimes/rare-millesime-2013
  ('Rare Champagne', 'Rare Rosé Millésime', 'Champagne, France', null, 'Sparkling', 'rosé')  -- https://www.rare-champagne.com/en/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HEIDSIECK & CO. MONOPOLE (Épernay) ----
-- Producer site https://www.heidsieckandco-monopole.com/our-cuvees
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Heidsieck & Co. Monopole', 'Blue Top', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.heidsieckandco-monopole.com/our-cuvees
  ('Heidsieck & Co. Monopole', 'Rose Top', 'Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.heidsieckandco-monopole.com/our-cuvees
  ('Heidsieck & Co. Monopole', 'Silver Top', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.heidsieckandco-monopole.com/our-cuvees
  ('Heidsieck & Co. Monopole', 'White Top Premier Cru', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.heidsieckandco-monopole.com/our-cuvees
  ('Heidsieck & Co. Monopole', 'Gold Top', 'Champagne, France', null, 'Sparkling', 'white')  -- https://www.heidsieckandco-monopole.com/our-cuvees
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DELAVENNE (Bouzy) ----
-- Producer site refused connection; Gault&Millau https://fr.gaultmillau.com/en/wineries/delavenne + Hachette + vino.com.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Delavenne', 'Réserve Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/delavenne + https://www.hachette-vins.com/guide-vins/producteurs/13479/champagne-delavenne-pere-et-fils/
  ('Delavenne', 'Tradition', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/delavenne + https://www.hachette-vins.com/guide-vins/producteurs/13479/champagne-delavenne-pere-et-fils/
  ('Delavenne', 'Brut Nature Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/delavenne + https://www.vino.com/en/produttore/-delavenne
  ('Delavenne', 'Rosé Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/delavenne + https://www.hachette-vins.com/guide-vins/producteurs/13479/champagne-delavenne-pere-et-fils/
  ('Delavenne', 'Amour de Louise Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://www.vino.com/en/produttore/-delavenne + https://www.hachette-vins.com/guide-vins/producteurs/13479/champagne-delavenne-pere-et-fils/
  ('Delavenne', 'Demi-Sec Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white')  -- https://www.hachette-vins.com/guide-vins/producteurs/13479/champagne-delavenne-pere-et-fils/ + https://www.vino.com/en/produttore/-delavenne
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Delavenne', 'Blanc de Blancs Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/delavenne — one page only'),  -- https://fr.gaultmillau.com/en/wineries/delavenne
  ('Delavenne', 'Balbiacus Blanc de Noirs Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.vino.com/en/produttore/-delavenne — one page only')  -- https://www.vino.com/en/produttore/-delavenne
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- GOSSET-BRABANT (Aÿ) ----
-- Producer domain lapsed; Gault&Millau https://fr.gaultmillau.com/en/wineries/gosset-brabant + Decanter reviews.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Gosset-Brabant', 'Noirs d''Aÿ Grand Cru', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gosset-brabant + https://www.decanter.com/wine-reviews/search/gosset-brabant/2/
  ('Gosset-Brabant', 'Réserve Grand Cru', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gosset-brabant + https://www.decanter.com/wine-reviews/search/gosset-brabant/2/
  ('Gosset-Brabant', 'Tradition Premier Cru', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gosset-brabant + https://www.decanter.com/wine-reviews/search/gosset-brabant/2/
  ('Gosset-Brabant', 'Nature Grand Cru', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gosset-brabant + https://www.decanter.com/wine-reviews/search/gosset-brabant/2/
  ('Gosset-Brabant', 'Rosé Premier Cru', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/gosset-brabant + https://www.decanter.com/wine-reviews/search/gosset-brabant/2/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Gosset-Brabant', 'Cuvée Gabriel', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/gosset-brabant — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/gosset-brabant
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- MOUTARD (Buxeuil, Côte des Bar) ----
-- Producer pages https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html + shop https://www.boutiquemoutard.com/champagne.html (page 1 of 3 read).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Moutard', 'Brut Grande Cuvée', 'Côte des Bar, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Brut Rosé de Cuvaison', 'Côte des Bar, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Champ Persin Blanc de Blancs', 'Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Brut Nature', 'Côte des Bar, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.boutiquemoutard.com/champagne.html
  ('Moutard', 'Demi-Sec', 'Côte des Bar, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.boutiquemoutard.com/champagne.html
  ('Moutard', 'Brut Pinot Blanc', 'Côte des Bar, Champagne, France', 'Pinot Blanc', 'Sparkling', 'white'),  -- https://www.boutiquemoutard.com/champagne.html
  ('Moutard', 'Chardonnay Bio', 'Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.boutiquemoutard.com/champagne.html
  ('Moutard', 'Cuvée des 2 Soeurs', 'Côte des Bar, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Cuvée des 6 Cépages', 'Côte des Bar, Champagne, France', 'Arbane/Petit Meslier/Pinot Blanc/Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Cuvée des 6 Cépages Rosé', 'Côte des Bar, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.boutiquemoutard.com/champagne.html
  ('Moutard', 'M de Moutard Ice', 'Côte des Bar, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Petit Meslier', 'Côte des Bar, Champagne, France', 'Petit Meslier', 'Sparkling', 'white'),  -- https://www.boutiquemoutard.com/champagne.html
  ('Moutard', 'Arbane Vieilles Vignes', 'Côte des Bar, Champagne, France', 'Arbane', 'Sparkling', 'white'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Richardot Pinot Noir Vieilles Vignes', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Les Troncs Pinot Noir', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Les Perrières Pinot Noir', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Vignes Chiennes Chardonnay', 'Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
  ('Moutard', 'Cuvée Pinot Noir Sans Soufre', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white')  -- https://www.famillemoutard.com/fr/la-collection-vins-spiritueux/champagne-moutard.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LE MESNIL (Union des Propriétaires Récoltants, Le Mesnil-sur-Oger) ----
-- Producer shop https://www.champagnelemesnil.com/collections/...
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Le Mesnil', 'Le Mesnil Brut Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnelemesnil.com/collections/le-mesnil-brut
  ('Le Mesnil', 'Le Mesnil Extra Brut Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnelemesnil.com/collections/le-mesnil-extra-brut
  ('Le Mesnil', 'Le Mesnil Demi-Sec Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnelemesnil.com/collections/le-mesnil-demi-sec
  ('Le Mesnil', 'Coeur de Mesnil Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnelemesnil.com/collections/le-mesnil-coeur-de-mesnil-2012
  ('Le Mesnil', 'Sublime Rosé Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagnelemesnil.com/collections/sublime-rose
  ('Le Mesnil', 'Héritage Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnelemesnil.com/collections/grand-cru-heptallesime
  ('Le Mesnil', 'Sublime Millésime Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnelemesnil.com/collections/sublime-millesime-2017
  ('Le Mesnil', 'Le Mesnil Millésime Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnelemesnil.com/collections/le-mesnil-millesime-2014
  ('Le Mesnil', 'Le Mesnil Prestige Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.champagnelemesnil.com/collections/le-mesnil-prestige-2007
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LAHERTE FRÈRES (Chavot) ----
-- Producer site https://www.champagne-laherte.com (16 current cuvées), cross-checked on Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Laherte Frères', 'Ultradition Brut Rosé', 'Chavot, Coteaux Sud d''Épernay, Champagne, France', 'Meunier', 'Sparkling', 'rosé'),  -- https://www.champagne-laherte.com
  ('Laherte Frères', 'Les 7', 'Chavot, Coteaux Sud d''Épernay, Champagne, France', 'Meunier/Chardonnay/Pinot Noir/Pinot Blanc/Pinot Gris/Arbane/Petit Meslier', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com
  ('Laherte Frères', 'Les Beaudiers Rosé de Saignée', 'Chavot, Coteaux Sud d''Épernay, Champagne, France', 'Meunier', 'Sparkling', 'rosé'),  -- https://www.champagne-laherte.com
  ('Laherte Frères', 'Nature de Craie Premier Cru', 'Chavot, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com
  ('Laherte Frères', 'Petit Meslier Extra Brut', 'Chavot, Coteaux Sud d''Épernay, Champagne, France', 'Petit Meslier', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com
  ('Laherte Frères', 'Bouzy Grand Cru Blanc de Noirs', 'Chavot, Coteaux Sud d''Épernay, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com
  ('Laherte Frères', 'Les Rouges Maisons Blanc de Noirs', 'Chavot, Coteaux Sud d''Épernay, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-laherte.com
  ('Laherte Frères', 'Blanc de Noirs Brut Nature', 'Chavot, Coteaux Sud d''Épernay, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white')  -- https://www.champagne-laherte.com
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARGUET (Ambonnay) ----
-- Producer site https://champagne-marguet.fr/les-champagnes/ (21 items) + /la-gamme-sapience/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Marguet', 'Yuman Blanc de Blancs', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Shaman Rosé', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Le Parc Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Les Saints Rémys Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Sapience Rosé', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://champagne-marguet.fr/la-gamme-sapience/
  ('Marguet', 'Chouilly Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Le Mesnil-sur-Oger Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Oger Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Verzy Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Vertus Premier Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Coteaux Champenois Ambonnay Blanc', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'White', 'white'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Coteaux Champenois Ambonnay Rouge', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red'),  -- https://champagne-marguet.fr/les-champagnes/
  ('Marguet', 'Coteaux Champenois Bouzy Rouge', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://champagne-marguet.fr/les-champagnes/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PAUL BARA (Bouzy) ----
-- Producer range page https://www.champagnepaulbara.com/gamme-de-caractere/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Paul Bara', 'Brut Réserve Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnepaulbara.com/gamme-de-caractere/
  ('Paul Bara', 'Extra Brut Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnepaulbara.com/gamme-de-caractere/
  ('Paul Bara', 'Grand Rosé Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagnepaulbara.com/gamme-de-caractere/
  ('Paul Bara', 'Grand Millésime Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnepaulbara.com/gamme-de-caractere/
  ('Paul Bara', 'Spécial Club Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnepaulbara.com/gamme-de-caractere/
  ('Paul Bara', 'Spécial Club Rosé Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagnepaulbara.com/gamme-de-caractere/
  ('Paul Bara', 'Comtesse Marie de France Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnepaulbara.com/gamme-de-caractere/
  ('Paul Bara', 'Annonciade Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnepaulbara.com/gamme-de-caractere/
  ('Paul Bara', 'L''Audacieuse Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnepaulbara.com/gamme-de-caractere/
  ('Paul Bara', 'Coteaux Champenois Bouzy Rouge', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://www.champagnepaulbara.com/gamme-de-caractere/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GASTON CHIQUET (Dizy) ----
-- Gault&Millau https://fr.gaultmillau.com/fr/wineries/gaston-chiquet + importer Skurnik https://www.skurnik.com/producer/gaston-chiquet/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Gaston Chiquet', 'Tradition Premier Cru', 'Dizy Premier Cru, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/gaston-chiquet + https://www.skurnik.com/producer/gaston-chiquet/
  ('Gaston Chiquet', 'Cuvée de Réserve', 'Dizy Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/gaston-chiquet + https://www.skurnik.com/producer/gaston-chiquet/
  ('Gaston Chiquet', 'Blanc de Blancs d''Aÿ Grand Cru', 'Dizy Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/gaston-chiquet + https://www.skurnik.com/producer/gaston-chiquet/
  ('Gaston Chiquet', 'Spécial Club Vauzelle Grand Cru', 'Dizy Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/gaston-chiquet + https://www.skurnik.com/producer/gaston-chiquet/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- RENÉ GEOFFROY (Aÿ / Cumières) ----
-- Producer site https://www.champagne-geoffroy.com (16 cuvées), cross-checked on Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('René Geoffroy', 'Pureté', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-geoffroy.com
  ('René Geoffroy', 'Terre', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-geoffroy.com
  ('René Geoffroy', 'Blanc de Rose', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagne-geoffroy.com
  ('René Geoffroy', 'Les Collinardins', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-geoffroy.com
  ('René Geoffroy', 'Les Tiersaudes', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.champagne-geoffroy.com
  ('René Geoffroy', 'Les Houtrants Complantés', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-geoffroy.com
  ('René Geoffroy', 'Coteaux Champenois Cumières Rouge', 'Cumières Premier Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://www.champagne-geoffroy.com
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MOUZON-LEROUX (Verzy) ----
-- Producer range page https://www.champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html (8 cuvées), cross-checked on Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Mouzon-Leroux', 'L''Incandescent', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html
  ('Mouzon-Leroux', 'L''Ascendant', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html
  ('Mouzon-Leroux', 'L''Ineffable', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html
  ('Mouzon-Leroux', 'L''Angélique', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html
  ('Mouzon-Leroux', 'Les Fervins', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html
  ('Mouzon-Leroux', 'L''Opiniâtre', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html
  ('Mouzon-Leroux', 'L''Exaltant', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white')  -- https://www.champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- OLIVIER HORIOT (Les Riceys) ----
-- Importer Louis/Dressner full list https://www.louisdressner.com/producers/Horiot + Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Olivier Horiot', 'Sève Blanc de Noirs', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.louisdressner.com/producers/Horiot + https://fr.gaultmillau.com/fr/wineries/olivier-horiot
  ('Olivier Horiot', 'Sève Rosé de Saignée', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé')  -- https://www.louisdressner.com/producers/Horiot + https://fr.gaultmillau.com/fr/wineries/olivier-horiot
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Olivier Horiot', 'Soléra', 'Les Riceys, Côte des Bar, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.louisdressner.com/producers/Horiot — importer page only'),  -- https://www.louisdressner.com/producers/Horiot
  ('Olivier Horiot', 'Ailleurs', 'Les Riceys, Côte des Bar, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.louisdressner.com/producers/Horiot — importer page only'),  -- https://www.louisdressner.com/producers/Horiot
  ('Olivier Horiot', 'Envol', 'Les Riceys, Côte des Bar, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.louisdressner.com/producers/Horiot — importer page only'),  -- https://www.louisdressner.com/producers/Horiot
  ('Olivier Horiot', 'Arbane', 'Les Riceys, Côte des Bar, Champagne, France', 'Arbane', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.louisdressner.com/producers/Horiot — importer page only'),  -- https://www.louisdressner.com/producers/Horiot
  ('Olivier Horiot', 'Rosé des Riceys En Valingrain', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Rosé', 'rosé', 'Single source 2026-12-06: https://www.louisdressner.com/producers/Horiot — importer page only'),  -- https://www.louisdressner.com/producers/Horiot
  ('Olivier Horiot', 'Rosé des Riceys En Barmont', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Rosé', 'rosé', 'Single source 2026-12-06: https://www.louisdressner.com/producers/Horiot — importer page only'),  -- https://www.louisdressner.com/producers/Horiot
  ('Olivier Horiot', 'Coteaux Champenois Riceys Blanc En Valingrain', 'Les Riceys, Côte des Bar, Champagne, France', 'Chardonnay/Pinot Blanc', 'White', 'white', 'Single source 2026-12-06: https://www.louisdressner.com/producers/Horiot — importer page only'),  -- https://www.louisdressner.com/producers/Horiot
  ('Olivier Horiot', 'Coteaux Champenois Riceys Rouge En Barmont', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Red', 'red', 'Single source 2026-12-06: https://www.louisdressner.com/producers/Horiot — importer page only')  -- https://www.louisdressner.com/producers/Horiot
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- CHRISTOPHE MIGNON (Festigny) ----
-- Producer site https://www.champagne-christophe-mignon.com (current range), cross-checked on Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Christophe Mignon', 'ADN de Meunier Brut Nature', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.champagne-christophe-mignon.com
  ('Christophe Mignon', 'ADN de Meunier Extra Brut', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.champagne-christophe-mignon.com
  ('Christophe Mignon', 'ADN de Meunier Rosé', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'rosé'),  -- https://www.champagne-christophe-mignon.com
  ('Christophe Mignon', 'ADN de Meunier Rosé de Saignée', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'rosé'),  -- https://www.champagne-christophe-mignon.com
  ('Christophe Mignon', 'ADN de Meunier Millésime', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.champagne-christophe-mignon.com
  ('Christophe Mignon', 'ADN de Foudre Meunier', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.champagne-christophe-mignon.com
  ('Christophe Mignon', 'ADN de Foudre Pinot Noir', 'Festigny, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-christophe-mignon.com
  ('Christophe Mignon', 'ADN de Foudre Chardonnay', 'Festigny, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-christophe-mignon.com
  ('Christophe Mignon', 'ADN de Foudre Trois Cépages', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-christophe-mignon.com
  ('Christophe Mignon', 'Vue sur la Vallée', 'Festigny, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white')  -- https://www.champagne-christophe-mignon.com
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DHONDT-GRELLET (Flavigny) ----
-- Gault&Millau https://fr.gaultmillau.com/fr/wineries/dhondt-grellet + importer Grand Cru Selections https://grandcruselections.com/champagne-dhondt-grellet-new
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Dhondt-Grellet', 'Les Terres Fines Blanc de Blancs Premier Cru Extra Brut', 'Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/dhondt-grellet + https://grandcruselections.com/champagne-dhondt-grellet-new
  ('Dhondt-Grellet', 'Cramant', 'Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/dhondt-grellet + https://grandcruselections.com/champagne-dhondt-grellet-new
  ('Dhondt-Grellet', 'Les Nogers', 'Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/dhondt-grellet + https://grandcruselections.com/champagne-dhondt-grellet-new
  ('Dhondt-Grellet', 'Le Bateau Cramant Grand Cru', 'Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/dhondt-grellet + https://grandcruselections.com/champagne-dhondt-grellet-new
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Dhondt-Grellet', 'Roc Solaire', 'Côte des Blancs, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://grandcruselections.com/champagne-dhondt-grellet-new — importer page only'),  -- https://grandcruselections.com/champagne-dhondt-grellet-new
  ('Dhondt-Grellet', 'Les Côtes au Vent', 'Côte des Blancs, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://grandcruselections.com/champagne-dhondt-grellet-new — importer page only'),  -- https://grandcruselections.com/champagne-dhondt-grellet-new
  ('Dhondt-Grellet', 'La Brute Chouilly Grand Cru', 'Côte des Blancs, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://grandcruselections.com/champagne-dhondt-grellet-new — importer page only')  -- https://grandcruselections.com/champagne-dhondt-grellet-new
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- AURÉLIEN LURQUIN (Romery) ----
-- Gault&Millau https://fr.gaultmillau.com/fr/wineries/aurelien-lurquin + Divvino https://divvino.com/en/pages/champagnes-aurelien-lurquin
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Aurélien Lurquin', 'Chardonnay Blanc de Blancs Brut Nature', 'Romery, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/aurelien-lurquin + https://divvino.com/en/pages/champagnes-aurelien-lurquin
  ('Aurélien Lurquin', 'Les Forcières', 'Romery, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/aurelien-lurquin + https://divvino.com/en/pages/champagnes-aurelien-lurquin
  ('Aurélien Lurquin', 'Les Crayères du Levant', 'Romery, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/aurelien-lurquin + https://divvino.com/en/pages/champagnes-aurelien-lurquin
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SINGLE-SOURCE (Gault&Millau) additions for growers whose sites could not be read ----
-- Doyard, Étienne Calsac, Tarlant, Lelarge-Pugeot, Pascal Doquet.
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Doyard', 'Révolution Grand Cru Brut Nature', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/doyard — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/doyard
  ('Doyard', 'Clos de l''Abbaye Premier Cru', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/doyard — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/doyard
  ('Doyard', 'En Vieux Fombrés', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/doyard — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/doyard
  ('Doyard', 'Œil de Perdrix', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/doyard — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/doyard
  ('Doyard', 'Les Lumières', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/doyard — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/doyard
  ('Doyard', 'La Libertine', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/doyard — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/doyard
  ('Étienne Calsac', 'Les Rocheforts Premier Cru Blanc de Blancs', 'Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/etienne-calsac — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/etienne-calsac
  ('Étienne Calsac', 'Rose de Craie', 'Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/etienne-calsac — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/etienne-calsac
  ('Tarlant', 'La Vigne d''Antan', 'Oeuilly, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/tarlant — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/tarlant
  ('Tarlant', 'L''Enclume', 'Oeuilly, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/tarlant — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/tarlant
  ('Tarlant', 'Argilité', 'Oeuilly, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/tarlant — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/tarlant
  ('Tarlant', 'Saignée des Tempêtées', 'Oeuilly, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/tarlant — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/tarlant
  ('Lelarge-Pugeot', 'Les Meuniers de Clémence Premier Cru', 'Vrigny Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/lelarge-pugeot — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/lelarge-pugeot
  ('Lelarge-Pugeot', 'Nature et Non Dosé', 'Vrigny Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/lelarge-pugeot — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/lelarge-pugeot
  ('Lelarge-Pugeot', 'Rosé de Saignée', 'Vrigny Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/lelarge-pugeot — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/lelarge-pugeot
  ('Pascal Doquet', 'Arpège Premier Cru Blanc de Blancs', 'Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/pascal-doquet — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/pascal-doquet
  ('Pascal Doquet', 'Anthocyanes Premier Cru', 'Côte des Blancs, Champagne, France', null, 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/pascal-doquet — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/pascal-doquet
  ('Pascal Doquet', 'Champ d''Alouettes Le Mesnil-sur-Oger Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.justerinis.com/fine-wines/france/champagne/pascal-doquet — Justerini & Brooks only')  -- https://www.justerinis.com/fine-wines/france/champagne/pascal-doquet
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- LILBERT-FILS (Cramant) ----
-- Producer site is all images; Gault&Millau https://fr.gaultmillau.com/en/wineries/lilbert-fils + importer Bowler https://www.bowlerwine.com/taxonomy/term/887
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Lilbert-Fils', 'Blanc de Blancs Grand Cru Brut', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/lilbert-fils + https://www.bowlerwine.com/taxonomy/term/887
  ('Lilbert-Fils', 'Perle Blanc de Blancs Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/lilbert-fils + https://www.bowlerwine.com/taxonomy/term/887
  ('Lilbert-Fils', 'Cramant Grand Cru Blanc de Blancs Millésime', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/lilbert-fils + https://www.bowlerwine.com/taxonomy/term/887
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Lilbert-Fils', 'Blanc de Blancs Grand Cru Extra Brut', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/lilbert-fils — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/lilbert-fils
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- PIERRE MONCUIT (Le Mesnil-sur-Oger) ----
-- Producer site https://www.pierre-moncuit.fr/en/cuvee-hugues-de-coulmet-brut (whole range listed); cross-checked on importer Polaner.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Pierre Moncuit', 'Cuvée Pierre Moncuit-Delos Brut Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pierre-moncuit.fr/en/cuvee-hugues-de-coulmet-brut
  ('Pierre Moncuit', 'Cuvée Pierre Moncuit-Delos Extra Brut Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pierre-moncuit.fr/en/cuvee-hugues-de-coulmet-brut
  ('Pierre Moncuit', 'Rosé Brut Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.pierre-moncuit.fr/en/cuvee-hugues-de-coulmet-brut
  ('Pierre Moncuit', 'Millésime Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pierre-moncuit.fr/en/cuvee-hugues-de-coulmet-brut
  ('Pierre Moncuit', 'Cuvée Nicole Moncuit Vieille Vigne Grand Cru Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pierre-moncuit.fr/en/cuvee-hugues-de-coulmet-brut
  ('Pierre Moncuit', 'Cuvée Hugues de Coulmet Brut', 'Sézanne, Côte de Sézanne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.pierre-moncuit.fr/en/cuvee-hugues-de-coulmet-brut
  ('Pierre Moncuit', 'Cuvée Hugues de Coulmet Demi-Sec', 'Sézanne, Côte de Sézanne, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.pierre-moncuit.fr/en/cuvee-hugues-de-coulmet-brut
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ROBERT MONCUIT (Le Mesnil-sur-Oger, Pierre Amillet) ----
-- No producer site; importer Grand Cru Selections https://grandcruselections.com/champagne-robert-moncuit-new + iDealwine magazine article + Callmewine.
-- NOT the same as champagne-robert-moncuit.com (EARL du Petit Orme, Bergères-lès-Vertus).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Robert Moncuit', 'Les Grands Blancs Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://grandcruselections.com/champagne-robert-moncuit-new + https://www.idealwine.net/robert-moncuit-des-chardonnays-champenois-classes-grands-crus-dune-garde-infinie/
  ('Robert Moncuit', 'Réserve Perpétuelle Blanc de Blancs Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://grandcruselections.com/champagne-robert-moncuit-new + https://www.idealwine.net/robert-moncuit-des-chardonnays-champenois-classes-grands-crus-dune-garde-infinie/
  ('Robert Moncuit', 'Les Chétillons Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://grandcruselections.com/champagne-robert-moncuit-new + https://www.idealwine.net/robert-moncuit-des-chardonnays-champenois-classes-grands-crus-dune-garde-infinie/
  ('Robert Moncuit', 'Les Vozémieux Oger Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://grandcruselections.com/champagne-robert-moncuit-new + https://www.idealwine.net/robert-moncuit-des-chardonnays-champenois-classes-grands-crus-dune-garde-infinie/
  ('Robert Moncuit', 'Millésime Blanc de Blancs Grand Cru Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://grandcruselections.com/champagne-robert-moncuit-new + https://www.idealwine.net/robert-moncuit-des-chardonnays-champenois-classes-grands-crus-dune-garde-infinie/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Robert Moncuit', 'Coteaux Champenois Le Mesnil-sur-Oger Blanc', 'Coteaux Champenois, Le Mesnil-sur-Oger, Champagne, France', 'Chardonnay', 'White', 'white', 'Single source 2026-12-06: https://www.idealwine.net/robert-moncuit-des-chardonnays-champenois-classes-grands-crus-dune-garde-infinie/ — iDealwine magazine only')  -- https://www.idealwine.net/robert-moncuit-des-chardonnays-champenois-classes-grands-crus-dune-garde-infinie/
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- DIEBOLT-VALLOIS (Cramant) ----
-- Producer site age-gated; Premium Grands Crus https://www.premiumgrandscrus.com/en/234_champagne-diebolt-vallois + Gault&Millau (+ Bottle of Italy, Justerini & Brooks).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Diebolt-Vallois', 'Blanc de Blancs Premier Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.premiumgrandscrus.com/en/234_champagne-diebolt-vallois + https://fr.gaultmillau.com/en/wineries/diebolt-vallois
  ('Diebolt-Vallois', 'Prestige Blanc de Blancs Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.premiumgrandscrus.com/en/234_champagne-diebolt-vallois + https://fr.gaultmillau.com/en/wineries/diebolt-vallois
  ('Diebolt-Vallois', 'Fleur de Passion Blanc de Blancs Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.premiumgrandscrus.com/en/234_champagne-diebolt-vallois + https://fr.gaultmillau.com/en/wineries/diebolt-vallois
  ('Diebolt-Vallois', 'Tradition', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://www.premiumgrandscrus.com/en/234_champagne-diebolt-vallois + https://fr.gaultmillau.com/en/wineries/diebolt-vallois
  ('Diebolt-Vallois', 'Rosé Premier Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.premiumgrandscrus.com/en/234_champagne-diebolt-vallois + https://fr.gaultmillau.com/en/wineries/diebolt-vallois
  ('Diebolt-Vallois', 'Millésime', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.justerinis.com/fine-wines/france/champagne/diebolt-vallois + https://fr.gaultmillau.com/en/wineries/diebolt-vallois
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GUY LARMANDIER (Vertus) ----
-- Producer site https://www.champagne-larmandier-guy.fr/nos-champagnes/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Guy Larmandier', 'Signé François Cramant Grand Cru Blanc de Blancs', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-larmandier-guy.fr/nos-champagnes/
  ('Guy Larmandier', 'Cramant Grand Cru Blanc de Blancs', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-larmandier-guy.fr/nos-champagnes/
  ('Guy Larmandier', 'Perlée Grand Cru Blanc de Blancs', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-larmandier-guy.fr/nos-champagnes/
  ('Guy Larmandier', 'GL Premier Cru', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-larmandier-guy.fr/nos-champagnes/
  ('Guy Larmandier', 'Rosé Brut Premier Cru', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.champagne-larmandier-guy.fr/nos-champagnes/
  ('Guy Larmandier', 'Coteaux Champenois Vertus Rouge', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://www.champagne-larmandier-guy.fr/nos-champagnes/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Guy Larmandier', 'Blanc de Noirs Premier Cru', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/guy-larmandier — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/guy-larmandier
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- PIERRE CALLOT (Avize) ----
-- Producer domain expired; Gault&Millau https://fr.gaultmillau.com/en/wineries/pierre-callot + lapassionduvin.com.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Pierre Callot', 'Grand Cru Blanc de Blancs', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/pierre-callot + https://www.lapassionduvin.com/champagne/39072-champagne-pierre-callot
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Pierre Callot', 'Les Avats Grand Cru Blanc de Blancs', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/pierre-callot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/pierre-callot
  ('Pierre Callot', 'Le Chemin de Paradis Grand Cru Blanc de Blancs', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/pierre-callot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/pierre-callot
  ('Pierre Callot', 'Les Chênes Avize Grand Cru Blanc de Blancs', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/pierre-callot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/pierre-callot
  ('Pierre Callot', 'Diversité Brut Nature Premier Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/pierre-callot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/pierre-callot
  ('Pierre Callot', 'Grauves Réserve Premier Cru Blanc de Blancs', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/pierre-callot — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/pierre-callot
  ('Pierre Callot', 'Clos Jacquin Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.saratogawine.com/product/pierre-callot-champagne-brut-grand-cru-clos-jacquin-nv-750ml/ — merchant page only')  -- https://www.saratogawine.com/product/pierre-callot-champagne-brut-grand-cru-clos-jacquin-nv-750ml/
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- VARNIER-FANNIÈRE (Avize) ----
-- Producer site https://www.varnier-fanniere.com/page5.html ("Nos champagnes").
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Varnier-Fannière', 'Esprit de Craie Extra Brut', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.varnier-fanniere.com/page5.html
  ('Varnier-Fannière', 'Brut Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.varnier-fanniere.com/page5.html
  ('Varnier-Fannière', 'Brut Zéro Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.varnier-fanniere.com/page5.html
  ('Varnier-Fannière', 'Esprit de Craie Rosé Extra Brut', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.varnier-fanniere.com/page5.html
  ('Varnier-Fannière', 'Rosé Brut Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.varnier-fanniere.com/page5.html
  ('Varnier-Fannière', 'Rosé Zéro Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.varnier-fanniere.com/page5.html
  ('Varnier-Fannière', 'Cuvée St-Denis Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.varnier-fanniere.com/page5.html
  ('Varnier-Fannière', 'Jean-Fannière Origine Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.varnier-fanniere.com/page5.html
  ('Varnier-Fannière', 'Grand Vintage Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.varnier-fanniere.com/page5.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JEAN-MARC SÉLÈQUE (Pierry) ----
-- Producer range PDF https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Jean-Marc Sélèque', 'Solessence', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
  ('Jean-Marc Sélèque', 'Solessence Nature', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
  ('Jean-Marc Sélèque', 'Solessence Rosé', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'rosé'),  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
  ('Jean-Marc Sélèque', 'Quintette', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
  ('Jean-Marc Sélèque', 'Soliste Meunier Les Gouttes d''Or', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
  ('Jean-Marc Sélèque', 'Soliste Meunier Rosé Les Charmiers', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Meunier', 'Sparkling', 'rosé'),  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
  ('Jean-Marc Sélèque', 'Soliste Pinot Noir Les Gayères', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
  ('Jean-Marc Sélèque', 'Soliste Chardonnay', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
  ('Jean-Marc Sélèque', 'Partition', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
  ('Jean-Marc Sélèque', 'Partition 2ème Lecture', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
  ('Jean-Marc Sélèque', 'Coteaux Champenois Pierry Rouge', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://jmseleque.fr/wp-content/uploads/2025/12/GammeComplete2026_FR.pdf
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GONET-MÉDEVILLE (Bisseuil) ----
-- Producer site is a holding page; Gault&Millau https://fr.gaultmillau.com/en/wineries/gonet-medeville + UK importer Adrian Chalk https://adrianchalkselections.com/?p=89
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Gonet-Médeville', 'Tradition Premier Cru', 'Bisseuil Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gonet-medeville + https://adrianchalkselections.com/?p=89
  ('Gonet-Médeville', 'Rosé Extra Brut Premier Cru', 'Bisseuil Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/gonet-medeville + https://adrianchalkselections.com/?p=89
  ('Gonet-Médeville', 'Blanc de Noirs Premier Cru', 'Bisseuil Premier Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gonet-medeville + https://adrianchalkselections.com/?p=89
  ('Gonet-Médeville', 'Cuvée Théophile Grand Cru', 'Bisseuil Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gonet-medeville + https://adrianchalkselections.com/?p=89
  ('Gonet-Médeville', 'Ambonnay Grande Ruelle Grand Cru', 'Bisseuil Premier Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gonet-medeville + https://adrianchalkselections.com/?p=89
  ('Gonet-Médeville', 'Champ d''Alouette Grand Cru', 'Bisseuil Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/gonet-medeville + https://adrianchalkselections.com/?p=89
  ('Gonet-Médeville', 'Coteaux Champenois Ambonnay Cuvée Athénaïs', 'Bisseuil Premier Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://fr.gaultmillau.com/en/wineries/gonet-medeville + https://adrianchalkselections.com/?p=89
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DE SOUSA (Avize) ----
-- Producer page https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('De Sousa', 'Extra Brut Tradition', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Extra Brut Réserve', 'Avize Grand Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Rosé', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', '3A Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Mycorhize Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Cuvée des Caudalies', 'Avize Grand Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Cuvée des Caudalies Rosé', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Caudalies Millésime', 'Avize Grand Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Umami', 'Avize Grand Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Blanc de Noirs', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Avec le Temps', 'Avize Grand Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Chemins des Terroirs', 'Avize Grand Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Coteaux Champenois Rouge', 'Avize Grand Cru, Côte des Blancs, Champagne, France', null, 'Red', 'red'),  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
  ('De Sousa', 'Coteaux Champenois Blanc Avize Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'White', 'white')  -- https://www.champagnedesousa.com/decouvrir-cuvees-champagne-desousa/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARC HÉBRART (Mareuil-sur-Aÿ) ----
-- No producer site; Gault&Millau https://fr.gaultmillau.com/en/wineries/marc-hebrart + Flatiron https://flatiron-wines.com/blogs/producers/marc-hebrart
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Marc Hébrart', 'Spécial Club Premier Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marc-hebrart + https://flatiron-wines.com/blogs/producers/marc-hebrart
  ('Marc Hébrart', 'Rive Gauche Rive Droite Grand Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marc-hebrart + https://flatiron-wines.com/blogs/producers/marc-hebrart
  ('Marc Hébrart', 'Noces de Craie Aÿ Grand Cru Blanc de Noirs', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marc-hebrart + https://flatiron-wines.com/blogs/producers/marc-hebrart
  ('Marc Hébrart', 'Clos Le Léon Premier Cru Blanc de Blancs', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marc-hebrart + https://flatiron-wines.com/blogs/producers/marc-hebrart
  ('Marc Hébrart', 'Mes Favorites Vieilles Vignes Premier Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marc-hebrart + https://flatiron-wines.com/blogs/producers/marc-hebrart
  ('Marc Hébrart', 'Rosé Premier Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/marc-hebrart + https://flatiron-wines.com/blogs/producers/marc-hebrart
  ('Marc Hébrart', 'Coteaux Champenois Blanc Le Léon Premier Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay', 'White', 'white')  -- https://fr.gaultmillau.com/en/wineries/marc-hebrart + https://flatiron-wines.com/blogs/producers/marc-hebrart
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BONNET-PONSON (Chamery) ----
-- Producer site https://www.champagne-bonnet-ponson.com/champagnebonnetponson + /champagnejulesbonnet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Bonnet-Ponson', 'Perpétuelle Non Dosé', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),  -- https://www.champagne-bonnet-ponson.com/champagnebonnetponson
  ('Bonnet-Ponson', 'Perpétuelle Rosé', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'rosé'),  -- https://www.champagne-bonnet-ponson.com/champagnebonnetponson
  ('Bonnet-Ponson', 'Seconde Nature Premier Cru', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),  -- https://www.champagne-bonnet-ponson.com/champagnebonnetponson
  ('Bonnet-Ponson', 'Petit Mélange', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Petit Meslier/Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),  -- https://www.champagne-bonnet-ponson.com/champagnebonnetponson
  ('Bonnet-Ponson', 'Le Jour Vrigny Premier Cru', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.champagne-bonnet-ponson.com/champagnebonnetponson
  ('Bonnet-Ponson', 'Blanc de Blancs Vrigny Premier Cru', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Petit Meslier', 'Sparkling', 'white'),  -- https://www.champagne-bonnet-ponson.com/champagnebonnetponson
  ('Bonnet-Ponson', 'Millésime', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),  -- https://www.champagne-bonnet-ponson.com/champagnebonnetponson
  ('Bonnet-Ponson', 'Coteaux Champenois Griblanc', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', null, 'White', 'white'),  -- https://www.champagne-bonnet-ponson.com/champagnebonnetponson
  ('Bonnet-Ponson', 'Coteaux Champenois Chamery Blanc', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'White', 'white'),  -- https://www.champagne-bonnet-ponson.com/champagnebonnetponson
  ('Bonnet-Ponson', 'Coteaux Champenois Chamery Rouge', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Red', 'red'),  -- https://www.champagne-bonnet-ponson.com/champagnebonnetponson
  ('Bonnet-Ponson', 'Jules Bonnet Blanc de Noirs', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-bonnet-ponson.com/champagnejulesbonnet
  ('Bonnet-Ponson', 'Jules Bonnet Rosé de Noirs', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé')  -- https://www.champagne-bonnet-ponson.com/champagnejulesbonnet
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JANISSON-BARADON (Épernay) ----
-- Producer site refused connections; Gault&Millau https://fr.gaultmillau.com/en/wineries/janisson-baradon (+ Falstaff for Toulette).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Janisson-Baradon', 'Toulette', 'Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/janisson-baradon + https://www.falstaff.com/en/wineries/champagne-janisson-baradon
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Janisson-Baradon', 'Sélection', 'Épernay, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/janisson-baradon — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/janisson-baradon
  ('Janisson-Baradon', 'Grande Réserve', 'Épernay, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/janisson-baradon — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/janisson-baradon
  ('Janisson-Baradon', 'Brut Nature', 'Épernay, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/janisson-baradon — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/janisson-baradon
  ('Janisson-Baradon', 'Rosé de Saignée', 'Épernay, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/janisson-baradon — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/janisson-baradon
  ('Janisson-Baradon', '7C', 'Épernay, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/janisson-baradon — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/janisson-baradon
  ('Janisson-Baradon', 'Tue Boeuf', 'Épernay, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/janisson-baradon — Gault&Millau only'),  -- https://fr.gaultmillau.com/en/wineries/janisson-baradon
  ('Janisson-Baradon', 'Conges', 'Épernay, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/en/wineries/janisson-baradon — Gault&Millau only')  -- https://fr.gaultmillau.com/en/wineries/janisson-baradon
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- PIERRE GIMONNET & FILS (Cuis) ----
-- Producer page https://www.champagne-gimonnet.com/cuvees/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Pierre Gimonnet & Fils', 'Cuis 1er Cru Brut', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Extra Brut', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Rosé de Blancs', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Le Perlé de Gimonnet', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'L''Esprit Millésime', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Version Non Dosé', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Club Grands Terroirs', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Millésime de Collection 1er Cru', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Oger Grand Cru', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Club Oger Grand Cru', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Club Cramant Grand Cru', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Club Chouilly Grand Cru', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-gimonnet.com/cuvees/
  ('Pierre Gimonnet & Fils', 'Club Cuis 1er Cru', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.champagne-gimonnet.com/cuvees/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VEUVE FOURNY & FILS (Vertus) ----
-- Producer site https://www.champagne-veuve-fourny.com/cuvee/...
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Veuve Fourny & Fils', 'Brut Nature Premier Cru', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-veuve-fourny.com/cuvee/brut-nature/
  ('Veuve Fourny & Fils', 'Blanc de Blancs Premier Cru Extra Brut', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-veuve-fourny.com/cuvee/blanc-de-blancs/
  ('Veuve Fourny & Fils', 'Les Grands Terroirs', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-veuve-fourny.com/cuvee/grands-terroirs/
  ('Veuve Fourny & Fils', 'Monts de Vertus Premier Cru Extra Brut', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-veuve-fourny.com/cuvee/monts-de-vertus-2017/
  ('Veuve Fourny & Fils', 'Rosé Premier Cru Brut', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.champagne-veuve-fourny.com/cuvee/rose/
  ('Veuve Fourny & Fils', 'Cuvée R Premier Cru Extra Brut', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-veuve-fourny.com/cuvee/cuvee-r/
  ('Veuve Fourny & Fils', 'Rosé Vinothèque', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.champagne-veuve-fourny.com/cuvee/rose-vinotheque-mv17/
  ('Veuve Fourny & Fils', 'Clos Faubourg Notre Dame Blanc de Blancs Premier Cru Extra Brut', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-veuve-fourny.com/cuvee/clos-faubourg-notre-dame-2015/
  ('Veuve Fourny & Fils', 'Rosé de Saignée Les Monts de Vertus Premier Cru', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé')  -- https://www.champagne-veuve-fourny.com/cuvee/rose-de-saignee/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- R. POUILLON & FILS (Mareuil-sur-Aÿ) ----
-- Producer page https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('R. Pouillon & Fils', 'Grande Vallée Extra Brut', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
  ('R. Pouillon & Fils', 'Rosé Premier Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
  ('R. Pouillon & Fils', 'Les Terres Froides Tauxières Premier Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
  ('R. Pouillon & Fils', 'Le MontGruguet Premier Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
  ('R. Pouillon & Fils', 'Les Valnons Aÿ Grand Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
  ('R. Pouillon & Fils', 'Les Blanchiens Premier Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
  ('R. Pouillon & Fils', 'Les Chataigniers', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
  ('R. Pouillon & Fils', 'Chemin du Bois Premier Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
  ('R. Pouillon & Fils', 'Solera Premier Cru', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
  ('R. Pouillon & Fils', 'Coteaux Champenois Mareuil-sur-Aÿ Rouge', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', null, 'Red', 'red'),  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
  ('R. Pouillon & Fils', 'Coteaux Champenois Mareuil-sur-Aÿ Blanc', 'Mareuil-sur-Aÿ Premier Cru, Vallée de la Marne, Champagne, France', null, 'White', 'white')  -- https://champagne-pouillon.com/cuvee-mareuil-sur-ay/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HUGUES GODMÉ (Verzenay) ----
-- Producer site reset connection; Gault&Millau + Premium Grands Crus https://www.premiumgrandscrus.com/en/290_champagne-hugues-godme + importer Bowler https://bowlerwine.com/producer/hugues-godme
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Hugues Godmé', 'Montagne Nord Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme + https://www.premiumgrandscrus.com/en/290_champagne-hugues-godme + https://bowlerwine.com/producer/hugues-godme
  ('Hugues Godmé', 'Blanc de Noirs Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme + https://www.premiumgrandscrus.com/en/290_champagne-hugues-godme + https://bowlerwine.com/producer/hugues-godme
  ('Hugues Godmé', 'Les Terres d''Unions Premier Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme + https://www.premiumgrandscrus.com/en/290_champagne-hugues-godme + https://bowlerwine.com/producer/hugues-godme
  ('Hugues Godmé', 'La Réserve Premier Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme + https://www.premiumgrandscrus.com/en/290_champagne-hugues-godme + https://bowlerwine.com/producer/hugues-godme
  ('Hugues Godmé', 'Blanc de Blancs Premier Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme + https://www.premiumgrandscrus.com/en/290_champagne-hugues-godme + https://bowlerwine.com/producer/hugues-godme
  ('Hugues Godmé', 'Les Alouettes Saint Bets Premier Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme + https://www.premiumgrandscrus.com/en/290_champagne-hugues-godme + https://bowlerwine.com/producer/hugues-godme
  ('Hugues Godmé', 'Millésime Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme + https://www.premiumgrandscrus.com/en/290_champagne-hugues-godme + https://bowlerwine.com/producer/hugues-godme
  ('Hugues Godmé', 'Les Romaines Premier Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme + https://www.premiumgrandscrus.com/en/290_champagne-hugues-godme + https://bowlerwine.com/producer/hugues-godme
  ('Hugues Godmé', 'Les Champs Saint Martin Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme + https://www.premiumgrandscrus.com/en/290_champagne-hugues-godme + https://bowlerwine.com/producer/hugues-godme
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Hugues Godmé', 'Rosé de Macération', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/hugues-godme — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme
  ('Hugues Godmé', 'Brut Nature Grand Cru Blanc de Noirs', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/hugues-godme — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/hugues-godme
  ('Hugues Godmé', 'Les Bouquets Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://bowlerwine.com/producer/hugues-godme — importer page only')  -- https://bowlerwine.com/producer/hugues-godme
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- BONNAIRE (Cramant) ----
-- Producer site TLS error; Gault&Millau + Vintage & Vine https://www.vintageandvine.com/champagne-bonnaire
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Bonnaire', 'Cramant Grand Cru Millésime', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/bonnaire + https://www.vintageandvine.com/champagne-bonnaire
  ('Bonnaire', 'Le Bateau Cramant Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/bonnaire + https://www.vintageandvine.com/champagne-bonnaire
  ('Bonnaire', 'Les Terres des Buissons Cramant Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/bonnaire + https://www.vintageandvine.com/champagne-bonnaire
  ('Bonnaire', 'Terroirs Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/bonnaire + https://www.vintageandvine.com/champagne-bonnaire
  ('Bonnaire', 'Les Versants', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/bonnaire + https://www.vintageandvine.com/champagne-bonnaire
  ('Bonnaire', 'Tradition L''Esprit du Temps', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/bonnaire + https://www.vintageandvine.com/champagne-bonnaire
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Bonnaire', 'Les Harengs Premier Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/bonnaire — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/bonnaire
  ('Bonnaire', 'Rosé Assemblage', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/bonnaire — Gault&Millau only')  -- https://fr.gaultmillau.com/fr/wineries/bonnaire
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- ANDRÉ CLOUET (Bouzy) ----
-- Producer site https://andreclouet.com/champagne (names only).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('André Clouet', 'Grande Réserve Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://andreclouet.com/champagne
  ('André Clouet', 'Silver Brut Nature Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://andreclouet.com/champagne
  ('André Clouet', 'Rosé No. 3', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://andreclouet.com/champagne
  ('André Clouet', 'Rosé No. 5', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://andreclouet.com/champagne
  ('André Clouet', 'The V6 Experience', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://andreclouet.com/champagne
  ('André Clouet', 'Chalky', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://andreclouet.com/champagne/chalky/
  ('André Clouet', 'Millésimé Empire', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://andreclouet.com/champagne
  ('André Clouet', 'Dream Vintage', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://andreclouet.com/champagne
  ('André Clouet', 'Le Clos', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://andreclouet.com/champagne
  ('André Clouet', 'Spiritum 96', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://andreclouet.com/champagne
  ('André Clouet', 'Un Jour de 1911 Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://andreclouet.com/champagne
  ('André Clouet', 'Les Jardins', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white')  -- https://andreclouet.com/champagne
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HENRI GIRAUD (Aÿ) ----
-- Producer site refused connection; Gault&Millau + Glengarry https://www.glengarrywines.co.nz/brands/henri%20giraud
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Henri Giraud', 'Blanc de Craie', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/henri-giraud + https://www.glengarrywines.co.nz/brands/henri%20giraud
  ('Henri Giraud', 'PR90 Perpetual Reserve', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/henri-giraud + https://www.glengarrywines.co.nz/brands/henri%20giraud (PR90/21 edition)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Henri Giraud', 'Esprit Nature', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/henri-giraud — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/henri-giraud
  ('Henri Giraud', 'MV Aÿ Grand Cru', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/henri-giraud — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/henri-giraud
  ('Henri Giraud', 'Soléra S', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/henri-giraud — Gault&Millau only')  -- https://fr.gaultmillau.com/fr/wineries/henri-giraud
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- SUENEN (Cramant) ----
-- No producer site; Gault&Millau + Kellogg Selections https://jeff-kellogg-r57f.squarespace.com/suenen
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Suenen', 'Oiry Grand Cru', 'Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/suenen + https://jeff-kellogg-r57f.squarespace.com/suenen
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Suenen', 'Les Robarts Cramant Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://jeff-kellogg-r57f.squarespace.com/suenen — importer page only')  -- https://jeff-kellogg-r57f.squarespace.com/suenen
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- NOWACK (Vandières) ----
-- No producer site; Leon & Son + La Tour d'Argent épicerie.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Nowack', 'Autre Cru', 'Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white')  -- https://leonandsonwine.com/collections/all/products/domaine-nowack-autre-cru-extra-brut-champagne-france-nv-1 + https://epicerie.tourdargent.com/en/wine-cellar/1011711-champagne.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- THOMAS PERSEVAL (Chamery) ----
-- Gault&Millau https://fr.gaultmillau.com/fr/wineries/thomas-perseval only — single-source.
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Thomas Perseval', 'Tradition Premier Cru', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Meunier/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/thomas-perseval — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/thomas-perseval
  ('Thomas Perseval', 'Grande Cuvée Premier Cru', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/thomas-perseval — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/thomas-perseval
  ('Thomas Perseval', 'Rosé Premier Cru', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/thomas-perseval — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/thomas-perseval
  ('Thomas Perseval', 'Le Hazat', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/thomas-perseval — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/thomas-perseval
  ('Thomas Perseval', 'Lieu-dit La Pucelle', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Meunier/Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/thomas-perseval — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/thomas-perseval
  ('Thomas Perseval', 'Lieu-dit Le Village Blanc de Blancs', 'Chamery Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/thomas-perseval — Gault&Millau only')  -- https://fr.gaultmillau.com/fr/wineries/thomas-perseval
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- HURÉ FRÈRES (Ludes) ----
-- Producer site unreachable; Gault&Millau + Lebendige Weine https://www.lebendigeweine.de/en/hure-freres/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Huré Frères', 'Inattendue Blanc de Blancs', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hure-freres + https://www.lebendigeweine.de/en/hure-freres/
  ('Huré Frères', 'Inspiration', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hure-freres + https://www.lebendigeweine.de/en/hure-freres/
  ('Huré Frères', '4 Éléments Pinot Noir La Perthe', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hure-freres + https://www.lebendigeweine.de/en/hure-freres/
  ('Huré Frères', '4 Éléments Pinot Meunier La Grosse Pierre', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/hure-freres + https://www.lebendigeweine.de/en/hure-freres/
  ('Huré Frères', '4 Éléments Chardonnay Les Blanches Voies', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/hure-freres + https://www.lebendigeweine.de/en/hure-freres/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CAMILLE SAVÈS (Bouzy) ----
-- Producer site https://www.champagne-saves.com/collection/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Camille Saves', 'Carte Blanche Extra Brut Premier Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-saves.com/collection/
  ('Camille Saves', 'Millésime Brut Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-saves.com/collection/
  ('Camille Saves', 'Prestige Brut Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-saves.com/collection/
  ('Camille Saves', 'Le Mont des Tours Blanc de Blancs Grand Cru Extra Brut', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-saves.com/collection/
  ('Camille Saves', 'Les Loges Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-saves.com/collection/
  ('Camille Saves', 'Cuvée Anaïs Jolicoeur Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white')  -- https://www.champagne-saves.com/collection/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ERIC RODEZ (Ambonnay) ----
-- Producer page https://www.champagne-rodez.com/notre-production/ (grapes from Gault&Millau).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Eric Rodez', 'Cuvée des Grands Vintages', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-rodez.com/notre-production/
  ('Eric Rodez', 'Rosé', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagne-rodez.com/notre-production/
  ('Eric Rodez', 'Les Genettes', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-rodez.com/notre-production/
  ('Eric Rodez', 'La Grande Ruelle', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-rodez.com/notre-production/
  ('Eric Rodez', 'Les Fournettes', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-rodez.com/notre-production/
  ('Eric Rodez', 'La Pierre aux Larrons', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-rodez.com/notre-production/
  ('Eric Rodez', 'Empreinte Blanche', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-rodez.com/notre-production/
  ('Eric Rodez', 'Empreinte Noire', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-rodez.com/notre-production/
  ('Eric Rodez', 'Coteaux Champenois Ambonnay Rouge Les Bouit', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.champagne-rodez.com/notre-production/
  ('Eric Rodez', 'Coteaux Champenois Ambonnay Blanc', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', null, 'White', 'white')  -- https://www.champagne-rodez.com/notre-production/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MOUSSÉ FILS / FAMILLE MOUSSÉ (Cuisles) ----
-- No producer site; importer Skurnik https://www.skurnik.com/producer/mousse-fils/ + Premium Grands Crus https://www.premiumgrandscrus.com/en/431_famille-mousse
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Moussé Fils', 'Eugène Blanc de Noirs', 'Cuisles, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.skurnik.com/producer/mousse-fils/ + https://www.premiumgrandscrus.com/en/431_famille-mousse
  ('Moussé Fils', 'Eugène Rosé', 'Cuisles, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.skurnik.com/producer/mousse-fils/ + https://www.premiumgrandscrus.com/en/431_famille-mousse
  ('Moussé Fils', 'L''Esquisse Blanc de Noirs', 'Cuisles, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.skurnik.com/producer/mousse-fils/ + https://www.premiumgrandscrus.com/en/431_famille-mousse
  ('Moussé Fils', 'L''Esquisse Blanc de Blancs', 'Cuisles, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.skurnik.com/producer/mousse-fils/ + https://www.premiumgrandscrus.com/en/431_famille-mousse
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Moussé Fils', 'Eugène Longue Garde', 'Cuisles, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.skurnik.com/producer/mousse-fils/ — Skurnik only'),  -- https://www.skurnik.com/producer/mousse-fils/
  ('Moussé Fils', 'Un Enfant de la Champagne', 'Cuisles, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.skurnik.com/producer/mousse-fils/ — Skurnik only'),  -- https://www.skurnik.com/producer/mousse-fils/
  ('Moussé Fils', 'L''Orage Blanc de Blancs', 'Cuisles, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.skurnik.com/producer/mousse-fils/ — Skurnik only'),  -- https://www.skurnik.com/producer/mousse-fils/
  ('Moussé Fils', 'Les Vignes de Mon Village', 'Cuisles, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.skurnik.com/producer/mousse-fils/ — Skurnik only'),  -- https://www.skurnik.com/producer/mousse-fils/
  ('Moussé Fils', 'Terre d''Illite', 'Cuisles, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.skurnik.com/producer/mousse-fils/ — Skurnik only'),  -- https://www.skurnik.com/producer/mousse-fils/
  ('Moussé Fils', 'La Confiance de Mon Père Rosé de Saignée', 'Cuisles, Vallée de la Marne, Champagne, France', null, 'Sparkling', 'rosé', 'Single source 2026-12-06: https://www.skurnik.com/producer/mousse-fils/ — Skurnik only')  -- https://www.skurnik.com/producer/mousse-fils/
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- LECLERC BRIANT (Épernay) ----
-- Producer site refused connection; Gault&Millau + Berry Bros https://www.bbr.com/producer-4182-champagne-leclerc-briant
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Leclerc Briant', 'Réserve', 'Épernay, Champagne, France', 'Pinot Noir/Meunier/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Rosé Extra Brut', 'Épernay, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Millésime', 'Épernay, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Abyss', 'Épernay, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Abyss Rosé', 'Épernay, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Blanc de Meuniers Premier Cru', 'Épernay, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Les Basses Prières Premier Cru', 'Épernay, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'La Croisette Blanc de Blancs', 'Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Grand Blanc', 'Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Château d''Avize Grand Cru', 'Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Les Carelles Grand Cru', 'Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Derrière les Clos Grand Cru', 'Épernay, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
  ('Leclerc Briant', 'Le Clos des 3 Clochers Premier Cru', 'Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/leclerc-briant + https://www.bbr.com/producer-4182-champagne-leclerc-briant
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PENET-CHARDONNET (Verzy) ----
-- Producer site reset; Gault&Millau + Sur la Pointe importer profile https://sur-la-pointe.com/?p=3509
-- Terroir & Sens range replaced by Epitome / Hypothesis in 2025.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Penet-Chardonnet', 'Epitome Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet + https://sur-la-pointe.com/?p=3509
  ('Penet-Chardonnet', 'Epitome Chardonnay Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet + https://sur-la-pointe.com/?p=3509
  ('Penet-Chardonnet', 'Hypothesis Blanc de Noirs Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet + https://sur-la-pointe.com/?p=3509
  ('Penet-Chardonnet', 'Les Fervins Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet + https://sur-la-pointe.com/?p=3509
  ('Penet-Chardonnet', 'Les Epinettes Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet + https://sur-la-pointe.com/?p=3509
  ('Penet-Chardonnet', 'Les Blanches Voies Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet + https://sur-la-pointe.com/?p=3509
  ('Penet-Chardonnet', 'La Croix L''Aumonier Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet + https://sur-la-pointe.com/?p=3509
  ('Penet-Chardonnet', 'Les Champs Saint-Martin Verzenay Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet + https://sur-la-pointe.com/?p=3509
  ('Penet-Chardonnet', 'Coline & Candice Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet + https://sur-la-pointe.com/?p=3509
  ('Penet-Chardonnet', 'Diane Claire Verzenay Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet + https://sur-la-pointe.com/?p=3509
  ('Penet-Chardonnet', 'Terroir & Sens Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/penet-chardonnet (discontinued 2025)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Penet-Chardonnet', 'Epitome Rosé Grand Cru', 'Verzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://sur-la-pointe.com/?p=3509 — importer page only')  -- https://sur-la-pointe.com/?p=3509
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- WARIS-LARMANDIER (Avize) ----
-- Gault&Millau https://fr.gaultmillau.com/fr/wineries/waris-larmandier + The Wine I Love catalogue.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Waris-Larmandier', 'Particules Crayeuses Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/waris-larmandier + https://www.thewineilove.com/france/champagne/champagne-waris-larmandier.html
  ('Waris-Larmandier', 'Racines de Trois', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/waris-larmandier + https://www.thewineilove.com/france/champagne/champagne-waris-larmandier.html
  ('Waris-Larmandier', 'Ses Arts Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/waris-larmandier + https://www.thewineilove.com/france/champagne/champagne-waris-larmandier.html
  ('Waris-Larmandier', 'VMHJPLI Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/waris-larmandier + https://www.thewineilove.com/france/champagne/champagne-waris-larmandier.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- J. LASSALLE (Chigny-les-Roses) ----
-- Producer site unreachable; only Hachette https://www.hachette-vins.com/guide-vins/producteurs/12679/j-lassalle (entries c. 2001-2011) — single-source.
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('J. Lassalle', 'Cuvée Angéline', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.hachette-vins.com/guide-vins/producteurs/12679/j-lassalle — Hachette only (older entries)'),  -- https://www.hachette-vins.com/guide-vins/producteurs/12679/j-lassalle
  ('J. Lassalle', 'Spécial Club', 'Chigny-les-Roses Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.hachette-vins.com/guide-vins/producteurs/12679/j-lassalle — Hachette only (older entries)')  -- https://www.hachette-vins.com/guide-vins/producteurs/12679/j-lassalle
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- RÉMI LEROY (Meurville, Côte des Bar) ----
-- Importer Skurnik https://www.skurnik.com/producer/remi-leroy/ + Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Rémi Leroy', 'Extra Brut', 'Meurville, Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/remi-leroy + https://www.skurnik.com/producer/remi-leroy/
  ('Rémi Leroy', 'Brut Nature', 'Meurville, Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/remi-leroy + https://www.skurnik.com/producer/remi-leroy/
  ('Rémi Leroy', 'Rosé Extra Brut', 'Meurville, Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/fr/wineries/remi-leroy + https://www.skurnik.com/producer/remi-leroy/
  ('Rémi Leroy', 'Blanc de Blancs', 'Meurville, Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/remi-leroy + https://www.skurnik.com/producer/remi-leroy/
  ('Rémi Leroy', 'Blanc de Noirs', 'Meurville, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/remi-leroy + https://www.skurnik.com/producer/remi-leroy/
  ('Rémi Leroy', 'Mer sur Mont', 'Meurville, Côte des Bar, Champagne, France', 'Pinot Noir/Meunier/Chardonnay/Pinot Blanc', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/remi-leroy + https://www.skurnik.com/producer/remi-leroy/
  ('Rémi Leroy', 'Rosé Demi-Sec', 'Meurville, Côte des Bar, Champagne, France', null, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/fr/wineries/remi-leroy + https://www.skurnik.com/producer/remi-leroy/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FRANCK PASCAL (Baslieux-sous-Châtillon) ----
-- Producer site does not resolve; Gault&Millau + wineterroirs.substack.com + Hachette.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Franck Pascal', 'Reliance', 'Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/franck-pascal + https://wineterroirs.substack.com/p/franck-pascal-champagne
  ('Franck Pascal', 'Sérénité', 'Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/franck-pascal + https://wineterroirs.substack.com/p/franck-pascal-champagne
  ('Franck Pascal', 'Pacifiance', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/franck-pascal + https://wineterroirs.substack.com/p/franck-pascal-champagne
  ('Franck Pascal', 'Harmonie', 'Vallée de la Marne, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/franck-pascal + https://wineterroirs.substack.com/p/franck-pascal-champagne
  ('Franck Pascal', 'Quinte Essence', 'Vallée de la Marne, Champagne, France', 'Pinot Noir/Meunier/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/franck-pascal + https://wineterroirs.substack.com/p/franck-pascal-champagne
  ('Franck Pascal', 'Tolérance Rosé', 'Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/fr/wineries/franck-pascal + https://wineterroirs.substack.com/p/franck-pascal-champagne
  ('Franck Pascal', 'Fluence', 'Vallée de la Marne, Champagne, France', null, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/franck-pascal + https://www.hachette-vins.com/guide-vins/producteurs/50052/franck-pascal-1/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Franck Pascal', 'Luminance', 'Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/franck-pascal — Gault&Millau only')  -- https://fr.gaultmillau.com/fr/wineries/franck-pascal
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- MARIE COPINET (Montgenost, Côte de Sézanne) ----
-- Producer site age-gated; Gault&Millau + Essi Avellan MW https://essiavellan.com/producer/marie-copinet/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Marie Copinet', 'Argilla Villonissa', 'Côte de Sézanne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet + https://essiavellan.com/producer/marie-copinet/
  ('Marie Copinet', 'Au Détour du Sézannais', 'Côte de Sézanne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet + https://essiavellan.com/producer/marie-copinet/
  ('Marie Copinet', 'La Ruelle des Loups', 'Côte de Sézanne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet + https://essiavellan.com/producer/marie-copinet/
  ('Marie Copinet', 'Nos Pas dans l''Argile', 'Côte de Sézanne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet + https://essiavellan.com/producer/marie-copinet/
  ('Marie Copinet', 'Nos Pas dans la Craie', 'Côte de Sézanne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet + https://essiavellan.com/producer/marie-copinet/
  ('Marie Copinet', 'Nos Pas dans la Terre', 'Côte de Sézanne, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet + https://essiavellan.com/producer/marie-copinet/
  ('Marie Copinet', 'Nos Pas dans la Pierre', 'Côte de Sézanne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet + https://essiavellan.com/producer/marie-copinet/
  ('Marie Copinet', 'Rupture', 'Côte de Sézanne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet + https://essiavellan.com/producer/marie-copinet/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Marie Copinet', 'Mademoiselle Victoire Rosé', 'Côte de Sézanne, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/marie-copinet — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet
  ('Marie Copinet', 'Alexandrine', 'Côte de Sézanne, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/marie-copinet — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet
  ('Marie Copinet', 'Tout Meunier', 'Côte de Sézanne, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/marie-copinet — Gault&Millau only')  -- https://fr.gaultmillau.com/fr/wineries/marie-copinet
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- CLANDESTIN (Buxières-sur-Arce, Benoît Doussot) ----
-- Berry Bros https://www.bbr.com/producer-593-champagne-clandestin + Lebendige Weine + Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Clandestin', 'Austral', 'Buxières-sur-Arce, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.bbr.com/producer-593-champagne-clandestin + https://www.lebendigeweine.de/en/clandestin/
  ('Clandestin', 'Boréal', 'Buxières-sur-Arce, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.bbr.com/producer-593-champagne-clandestin + https://www.lebendigeweine.de/en/clandestin/
  ('Clandestin', 'Les Passagers Haut de Val Barmont', 'Buxières-sur-Arce, Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.bbr.com/producer-593-champagne-clandestin + https://www.lebendigeweine.de/en/clandestin/
  ('Clandestin', 'Les Passagers Fiole', 'Buxières-sur-Arce, Côte des Bar, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.bbr.com/producer-593-champagne-clandestin + https://www.lebendigeweine.de/en/clandestin/
  ('Clandestin', 'Trilogie KM1', 'Buxières-sur-Arce, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.bbr.com/producer-593-champagne-clandestin + https://www.lebendigeweine.de/en/clandestin/
  ('Clandestin', 'Trilogie KM2', 'Buxières-sur-Arce, Côte des Bar, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.bbr.com/producer-593-champagne-clandestin + https://www.lebendigeweine.de/en/clandestin/
  ('Clandestin', 'Trilogie KM3', 'Buxières-sur-Arce, Côte des Bar, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.bbr.com/producer-593-champagne-clandestin + https://www.lebendigeweine.de/en/clandestin/
  ('Clandestin', 'Les Revers', 'Buxières-sur-Arce, Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.bbr.com/producer-593-champagne-clandestin + https://fr.gaultmillau.com/fr/wineries/clandestin
  ('Clandestin', 'Les Grandes Lignes', 'Buxières-sur-Arce, Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/fr/wineries/clandestin + https://www.lebendigeweine.de/en/clandestin/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Clandestin', 'Les Semblables', 'Buxières-sur-Arce, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/clandestin — Gault&Millau only')  -- https://fr.gaultmillau.com/fr/wineries/clandestin
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- CHEVREUX-BOURNAZEL (Connigis) ----
-- Gault&Millau https://fr.gaultmillau.com/fr/wineries/chevreux-bournazel only — single-source.
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Chevreux-Bournazel', 'La Parcelle Connigis', 'Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/chevreux-bournazel — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/chevreux-bournazel
  ('Chevreux-Bournazel', 'La Parcelle La Capella', 'Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/chevreux-bournazel — Gault&Millau only')  -- https://fr.gaultmillau.com/fr/wineries/chevreux-bournazel
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- HERVIEUX-DUMEZ (Sacy) ----
-- Club Trésors de Champagne https://www.clubtresorsdechampagne.com/en/?p=6236 only — single-source.
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Hervieux-Dumez', 'Spécial Club Premier Cru', 'Sacy Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.clubtresorsdechampagne.com/en/?p=6236 — Club Trésors only'),  -- https://www.clubtresorsdechampagne.com/en/?p=6236
  ('Hervieux-Dumez', 'Les Grains Noirs', 'Sacy Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.clubtresorsdechampagne.com/en/?p=6236 — Club Trésors only'),  -- https://www.clubtresorsdechampagne.com/en/?p=6236
  ('Hervieux-Dumez', 'Les Grains Blancs', 'Sacy Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.clubtresorsdechampagne.com/en/?p=6236 — Club Trésors only'),  -- https://www.clubtresorsdechampagne.com/en/?p=6236
  ('Hervieux-Dumez', 'La Vieille Cave', 'Sacy Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://www.clubtresorsdechampagne.com/en/?p=6236 — Club Trésors only')  -- https://www.clubtresorsdechampagne.com/en/?p=6236
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- LES MONTS FOURNOIS (Ludes, Bérêche family) ----
-- Producer site https://www.lesmontsfournois.com/ (inaugural releases) + US importer Wilson Daniels https://wilsondaniels.com/winery/monts-fournois/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Les Monts Fournois', 'Côte Grand Cru', 'Champagne, France', null, 'Sparkling', 'white'),  -- https://www.lesmontsfournois.com/
  ('Les Monts Fournois', 'Côte Oger Grand Cru', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.lesmontsfournois.com/ + https://wilsondaniels.com/winery/monts-fournois/
  ('Les Monts Fournois', 'Montagne Grand Cru', 'Champagne, France', null, 'Sparkling', 'white')  -- https://www.lesmontsfournois.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Les Monts Fournois', 'Côte Cramant Grand Cru', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://wilsondaniels.com/wine/monts-fournois/crus-selectionnes-cote-cramant-grand-cru/ — Wilson Daniels only'),  -- https://wilsondaniels.com/wine/monts-fournois/crus-selectionnes-cote-cramant-grand-cru/
  ('Les Monts Fournois', 'Côte Chouilly Grand Cru', 'Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://wilsondaniels.com/winery/monts-fournois/ — Wilson Daniels only'),  -- https://wilsondaniels.com/winery/monts-fournois/
  ('Les Monts Fournois', 'Côte Avize Grand Cru Luxe', 'Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://wilsondaniels.com/winery/monts-fournois/ — Wilson Daniels only'),  -- https://wilsondaniels.com/winery/monts-fournois/
  ('Les Monts Fournois', 'Côte Vertus Premier Cru', 'Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://wilsondaniels.com/winery/monts-fournois/ — Wilson Daniels only'),  -- https://wilsondaniels.com/winery/monts-fournois/
  ('Les Monts Fournois', 'Montagne Verzy Grand Cru', 'Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://wilsondaniels.com/winery/monts-fournois/ — Wilson Daniels only'),  -- https://wilsondaniels.com/winery/monts-fournois/
  ('Les Monts Fournois', 'Montagne Mailly Grand Cru', 'Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://wilsondaniels.com/winery/monts-fournois/ — Wilson Daniels only'),  -- https://wilsondaniels.com/winery/monts-fournois/
  ('Les Monts Fournois', 'Montagne Verzenay Grand Cru', 'Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://wilsondaniels.com/winery/monts-fournois/ — Wilson Daniels only'),  -- https://wilsondaniels.com/winery/monts-fournois/
  ('Les Monts Fournois', 'Montagne Bouzy Grand Cru', 'Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://wilsondaniels.com/winery/monts-fournois/ — Wilson Daniels only'),  -- https://wilsondaniels.com/winery/monts-fournois/
  ('Les Monts Fournois', 'Vallée Aÿ Grand Cru', 'Champagne, France', null, 'Sparkling', 'white', 'Single source 2026-12-06: https://wilsondaniels.com/winery/monts-fournois/ — Wilson Daniels only')  -- https://wilsondaniels.com/winery/monts-fournois/
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- PIERRE BRIGANDAT (Channes, Côte des Bar) ----
-- Merchant pages only (burgundywine.com, bottleofitaly.com) — single-source.
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Pierre Brigandat', 'Brut Tradition', 'Channes, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.burgundywine.com/winemakers/champagne-pierre-brigandat/ — one merchant page only'),  -- https://www.burgundywine.com/winemakers/champagne-pierre-brigandat/
  ('Pierre Brigandat', 'Cuvée Dentelles et Crinolines', 'Channes, Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://www.burgundywine.com/winemakers/champagne-pierre-brigandat/ — one merchant page only'),  -- https://www.burgundywine.com/winemakers/champagne-pierre-brigandat/
  ('Pierre Brigandat', 'Rosé de Saignée Brut', 'Channes, Côte des Bar, Champagne, France', 'Pinot Noir/Meunier/Chardonnay', 'Sparkling', 'rosé', 'Single source 2026-12-06: https://bottleofitaly.com/en/cantine/beltrand-brigandat — one merchant page only'),  -- https://bottleofitaly.com/en/cantine/beltrand-brigandat
  ('Pierre Brigandat', 'Pinot Noir de Channes Nature', 'Channes, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white', 'Single source 2026-12-06: https://bottleofitaly.com/en/cantine/beltrand-brigandat — one merchant page only')  -- https://bottleofitaly.com/en/cantine/beltrand-brigandat
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- APOLLONIS (Festigny, Loriot family) ----
-- Producer page https://champagneapollonis.com/fr/champagnes/cuvees/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Apollonis', 'Composition', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay', 'Sparkling', 'white'),  -- https://champagneapollonis.com/fr/champagnes/cuvees/
  ('Apollonis', 'Meunier', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagneapollonis.com/fr/champagnes/cuvees/
  ('Apollonis', 'Rosé Composition', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://champagneapollonis.com/fr/champagnes/cuvees/
  ('Apollonis', 'Palmyre Zéro Dosage', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay', 'Sparkling', 'white'),  -- https://champagneapollonis.com/fr/champagnes/cuvees/
  ('Apollonis', 'Sources du Flagot Blanc de Chardonnay', 'Festigny, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagneapollonis.com/fr/champagnes/cuvees/
  ('Apollonis', 'Marie Léopold Dry', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay', 'Sparkling', 'white'),  -- https://champagneapollonis.com/fr/champagnes/cuvees/
  ('Apollonis', 'Saison Cépages à l''Unisson', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://champagneapollonis.com/fr/champagnes/cuvees/
  ('Apollonis', 'Monodie Meunier Vieilles Vignes', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://champagneapollonis.com/fr/champagnes/cuvees/
  ('Apollonis', 'Terra 15 Vignes de Festigny', 'Festigny, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay/Pinot Noir', 'Sparkling', 'white')  -- https://champagneapollonis.com/fr/champagnes/cuvees/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ROLAND CHAMPION (Chouilly) ----
-- Producer page https://www.champagne-roland-champion.com/fr/gammes
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Roland Champion', 'Secret d''Aramis', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Meunier/Chardonnay/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-roland-champion.com/fr/gammes
  ('Roland Champion', 'Éclat de Craie Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-roland-champion.com/fr/gammes
  ('Roland Champion', 'Grand Éclat Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-roland-champion.com/fr/gammes
  ('Roland Champion', 'Spécial Club Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-roland-champion.com/fr/gammes
  ('Roland Champion', 'Spécial Club Rosé Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Meunier', 'Sparkling', 'rosé'),  -- https://www.champagne-roland-champion.com/fr/gammes
  ('Roland Champion', 'Le Cul du Singe', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.champagne-roland-champion.com/fr/gammes
  ('Roland Champion', 'Rosé Carat', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Meunier/Chardonnay/Pinot Noir', 'Sparkling', 'rosé')  -- https://www.champagne-roland-champion.com/fr/gammes
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MANDOIS (Pierry) ----
-- Producer page https://www.champagne-mandois.fr/nos-vins/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Mandois', 'Brut Origine', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-mandois.fr/nos-vins/
  ('Mandois', 'Non Dosé Origine', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-mandois.fr/nos-vins/
  ('Mandois', 'Rosé Origine', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.champagne-mandois.fr/nos-vins/
  ('Mandois', 'Blanc de Noirs Origine', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-mandois.fr/nos-vins/
  ('Mandois', 'Demi-Sec', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-mandois.fr/nos-vins/
  ('Mandois', 'Blanc de Blancs', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-mandois.fr/nos-vins/
  ('Mandois', 'Vertus Blanc de Blancs Premier Cru', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-mandois.fr/nos-vins/
  ('Mandois', 'Chouilly Blanc de Blancs Grand Cru', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-mandois.fr/nos-vins/
  ('Mandois', 'Victor Blanc de Blancs', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-mandois.fr/nos-vins/
  ('Mandois', 'Victor Rosé', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagne-mandois.fr/nos-vins/
  ('Mandois', 'Clos Mandois', 'Pierry Premier Cru, Coteaux Sud d''Épernay, Champagne, France', null, 'Sparkling', 'white')  -- https://www.champagne-mandois.fr/nos-vins/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HOSTOMME (Chouilly) ----
-- Producer site SSL error; Gault&Millau + Hachette.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Hostomme', 'Rosé', 'Chouilly, Côte des Blancs, Champagne, France', 'Meunier/Pinot Noir', 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/fr/wineries/m--hostomme + https://www.hachette-vins.com/guide-vins/producteurs/16151/hostomme
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
-- Single-source rows (one reputable page only):
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'needs_review', 'web-page', now(), n
from (values
  ('Hostomme', 'Origine Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/m--hostomme — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/m--hostomme
  ('Hostomme', 'Réserve Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/m--hostomme — Gault&Millau only'),  -- https://fr.gaultmillau.com/fr/wineries/m--hostomme
  ('Hostomme', 'Arpent', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Meunier/Chardonnay', 'Sparkling', 'white', 'Single source 2026-12-06: https://fr.gaultmillau.com/fr/wineries/m--hostomme — Gault&Millau only')  -- https://fr.gaultmillau.com/fr/wineries/m--hostomme
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do nothing;

-- ---- BONNET-GILMERT (Oger) ----
-- Producer page https://www.champagne-bonnet-gilmert.com/cuvees.php (all 100% Chardonnay per site).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Bonnet-Gilmert', 'La Réserve Grand Cru', 'Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-bonnet-gilmert.com/cuvees.php
  ('Bonnet-Gilmert', 'L''Extra Grand Cru', 'Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-bonnet-gilmert.com/cuvees.php
  ('Bonnet-Gilmert', 'Rosé d''Assemblage Grand Cru', 'Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.champagne-bonnet-gilmert.com/cuvees.php
  ('Bonnet-Gilmert', 'Rosé de Saignée', 'Oger Grand Cru, Côte des Blancs, Champagne, France', null, 'Sparkling', 'rosé'),  -- https://www.champagne-bonnet-gilmert.com/cuvees.php
  ('Bonnet-Gilmert', 'Millésime Grand Cru', 'Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-bonnet-gilmert.com/cuvees.php
  ('Bonnet-Gilmert', 'Précieuse d''Ambroise Grand Cru', 'Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://www.champagne-bonnet-gilmert.com/cuvees.php
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JACQUES PICARD (Berru) ----
-- Producer page https://www.champagnepicard.com/en/champagnes.html
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Jacques Picard', 'Iconique', 'Berru, Montagne de Reims, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnepicard.com/en/champagnes.html
  ('Jacques Picard', 'Réserve', 'Berru, Montagne de Reims, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnepicard.com/en/champagnes.html
  ('Jacques Picard', 'Rosé', 'Berru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.champagnepicard.com/en/champagnes.html
  ('Jacques Picard', 'Blanc de Blancs 270', 'Berru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnepicard.com/en/champagnes.html
  ('Jacques Picard', 'Zéro Dosage Double Soléra', 'Berru, Montagne de Reims, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnepicard.com/en/champagnes.html
  ('Jacques Picard', 'Art de Vigne', 'Berru, Montagne de Reims, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnepicard.com/en/champagnes.html
  ('Jacques Picard', 'Les Termes Montbré Premier Cru', 'Berru, Montagne de Reims, Champagne, France', 'Meunier/Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagnepicard.com/en/champagnes.html
  ('Jacques Picard', 'Les Champs Renard', 'Berru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnepicard.com/en/champagnes.html
  ('Jacques Picard', 'Les Bénis', 'Berru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagnepicard.com/en/champagnes.html
  ('Jacques Picard', 'Coteaux Champenois Rouge Le Revers d''Ail Noé', 'Berru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.champagnepicard.com/en/champagnes.html
  ('Jacques Picard', 'Coteaux Champenois Son Palais', 'Berru, Montagne de Reims, Champagne, France', 'Chardonnay', 'White', 'white')  -- https://www.champagnepicard.com/en/champagnes.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- NICOLAS MAILLART (Écueil) ----
-- Producer site https://www.champagne-maillart.fr/ (gamme pages); grapes partly from Gault&Millau.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Nicolas Maillart', 'Platine Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),  -- https://www.champagne-maillart.fr/
  ('Nicolas Maillart', 'Rosé Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),  -- https://www.champagne-maillart.fr/
  ('Nicolas Maillart', 'Montchenot Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white'),  -- https://www.champagne-maillart.fr/
  ('Nicolas Maillart', 'Les Loges Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-maillart.fr/
  ('Nicolas Maillart', 'Mont Martin Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),  -- https://www.champagne-maillart.fr/
  ('Nicolas Maillart', 'Les Courzy Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Petit Meslier', 'Sparkling', 'white'),  -- https://champagne-maillart.fr/gamme/les-courzy/
  ('Nicolas Maillart', 'Les Auges Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-maillart.fr/
  ('Nicolas Maillart', 'Ronsures Chardonnay Grand Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.champagne-maillart.fr/
  ('Nicolas Maillart', 'Ronsures Pinot Noir Grand Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-maillart.fr/
  ('Nicolas Maillart', 'Jolivettes Grand Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.champagne-maillart.fr/
  ('Nicolas Maillart', 'Les Chaillots Gillis Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-maillart.fr/gamme/les-chaillots-gillis/
  ('Nicolas Maillart', 'Les Coupés Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white'),  -- https://www.champagne-maillart.fr/
  ('Nicolas Maillart', 'Gillis Premier Cru', 'Écueil Premier Cru, Montagne de Reims, Champagne, France', null, 'Sparkling', 'white')  -- https://www.champagne-maillart.fr/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JEAN VESSELLE (Bouzy) ----
-- Producer site certificate error; Gault&Millau + Hachette (+ Skurnik for Œil de Perdrix).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a real page 2026-12-06 (URL in supabase/seeds/producer_ranges_r10_champagne.sql)'
from (values
  ('Jean Vesselle', 'Œil de Perdrix Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/fr/wineries/jean-vesselle + https://www.hachette-vins.com/guide-vins/producteurs/3391/delphine-vesselle
  ('Jean Vesselle', 'L''Expression Nature', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/jean-vesselle + https://www.hachette-vins.com/guide-vins/producteurs/3391/delphine-vesselle
  ('Jean Vesselle', 'Prestige Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/jean-vesselle + https://www.hachette-vins.com/guide-vins/producteurs/3391/delphine-vesselle
  ('Jean Vesselle', 'Réserve', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/jean-vesselle + https://www.hachette-vins.com/guide-vins/producteurs/3391/delphine-vesselle
  ('Jean Vesselle', 'Pur B3 Blanc de Blancs de Bouzy', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/jean-vesselle + https://www.hachette-vins.com/guide-vins/producteurs/3391/delphine-vesselle
  ('Jean Vesselle', 'Pur B2C Blanc de Blancs de Chouilly', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/jean-vesselle + https://www.hachette-vins.com/guide-vins/producteurs/3391/delphine-vesselle
  ('Jean Vesselle', 'Rosé de Saignée', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/fr/wineries/jean-vesselle + https://www.hachette-vins.com/guide-vins/producteurs/3391/delphine-vesselle
  ('Jean Vesselle', 'Le Petit Clos Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/fr/wineries/jean-vesselle + https://www.hachette-vins.com/guide-vins/producteurs/3391/delphine-vesselle
  ('Jean Vesselle', 'Coteaux Champenois Bouzy Rouge', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red')  -- https://fr.gaultmillau.com/fr/wineries/jean-vesselle + https://www.hachette-vins.com/guide-vins/producteurs/3391/delphine-vesselle
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- =====================================================================
-- CORRECTIONS: existing rows shown wrong by a page read 2026-12-06.
-- Matched by exact producer + wine_name. Only rows not already verified.
-- =====================================================================
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 701' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 702' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 703' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 704' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 705' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 706' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 707' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 708' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 709' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 710' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 711' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 712' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 713' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 714' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 715' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 716' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 717' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 718' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 719' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 720' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 721' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 722' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 723' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 724' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 726' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Never made: Jacquesson''s 700 series started at Cuvée 728 (2000 base) — champagnejacquesson.com/en/manifeste-des-700 (checked 2026-12-06)'
where producer = 'Champagne Jacquesson' and wine_name = 'Cuvée 727' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not in the importer''s full Savart range (grandcruselections.com/champagne-savart-new) or Gault&Millau; real Pinot Noir BdN cuvées are L''Ouverture and Expression (checked 2026-12-06)'
where producer = 'Savart' and wine_name = 'Blanc de Noirs L''Eloquente' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not in the importer''s full Savart range (grandcruselections.com/champagne-savart-new) or Gault&Millau (checked 2026-12-06)'
where producer = 'Savart' and wine_name = 'L''Éloge Premier Cru Blanc de Noirs' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on the producer''s cuvée list larmandier.fr/champagnes/ or Gault&Millau; no page found (checked 2026-12-06)'
where producer = 'Larmandier-Bernier' and wine_name = 'Les Basses Moères Extra Brut Premier Cru' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: Larmandier-Bernier makes no Spécial Club — producer list larmandier.fr/champagnes/ (checked 2026-12-06)'
where producer = 'Larmandier-Bernier' and wine_name = 'Special Club Blanc de Blancs Extra Brut' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: conflation of L''Esprit and Cuvée de Réserve; not in importer''s full range grandcruselections.com/champagne-pierre-peters or Gault&Millau (checked 2026-12-06)'
where producer = 'Pierre Péters' and wine_name = 'L''Esprit de Réserve' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Wrong identity: Les Roises is a Chardonnay Blanc de Blancs; the only rosé de saignée is from Les Maillons — bowlerwine.com/producer/collin-ulysse, wineanorak.com (checked 2026-12-06)'
where producer = 'Ulysse Collin' and wine_name = 'Les Roises Rosé de Saignée' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Wrong identity: Concordance is Pinot Noir (Brut Nature, no added sulphur), no Blanc de Blancs version — fr.gaultmillau.com/en/wineries/marie-courtin (checked 2026-12-06)'
where producer = 'Marie-Courtin' and wine_name = 'Blanc de Blancs Concordance' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Gault&Millau''s Chartogne-Taillet listing or Flatiron''s producer page; no page found (checked 2026-12-06)'
where producer = 'Chartogne-Taillet' and wine_name = 'Cuvée Baronne' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: only Les Couarres and Couarres Château exist — fr.gaultmillau.com/en/wineries/chartogne-taillet (checked 2026-12-06)'
where producer = 'Chartogne-Taillet' and wine_name = 'Les Couarres du Temple' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: the rosé is a Pinot Noir/Chardonnay blend (Rosé Grand Cru Extra Brut), not a saignée — Egly-Ouriet''s full lists on Gault&Millau and importer Skurnik (skurnik.com/producer/egly-ouriet/) (checked 2026-12-06)'
where producer = 'Egly-Ouriet' and wine_name = 'Rosé de Saignée Grand Cru' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Egly-Ouriet''s full lists on Gault&Millau and importer Skurnik (skurnik.com/producer/egly-ouriet/) (checked 2026-12-06)'
where producer = 'Égly-Ouriet' and wine_name = 'Millésime Blanc de Noirs' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Egly-Ouriet''s full lists on Gault&Millau and importer Skurnik (skurnik.com/producer/egly-ouriet/) (checked 2026-12-06)'
where producer = 'Egly-Ouriet' and wine_name = 'Brut Nature Grand Cru' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: conflates V.P. (Vieillissement Prolongé) with Les Crayères Vieilles Vignes — Egly-Ouriet''s full lists on Gault&Millau and importer Skurnik (skurnik.com/producer/egly-ouriet/) (checked 2026-12-06)'
where producer = 'Egly-Ouriet' and wine_name = 'VP Vieilles Vignes Extra Brut' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Bérêche''s lists on Gault&Millau and importer Rare Wine Co. (rarewineco.com/growers/bereche-et-fils-99/) (checked 2026-12-06)'
where producer = 'Bereche & Fils' and wine_name = 'Montagne de Reims' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: the only Blanc de Blancs is Les Beaux Regards — Bérêche''s lists on Gault&Millau and importer Rare Wine Co. (rarewineco.com/growers/bereche-et-fils-99/) (checked 2026-12-06)'
where producer = 'Bereche & Fils' and wine_name = 'Blanc de Blancs Premier Cru Brut Nature' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not a separate cuvée: the only rosé is Saignée de Sorbée — importer europeancellars.com + Gault&Millau (checked 2026-12-06)'
where producer = 'Vouette & Sorbée' and wine_name = 'Rosé de Saignée' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on the producer range page champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html or Gault&Millau (17 bottles) (checked 2026-12-06)'
where producer = 'Mouzon-Leroux' and wine_name = 'L''Insolite Grand Cru' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on the producer range page champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html or Gault&Millau (17 bottles) (checked 2026-12-06)'
where producer = 'Mouzon-Leroux' and wine_name = 'La Défense Grand Cru' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on the producer range page champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html or Gault&Millau (17 bottles) (checked 2026-12-06)'
where producer = 'Mouzon-Leroux' and wine_name = 'Les 4 Terroirs Grand Cru' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on the producer range page champagne-mouzon-leroux.com/fr/notre-gamme-naturelle.html or Gault&Millau (17 bottles) (checked 2026-12-06)'
where producer = 'Mouzon-Leroux' and wine_name = 'Traversée Grand Cru' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on importer list grandcruselections.com/champagne-dhondt-grellet-new or Gault&Millau (checked 2026-12-06)'
where producer = 'Dhondt-Grellet' and wine_name = 'Clos des Grand-Pères Blanc de Blancs Extra Brut' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on importer list grandcruselections.com/champagne-dhondt-grellet-new or Gault&Millau (checked 2026-12-06)'
where producer = 'Dhondt-Grellet' and wine_name = 'En Achievé Blanc de Blancs Extra Brut' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on importer list grandcruselections.com/champagne-dhondt-grellet-new or Gault&Millau (checked 2026-12-06)'
where producer = 'Dhondt-Grellet' and wine_name = 'Un Instant sur Terre Rosé' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Gault&Millau or divvino.com Lurquin pages; no page found (checked 2026-12-06)'
where producer = 'Aurélien Lurquin' and wine_name = 'La Côte Fargeon' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Gault&Millau or divvino.com Lurquin pages; no page found (checked 2026-12-06)'
where producer = 'Aurélien Lurquin' and wine_name = 'La Pucelle' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Gault&Millau or divvino.com Lurquin pages; no page found (checked 2026-12-06)'
where producer = 'Aurélien Lurquin' and wine_name = 'Le Cotet' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Gault&Millau or divvino.com Lurquin pages; no page found (checked 2026-12-06)'
where producer = 'Aurélien Lurquin' and wine_name = 'Le Dessous des Dames' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Gault&Millau, mareehaute.vin or lebendigeweine.de Dufour pages; no page found (checked 2026-12-06)'
where producer = 'Charles Dufour' and wine_name = 'La Bourbonne' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Gault&Millau, mareehaute.vin or lebendigeweine.de Dufour pages; no page found (checked 2026-12-06)'
where producer = 'Charles Dufour' and wine_name = 'Les Boisés' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on importer Louis/Dressner''s full list (louisdressner.com/producers/Horiot) or Gault&Millau (checked 2026-12-06)'
where producer = 'Olivier Horiot' and wine_name = 'En Fleur' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on importer Louis/Dressner''s full list (louisdressner.com/producers/Horiot) or Gault&Millau (checked 2026-12-06)'
where producer = 'Olivier Horiot' and wine_name = 'Rosé en Vaux Brut Nature' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on producer site champagne-christophe-mignon.com, Gault&Millau or Vivino (oak cuvées are ADN de Foudre / Coup de Foudre) (checked 2026-12-06)'
where producer = 'Christophe Mignon' and wine_name = 'Brut Sélection' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on producer site champagne-christophe-mignon.com, Gault&Millau or Vivino (oak cuvées are ADN de Foudre / Coup de Foudre) (checked 2026-12-06)'
where producer = 'Christophe Mignon' and wine_name = 'Fût de Chêne' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on producer site champagne-laherte.com (16 cuvées) or Gault&Millau (checked 2026-12-06)'
where producer = 'Laherte Frères' and wine_name = 'Clos de Lard' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on producer site champagne-laherte.com (16 cuvées) or Gault&Millau (checked 2026-12-06)'
where producer = 'Laherte Frères' and wine_name = 'Les Clos' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on Laherte Frères site champagne-laherte.com (16 cuvées) or Gault&Millau (checked 2026-12-06)'
where producer = 'Aurélien Laherte' and wine_name = 'Les Clos' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on producer page champagne-marguet.fr/les-champagnes/ (21 items) or Gault&Millau (checked 2026-12-06)'
where producer = 'Marguet' and wine_name = 'Côte Faron Grand Cru' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée name: not on producer page champagne-marguet.fr/les-champagnes/ or Gault&Millau (checked 2026-12-06)'
where producer = 'Marguet' and wine_name = 'Blanc de Noirs Grand Cru' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée name: not on producer page champagne-marguet.fr/les-champagnes/ or Gault&Millau (checked 2026-12-06)'
where producer = 'Champagne Marguet' and wine_name = 'Blanc de Noirs Grand Cru' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: only Blanc de Blancs d''Aÿ exists — Gault&Millau + importer skurnik.com/producer/gaston-chiquet/ (checked 2026-12-06)'
where producer = 'Gaston Chiquet' and wine_name = 'Blanc de Noirs d''Aÿ' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Garbled name of La Vigne d''Or — not on Gault&Millau (26 bottles) or BBR (checked 2026-12-06)'
where producer = 'Tarlant' and wine_name = 'La Vigne Dorée' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Garbled name of La Vigne d''Or — not on Gault&Millau (26 bottles) or BBR (checked 2026-12-06)'
where producer = 'Tarlant' and wine_name = 'La Vigne Or' and verification_status is distinct from 'verified';

update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'No such cuvée: not on producer page champagne-pouillon.com/cuvee-mareuil-sur-ay/ (Le Mont Benoît is a Savart / Emmanuel Brochet name) (checked 2026-12-06)'
where producer = 'R. Pouillon & Fils' and wine_name = 'Le Mont Benoit Premier Cru' and verification_status is distinct from 'verified';

