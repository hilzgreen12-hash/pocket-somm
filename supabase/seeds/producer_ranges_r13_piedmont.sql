-- ---- FRATELLI ALESSANDRIA (Verduno) ----
-- https://www.bowlerwine.com/producer/fratelli-alessandria
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Fratelli Alessandria', 'Barolo Monvigliero', 'Barolo, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.bowlerwine.com/producer/fratelli-alessandria -- upgrade
  ('Fratelli Alessandria', 'Barolo Gramolere', 'Barolo, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.bowlerwine.com/producer/fratelli-alessandria -- upgrade
  ('Fratelli Alessandria', 'Barolo San Lorenzo di Verduno', 'Barolo, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.bowlerwine.com/producer/fratelli-alessandria -- upgrade
  ('Fratelli Alessandria', 'Barolo del Comune di Verduno', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.bowlerwine.com/producer/fratelli-alessandria
  ('Fratelli Alessandria', 'Verduno Pelaverga Speziale', 'Verduno Pelaverga, Piedmont, Italy', 'Pelaverga Piccolo', 'Red', 'red'),  -- https://www.bowlerwine.com/producer/fratelli-alessandria
  ('Fratelli Alessandria', 'Langhe Favorita', 'Langhe, Piedmont, Italy', 'Favorita', 'White', 'white'),  -- https://www.bowlerwine.com/producer/fratelli-alessandria
  ('Fratelli Alessandria', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.bowlerwine.com/producer/fratelli-alessandria
  ('Fratelli Alessandria', 'Barbera d''Alba Superiore Priòra', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.bowlerwine.com/producer/fratelli-alessandria
  ('Fratelli Alessandria', 'Langhe Nebbiolo Prinsiòt', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.bbr.com/producer-1808-fratelli-alessandria
  ('Fratelli Alessandria', 'Langhe Rosso Rossoluna', 'Langhe, Piedmont, Italy', 'Nebbiolo, Freisa, Barbera', 'Red', 'red')  -- https://www.bowlerwine.com/producer/fratelli-alessandria
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MOCCAGATTA (Barbaresco) ----
-- https://www.moccagatta.eu/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Moccagatta', 'Barbaresco Basarin', 'Barbaresco, Piedmont', NULL, 'Red', 'red'),  -- https://www.moccagatta.eu/ -- upgrade
  ('Moccagatta', 'Barbaresco Bric Balin', 'Barbaresco, Piedmont', NULL, 'Red', 'red'),  -- https://www.moccagatta.eu/ -- upgrade
  ('Moccagatta', 'Barbaresco Cole', 'Barbaresco, Piedmont', NULL, 'Red', 'red'),  -- https://www.moccagatta.eu/ -- upgrade
  ('Moccagatta', 'Langhe Nebbiolo', 'Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.moccagatta.eu/ -- upgrade
  ('Moccagatta', 'Barbaresco', 'Barbaresco, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.moccagatta.eu/
  ('Moccagatta', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.moccagatta.eu/
  ('Moccagatta', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.moccagatta.eu/
  ('Moccagatta', 'Langhe Rosato', 'Langhe, Piedmont, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.moccagatta.eu/
  ('Moccagatta', 'Langhe Chardonnay Buschet', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.moccagatta.eu/
  ('Moccagatta', 'Langhe Chardonnay', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white')  -- https://www.moccagatta.eu/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CIGLIUTI (Neive) ----
-- https://www.cigliuti.it/en/wines
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Cigliuti', 'Barbaresco Serraboella', 'Barbaresco, Piedmont', NULL, 'Red', 'red'),  -- https://www.cigliuti.it/en/wines -- upgrade
  ('Cigliuti', 'Barbaresco Vie Erte', 'Barbaresco, Piedmont', NULL, 'Red', 'red'),  -- https://www.cigliuti.it/en/wines -- upgrade
  ('Cigliuti', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.cigliuti.it/en/wines
  ('Cigliuti', 'Barbera d''Alba Vigna Serraboella', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.cigliuti.it/en/wines
  ('Cigliuti', 'Barbera d''Alba Campass', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.cigliuti.it/en/wines
  ('Cigliuti', 'Langhe Chardonnay', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white')  -- https://www.cigliuti.it/en/wines
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CASCINA DELLE ROSE (Barbaresco) ----
-- https://www.polanerselections.com/producers/cascina-delle-rose/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Cascina delle Rose', 'Barbaresco Rio Sordo', 'Barbaresco, Piedmont', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/cascina-delle-rose/ -- upgrade
  ('Cascina delle Rose', 'Barbaresco Tre Stelle', 'Barbaresco, Piedmont', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/cascina-delle-rose/ -- upgrade
  ('Cascina delle Rose', 'Barbaresco Marcorino', 'Barbaresco, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/cascina-delle-rose/
  ('Cascina delle Rose', 'Barbera d''Alba Superiore Donna Elena', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.polanerselections.com/producers/cascina-delle-rose/
  ('Cascina delle Rose', 'Dolcetto d''Alba A Elizabeth', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.polanerselections.com/producers/cascina-delle-rose/
  ('Cascina delle Rose', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.polanerselections.com/producers/cascina-delle-rose/
  ('Cascina delle Rose', 'Arneis Mun Cru', 'Piedmont, Italy', 'Arneis', 'White', 'white')  -- https://www.polanerselections.com/producers/cascina-delle-rose/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ROAGNA (Barbaresco) ----
-- https://www.polanerselections.com/producers/roagna/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Roagna', 'Barbaresco Crichet Pajè', 'Barbaresco, Piedmont', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/roagna/ -- upgrade
  ('Roagna', 'Barolo Pira Soprabosco', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/roagna/
  ('Roagna', 'Barolo Pira Sottorocca', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/roagna/
  ('Roagna', 'Barolo Serra', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/roagna/
  ('Roagna', 'Derthona Montemarzino', 'Colli Tortonesi, Piedmont, Italy', 'Timorasso', 'White', 'white'),  -- https://www.polanerselections.com/producers/roagna/
  ('Roagna', 'Langhe Bianco', 'Langhe, Piedmont, Italy', NULL, 'White', 'white')  -- https://www.polanerselections.com/producers/roagna/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ODDERO (La Morra) ----
-- https://www.polanerselections.com/producers/oddero/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Oddero', 'Barolo', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.polanerselections.com/producers/oddero/
  ('Oddero', 'Barolo Capalot', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- https://www.polanerselections.com/producers/oddero/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PAITIN (Neive) ----
-- https://www.polanerselections.com/producers/paitin/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Paitin', 'Barbaresco Serraboella', 'Barbaresco, Piedmont', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/paitin/ -- upgrade
  ('Paitin', 'Barbaresco Sorì Paitin Vecchie Vigne', 'Barbaresco, Piedmont', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/paitin/ -- upgrade
  ('Paitin', 'Barbaresco Sorì Paitin', 'Barbaresco, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/paitin/
  ('Paitin', 'Barbera d''Alba Serra', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.polanerselections.com/producers/paitin/
  ('Paitin', 'Langhe Freisa Bonina', 'Langhe, Piedmont, Italy', 'Freisa', 'Red', 'red'),  -- https://www.polanerselections.com/producers/paitin/
  ('Paitin', 'Langhe Nebbiolo Starda', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.polanerselections.com/producers/paitin/
  ('Paitin', 'Roero Arneis Elisa', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white')  -- https://www.polanerselections.com/producers/paitin/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- NERVI (Gattinara) ----
-- https://www.polanerselections.com/producers/nervi-conterno/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Nervi', 'Gattinara', 'Gattinara, Piedmont', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/nervi-conterno/ -- upgrade
  ('Nervi', 'Gattinara Molsino', 'Gattinara, Piedmont', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/nervi-conterno/ -- upgrade
  ('Nervi', 'Gattinara Valferana', 'Gattinara, Piedmont', NULL, 'Red', 'red'),  -- https://www.polanerselections.com/producers/nervi-conterno/ -- upgrade
  ('Nervi', 'Jefferson Dosaggio Zero', 'Piedmont, Italy', 'Nebbiolo', 'Sparkling', 'rosé')  -- https://www.polanerselections.com/producers/nervi-conterno/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CANTALUPO (Ghemme) ----
-- https://www.polanerselections.com/producers/cantalupo/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Cantalupo', 'Ghemme', 'Ghemme, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.polanerselections.com/producers/cantalupo/ -- upgrade
  ('Cantalupo', 'Ghemme Collis Breclemae', 'Ghemme, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.polanerselections.com/producers/cantalupo/ -- upgrade
  ('Cantalupo', 'Ghemme Collis Carellae', 'Ghemme, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.polanerselections.com/producers/cantalupo/ -- upgrade
  ('Cantalupo', 'Ghemme Signore di Bayard', 'Ghemme, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.polanerselections.com/producers/cantalupo/
  ('Cantalupo', 'Agamium', 'Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.polanerselections.com/producers/cantalupo/
  ('Cantalupo', 'Il Mimo', 'Piedmont, Italy', NULL, 'Rosé', 'rosé')  -- https://www.polanerselections.com/producers/cantalupo/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PRODUTTORI DI CAREMA (Carema) ----
-- https://www.polanerselections.com/producers/produttori-di-carema/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Cantina Produttori Nebbiolo di Carema', 'Carema Classico', 'Carema, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.polanerselections.com/producers/produttori-di-carema/
  ('Cantina Produttori Nebbiolo di Carema', 'Carema Riserva', 'Carema, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- https://www.polanerselections.com/producers/produttori-di-carema/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MALVIRÀ (Canale, Roero) ----
-- https://www.malvira.com/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Malvirà', 'Roero Mombeltramo', 'Roero, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.malvira.com/en/wines/ -- upgrade
  ('Malvirà', 'Roero Trinità', 'Roero, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.malvira.com/en/wines/ -- upgrade
  ('Malvirà', 'Roero Riserva Renesio', 'Roero, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Roero', 'Roero, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Roero Arneis Trinità', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Roero Arneis Renesio', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Roero Arneis Riserva Vigna Saglietto', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Roero Arneis', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Langhe Bianco Treuve', 'Langhe, Piedmont, Italy', NULL, 'White', 'white'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Langhe Sauvignon', 'Langhe, Piedmont, Italy', 'Sauvignon', 'White', 'white'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Langhe Riesling', 'Langhe, Piedmont, Italy', 'Riesling', 'White', 'white'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Barolo Boiolo', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Barbera d''Alba Superiore Vigna San Michele', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Langhe Rosso San Guglielmo', 'Langhe, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Rive Gauche Extra Brut', 'Piedmont, Italy', NULL, 'Sparkling', 'white'),  -- https://www.malvira.com/en/wines/
  ('Malvirà', 'Rive Gauche Rosé Extra Brut', 'Piedmont, Italy', NULL, 'Sparkling', 'rosé')  -- https://www.malvira.com/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- RIVETTO (Serralunga d'Alba) ----
-- https://www.rivetto.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Rivetto', 'Barolo Briccolina', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://www.rivetto.it/en/wines/ -- upgrade
  ('Rivetto', 'Langhe Nebbiolo', 'Langhe, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.rivetto.it/en/wines/ -- upgrade
  ('Rivetto', 'Barolo Leon Riserva', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.rivetto.it/en/wines/
  ('Rivetto', 'Barolo del Comune di Serralunga d''Alba', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.rivetto.it/en/wines/
  ('Rivetto', 'Barbaresco Nervo', 'Barbaresco, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.rivetto.it/en/wines/
  ('Rivetto', 'Nebbiolo d''Alba Vigna Lirano', 'Nebbiolo d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.rivetto.it/en/wines/
  ('Rivetto', 'Barbera d''Alba Loirano Soprano', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.rivetto.it/en/wines/
  ('Rivetto', 'Barbera d''Alba Zio Nando', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.rivetto.it/en/wines/
  ('Rivetto', 'Langhe Nascetta Vigna Lirano', 'Langhe, Piedmont, Italy', 'Nascetta', 'White', 'white')  -- https://www.rivetto.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GIACOMO FENOCCHIO (Monforte d'Alba) ----
-- https://www.skurnik.com/producer/giacomo-fenocchio/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Giacomo Fenocchio', 'Barolo Bussia', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/giacomo-fenocchio/ -- upgrade
  ('Giacomo Fenocchio', 'Barolo Cannubi', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/giacomo-fenocchio/ -- upgrade
  ('Giacomo Fenocchio', 'Barolo Castellero', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/giacomo-fenocchio/ -- upgrade
  ('Giacomo Fenocchio', 'Barolo Villero', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/giacomo-fenocchio/ -- upgrade
  ('Giacomo Fenocchio', 'Langhe Nebbiolo', 'Langhe, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.skurnik.com/producer/giacomo-fenocchio/ -- upgrade
  ('Giacomo Fenocchio', 'Barolo', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/giacomo-fenocchio/
  ('Giacomo Fenocchio', 'Barolo Riserva Bussia 90 di', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/giacomo-fenocchio/
  ('Giacomo Fenocchio', 'Roero Arneis', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://www.skurnik.com/producer/giacomo-fenocchio/
  ('Giacomo Fenocchio', 'Barbera d''Alba Superiore', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.skurnik.com/producer/giacomo-fenocchio/
  ('Giacomo Fenocchio', 'Langhe Freisa', 'Langhe, Piedmont, Italy', 'Freisa', 'Red', 'red')  -- https://www.skurnik.com/producer/giacomo-fenocchio/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MAURO MOLINO (La Morra) ----
-- https://www.skurnik.com/producer/molino
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Mauro Molino', 'Barolo Conca', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/molino -- upgrade
  ('Mauro Molino', 'Barolo Gallinotto', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/molino -- upgrade
  ('Mauro Molino', 'Langhe Dolcetto', 'Langhe, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.skurnik.com/producer/molino
  ('Mauro Molino', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.skurnik.com/producer/molino
  ('Mauro Molino', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.skurnik.com/producer/molino
  ('Mauro Molino', 'Barolo', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/molino
  ('Mauro Molino', 'Barbaresco Giacosa', 'Barbaresco, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/molino
  ('Mauro Molino', 'Barolo Bricco Luciani', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/molino
  ('Mauro Molino', 'Barolo La Serra', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/molino
  ('Mauro Molino', 'Barolo Riserva Annunziata', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red')  -- https://www.skurnik.com/producer/molino
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PAOLO SCAVINO (Castiglione Falletto) ----
-- https://www.skurnik.com/producer_name/paolo-scavino
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Paolo Scavino', 'Barolo Cannubi', 'Barolo, Piedmont', 'Nebbiolo', 'Red', 'red'),  -- https://www.skurnik.com/producer_name/paolo-scavino -- upgrade
  ('Paolo Scavino', 'Barolo Bricco Ambrogio', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.skurnik.com/producer_name/paolo-scavino
  ('Paolo Scavino', 'Barbera d''Alba Carati', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.skurnik.com/producer_name/paolo-scavino
  ('Paolo Scavino', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red')  -- https://www.skurnik.com/producer_name/paolo-scavino
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- AZELIA (Castiglione Falletto) ----
-- https://www.skurnik.com/producer/azelia/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Azelia', 'Barolo San Rocco', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/azelia/ -- upgrade
  ('Azelia', 'Barolo Cerretta', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/azelia/
  ('Azelia', 'Dolcetto d''Alba Bricco dell''Oriolo', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.skurnik.com/producer/azelia/
  ('Azelia', 'Barbera d''Alba Punta', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.skurnik.com/producer/azelia/
  ('Azelia', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- https://www.skurnik.com/producer/azelia/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CARLO GIACOSA (Barbaresco) ----
-- https://www.skurnik.com/producer/carlo-giacosa/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Carlo Giacosa', 'Barbaresco', 'Barbaresco, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/carlo-giacosa/
  ('Carlo Giacosa', 'Barbaresco Montefico', 'Barbaresco, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/carlo-giacosa/
  ('Carlo Giacosa', 'Barbaresco Ovello', 'Barbaresco, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/carlo-giacosa/
  ('Carlo Giacosa', 'Barbaresco Asili', 'Barbaresco, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/carlo-giacosa/
  ('Carlo Giacosa', 'Barbera d''Alba Superiore Lina', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.skurnik.com/producer/carlo-giacosa/
  ('Carlo Giacosa', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.skurnik.com/producer/carlo-giacosa/
  ('Carlo Giacosa', 'Langhe Nebbiolo Maria Grazia', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- https://www.skurnik.com/producer/carlo-giacosa/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LUIGI PIRA (Serralunga d'Alba) ----
-- https://fortyfive10.squarespace.com/our-producers/luigi-pira
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Luigi Pira', 'Barolo Marenca', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://fortyfive10.squarespace.com/our-producers/luigi-pira -- upgrade
  ('Luigi Pira', 'Barolo Margheria', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://fortyfive10.squarespace.com/our-producers/luigi-pira -- upgrade
  ('Luigi Pira', 'Barolo Vigna Rionda', 'Barolo, Piedmont', NULL, 'Red', 'red'),  -- https://fortyfive10.squarespace.com/our-producers/luigi-pira -- upgrade
  ('Luigi Pira', 'Barolo Serralunga', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://fortyfive10.squarespace.com/our-producers/luigi-pira
  ('Luigi Pira', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://fortyfive10.squarespace.com/our-producers/luigi-pira
  ('Luigi Pira', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Piedmont, Italy', NULL, 'Red', 'red')  -- https://fortyfive10.squarespace.com/our-producers/luigi-pira
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ANTONIOLO (Gattinara) ----
-- https://www.skurnik.com/producer/antoniolo/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Antoniolo', 'Gattinara Riserva', 'Gattinara, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/antoniolo/ -- upgrade
  ('Antoniolo', 'Gattinara Castelle', 'Gattinara, Piedmont', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/antoniolo/ -- upgrade
  ('Antoniolo', 'Gattinara San Francesco', 'Gattinara, Piedmont', NULL, 'Red', 'red'),  -- https://www.skurnik.com/producer/antoniolo/ -- upgrade
  ('Antoniolo', 'Coste della Sesia Nebbiolo Juvenia', 'Coste della Sesia, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.skurnik.com/producer/antoniolo/
  ('Antoniolo', 'Nebbiolo Rosato Bricco Lorella', 'Piedmont, Italy', 'Nebbiolo', 'Rosé', 'rosé')  -- https://www.skurnik.com/producer/antoniolo/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LUIGI ODDERO (La Morra) ----
-- https://www.justerinis.com/fine-wines/italy/piedmont/luigi-oddero
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_piedmont.sql)'
from (values
  ('Luigi Oddero', 'Barbaresco Rombone', 'Barbaresco, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/italy/piedmont/luigi-oddero
  ('Luigi Oddero', 'Barolo Vigna Rionda', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/italy/piedmont/luigi-oddero
  ('Luigi Oddero', 'Barolo Vigna Rionda Riserva', 'Barolo, Piedmont, Italy', NULL, 'Red', 'red')  -- https://www.justerinis.com/fine-wines/italy/piedmont/luigi-oddero
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

