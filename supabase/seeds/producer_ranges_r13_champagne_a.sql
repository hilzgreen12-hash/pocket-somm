-- ---- DIEBOLT-VALLOIS (Cramant) ----
-- https://fr.gaultmillau.com/en/wineries/diebolt-vallois
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Diebolt-Vallois', 'Brut Rosé', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/diebolt-vallois
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LILBERT-FILS (Cramant) ----
-- https://www.bowlerwine.com/producer/lilbert-fils
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Lilbert-Fils', 'Blanc de Blancs Grand Cru Extra Brut', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/lilbert-fils -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HOSTOMME (Chouilly) ----
-- https://fr.gaultmillau.com/en/wineries/m--hostomme
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Hostomme', 'Arpent', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/m--hostomme -- upgrade
  ('Hostomme', 'Origine Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/m--hostomme -- upgrade
  ('Hostomme', 'Réserve Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/m--hostomme -- upgrade
  ('Hostomme', 'Rosé de Saignée', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/m--hostomme
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LEGRAS & HAAS (Chouilly) ----
-- https://www.legras-et-haas.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Legras & Haas', 'Intuition', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.legras-et-haas.com/cuvees/brut-intuition/
  ('Legras & Haas', 'Intuition Rosé', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://www.legras-et-haas.com/cuvees/intuition-rose/
  ('Legras & Haas', 'Exigence', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.legras-et-haas.com/cuvees/exigence-brut/
  ('Legras & Haas', 'Les Visions Blanc de Blancs Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.legras-et-haas.com/cuvees/blanc-de-blancs-grand-cru/
  ('Legras & Haas', 'L''Évidence Blanc de Blancs Grand Cru', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.legras-et-haas.com/cuvees/blanc-de-blancs-grand-cru-evidence/
  ('Legras & Haas', 'Blanc de Blancs Grand Cru Millésimé', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.legras-et-haas.com/cuvees/blanc-de-blancs-grand-cru-2014/
  ('Legras & Haas', 'Les Sillons', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')  -- https://www.legras-et-haas.com/cuvees/les-sillons-2016/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FRANCK BONVILLE (Avize) ----
-- https://champagne-franck-bonville.com/fr/les-cuvees
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Franck Bonville', 'Blanc de Blancs Grand Cru Brut', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-franck-bonville.com/fr/les-cuvees -- upgrade
  ('Franck Bonville', 'Unisson Blanc de Blancs Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-franck-bonville.com/fr/les-cuvees
  ('Franck Bonville', 'Blanc de Blancs Grand Cru Millésimé', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-franck-bonville.com/fr/les-cuvees -- upgrade
  ('Franck Bonville', 'Les Belles Voyes Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-franck-bonville.com/fr/les-cuvees -- upgrade
  ('Franck Bonville', 'Pur Avize Blanc de Blancs Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-franck-bonville.com/fr/les-cuvees
  ('Franck Bonville', 'Pur Mesnil Blanc de Blancs Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://champagne-franck-bonville.com/fr/les-cuvees
  ('Franck Bonville', 'Pur Oger Blanc de Blancs Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')  -- https://champagne-franck-bonville.com/fr/les-cuvees
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JEAN-LOUIS VERGNON (Le Mesnil-sur-Oger) ----
-- https://fr.gaultmillau.com/en/wineries/jean-louis-vergnon
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Jean-Louis Vergnon', 'Conversation Blanc de Blancs Grand Cru Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jean-louis-vergnon -- upgrade
  ('Jean-Louis Vergnon', 'Éloquence Blanc de Blancs Grand Cru Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jean-louis-vergnon
  ('Jean-Louis Vergnon', 'Murmure Blanc de Blancs Premier Cru Brut Nature', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jean-louis-vergnon
  ('Jean-Louis Vergnon', 'Confidence Blanc de Blancs Grand Cru Brut Nature', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jean-louis-vergnon
  ('Jean-Louis Vergnon', 'Résonance Blanc de Blancs Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jean-louis-vergnon
  ('Jean-Louis Vergnon', 'Hautes Mottes Blanc de Blancs Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jean-louis-vergnon
  ('Jean-Louis Vergnon', 'MSNL Blanc de Blancs Grand Cru Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jean-louis-vergnon
  ('Jean-Louis Vergnon', 'Rosémotion Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/jean-louis-vergnon
  ('Jean-Louis Vergnon', 'O.G Blanc de Blancs Grand Cru Brut Nature', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/jean-louis-vergnon
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JACQUES SELOSSE (Avize) ----
-- https://fr.gaultmillau.com/en/wineries/jacques-selosse
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Jacques Selosse', 'Exquise', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse -- upgrade
  ('Jacques Selosse', 'Substance Blanc de Blancs Grand Cru', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse -- upgrade
  ('Jacques Selosse', 'Version Originale Blanc de Blancs', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse -- upgrade
  ('Jacques Selosse', 'Lieux-Dits Les Carelles', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse -- upgrade
  ('Jacques Selosse', 'Lieux-Dits Le Bout du Clos', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse -- upgrade
  ('Jacques Selosse', 'Lieux-Dits La Côte Faron', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse -- upgrade
  ('Jacques Selosse', 'Lieux-Dits Mareuil-sur-Aÿ — Sous le Mont', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/jacques-selosse -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PIERRE PÉTERS (Le Mesnil-sur-Oger) ----
-- https://www.champagne-peters.com/fr/cuvees
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Pierre Péters', 'L''Étonnant Monsieur Victor', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-peters.com/fr/cuvees -- upgrade
  ('Pierre Péters', 'Les Montjolys', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-peters.com/fr/cuvees -- upgrade
  ('Pierre Péters', 'L''Esprit Blanc de Blancs Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-peters.com/fr/cuvees -- upgrade
  ('Pierre Péters', 'Les Chétillons Blanc de Blancs Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-peters.com/fr/cuvees -- upgrade
  ('Pierre Péters', 'Extra Brut Blanc de Blancs Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-peters.com/fr/cuvees -- upgrade
  ('Pierre Péters', 'La Grande Réserve', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://www.champagne-peters.com/fr/cuvees
  ('Pierre Péters', 'La Perle', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-peters -- upgrade
  ('Pierre Péters', 'Blanc de Blancs Grand Cru Millésime', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/pierre-peters -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- EGLY-OURIET (Ambonnay) ----
-- https://fr.gaultmillau.com/en/wineries/egly-ouriet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Egly-Ouriet', 'Brut Tradition Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/egly-ouriet -- upgrade
  ('Egly-Ouriet', 'Brut Rosé Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/egly-ouriet -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BENOÎT LAHAYE (Bouzy) ----
-- https://fr.gaultmillau.com/en/wineries/benoit-lahaye
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Benoît Lahaye', 'Violaine', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/benoit-lahaye -- upgrade
  ('Benoît Lahaye', 'Rosé de Macération', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/benoit-lahaye -- upgrade
  ('Benoît Lahaye', 'Brut Nature Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/benoit-lahaye -- upgrade
  ('Benoît Lahaye', 'Millésime Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/benoit-lahaye -- upgrade
  ('Benoît Lahaye', 'Blanc de Blancs', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/benoit-lahaye
  ('Benoît Lahaye', 'Blanc de Noirs Premier Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/benoit-lahaye
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PASCAL DOQUET (Vertus) ----
-- https://fr.gaultmillau.com/en/wineries/pascal-doquet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Pascal Doquet', 'Anthocyanes Premier Cru', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', NULL),  -- https://fr.gaultmillau.com/en/wineries/pascal-doquet -- upgrade
  ('Pascal Doquet', 'Arpège Premier Cru Blanc de Blancs', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pascal-doquet -- upgrade
  ('Pascal Doquet', 'Horizon Blanc de Blancs', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/pascal-doquet -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VILMART & CIE (Rilly-la-Montagne) ----
-- https://www.champagnevilmart.fr/nos-vins/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Vilmart & Cie', 'Ratafia Chardonnay', 'Rilly-la-Montagne Premier Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Fortified', NULL)  -- https://www.champagnevilmart.fr/nos-vins/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SUENEN (Cramant) ----
-- https://fr.gaultmillau.com/en/wineries/suenen
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Suenen', 'C+C', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/suenen
  ('Suenen', 'Millésime', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/suenen
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOYARD (Vertus) ----
-- https://fr.gaultmillau.com/en/wineries/doyard
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Doyard', 'Révolution Grand Cru Brut Nature', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/doyard -- upgrade
  ('Doyard', 'Vendémiaire Blanc de Blancs Premier Cru', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/doyard -- upgrade
  ('Doyard', 'En Vieux Fombrés', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/doyard -- upgrade
  ('Doyard', 'La Libertine', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sweet', NULL),  -- https://fr.gaultmillau.com/en/wineries/doyard -- upgrade
  ('Doyard', 'Les Lumières', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/doyard -- upgrade
  ('Doyard', 'Clos de l''Abbaye Premier Cru', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/doyard -- upgrade
  ('Doyard', 'Œil de Perdrix', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/doyard -- upgrade
  ('Doyard', 'Blanc de Blancs Collection de l''An 1 Premier Cru', 'Vertus Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/doyard
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CLAUDE CAZALS (Le Mesnil-sur-Oger) ----
-- https://fr.gaultmillau.com/en/wineries/claude-cazals
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Claude Cazals', 'Clos Cazals Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/claude-cazals -- upgrade
  ('Claude Cazals', 'Millésime Blanc de Blancs Grand Cru Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/claude-cazals
  ('Claude Cazals', 'Soléra Grand Cru Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/claude-cazals
  ('Claude Cazals', 'Bulles de Craie Premier Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/claude-cazals
  ('Claude Cazals', 'La Chapelle du Clos Blanc de Blancs Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/claude-cazals
  ('Claude Cazals', 'Carte Or Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/claude-cazals
  ('Claude Cazals', 'Cuvée Vive Blanc de Blancs', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/claude-cazals
  ('Claude Cazals', 'Rosé XV', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/claude-cazals
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BARNAUT (Bouzy) ----
-- https://fr.gaultmillau.com/en/wineries/barnaut
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Barnaut', 'Blanc de Noirs Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/barnaut -- upgrade
  ('Barnaut', 'Cuvée Edmond', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/barnaut -- upgrade
  ('Barnaut', 'Douceur', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/barnaut -- upgrade
  ('Barnaut', 'Pureté du Terroir', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/barnaut -- upgrade
  ('Barnaut', 'Sélection', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/barnaut -- upgrade
  ('Barnaut', 'Éclat de Chardonnay', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/barnaut -- upgrade
  ('Barnaut', 'Millésime Empreinte d''une Vendange', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/barnaut
  ('Barnaut', 'Coteaux Champenois Bouzy Rouge', 'Coteaux Champenois, Bouzy, Champagne, France', NULL, 'Red', 'red')  -- https://fr.gaultmillau.com/en/wineries/barnaut
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HENRI GIRAUD (Aÿ) ----
-- https://fr.gaultmillau.com/en/wineries/henri-giraud
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Henri Giraud', 'Hommage au Pinot Noir', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/henri-giraud -- upgrade
  ('Henri Giraud', 'Esprit Nature', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/henri-giraud -- upgrade
  ('Henri Giraud', 'Soléra S', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/henri-giraud -- upgrade
  ('Henri Giraud', 'MV Aÿ Grand Cru', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/henri-giraud -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MICHEL ARNOULD & FILS (Verzenay) ----
-- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Michel Arnould & Fils', 'Mémoire de Vignes Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Causalité Grand Cru Extra Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Genèse Grand Cru Extra Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Heuristique Grand Cru Extra Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Terre de Blancs Blanc de Blancs Grand Cru Extra Brut', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'B50 Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Carte d''Or Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Extra Brut Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Blanc de Noirs Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Rosé Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Rosé de Saignée Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Réserve Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'La Grande Cuvée Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
  ('Michel Arnould & Fils', 'Tradition Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/michel-arnould-et-fils
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JEAN MILAN (Oger) ----
-- https://fr.gaultmillau.com/en/wineries/jean-milan
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Jean Milan', 'Symphorine Blanc de Blancs Grand Cru', 'Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jean-milan
  ('Jean Milan', 'Extra Brut Grand Cru', 'Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jean-milan
  ('Jean Milan', 'Brut Blanc de Blancs Grand Cru', 'Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/jean-milan
  ('Jean Milan', 'Tendresse Blanc de Blancs', 'Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/jean-milan
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VOIRIN-JUMEL (Cramant) ----
-- https://fr.gaultmillau.com/en/wineries/voirin-jumel
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Voirin-Jumel', 'La V.1 Grand Cru', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/voirin-jumel
  ('Voirin-Jumel', 'Cramant Blanc de Blancs Grand Cru Extra Brut', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/voirin-jumel
  ('Voirin-Jumel', 'Grand Cru Blanc de Blancs', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/voirin-jumel
  ('Voirin-Jumel', 'Cuvée 555', 'Cramant Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/voirin-jumel
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GEORGES RÉMY (Bouzy) ----
-- https://fr.gaultmillau.com/en/wineries/georges-remy
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Georges Remy', 'Blanc de Noirs', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/georges-remy -- upgrade
  ('Georges Remy', 'Les Muits Premier Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/georges-remy
  ('Georges Remy', 'Le Mont de Tauxières Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/georges-remy
  ('Georges Remy', 'Les Quatre Terroirs Premier Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/georges-remy
  ('Georges Remy', 'Les Hauts Clos Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/georges-remy
  ('Georges Remy', 'Les Vaudayants Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/georges-remy
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ALFRED TRITANT (Bouzy) ----
-- https://fr.gaultmillau.com/en/wineries/alfred-tritant
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Champagne Tritant', 'Mes Racines Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/alfred-tritant
  ('Champagne Tritant', 'L''Instant Blanc Blanc de Blancs Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/alfred-tritant
  ('Champagne Tritant', 'Mon Essentiel Grand Cru Extra Brut', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/alfred-tritant
  ('Champagne Tritant', 'Mon Rosé', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/alfred-tritant
  ('Champagne Tritant', 'Millésime', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/alfred-tritant
  ('Champagne Tritant', 'Coteaux Champenois Bouzy Rouge', 'Coteaux Champenois, Bouzy, Champagne, France', NULL, 'Red', 'red')  -- https://fr.gaultmillau.com/en/wineries/alfred-tritant
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SERGE PIERLOT (Ambonnay) ----
-- https://fr.gaultmillau.com/en/wineries/serge-pierlot
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Serge Pierlot', 'Extra Brut Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/serge-pierlot
  ('Serge Pierlot', 'Millésime Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/serge-pierlot
  ('Serge Pierlot', 'Extra Brut Rosé Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/serge-pierlot
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARGUET (Ambonnay) ----
-- https://fr.gaultmillau.com/en/wineries/marguet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Marguet', 'Shaman Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marguet -- upgrade
  ('Marguet', 'Crayères Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marguet -- upgrade
  ('Marguet', 'Ambonnay Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marguet -- upgrade
  ('Marguet', 'Ambonnay Rosé Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/marguet
  ('Marguet', 'Sapience', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/marguet
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HUGUES GODMÉ (Verzenay) ----
-- https://fr.gaultmillau.com/en/wineries/hugues-godme
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Hugues Godmé', 'Brut Nature Grand Cru Blanc de Noirs', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/hugues-godme -- upgrade
  ('Hugues Godmé', 'Rosé de Macération', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/hugues-godme -- upgrade
  ('Hugues Godmé', 'Fins Bois Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/hugues-godme
  ('Hugues Godmé', 'Rosé Grand Cru', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/hugues-godme
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GUY CHARLEMAGNE (Le Mesnil-sur-Oger) ----
-- https://fr.gaultmillau.com/en/wineries/guy-charlemagne
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Guy Charlemagne', 'Mesnillésime Blanc de Blancs Grand Cru Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/guy-charlemagne -- upgrade
  ('Guy Charlemagne', 'Cuvée Charlemagne Les Coulmets', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/guy-charlemagne
  ('Guy Charlemagne', 'Mesnillésime Sélection Vieilles Vignes Grand Cru', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/guy-charlemagne
  ('Guy Charlemagne', 'Réserve Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/guy-charlemagne
  ('Guy Charlemagne', 'Brut Classic', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/guy-charlemagne
  ('Guy Charlemagne', 'Nature Brut Nature', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/guy-charlemagne
  ('Guy Charlemagne', 'Rosé Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/guy-charlemagne
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARIE-NOËLLE LEDRU (Ambonnay) ----
-- https://fr.gaultmillau.com/en/wineries/marie-noelle-ledru
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Marie-Noëlle Ledru', 'Cuvée du Goulté Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marie-noelle-ledru -- upgrade
  ('Marie-Noëlle Ledru', 'Brut Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marie-noelle-ledru -- upgrade
  ('Marie-Noëlle Ledru', 'Extra Brut Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marie-noelle-ledru -- upgrade
  ('Marie-Noëlle Ledru', 'Blanc de Blancs Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marie-noelle-ledru
  ('Marie-Noëlle Ledru', 'Rosé de Saignée Grand Cru', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),  -- https://fr.gaultmillau.com/en/wineries/marie-noelle-ledru
  ('Marie-Noëlle Ledru', 'Millésime', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/marie-noelle-ledru
  ('Marie-Noëlle Ledru', 'Coteaux Champenois Ambonnay Rouge', 'Coteaux Champenois, Ambonnay, Champagne, France', NULL, 'Red', 'red')  -- https://fr.gaultmillau.com/en/wineries/marie-noelle-ledru
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MICHEL GONET (Avize) ----
-- https://fr.gaultmillau.com/en/wineries/michel-gonet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Michel Gonet', 'Coeur de Mesnil Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-gonet
  ('Michel Gonet', 'Les 3 Terroirs Blanc de Blancs Extra Brut', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-gonet
  ('Michel Gonet', 'Grand Cru Mesnil sur Oger Blanc de Blancs Extra Brut', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-gonet
  ('Michel Gonet', 'Cuvée Authentique', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-gonet
  ('Michel Gonet', 'Grand Cru Zéro Dosage', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-gonet
  ('Michel Gonet', '6g Brut', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/michel-gonet
  ('Michel Gonet', 'Rosé Extra Brut', 'Avize Grand Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'rosé')  -- https://fr.gaultmillau.com/en/wineries/michel-gonet
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PIERRE GIMONNET & FILS (Cuis) ----
-- https://fr.gaultmillau.com/en/wineries/pierre-gimonnet-et-fils
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_champagne_a.sql)'
from (values
  ('Pierre Gimonnet & Fils', 'Fleuron 1er Cru Brut', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gimonnet-et-fils -- upgrade
  ('Pierre Gimonnet & Fils', 'Gastronome 1er Cru Brut', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gimonnet-et-fils -- upgrade
  ('Pierre Gimonnet & Fils', 'Oenophile 1er Cru Brut Nature', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),  -- https://fr.gaultmillau.com/en/wineries/pierre-gimonnet-et-fils
  ('Pierre Gimonnet & Fils', 'Collection Magnum', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')  -- https://fr.gaultmillau.com/en/wineries/pierre-gimonnet-et-fils
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
