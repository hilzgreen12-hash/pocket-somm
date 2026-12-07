-- Round 12 (southitaly), 2026-12-07: web-confirmed producer ranges (source URL on every row). LOADED 2026-12-07.
-- ---- PLANETA (Sicily) ----
-- https://www.planeta.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Planeta', 'Cometa', 'Menfi, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.planeta.it/en/wines/ -- upgrade
  ('Planeta', 'Plumbago', 'Menfi, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.planeta.it/en/wines/ -- upgrade
  ('Planeta', 'Sito dell''Ulmo', 'Menfi, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.planeta.it/en/wines/
  ('Planeta', 'Maroccoli', 'Menfi, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.planeta.it/en/wines/
  ('Planeta', 'Burdese', 'Menfi, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.planeta.it/en/wines/
  ('Planeta', 'Alastro', 'Menfi, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.planeta.it/en/wines/
  ('Planeta', 'Terebinto', 'Menfi, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.planeta.it/en/wines/
  ('Planeta', 'Dorilli', 'Vittoria, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.planeta.it/en/wines/
  ('Planeta', 'Controdanza', 'Noto, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.planeta.it/en/wines/
  ('Planeta', 'Allemanda', 'Noto, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.planeta.it/en/wines/
  ('Planeta', 'Mamertino', 'Capo Milazzo, Sicily, Italy', NULL, 'Red', 'red')  -- https://www.planeta.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DONNAFUGATA (Sicily) ----
-- https://www.donnafugata.it/en/the-wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Donnafugata', 'Ben Ryé', 'Pantelleria, Sicily', 'Zibibbo', 'Sweet', NULL),  -- https://www.donnafugata.it/en/the-wines/ -- upgrade
  ('Donnafugata', 'La Fuga', 'Contessa Entellina, Sicily, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.donnafugata.it/en/the-wines/ -- upgrade
  ('Donnafugata', 'Lighea', 'Sicilia, Sicily, Italy', 'Zibibbo', 'White', 'white'),  -- https://www.donnafugata.it/en/the-wines/ -- upgrade
  ('Donnafugata', 'Tancredi', 'Terre Siciliane IGT, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.donnafugata.it/en/the-wines/ -- upgrade
  ('Donnafugata', 'Damarino', 'Sicilia, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.donnafugata.it/en/the-wines/
  ('Donnafugata', 'Prio', 'Sicilia, Sicily, Italy', 'Lucido', 'White', 'white'),  -- https://www.donnafugata.it/en/the-wines/
  ('Donnafugata', 'Passiperduti', 'Sicilia, Sicily, Italy', 'Grillo', 'White', 'white'),  -- https://www.donnafugata.it/en/the-wines/
  ('Donnafugata', 'Dea Vulcano', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.donnafugata.it/en/the-wines/
  ('Donnafugata', 'Contrada Marchesa Etna Rosso', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.donnafugata.it/en/the-wines/
  ('Donnafugata', 'Vigna di Gabri', 'Sicilia, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.donnafugata.it/en/the-wines/
  ('Donnafugata', 'Opera Unica', 'Contessa Entellina, Sicily, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.donnafugata.it/en/the-wines/
  ('Donnafugata', 'Cuordilava', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.donnafugata.it/en/the-wines/
  ('Donnafugata', 'Isolano', 'Etna, Sicily, Italy', NULL, 'White', 'white')  -- https://www.donnafugata.it/en/the-wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TASCA D'ALMERITA (Regaleali / Tascante / Capofaro, Sicily) ----
-- https://www.tascadalmerita.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Tasca d''Almerita', 'Capofaro', 'Salina, Sicily', NULL, 'Sweet', NULL),  -- https://www.tascadalmerita.it/en/wines/ -- upgrade
  ('Tasca d''Almerita', 'Nozze d''Oro', 'Sicily', NULL, 'White', 'white'),  -- https://www.tascadalmerita.it/en/wines/ -- upgrade
  ('Tasca d''Almerita', 'Regaleali Bianco', 'Sicily', NULL, 'White', 'white'),  -- https://www.tascadalmerita.it/en/wines/ -- upgrade
  ('Tasca d''Almerita', 'Regaleali Nero d''Avola', 'Sicily', 'Nero d''Avola', 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/ -- upgrade
  ('Tasca d''Almerita', 'Rosso del Conte', 'Sicily', NULL, 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/ -- upgrade
  ('Tasca d''Almerita', 'Riserva del Conte', 'Contea di Sclafani, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Vigna San Francesco Cabernet Sauvignon', 'Sicilia, Sicily, Italy', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Vigna San Francesco Chardonnay', 'Sicilia, Sicily, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Almerita Brut', 'Sicilia, Sicily, Italy', NULL, 'Sparkling', 'white'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Almerita Rosé', 'Sicilia, Sicily, Italy', NULL, 'Sparkling', 'rosé'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Almerita Contessa Franca', 'Sicilia, Sicily, Italy', NULL, 'Sparkling', 'white'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Cygnus', 'Sicilia, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Lamuri', 'Sicilia, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Guarnaccio', 'Sicilia, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Cavallo delle Fate', 'Sicilia, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Buonsenso', 'Sicilia, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Regaleali Le Rose', 'Terre Siciliane IGT, Sicily, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Tascante Contrada Sciaranuova', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Tascante Contrada Sciaranuova V.V.', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Tascante Contrada Sciaranuova Bianco', 'Etna, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Tascante Contrada Pianodario', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Tascante Contrada Rampante', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Tascante Ghiaia Nera', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Tascante Buonora', 'Etna, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Didyme', 'Salina, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.tascadalmerita.it/en/wines/
  ('Tasca d''Almerita', 'Mozia Grillo', 'Sicilia, Sicily, Italy', 'Grillo', 'White', 'white')  -- https://www.tascadalmerita.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CUSUMANO (Sicily (incl. Alta Mora, Etna)) ----
-- https://www.cusumano.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Cusumano', 'Angimbé', 'Sicily, Italy', NULL, 'White', 'white'),  -- https://www.cusumano.it/en/wines/ -- upgrade
  ('Cusumano', 'Jalé', 'Sicily', NULL, 'White', 'white'),  -- https://www.cusumano.it/en/wines/ -- upgrade
  ('Cusumano', 'Noa', 'Sicily', NULL, 'Red', 'red'),  -- https://www.cusumano.it/en/wines/ -- upgrade
  ('Cusumano', 'Sagana', 'Sicily', NULL, 'Red', 'red'),  -- https://www.cusumano.it/en/wines/ -- upgrade
  ('Cusumano', 'Shamaris', 'Sicily', NULL, 'White', 'white'),  -- https://www.cusumano.it/en/wines/ -- upgrade
  ('Cusumano', '700slm', 'Sicily, Italy', NULL, 'Sparkling', 'white'),  -- https://www.cusumano.it/en/wines/
  ('Cusumano', 'Moscato dello Zucco', 'Sicily, Italy', NULL, 'Sweet', NULL),  -- https://www.cusumano.it/en/wines/
  ('Cusumano', 'Benuara', 'Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.cusumano.it/en/wines/
  ('Cusumano', 'Salealto', 'Sicily, Italy', NULL, 'White', 'white')  -- https://www.cusumano.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CUSUMANO (Alta Mora, Etna) ----
-- https://www.altamora.it/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Cusumano', 'Alta Mora Etna Bianco', 'Etna, Sicily', NULL, 'White', 'white'),  -- https://www.altamora.it/en/ -- upgrade
  ('Cusumano', 'Alta Mora Etna Rosso', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.altamora.it/en/ -- upgrade
  ('Cusumano', 'Alta Mora Guardiola', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.altamora.it/en/ -- upgrade
  ('Cusumano', 'Alta Mora Feudo di Mezzo', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.altamora.it/en/
  ('Cusumano', 'Alta Mora Etna Rosato', 'Etna, Sicily, Italy', NULL, 'Rosé', 'rosé')  -- https://www.altamora.it/en/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FIRRIATO (Sicily) ----
-- https://www.firriato.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Firriato', 'Camelot', 'Sicily', NULL, 'Red', 'red'),  -- https://www.firriato.it/en/wines/ -- upgrade
  ('Firriato', 'Ribeca', 'Sicily', NULL, 'Red', 'red'),  -- https://www.firriato.it/en/wines/ -- upgrade
  ('Firriato', 'Cavanera Rovo delle Coturnie', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.firriato.it/en/wines/ -- upgrade
  ('Firriato', 'Harmonium', 'Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'L''Ecru', 'Sicily, Italy', NULL, 'Sweet', NULL),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Signum Aetnae', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Cavanera Ripa di Scorciavacca', 'Etna, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Cavanera Sciara del Tiglio', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Le Sabbie dell''Etna Rosso', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Le Sabbie dell''Etna Bianco', 'Etna, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Gaudensius Blanc de Blancs', 'Etna, Sicily, Italy', NULL, 'Sparkling', 'white'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Gaudensius Blanc de Noir', 'Etna, Sicily, Italy', NULL, 'Sparkling', 'white'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Gaudensius Rosé', 'Etna, Sicily, Italy', NULL, 'Sparkling', 'rosé'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Quater Vitis Rosso', 'Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Santagostino Rosso', 'Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.firriato.it/en/wines/
  ('Firriato', 'Santagostino Bianco', 'Sicily, Italy', NULL, 'White', 'white')  -- https://www.firriato.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TENUTA DELLE TERRE NERE (Etna) ----
-- https://www.tenutaterrenere.com/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Tenuta delle Terre Nere', 'Calderara Sottana', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.tenutaterrenere.com/en/wines/ -- upgrade
  ('Tenuta delle Terre Nere', 'Etna Bianco', 'Etna, Sicily', NULL, 'White', 'white'),  -- https://www.tenutaterrenere.com/en/wines/ -- upgrade
  ('Tenuta delle Terre Nere', 'Feudo di Mezzo', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.tenutaterrenere.com/en/wines/ -- upgrade
  ('Tenuta delle Terre Nere', 'Guardiola', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.tenutaterrenere.com/en/wines/ -- upgrade
  ('Tenuta delle Terre Nere', 'Moganazzi', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.tenutaterrenere.com/en/wines/ -- upgrade
  ('Tenuta delle Terre Nere', 'Santo Spirito', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.tenutaterrenere.com/en/wines/ -- upgrade
  ('Tenuta delle Terre Nere', 'San Lorenzo', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.tenutaterrenere.com/en/wines/
  ('Tenuta delle Terre Nere', 'Etna Rosato', 'Etna, Sicily, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.tenutaterrenere.com/en/wines/
  ('Tenuta delle Terre Nere', 'Calderara Sottana Bianco', 'Etna, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.tenutaterrenere.com/en/wines/
  ('Tenuta delle Terre Nere', 'Santo Spirito Bianco', 'Etna, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.tenutaterrenere.com/en/wines/
  ('Tenuta delle Terre Nere', 'Contrada Salice', 'Etna, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.tenutaterrenere.com/en/wines/
  ('Tenuta delle Terre Nere', 'Montalto Bianco', 'Etna, Sicily, Italy', NULL, 'White', 'white')  -- https://www.tenutaterrenere.com/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PIETRADOLCE (Etna) ----
-- https://www.pietradolce.com/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Pietradolce', 'Barbagalli', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.pietradolce.com/en/wines/ -- upgrade
  ('Pietradolce', 'Archineri Etna Rosso', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.pietradolce.com/en/wines/ -- upgrade
  ('Pietradolce', 'Archineri Etna Bianco', 'Etna, Sicily', NULL, 'White', 'white'),  -- https://www.pietradolce.com/en/wines/ -- upgrade
  ('Pietradolce', 'Etna Bianco', 'Etna, Sicily', NULL, 'White', 'white'),  -- https://www.pietradolce.com/en/wines/ -- upgrade
  ('Pietradolce', 'Sant''Andrea', 'Etna, Sicily, Italy', 'Carricante', 'White', 'white'),  -- https://www.pietradolce.com/en/wines/
  ('Pietradolce', 'Feudo di Mezzo', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.pietradolce.com/en/wines/
  ('Pietradolce', 'Rampante', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.pietradolce.com/en/wines/
  ('Pietradolce', 'Santo Spirito', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.pietradolce.com/en/wines/
  ('Pietradolce', 'Etna Rosato', 'Etna, Sicily, Italy', NULL, 'Rosé', 'rosé')  -- https://www.pietradolce.com/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GRACI (Etna) ----
-- https://www.graci.eu/category/vini/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Graci', 'Etna Bianco', 'Etna, Sicily', NULL, 'White', 'white'),  -- https://www.graci.eu/category/vini/ -- upgrade
  ('Graci', 'Etna Rosso', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.graci.eu/category/vini/ -- upgrade
  ('Graci', 'Etna Bianco Arcurìa', 'Etna, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.graci.eu/category/vini/
  ('Graci', 'Etna Bianco Muganazzi', 'Etna, Sicily, Italy', NULL, 'White', 'white'),  -- https://www.graci.eu/category/vini/
  ('Graci', 'Etna Rosato', 'Etna, Sicily, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.graci.eu/category/vini/
  ('Graci', 'Etna Rosso Feudo di Mezzo', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.graci.eu/category/vini/
  ('Graci', 'Quota 1000 Contrada Barbabecchi', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.graci.eu/category/vini/
  ('Graci', 'Etna Rosso Arcurìa Sopra il Pozzo', 'Etna, Sicily, Italy', NULL, 'Red', 'red')  -- https://www.graci.eu/category/vini/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PASSOPISCIARO (Etna) ----
-- https://www.vinifranchetti.com/passopisciaro/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Passopisciaro', 'Guardiola', 'Etna, Sicily', NULL, 'Red', 'red'),  -- https://www.vinifranchetti.com/passopisciaro/ -- upgrade
  ('Passopisciaro', 'Porcaria', 'Etna, Sicily', NULL, 'Red', 'red')  -- https://www.vinifranchetti.com/passopisciaro/ -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GULFI (Sicily) ----
-- https://www.gulfi.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Gulfi', 'Carjcanti', 'Etna, Sicily', NULL, 'White', 'white'),  -- https://www.gulfi.it/en/wines/ -- upgrade
  ('Gulfi', 'Nerojbleo', 'Sicily', NULL, 'Red', 'red'),  -- https://www.gulfi.it/en/wines/ -- upgrade
  ('Gulfi', 'Cerasuolo di Vittoria', 'Vittoria, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.gulfi.it/en/wines/ -- upgrade
  ('Gulfi', 'Cerasuolo di Vittoria Classico', 'Vittoria, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.gulfi.it/en/wines/
  ('Gulfi', 'Valcanzjria', 'Sicily, Italy', NULL, 'White', 'white'),  -- https://www.gulfi.it/en/wines/
  ('Gulfi', 'Rossojbleo', 'Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.gulfi.it/en/wines/
  ('Gulfi', 'Reseca', 'Etna, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.gulfi.it/en/wines/
  ('Gulfi', 'Pinò', 'Etna, Sicily, Italy', NULL, 'Red', 'red')  -- https://www.gulfi.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- OCCHIPINTI (Vittoria, Sicily) ----
-- https://www.superiore.de/en/wine/sicily/occhipinti/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Occhipinti', 'SP68 Bianco', 'Vittoria, Sicily', NULL, 'White', 'white'),  -- https://www.superiore.de/en/wine/sicily/occhipinti/ -- upgrade
  ('Occhipinti', 'SP68 Rosso', 'Vittoria, Sicily', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/sicily/occhipinti/ -- upgrade
  ('Occhipinti', 'Siccagno', 'Vittoria, Sicily', 'Nero d''Avola', 'Red', 'red'),  -- https://www.superiore.de/en/wine/sicily/occhipinti/ -- upgrade
  ('Occhipinti', 'Il Frappato', 'Vittoria, Sicily', 'Frappato', 'Red', 'red'),  -- https://www.superiore.de/en/wine/sicily/occhipinti/ -- upgrade
  ('Occhipinti', 'Grotte Alte', 'Vittoria, Sicily', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/sicily/occhipinti/ -- upgrade
  ('Occhipinti', 'Serracalcara', 'Vittoria, Sicily, Italy', 'Grillo', 'White', 'white'),  -- https://www.superiore.de/en/wine/sicily/occhipinti/
  ('Occhipinti', 'Contrada FL Fossa di Lupo', 'Vittoria, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/sicily/occhipinti/
  ('Occhipinti', 'Contrada PT Pettineo', 'Vittoria, Sicily, Italy', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/sicily/occhipinti/
  ('Occhipinti', 'Contrada BB Bombolieri', 'Vittoria, Sicily, Italy', NULL, 'Red', 'red')  -- https://www.superiore.de/en/wine/sicily/occhipinti/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARCO DE BARTOLI (Marsala & Pantelleria) ----
-- https://marcodebartoli.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Marco de Bartoli', 'Bukkuram Padre della Vigna', 'Pantelleria, Sicily', 'Zibibbo', 'Sweet', NULL),  -- https://marcodebartoli.it/en/wines/ -- upgrade
  ('Marco de Bartoli', 'Bukkuram Sole d''Agosto', 'Pantelleria, Sicily, Italy', 'Zibibbo', 'Sweet', NULL),  -- https://marcodebartoli.it/en/wines/ -- upgrade
  ('Marco de Bartoli', 'Grappoli del Grillo', 'Sicily', 'Grillo', 'White', 'white'),  -- https://marcodebartoli.it/en/wines/ -- upgrade
  ('Marco de Bartoli', 'Grillo Vignaverde', 'Sicily, Italy', 'Grillo', 'White', 'white'),  -- https://marcodebartoli.it/en/wines/ -- upgrade
  ('Marco de Bartoli', 'Pietranera', 'Pantelleria, Sicily', 'Zibibbo', 'White', 'white'),  -- https://marcodebartoli.it/en/wines/ -- upgrade
  ('Marco de Bartoli', 'Terzavia', 'Sicily, Italy', 'Grillo', 'Sparkling', 'white'),  -- https://marcodebartoli.it/en/wines/ -- upgrade
  ('Marco de Bartoli', 'Vecchio Samperi', 'Marsala, Sicily', 'Grillo', 'Fortified', NULL),  -- https://marcodebartoli.it/en/wines/ -- upgrade
  ('Marco de Bartoli', 'Vecchio Samperi Quarantennale', 'Marsala, Sicily, Italy', 'Grillo', 'Fortified', NULL),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Marsala Oro Superiore Riserva', 'Marsala, Sicily, Italy', 'Grillo', 'Fortified', NULL),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Marsala Vergine Riserva', 'Marsala, Sicily, Italy', 'Grillo', 'Fortified', NULL),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Vigna la Miccia', 'Marsala, Sicily, Italy', 'Grillo', 'Fortified', NULL),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Integer Grillo', 'Sicily, Italy', 'Grillo', 'White', 'white'),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Integer Zibibbo', 'Sicily, Italy', 'Zibibbo', 'White', 'white'),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Lucido', 'Sicily, Italy', 'Catarratto Lucido', 'White', 'white'),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Sole e Vento', 'Sicily, Italy', 'Zibibbo, Grillo', 'White', 'white'),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Rosso di Marco', 'Sicily, Italy', 'Pignatello', 'Red', 'red'),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Terzavia Cuvée VS', 'Sicily, Italy', 'Grillo', 'Sparkling', 'white'),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Terzavia Rosé', 'Sicily, Italy', 'Pignatello', 'Sparkling', 'rosé'),  -- https://marcodebartoli.it/en/wines/
  ('Marco de Bartoli', 'Joséphine Rouge', 'Sicily, Italy', 'Pignatello', 'Red', 'red')  -- https://marcodebartoli.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ARGIOLAS (Sardinia) ----
-- https://www.argiolas.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Argiolas', 'Angialis', 'Sardinia, Italy', NULL, 'Sweet', NULL),  -- https://www.argiolas.it/en/wines/ -- upgrade
  ('Argiolas', 'Costera', 'Cannonau di Sardegna, Sardinia', 'Cannonau', 'Red', 'red'),  -- https://www.argiolas.it/en/wines/ -- upgrade
  ('Argiolas', 'Perdera', 'Sardinia, Italy', 'Monica', 'Red', 'red'),  -- https://www.argiolas.it/en/wines/ -- upgrade
  ('Argiolas', 'S''elegas', 'Sardinia, Italy', 'Nuragus', 'White', 'white'),  -- https://www.argiolas.it/en/wines/ -- upgrade
  ('Argiolas', 'Turriga', 'Sardinia, Italy', NULL, 'Red', 'red'),  -- https://www.argiolas.it/en/wines/ -- upgrade
  ('Argiolas', 'Korem', 'Isola dei Nuraghi, Sardinia, Italy', 'Bovale', 'Red', 'red'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Cerdeña', 'Vermentino di Sardegna, Sardinia, Italy', 'Vermentino', 'White', 'white'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Antonio 100', 'Cannonau di Sardegna, Sardinia, Italy', 'Cannonau', 'Sweet', NULL),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Iselis Monica', 'Monica di Sardegna, Sardinia, Italy', 'Monica', 'Red', 'red'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Iselis Nasco', 'Nasco di Cagliari, Sardinia, Italy', 'Nasco', 'White', 'white'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Serra Lori', 'Isola dei Nuraghi, Sardinia, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Senes', 'Cannonau di Sardegna, Sardinia, Italy', 'Cannonau', 'Red', 'red'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Is Solinas', 'Isola dei Nuraghi, Sardinia, Italy', 'Carignano', 'Red', 'red'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Is Argiolas', 'Vermentino di Sardegna, Sardinia, Italy', 'Vermentino', 'White', 'white'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Cardanera', 'Sardinia, Italy', 'Carignano', 'Red', 'red'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Merì', 'Vermentino di Sardegna, Sardinia, Italy', 'Vermentino', 'White', 'white'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Arjola', 'Cannonau di Sardegna, Sardinia, Italy', 'Cannonau', 'Rosé', 'rosé'),  -- https://www.argiolas.it/en/wines/
  ('Argiolas', 'Tagliamare', 'Sardinia, Italy', NULL, 'Sparkling', 'white')  -- https://www.argiolas.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SANTADI (Sulcis, Sardinia) ----
-- https://www.superiore.de/en/wine/sardinia/santadi/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Santadi', 'Cala Silente Vermentino di Sardegna', 'Sardinia, Italy', 'Vermentino', 'White', 'white'),  -- https://www.superiore.de/en/wine/sardinia/santadi/ -- upgrade
  ('Santadi', 'Grotta Rossa Carignano del Sulcis', 'Carignano del Sulcis, Sardinia', 'Carignano', 'Red', 'red'),  -- https://www.superiore.de/en/wine/sardinia/santadi/ -- upgrade
  ('Santadi', 'Rocca Rubia Carignano del Sulcis Riserva', 'Carignano del Sulcis, Sardinia', 'Carignano', 'Red', 'red'),  -- https://www.superiore.de/en/wine/sardinia/santadi/ -- upgrade
  ('Santadi', 'Terre Brune', 'Carignano del Sulcis, Sardinia', 'Carignano', 'Red', 'red'),  -- https://www.superiore.de/en/wine/sardinia/santadi/ -- upgrade
  ('Santadi', 'Villa di Chiesa', 'Sardinia, Italy', NULL, 'White', 'white'),  -- https://www.superiore.de/en/wine/sardinia/santadi/ -- upgrade
  ('Santadi', 'Villa Solais', 'Vermentino di Sardegna, Sardinia, Italy', 'Vermentino', 'White', 'white'),  -- https://www.superiore.de/en/wine/sardinia/santadi/
  ('Santadi', 'Tre Torri', 'Carignano del Sulcis, Sardinia, Italy', 'Carignano', 'Rosé', 'rosé'),  -- https://www.superiore.de/en/wine/sardinia/santadi/
  ('Santadi', 'Pedraia', 'Nuragus di Cagliari, Sardinia, Italy', 'Nuragus', 'White', 'white'),  -- https://www.superiore.de/en/wine/sardinia/santadi/
  ('Santadi', 'Antigua', 'Monica di Sardegna, Sardinia, Italy', 'Monica', 'Red', 'red'),  -- https://www.superiore.de/en/wine/sardinia/santadi/
  ('Santadi', 'Araja', 'Valli di Porto Pino, Sardinia, Italy', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/sardinia/santadi/
  ('Santadi', 'Shardana', 'Valli di Porto Pino, Sardinia, Italy', NULL, 'Red', 'red')  -- https://www.superiore.de/en/wine/sardinia/santadi/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PUNICA (Sulcis, Sardinia) ----
-- https://www.superiore.de/en/wine/sardinia/agricola-punica/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Punica', 'Barrua', 'Isola dei Nuraghi, Sardinia, Italy', 'Carignano, Cabernet Sauvignon, Merlot', 'Red', 'red'),  -- https://www.superiore.de/en/wine/sardinia/agricola-punica/
  ('Punica', 'Samas', 'Isola dei Nuraghi, Sardinia, Italy', 'Vermentino, Chardonnay', 'White', 'white')  -- https://www.superiore.de/en/wine/sardinia/agricola-punica/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CAPICHERA (Gallura, Sardinia) ----
-- https://www.superiore.de/en/wine/sardinia/capichera/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Capichera', 'Assajé', 'Sardinia, Italy', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/sardinia/capichera/ -- upgrade
  ('Capichera', 'Vermentino di Gallura Superiore', 'Vermentino di Gallura, Sardinia', 'Vermentino', 'White', 'white'),  -- https://www.superiore.de/en/wine/sardinia/capichera/ -- upgrade
  ('Capichera', 'Lianti', 'Isola dei Nuraghi, Sardinia, Italy', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/sardinia/capichera/
  ('Capichera', 'Lintori', 'Vermentino di Sardegna, Sardinia, Italy', 'Vermentino', 'White', 'white'),  -- https://www.superiore.de/en/wine/sardinia/capichera/
  ('Capichera', 'També', 'Isola dei Nuraghi, Sardinia, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.superiore.de/en/wine/sardinia/capichera/
  ('Capichera', 'Amistai', 'Isola dei Nuraghi, Sardinia, Italy', NULL, 'Rosé', 'rosé')  -- https://www.superiore.de/en/wine/sardinia/capichera/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CAPICHERA (Gallura, Sardinia) ----
-- https://www.callmewine.com/en/capichera-B16.htm
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Capichera', 'Santigaini', 'Sardinia, Italy', NULL, 'White', 'white'),  -- https://www.callmewine.com/en/capichera-B16.htm -- upgrade
  ('Capichera', 'Vigna ''Ngena', 'Vermentino di Gallura, Sardinia, Italy', 'Vermentino', 'White', 'white'),  -- https://www.callmewine.com/en/capichera-B16.htm
  ('Capichera', 'Vendemmia Tardiva', 'Sardinia, Italy', NULL, 'White', 'white')  -- https://www.callmewine.com/en/capichera-B16.htm
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SELLA & MOSCA (Alghero, Sardinia) ----
-- https://www.sellaemosca.com/site/it/i_vini/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Sella & Mosca', 'Alghero Rosso Tanca Farrà', 'Sardinia, Italy', NULL, 'Red', 'red'),  -- https://www.sellaemosca.com/site/it/i_vini/ -- upgrade
  ('Sella & Mosca', 'Marchese di Villamarina', 'Sardinia, Italy', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://www.sellaemosca.com/site/it/i_vini/ -- upgrade
  ('Sella & Mosca', 'Monteoro Vermentino di Gallura DOCG', 'Vermentino di Gallura, Sardinia', 'Vermentino', 'White', 'white'),  -- https://www.sellaemosca.com/site/it/i_vini/ -- upgrade
  ('Sella & Mosca', 'Miràll', 'Alghero, Sardinia, Italy', 'Torbato', 'Sparkling', 'white'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Oscarì', 'Alghero, Sardinia, Italy', 'Torbato', 'Sparkling', 'white'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Cala Reale', 'Vermentino di Sardegna, Sardinia, Italy', 'Vermentino', 'White', 'white'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Cuvée 161', 'Alghero, Sardinia, Italy', 'Torbato', 'White', 'white'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Parallelo 41', 'Alghero, Sardinia, Italy', NULL, 'White', 'white'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Ambat', 'Vermentino di Sardegna, Sardinia, Italy', 'Vermentino', 'White', 'white'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Catore', 'Alghero, Sardinia, Italy', 'Torbato', 'White', 'white'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Anemone', 'Alghero, Sardinia, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Medeus', 'Cannonau di Sardegna, Sardinia, Italy', 'Cannonau', 'Red', 'red'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Rujas', 'Alghero, Sardinia, Italy', 'Cagnulari', 'Red', 'red'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Dimonios', 'Cannonau di Sardegna, Sardinia, Italy', 'Cannonau', 'Red', 'red'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Terre Rare', 'Carignano del Sulcis, Sardinia, Italy', 'Carignano', 'Red', 'red'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Mustazzo', 'Cannonau di Sardegna, Sardinia, Italy', 'Cannonau', 'Red', 'red'),  -- https://www.sellaemosca.com/site/it/i_vini/
  ('Sella & Mosca', 'Anghelu Ruju', 'Alghero, Sardinia, Italy', NULL, 'Fortified', NULL)  -- https://www.sellaemosca.com/site/it/i_vini/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MASTROBERARDINO (Irpinia, Campania) ----
-- https://mastroberardino.com/i-vini/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Mastroberardino', 'Radici', 'Taurasi DOCG, Campania', 'Aglianico', 'Red', 'red'),  -- https://mastroberardino.com/i-vini/ -- upgrade
  ('Mastroberardino', 'Radici Taurasi', 'Taurasi, Campania', 'Aglianico', 'Red', 'red'),  -- https://mastroberardino.com/i-vini/ -- upgrade
  ('Mastroberardino', 'Radici Riserva', 'Taurasi DOCG, Campania', 'Aglianico', 'Red', 'red'),  -- https://mastroberardino.com/i-vini/ -- upgrade
  ('Mastroberardino', 'Radici Fiano di Avellino', 'Fiano di Avellino, Campania', 'Fiano', 'White', 'white'),  -- https://mastroberardino.com/i-vini/ -- upgrade
  ('Mastroberardino', 'Naturalis Historia', 'Taurasi DOCG, Campania', 'Aglianico', 'Red', 'red'),  -- https://mastroberardino.com/i-vini/ -- upgrade
  ('Mastroberardino', 'Naturalis Historia Taurasi', 'Taurasi, Campania', 'Aglianico', 'Red', 'red'),  -- https://mastroberardino.com/i-vini/ -- upgrade
  ('Mastroberardino', 'Greco di Tufo', 'Greco di Tufo DOCG, Campania', 'Greco', 'White', 'white'),  -- https://mastroberardino.com/i-vini/ -- upgrade
  ('Mastroberardino', 'Nova Serra Greco di Tufo', 'Greco di Tufo DOCG, Campania, Italy', 'Greco', 'White', 'white'),  -- https://mastroberardino.com/i-vini/ -- upgrade
  ('Mastroberardino', 'More Maiorum Irpinia Bianco', 'Irpinia, Campania, Italy', NULL, 'White', 'white'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Stilema Taurasi Riserva', 'Taurasi, Campania, Italy', 'Aglianico', 'Red', 'red'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Stilema Fiano di Avellino Riserva', 'Fiano di Avellino, Campania, Italy', 'Fiano', 'White', 'white'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Stilema Greco di Tufo Riserva', 'Greco di Tufo, Campania, Italy', 'Greco', 'White', 'white'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Redimore Irpinia Aglianico', 'Irpinia, Campania, Italy', 'Aglianico', 'Red', 'red'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Morabianca Irpinia Falanghina', 'Irpinia, Campania, Italy', 'Falanghina', 'White', 'white'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Lacrimarosa Irpinia Rosato', 'Irpinia, Campania, Italy', NULL, 'Rosé', 'rosé'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Vignadangelo Greco di Tufo', 'Greco di Tufo, Campania, Italy', 'Greco', 'White', 'white'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Falanghina del Sannio', 'Sannio, Campania, Italy', 'Falanghina', 'White', 'white'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Fiano di Avellino', 'Fiano di Avellino, Campania, Italy', 'Fiano', 'White', 'white'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Irpinia Aglianico', 'Irpinia, Campania, Italy', 'Aglianico', 'Red', 'red'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Lacryma Christi del Vesuvio Bianco', 'Vesuvio, Campania, Italy', NULL, 'White', 'white'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Lacryma Christi del Vesuvio Rosso', 'Vesuvio, Campania, Italy', NULL, 'Red', 'red'),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Antheres Irpinia Aglianico Passito', 'Irpinia, Campania, Italy', 'Aglianico', 'Sweet', NULL),  -- https://mastroberardino.com/i-vini/
  ('Mastroberardino', 'Melizie Irpinia Fiano Passito', 'Irpinia, Campania, Italy', 'Fiano', 'Sweet', NULL)  -- https://mastroberardino.com/i-vini/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FEUDI DI SAN GREGORIO (Irpinia, Campania) ----
-- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Feudi di San Gregorio', 'Campanaro', 'Irpinia, Campania', NULL, 'White', 'white'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Cutizzi', 'Greco di Tufo DOCG, Campania', 'Greco', 'White', 'white'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Cutizzi Greco di Tufo', 'Greco di Tufo, Campania', 'Greco', 'White', 'white'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Falanghina', 'Falanghina del Sannio DOC, Campania, Italy', 'Falanghina', 'White', 'white'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Patrimo', 'Campania IGT', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Piano di Montevergine', 'Taurasi DOCG, Campania', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Pietracalda', 'Fiano di Avellino DOCG, Campania', 'Fiano', 'White', 'white'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Pietracalda Fiano di Avellino', 'Fiano di Avellino, Campania', 'Fiano', 'White', 'white'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Rubrato Aglianico', 'Campania', 'Aglianico', 'Red', 'red'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Sannio Falanghina', 'Sannio DOC, Campania', 'Falanghina', 'White', 'white'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Serpico', 'Irpinia, Campania', 'Aglianico', 'Red', 'red'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/ -- upgrade
  ('Feudi di San Gregorio', 'Dalisi Taurasi', 'Taurasi, Campania, Italy', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/
  ('Feudi di San Gregorio', 'Piedirosso', 'Campania, Italy', 'Piedirosso', 'Red', 'red'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/
  ('Feudi di San Gregorio', 'DUBL Rosé', 'Campania, Italy', NULL, 'Sparkling', 'rosé'),  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/
  ('Feudi di San Gregorio', 'DUBL Esse', 'Campania, Italy', NULL, 'Sparkling', 'white')  -- https://www.superiore.de/en/wine/campania/feudi-di-san-gregorio/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- QUINTODECIMO (Irpinia, Campania) ----
-- https://www.quintodecimo.it/le-schede-tecniche/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Quintodecimo', 'Vigna Quintodecimo', 'Taurasi DOCG, Campania', 'Aglianico', 'Red', 'red'),  -- https://www.quintodecimo.it/le-schede-tecniche/ -- upgrade
  ('Quintodecimo', 'Vigna Quintodecimo Taurasi', 'Taurasi, Campania', 'Aglianico', 'Red', 'red'),  -- https://www.quintodecimo.it/le-schede-tecniche/ -- upgrade
  ('Quintodecimo', 'Taurasi Vigna Quintodecimo', 'Taurasi DOCG, Campania, Italy', 'Aglianico', 'Red', 'red'),  -- https://www.quintodecimo.it/le-schede-tecniche/ -- upgrade
  ('Quintodecimo', 'Terra d''Eclano', 'Irpinia DOC, Campania, Italy', 'Aglianico', 'Red', 'red'),  -- https://www.quintodecimo.it/le-schede-tecniche/ -- upgrade
  ('Quintodecimo', 'Terra d''Eclano Irpinia Aglianico', 'Irpinia, Campania', 'Aglianico', 'Red', 'red'),  -- https://www.quintodecimo.it/le-schede-tecniche/ -- upgrade
  ('Quintodecimo', 'Vigna Grande Cerzito', 'Taurasi, Campania, Italy', 'Aglianico', 'Red', 'red'),  -- https://www.quintodecimo.it/le-schede-tecniche/
  ('Quintodecimo', 'Exultet Fiano di Avellino', 'Fiano di Avellino DOCG, Campania, Italy', 'Fiano', 'White', 'white'),  -- https://www.quintodecimo.it/le-schede-tecniche/ -- upgrade
  ('Quintodecimo', 'Giallo d''Arles Greco di Tufo', 'Greco di Tufo, Campania', 'Greco', 'White', 'white')  -- https://www.quintodecimo.it/le-schede-tecniche/ -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARISA CUOMO (Costa d'Amalfi, Campania) ----
-- https://www.callmewine.com/en/cuomo-marisa-B119.htm
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Marisa Cuomo', 'Furore Bianco Fiorduva', 'Costa d''Amalfi, Campania', NULL, 'White', 'white'),  -- https://www.callmewine.com/en/cuomo-marisa-B119.htm -- upgrade
  ('Marisa Cuomo', 'Furore Rosso Riserva', 'Costa d''Amalfi DOC, Campania, Italy', NULL, 'Red', 'red'),  -- https://www.callmewine.com/en/cuomo-marisa-B119.htm -- upgrade
  ('Marisa Cuomo', 'Ravello Rosso Riserva', 'Costa d''Amalfi, Campania', NULL, 'Red', 'red'),  -- https://www.callmewine.com/en/cuomo-marisa-B119.htm -- upgrade
  ('Marisa Cuomo', 'Costa d''Amalfi Ravello Bianco', 'Costa d''Amalfi DOC, Campania, Italy', NULL, 'White', 'white'),  -- https://www.callmewine.com/en/cuomo-marisa-B119.htm -- upgrade
  ('Marisa Cuomo', 'Furore Bianco', 'Costa d''Amalfi, Campania, Italy', NULL, 'White', 'white'),  -- https://www.callmewine.com/en/cuomo-marisa-B119.htm
  ('Marisa Cuomo', 'Furore Rosso', 'Costa d''Amalfi, Campania, Italy', NULL, 'Red', 'red'),  -- https://www.callmewine.com/en/cuomo-marisa-B119.htm
  ('Marisa Cuomo', 'Costa d''Amalfi Bianco', 'Costa d''Amalfi, Campania, Italy', NULL, 'White', 'white'),  -- https://www.callmewine.com/en/cuomo-marisa-B119.htm
  ('Marisa Cuomo', 'Costa d''Amalfi Rosso', 'Costa d''Amalfi, Campania, Italy', NULL, 'Red', 'red'),  -- https://www.callmewine.com/en/cuomo-marisa-B119.htm
  ('Marisa Cuomo', 'Costa d''Amalfi Rosato', 'Costa d''Amalfi, Campania, Italy', NULL, 'Rosé', 'rosé')  -- https://www.callmewine.com/en/cuomo-marisa-B119.htm
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GIANFRANCO FINO (Manduria, Puglia) ----
-- https://www.superiore.de/en/wine/puglia/gianfranco-fino
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Gianfranco Fino', 'Es', 'Primitivo di Manduria, Puglia', 'Primitivo', 'Red', 'red'),  -- https://www.superiore.de/en/wine/puglia/gianfranco-fino -- upgrade
  ('Gianfranco Fino', 'Jo', 'Salento, Puglia', 'Negroamaro', 'Red', 'red'),  -- https://www.superiore.de/en/wine/puglia/gianfranco-fino -- upgrade
  ('Gianfranco Fino', 'Sé', 'Salento, Puglia, Italy', 'Primitivo', 'Red', 'red')  -- https://www.superiore.de/en/wine/puglia/gianfranco-fino
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LEONE DE CASTRIS (Salice Salentino, Puglia) ----
-- https://www.leonedecastris.com/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Leone de Castris', 'Five Roses', 'Salento, Puglia', NULL, 'Rosé', 'rosé'),  -- https://www.leonedecastris.com/en/wines/ -- upgrade
  ('Leone de Castris', 'Five Roses Anniversario', 'Salento, Puglia, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.leonedecastris.com/en/wines/
  ('Leone de Castris', 'Donna Lisa Rosso', 'Salice Salentino, Puglia, Italy', NULL, 'Red', 'red'),  -- https://www.leonedecastris.com/en/wines/
  ('Leone de Castris', 'Maiana Rosso', 'Salice Salentino, Puglia, Italy', NULL, 'Red', 'red'),  -- https://www.leonedecastris.com/en/wines/
  ('Leone de Castris', 'Maiana Bianco', 'Salento, Puglia, Italy', NULL, 'White', 'white'),  -- https://www.leonedecastris.com/en/wines/
  ('Leone de Castris', '50° Vendemmia Salice Salentino', 'Salice Salentino, Puglia, Italy', NULL, 'Red', 'red'),  -- https://www.leonedecastris.com/en/wines/
  ('Leone de Castris', 'Villa Santera Primitivo di Manduria', 'Primitivo di Manduria, Puglia, Italy', 'Primitivo', 'Red', 'red'),  -- https://www.leonedecastris.com/en/wines/
  ('Leone de Castris', 'Per Lui Rosso', 'Salento, Puglia, Italy', NULL, 'Red', 'red'),  -- https://www.leonedecastris.com/en/wines/
  ('Leone de Castris', 'Five Roses Metodo Classico', 'Puglia, Italy', NULL, 'Sparkling', 'rosé')  -- https://www.leonedecastris.com/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CANTELE (Salento, Puglia) ----
-- https://www.cantele.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Cantele', 'Amativo', 'Salento, Puglia', NULL, 'Red', 'red'),  -- https://www.cantele.it/en/wines/ -- upgrade
  ('Cantele', 'Negroamaro', 'Salento, Puglia', 'Negroamaro', 'Red', 'red'),  -- https://www.cantele.it/en/wines/ -- upgrade
  ('Cantele', 'Primitivo', 'Salento, Puglia', 'Primitivo', 'Red', 'red'),  -- https://www.cantele.it/en/wines/ -- upgrade
  ('Cantele', 'Teresa Manara Negroamaro', 'Salento, Puglia', 'Negroamaro', 'Red', 'red'),  -- https://www.cantele.it/en/wines/ -- upgrade
  ('Cantele', 'Teresa Manara Chardonnay Salento', 'Salento, Puglia', 'Chardonnay', 'White', 'white'),  -- https://www.cantele.it/en/wines/ -- upgrade
  ('Cantele', 'Teresa Manara Primitivo', 'Salento, Puglia, Italy', 'Primitivo', 'Red', 'red'),  -- https://www.cantele.it/en/wines/
  ('Cantele', 'Teresa Manara Chardonnay VT', 'Salento, Puglia, Italy', 'Chardonnay', 'Sweet', NULL),  -- https://www.cantele.it/en/wines/
  ('Cantele', 'Rohesia Negroamaro', 'Salento, Puglia, Italy', 'Negroamaro', 'Rosé', 'rosé'),  -- https://www.cantele.it/en/wines/
  ('Cantele', 'Fanoi Negroamaro', 'Salento, Puglia, Italy', 'Negroamaro', 'Red', 'red'),  -- https://www.cantele.it/en/wines/
  ('Cantele', 'Fanoi Primitivo', 'Salento, Puglia, Italy', 'Primitivo', 'Red', 'red'),  -- https://www.cantele.it/en/wines/
  ('Cantele', 'Salice Salentino', 'Salice Salentino, Puglia, Italy', NULL, 'Red', 'red'),  -- https://www.cantele.it/en/wines/
  ('Cantele', 'Negroamaro Rosato', 'Salento, Puglia, Italy', 'Negroamaro', 'Rosé', 'rosé'),  -- https://www.cantele.it/en/wines/
  ('Cantele', 'Verdeca', 'Salento, Puglia, Italy', 'Verdeca', 'White', 'white'),  -- https://www.cantele.it/en/wines/
  ('Cantele', 'Susumaniello', 'Salento, Puglia, Italy', 'Susumaniello', 'Red', 'red')  -- https://www.cantele.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ELENA FUCCI (Barile, Basilicata) ----
-- https://www.superiore.de/en/wine/basilicata/elena-fucci/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Elena Fucci', 'Aglianico del Vulture Superiore Riserva Titolo', 'Aglianico del Vulture Superiore DOCG, Barile, Basilicata, Italy', 'Aglianico', 'Red', 'red'),  -- https://www.superiore.de/en/wine/basilicata/elena-fucci/ -- upgrade
  ('Elena Fucci', 'Aglianico del Vulture Titolo 25 Anni', 'Aglianico del Vulture, Barile, Basilicata, Italy', 'Aglianico', 'Red', 'red'),  -- https://www.superiore.de/en/wine/basilicata/elena-fucci/ -- upgrade
  ('Elena Fucci', 'Aglianico del Vulture Titolo by Amfora', 'Aglianico del Vulture, Barile, Basilicata, Italy', 'Aglianico', 'Red', 'red'),  -- https://www.superiore.de/en/wine/basilicata/elena-fucci/ -- upgrade
  ('Elena Fucci', 'Titolo Pink Edition', 'Basilicata IGT, Barile, Basilicata, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.superiore.de/en/wine/basilicata/elena-fucci/ -- upgrade
  ('Elena Fucci', 'Verha Bianco', 'Basilicata IGT, Basilicata, Italy', NULL, 'White', 'white'),  -- https://www.superiore.de/en/wine/basilicata/elena-fucci/ -- upgrade
  ('Elena Fucci', 'Verha Rosato', 'Basilicata IGT, Basilicata, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.superiore.de/en/wine/basilicata/elena-fucci/ -- upgrade
  ('Elena Fucci', 'Verha Rosso', 'Basilicata IGT, Basilicata, Italy', NULL, 'Red', 'red')  -- https://www.superiore.de/en/wine/basilicata/elena-fucci/ -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CANTINE DEL NOTAIO (Rionero in Vulture, Basilicata) ----
-- https://www.superiore.de/en/wine/basilicata/cantina-del-notaio/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Cantine del Notaio', 'Il Repertorio Aglianico del Vulture', 'Aglianico del Vulture, Basilicata', 'Aglianico', 'Red', 'red'),  -- https://www.superiore.de/en/wine/basilicata/cantina-del-notaio/ -- upgrade
  ('Cantine del Notaio', 'La Firma Aglianico del Vulture', 'Aglianico del Vulture, Basilicata', 'Aglianico', 'Red', 'red'),  -- https://www.superiore.de/en/wine/basilicata/cantina-del-notaio/ -- upgrade
  ('Cantine del Notaio', 'Il Sigillo Aglianico del Vulture', 'Aglianico del Vulture, Basilicata, Italy', 'Aglianico', 'Red', 'red'),  -- https://www.superiore.de/en/wine/basilicata/cantina-del-notaio/
  ('Cantine del Notaio', 'Il Preliminare', 'Basilicata IGT, Basilicata, Italy', NULL, 'White', 'white'),  -- https://www.superiore.de/en/wine/basilicata/cantina-del-notaio/
  ('Cantine del Notaio', 'L''Atto', 'Basilicata IGT, Basilicata, Italy', NULL, 'Red', 'red'),  -- https://www.superiore.de/en/wine/basilicata/cantina-del-notaio/
  ('Cantine del Notaio', 'Il Rogito', 'Basilicata IGT, Basilicata, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.superiore.de/en/wine/basilicata/cantina-del-notaio/
  ('Cantine del Notaio', 'La Stipula', 'Basilicata, Italy', NULL, 'Sparkling', 'white'),  -- https://www.superiore.de/en/wine/basilicata/cantina-del-notaio/
  ('Cantine del Notaio', 'La Procura', 'Basilicata IGT, Basilicata, Italy', 'Primitivo', 'Red', 'red')  -- https://www.superiore.de/en/wine/basilicata/cantina-del-notaio/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LIBRANDI (Cirò, Calabria) ----
-- https://www.librandi.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southitaly.sql)'
from (values
  ('Librandi', 'Cirò Bianco', 'Cirò, Calabria', NULL, 'White', 'white'),  -- https://www.librandi.it/en/wines/ -- upgrade
  ('Librandi', 'Cirò Rosato', 'Cirò, Calabria', NULL, 'Rosé', 'rosé'),  -- https://www.librandi.it/en/wines/ -- upgrade
  ('Librandi', 'Duca Sanfelice Cirò Rosso Classico Riserva', 'Cirò, Calabria', NULL, 'Red', 'red'),  -- https://www.librandi.it/en/wines/ -- upgrade
  ('Librandi', 'Gravello', 'Calabria IGT, Calabria, Italy', NULL, 'Red', 'red'),  -- https://www.librandi.it/en/wines/
  ('Librandi', 'Critone', 'Calabria IGT, Calabria, Italy', NULL, 'White', 'white'),  -- https://www.librandi.it/en/wines/
  ('Librandi', 'Terre Lontane', 'Calabria IGT, Calabria, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.librandi.it/en/wines/
  ('Librandi', 'Efeso', 'Calabria IGT, Calabria, Italy', NULL, 'White', 'white'),  -- https://www.librandi.it/en/wines/
  ('Librandi', 'Megonio', 'Calabria IGT, Calabria, Italy', NULL, 'Red', 'red'),  -- https://www.librandi.it/en/wines/
  ('Librandi', 'Segno Cirò Rosso', 'Cirò, Calabria, Italy', NULL, 'Red', 'red'),  -- https://www.librandi.it/en/wines/
  ('Librandi', 'Asylia Bianco', 'Melissa, Calabria, Italy', NULL, 'White', 'white'),  -- https://www.librandi.it/en/wines/
  ('Librandi', 'Asylia Rosso', 'Melissa, Calabria, Italy', NULL, 'Red', 'red'),  -- https://www.librandi.it/en/wines/
  ('Librandi', 'Le Passule', 'Calabria IGT, Calabria, Italy', NULL, 'Sweet', NULL)  -- https://www.librandi.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
