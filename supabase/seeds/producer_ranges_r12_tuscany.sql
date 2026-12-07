-- Round 12 (tuscany), 2026-12-07: web-confirmed producer ranges (source URL on every row). LOADED 2026-12-07.
-- ---- TENUTA DELL'ORNELLAIA (Bolgheri) ----
-- https://www.ornellaia.com/en/wines
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Ornellaia', 'Ornellaia', 'Bolgheri, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.ornellaia.com/en/wines
  ('Ornellaia', 'Le Serre Nuove dell''Ornellaia', 'Bolgheri, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.ornellaia.com/en/wines
  ('Tenuta dell''Ornellaia', 'Ornellaia Poggio alle Gazze', 'Bolgheri, Tuscany, Italy', NULL, 'White', 'white')  -- upgrade https://www.ornellaia.com/en/wines
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LE MACCHIOLE (Bolgheri) ----
-- http://www.lemacchiole.it/en/vini.html
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Le Macchiole', 'Messorio', 'Bolgheri, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade http://www.lemacchiole.it/en/vini.html
  ('Le Macchiole', 'Scrio', 'Bolgheri, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade http://www.lemacchiole.it/en/vini.html
  ('Le Macchiole', 'Paleo Rosso', 'Bolgheri, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade http://www.lemacchiole.it/en/vini.html
  ('Le Macchiole', 'Paleo Bianco', 'Bolgheri, Tuscany, Italy', NULL, 'White', 'white')  -- http://www.lemacchiole.it/en/vini.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TUA RITA (Suvereto, Val di Cornia) ----
-- https://www.tuarita.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Tua Rita', 'Giusto di Notri', 'Suvereto, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.tuarita.it/en/wines/
  ('Tua Rita', 'Per Sempre', 'Suvereto, Tuscany, Italy', 'Syrah', 'Red', 'red'),  -- upgrade https://www.tuarita.it/en/wines/
  ('Tua Rita', 'Keir Syrah', 'Suvereto, Tuscany, Italy', 'Syrah', 'Red', 'red'),  -- https://www.tuarita.it/en/wines/
  ('Tua Rita', 'Keir Ansonica', 'Suvereto, Tuscany, Italy', 'Ansonica', 'White', 'white'),  -- https://www.tuarita.it/en/wines/
  ('Tua Rita', 'Lodano Bianco', 'Suvereto, Tuscany, Italy', NULL, 'White', 'white'),  -- https://www.tuarita.it/en/wines/
  ('Tua Rita', 'Lodano Rosso', 'Suvereto, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.tuarita.it/en/wines/
  ('Tua Rita', 'Perlato del Bosco Rosso', 'Suvereto, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.tuarita.it/en/wines/
  ('Tua Rita', 'Perlato del Bosco Vermentino', 'Suvereto, Tuscany, Italy', 'Vermentino', 'White', 'white'),  -- https://www.tuarita.it/en/wines/
  ('Tua Rita', 'Palazzetto', 'Suvereto, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.tuarita.it/en/wines/
  ('Tua Rita', 'Rosso dei Notri', 'Suvereto, Tuscany, Italy', NULL, 'Red', 'red')  -- https://www.tuarita.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TENUTA DI TRINORO (Sarteano) ----
-- https://www.tenutaditrinoro.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Tenuta di Trinoro', 'Trinoro', 'Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.tenutaditrinoro.com/
  ('Tenuta di Trinoro', 'Palazzi', 'Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.tenutaditrinoro.com/
  ('Tenuta di Trinoro', 'Le Cupole', 'Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.tenutaditrinoro.com/
  ('Tenuta di Trinoro', 'Campo di Magnacosta', 'Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.tenutaditrinoro.com/
  ('Tenuta di Trinoro', 'Campo di Tenaglia', 'Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.tenutaditrinoro.com/
  ('Tenuta di Trinoro', 'Campo di Camagi', 'Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.tenutaditrinoro.com/
  ('Tenuta di Trinoro', 'Bianco Trinoro', 'Tuscany, Italy', NULL, 'White', 'white')  -- https://www.tenutaditrinoro.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FONTODI (Panzano, Chianti Classico) ----
-- https://www.fontodi.com/Prodotti.html
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Fontodi', 'Flaccianello della Pieve', 'Colli della Toscana Centrale, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.fontodi.com/Prodotti.html
  ('Fontodi', 'Vigna del Sorbo Gran Selezione', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.fontodi.com/Prodotti.html
  ('Fontodi', 'Terrazze San Leolino Chianti Classico Gran Selezione', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.fontodi.com/Prodotti.html
  ('Fontodi', 'Filetta di Lamole Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.fontodi.com/Prodotti.html
  ('Fontodi', 'Case Via Pinot Nero', 'Colli della Toscana Centrale, Tuscany, Italy', 'Pinot Nero', 'Red', 'red'),  -- https://www.fontodi.com/Prodotti.html
  ('Fontodi', 'Case Via Syrah', 'Colli della Toscana Centrale, Tuscany, Italy', 'Syrah', 'Red', 'red'),  -- upgrade https://www.fontodi.com/Prodotti.html
  ('Fontodi', 'Meriggio', 'Colli della Toscana Centrale, Tuscany, Italy', NULL, 'White', 'white'),  -- https://www.fontodi.com/Prodotti.html
  ('Fontodi', 'Vin Santo del Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Sweet', NULL)  -- https://www.fontodi.com/Prodotti.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CASTELLO DI AMA (Gaiole, Chianti Classico) ----
-- https://www.castellodiama.com/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Castello di Ama', 'Al Poggio', 'Toscana, Tuscany, Italy', 'Chardonnay', 'White', 'white'),  -- upgrade https://www.castellodiama.com/en/wines/
  ('Castello di Ama', 'Bellavista Chianti Classico Gran Selezione', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.castellodiama.com/en/wines/
  ('Castello di Ama', 'La Casuccia Chianti Classico Gran Selezione', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.castellodiama.com/en/wines/
  ('Castello di Ama', 'L''Apparita', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.castellodiama.com/en/wines/
  ('Castello di Ama', 'Montebuoni Chianti Classico Riserva', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.castellodiama.com/en/wines/
  ('Castello di Ama', 'Chianti Classico Riserva', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.castellodiama.com/en/wines/
  ('Castello di Ama', 'Haiku', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.castellodiama.com/en/wines/
  ('Castello di Ama', 'Il Chiuso', 'Toscana, Tuscany, Italy', 'Pinot Nero', 'Red', 'red'),  -- https://www.castellodiama.com/en/wines/
  ('Castello di Ama', 'Purple Rose', 'Toscana, Tuscany, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.castellodiama.com/en/wines/
  ('Castello di Ama', 'Vin Santo del Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Sweet', NULL)  -- https://www.castellodiama.com/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- QUERCIABELLA (Greve, Chianti Classico) ----
-- https://www.querciabella.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Querciabella', 'Batar', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- upgrade https://www.querciabella.com/
  ('Querciabella', 'Camartina', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.querciabella.com/
  ('Querciabella', 'Palafreno', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.querciabella.com/
  ('Querciabella', 'Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.querciabella.com/
  ('Querciabella', 'Chianti Classico Riserva', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.querciabella.com/
  ('Querciabella', 'Chianti Classico Gran Selezione', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.querciabella.com/
  ('Querciabella', 'Mongrana', 'Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.querciabella.com/
  ('Querciabella', 'Mongrana Bianco', 'Tuscany, Italy', NULL, 'White', 'white'),  -- https://www.querciabella.com/
  ('Querciabella', 'Turpino', 'Tuscany, Italy', NULL, 'Red', 'red')  -- https://www.querciabella.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FÈLSINA (Castelnuovo Berardenga, Chianti Classico) ----
-- https://www.felsina.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Fèlsina', 'Rancia Gran Selezione', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.felsina.it/en/wines/
  ('Fèlsina', 'Berardenga Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.felsina.it/en/wines/
  ('Felsina', 'Maestro Raro', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.felsina.it/en/wines/
  ('Fèlsina', 'I Sistri', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- https://www.felsina.it/en/wines/
  ('Fèlsina', 'I Sistri Collezione Privata', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- https://www.felsina.it/en/wines/
  ('Fèlsina', 'Spumante Brut Metodo Classico', 'Tuscany, Italy', NULL, 'Sparkling', 'white'),  -- https://www.felsina.it/en/wines/
  ('Fèlsina', 'Spumante Brut Rosé Metodo Classico', 'Tuscany, Italy', NULL, 'Sparkling', 'rosé'),  -- https://www.felsina.it/en/wines/
  ('Fèlsina', 'Spumante Brut Blanc de Noir Metodo Classico', 'Tuscany, Italy', NULL, 'Sparkling', 'white'),  -- https://www.felsina.it/en/wines/
  ('Fèlsina', 'Spumante Brut Millesimato Metodo Classico', 'Tuscany, Italy', NULL, 'Sparkling', 'white'),  -- https://www.felsina.it/en/wines/
  ('Fèlsina', 'Vin Santo del Chianti Classico Occhio di Pernice', 'Chianti Classico, Tuscany, Italy', NULL, 'Sweet', NULL)  -- https://www.felsina.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BARONE RICASOLI / BROLIO (Gaiole, Chianti Classico) ----
-- https://www.ricasoli.com/en/products/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Barone Ricasoli', 'Brolio Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Casalferro', 'Toscana, Tuscany, Italy', 'Merlot', 'Red', 'red'),  -- upgrade https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Colledilà Chianti Classico Gran Selezione', 'Chianti Classico, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- upgrade https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Roncicone Chianti Classico Gran Selezione', 'Chianti Classico, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- upgrade https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'CeniPrimo Chianti Classico Gran Selezione', 'Chianti Classico, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- upgrade https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Rocca Guicciarda Chianti Classico Riserva', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Castello di Brolio Chianti Classico Gran Selezione', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Brolio Bettino Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Brolio Chianti Classico Riserva', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Historia Familiae', 'Toscana, Tuscany, Italy', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Torricella', 'Toscana, Tuscany, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Sanbarnaba', 'Toscana, Tuscany, Italy', 'Trebbiano', 'White', 'white'),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Metodo Classico Pas Dosé Millesimato', 'Tuscany, Italy', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Granello Passito di Toscana', 'Toscana, Tuscany, Italy', NULL, 'Sweet', NULL),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Castello di Brolio Vin Santo del Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Sweet', NULL),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Albia Bianco', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Albia Rosato', 'Toscana, Tuscany, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.ricasoli.com/en/products/
  ('Barone Ricasoli', 'Antico Feudo Rosso Toscano', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red')  -- https://www.ricasoli.com/en/products/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CASTELLO DI VOLPAIA (Radda, Chianti Classico) ----
-- https://volpaia.com/i-nostri-vini/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Castello di Volpaia', 'Chianti Classico', 'Chianti Classico, Tuscany, Italy', 'Sangiovese, Merlot', 'Red', 'red'),  -- upgrade https://volpaia.com/i-nostri-vini/
  ('Castello di Volpaia', 'Chianti Classico Riserva', 'Chianti Classico, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- upgrade https://volpaia.com/i-nostri-vini/
  ('Castello di Volpaia', 'Il Puro Chianti Classico Gran Selezione', 'Chianti Classico, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- upgrade https://volpaia.com/i-nostri-vini/
  ('Volpaia', 'Il Puro Gran Selezione', 'Chianti Classico, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- upgrade https://volpaia.com/i-nostri-vini/
  ('Volpaia', 'Coltassala', 'Chianti Classico, Tuscany, Italy', 'Sangiovese, Mammolo', 'Red', 'red'),  -- upgrade https://volpaia.com/i-nostri-vini/
  ('Volpaia', 'Balifico', 'Toscana, Tuscany, Italy', 'Sangiovese, Cabernet Sauvignon', 'Red', 'red'),  -- upgrade https://volpaia.com/i-nostri-vini/
  ('Volpaia', 'Chianti Classico', 'Chianti Classico, Tuscany, Italy', 'Sangiovese, Merlot', 'Red', 'red'),  -- upgrade https://volpaia.com/i-nostri-vini/
  ('Castello di Volpaia', 'Vermentino', 'Maremma Toscana, Tuscany, Italy', 'Vermentino', 'White', 'white'),  -- https://volpaia.com/i-nostri-vini/
  ('Castello di Volpaia', 'Vermentino Superiore', 'Maremma Toscana, Tuscany, Italy', 'Vermentino', 'White', 'white'),  -- https://volpaia.com/i-nostri-vini/
  ('Castello di Volpaia', 'Spumante Brut Nature Metodo Classico', 'Tuscany, Italy', 'Sangiovese', 'Sparkling', 'white'),  -- https://volpaia.com/i-nostri-vini/
  ('Castello di Volpaia', 'Vinsanto del Chianti Classico', 'Chianti Classico, Tuscany, Italy', 'Trebbiano, Malvasia', 'Sweet', NULL),  -- https://volpaia.com/i-nostri-vini/
  ('Castello di Volpaia', 'Prelius Vermentino', 'Maremma Toscana, Tuscany, Italy', 'Vermentino', 'White', 'white'),  -- https://volpaia.com/i-nostri-vini/
  ('Castello di Volpaia', 'Prelius Cabernet Sauvignon', 'Maremma Toscana, Tuscany, Italy', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://volpaia.com/i-nostri-vini/
  ('Castello di Volpaia', 'Castelprile', 'Maremma Toscana, Tuscany, Italy', 'Sangiovese, Cabernet Sauvignon, Merlot', 'Red', 'red'),  -- https://volpaia.com/i-nostri-vini/
  ('Castello di Volpaia', 'Castelprile Vermentino Superiore', 'Maremma Toscana, Tuscany, Italy', 'Vermentino', 'White', 'white')  -- https://volpaia.com/i-nostri-vini/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BADIA A COLTIBUONO (Gaiole, Chianti Classico) ----
-- https://www.coltibuono.com/cantina/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Coltibuono', 'RS Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.coltibuono.com/cantina/
  ('Badia a Coltibuono', 'Cultus Chianti Classico Riserva', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.coltibuono.com/cantina/
  ('Badia a Coltibuono', 'Cultusboni RS Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.coltibuono.com/cantina/
  ('Badia a Coltibuono', 'Montebello', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.coltibuono.com/cantina/
  ('Badia a Coltibuono', 'Occhio di Pernice Vin Santo del Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Sweet', NULL),  -- https://www.coltibuono.com/cantina/
  ('Badia a Coltibuono', 'Cetamura Chianti', 'Chianti, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.coltibuono.com/cantina/
  ('Badia a Coltibuono', 'Cetamura Bianco', 'Toscana, Tuscany, Italy', NULL, 'White', 'white')  -- https://www.coltibuono.com/cantina/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ISOLE E OLENA (Barberino Tavarnelle, Chianti Classico) ----
-- https://www.isoleeolena.it/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Isole e Olena', 'Chardonnay', 'Toscana, Tuscany, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.isoleeolena.it/
  ('Isole e Olena', 'Syrah', 'Toscana, Tuscany, Italy', 'Syrah', 'Red', 'red'),  -- https://www.isoleeolena.it/
  ('Isole e Olena', 'Cabernet Sauvignon', 'Toscana, Tuscany, Italy', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://www.isoleeolena.it/
  ('Isole e Olena', 'Vin Santo del Chianti Classico', 'Chianti Classico, Tuscany, Italy', NULL, 'Sweet', NULL)  -- https://www.isoleeolena.it/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ALTESINO (Montalcino) ----
-- https://www.altesino.it/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Altesino', 'Brunello di Montalcino Montosoli', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.altesino.it/
  ('Altesino', 'Brunello di Montalcino Riserva', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.altesino.it/
  ('Altesino', 'Rosso Toscana', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.altesino.it/
  ('Altesino', 'Palazzo d''Altesi', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.altesino.it/
  ('Altesino', 'Alte d''Altesi', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.altesino.it/
  ('Altesino', 'Bianco Toscana', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- https://www.altesino.it/
  ('Altesino', 'Vin Santo', 'Toscana, Tuscany, Italy', NULL, 'Sweet', NULL)  -- https://www.altesino.it/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TENUTA IL POGGIONE (Montalcino) ----
-- http://www.tenutailpoggione.it/it/prodotti/prodotti
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Tenuta Il Poggione', 'Brunello di Montalcino', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade http://www.tenutailpoggione.it/it/prodotti/prodotti
  ('Tenuta Il Poggione', 'Brunello di Montalcino Riserva Vigna Paganelli', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade http://www.tenutailpoggione.it/it/prodotti/prodotti
  ('Tenuta Il Poggione', 'Rosso di Montalcino', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade http://www.tenutailpoggione.it/it/prodotti/prodotti
  ('Tenuta Il Poggione', 'Rosso di Toscana', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- http://www.tenutailpoggione.it/it/prodotti/prodotti
  ('Tenuta Il Poggione', 'Bianco di Toscana', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- http://www.tenutailpoggione.it/it/prodotti/prodotti
  ('Tenuta Il Poggione', 'Vin Santo Sant''Antimo Riserva', 'Sant''Antimo, Tuscany, Italy', NULL, 'Sweet', NULL),  -- http://www.tenutailpoggione.it/it/prodotti/prodotti
  ('Tenuta Il Poggione', 'Moscadello di Montalcino', 'Montalcino, Tuscany, Italy', NULL, 'Sweet', NULL)  -- http://www.tenutailpoggione.it/it/prodotti/prodotti
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- POGGIO ANTICO (Montalcino) ----
-- https://www.poggioantico.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Poggio Antico', 'Brunello di Montalcino', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.poggioantico.com/
  ('Poggio Antico', 'Brunello di Montalcino Riserva', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.poggioantico.com/
  ('Poggio Antico', 'Chardonnay', 'Toscana, Tuscany, Italy', NULL, 'White', 'white')  -- https://www.poggioantico.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SIRO PACENTI (Montalcino) ----
-- http://www.siropacenti.it/en/home/home
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Siro Pacenti', 'Brunello di Montalcino Pelagrilli', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade http://www.siropacenti.it/en/home/home
  ('Siro Pacenti', 'Brunello di Montalcino Vecchie Vigne', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red')  -- upgrade http://www.siropacenti.it/en/home/home
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LE RAGNAIE (Montalcino) ----
-- https://leragnaie.com/i-nostri-vini/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Le Ragnaie', 'Brunello di Montalcino', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://leragnaie.com/i-nostri-vini/
  ('Le Ragnaie', 'Brunello di Montalcino Vigna Vecchia', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://leragnaie.com/i-nostri-vini/
  ('Le Ragnaie', 'Passo del Lume Spento', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://leragnaie.com/i-nostri-vini/
  ('Le Ragnaie', 'Brunello di Montalcino Fornace', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://leragnaie.com/i-nostri-vini/
  ('Le Ragnaie', 'Brunello di Montalcino Petroso', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://leragnaie.com/i-nostri-vini/
  ('Le Ragnaie', 'Rosso di Montalcino', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://leragnaie.com/i-nostri-vini/
  ('Le Ragnaie', 'Troncone', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://leragnaie.com/i-nostri-vini/
  ('Le Ragnaie', 'Miscelone', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://leragnaie.com/i-nostri-vini/
  ('Le Ragnaie', 'Civitella', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- https://leragnaie.com/i-nostri-vini/
  ('Le Ragnaie', 'Toscana Bianco', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- https://leragnaie.com/i-nostri-vini/
  ('Le Ragnaie', 'Toscana Rosato', 'Toscana, Tuscany, Italy', NULL, 'Rosé', 'rosé')  -- https://leragnaie.com/i-nostri-vini/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FULIGNI (Montalcino) ----
-- https://www.fuligni.it/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Fuligni', 'Ginestreto Rosso di Montalcino', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.fuligni.it/
  ('Fuligni', 'S.J. San Jacopo', 'Toscana, Tuscany, Italy', 'Sangiovese, Merlot', 'Red', 'red'),  -- https://www.fuligni.it/
  ('Fuligni', 'Joanni', 'Toscana, Tuscany, Italy', 'Merlot', 'Red', 'red'),  -- https://www.fuligni.it/
  ('Fuligni', 'Rosato', 'Toscana, Tuscany, Italy', 'Sangiovese', 'Rosé', 'rosé')  -- https://www.fuligni.it/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TALENTI (Montalcino) ----
-- https://www.talentimontalcino.it/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Talenti', 'Brunello di Montalcino Coesioni', 'Montalcino, Tuscany, Italy', NULL, 'Red', 'red')  -- https://www.talentimontalcino.it/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- AVIGNONESI (Montepulciano) ----
-- https://www.avignonesi.it/vino/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Avignonesi', 'Vino Nobile di Montepulciano', 'Montepulciano, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- upgrade https://www.avignonesi.it/vino/
  ('Avignonesi', 'Desiderio', 'Toscana, Tuscany, Italy', 'Merlot', 'Red', 'red'),  -- upgrade https://www.avignonesi.it/vino/
  ('Avignonesi', 'Grifi', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://www.avignonesi.it/vino/
  ('Avignonesi', 'Poggetto di Sopra Vino Nobile di Montepulciano', 'Montepulciano, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.avignonesi.it/vino/
  ('Avignonesi', 'In Grandi Annate', 'Toscana, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.avignonesi.it/vino/
  ('Avignonesi', 'Vino Nobile di Montepulciano Late Release', 'Montepulciano, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.avignonesi.it/vino/
  ('Avignonesi', 'Rosso di Montepulciano', 'Montepulciano, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.avignonesi.it/vino/
  ('Avignonesi', 'QX Rosato', 'Toscana, Tuscany, Italy', NULL, 'Rosé', 'rosé'),  -- https://www.avignonesi.it/vino/
  ('Avignonesi', 'Il Marzocco', 'Toscana, Tuscany, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.avignonesi.it/vino/
  ('Avignonesi', '50&50', 'Toscana, Tuscany, Italy', 'Merlot, Sangiovese', 'Red', 'red'),  -- https://www.avignonesi.it/vino/
  ('Avignonesi', 'Vin Santo di Montepulciano', 'Montepulciano, Tuscany, Italy', NULL, 'Sweet', NULL),  -- https://www.avignonesi.it/vino/
  ('Avignonesi', 'Occhio di Pernice Vin Santo di Montepulciano', 'Montepulciano, Tuscany, Italy', 'Sangiovese', 'Sweet', NULL),  -- https://www.avignonesi.it/vino/
  ('Avignonesi', 'Cantaloro', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red')  -- https://www.avignonesi.it/vino/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- POLIZIANO (Montepulciano) ----
-- https://carlettipoliziano.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Poliziano', 'Vino Nobile di Montepulciano', 'Montepulciano, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://carlettipoliziano.com/
  ('Poliziano', 'Vino Nobile di Montepulciano Asinone', 'Montepulciano, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://carlettipoliziano.com/
  ('Poliziano', 'Le Stanze', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://carlettipoliziano.com/
  ('Poliziano', 'Vino Nobile di Montepulciano Le Caggiole', 'Montepulciano, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://carlettipoliziano.com/
  ('Poliziano', 'Rosso di Montepulciano', 'Montepulciano, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://carlettipoliziano.com/
  ('Poliziano', 'Fiori Rossi Rosso di Montepulciano', 'Montepulciano, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://carlettipoliziano.com/
  ('Poliziano', 'Ambrae', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- https://carlettipoliziano.com/
  ('Poliziano', 'In Violas', 'Cortona, Tuscany, Italy', 'Merlot', 'Red', 'red'),  -- https://carlettipoliziano.com/
  ('Poliziano', 'Mandrone di Lohsa', 'Maremma Toscana, Tuscany, Italy', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://carlettipoliziano.com/
  ('Poliziano', 'Morellino di Scansano', 'Morellino di Scansano, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://carlettipoliziano.com/
  ('Poliziano', 'Vin Santo di Montepulciano', 'Montepulciano, Tuscany, Italy', NULL, 'Sweet', NULL)  -- https://carlettipoliziano.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PODERI BOSCARELLI (Montepulciano) ----
-- https://www.poderiboscarelli.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Poderi Boscarelli', 'Prugnolo Rosso di Montepulciano', 'Montepulciano, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.poderiboscarelli.com/
  ('Poderi Boscarelli', 'De Ferrari', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://www.poderiboscarelli.com/
  ('Poderi Boscarelli', 'Il Bianco', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- https://www.poderiboscarelli.com/
  ('Poderi Boscarelli', 'Merlot', 'Toscana, Tuscany, Italy', 'Merlot', 'Red', 'red')  -- https://www.poderiboscarelli.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SALCHETO (Montepulciano) ----
-- https://salcheto.it/vini/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Salcheto', 'Vino Nobile di Montepulciano', 'Montepulciano, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- upgrade https://salcheto.it/vini/
  ('Salcheto', 'Vino Nobile di Montepulciano Riserva', 'Montepulciano, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- upgrade https://salcheto.it/vini/
  ('Salcheto', 'Vino Nobile di Montepulciano Salco', 'Montepulciano, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- upgrade https://salcheto.it/vini/
  ('Salcheto', 'Nobile Vecchie Viti del Salco', 'Montepulciano, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://salcheto.it/vini/
  ('Salcheto', 'Obvius Rosso', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://salcheto.it/vini/
  ('Salcheto', 'Obvius Bianco', 'Toscana, Tuscany, Italy', 'Trebbiano, Vermentino', 'White', 'white'),  -- https://salcheto.it/vini/
  ('Salcheto', 'Obvius Rosato', 'Toscana, Tuscany, Italy', NULL, 'Rosé', 'rosé'),  -- https://salcheto.it/vini/
  ('Salcheto', 'Rosso di Montepulciano', 'Montepulciano, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://salcheto.it/vini/
  ('Salcheto', 'Chianti Biskero', 'Chianti, Tuscany, Italy', NULL, 'Red', 'red')  -- https://salcheto.it/vini/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TENUTA DI CAPEZZANA (Carmignano) ----
-- https://capezzana.it/prodotti/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_tuscany.sql)'
from (values
  ('Tenuta di Capezzana', 'Barco Reale di Carmignano', 'Carmignano, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://capezzana.it/prodotti/
  ('Tenuta di Capezzana', 'Carmignano Villa di Capezzana', 'Carmignano, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://capezzana.it/prodotti/
  ('Tenuta di Capezzana', 'Carmignano Trefiano Riserva', 'Carmignano, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://capezzana.it/prodotti/
  ('Tenuta di Capezzana', 'Ghiaie della Furba', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- upgrade https://capezzana.it/prodotti/
  ('Tenuta di Capezzana', 'Trebbiano di Capezzana', 'Toscana, Tuscany, Italy', NULL, 'White', 'white'),  -- upgrade https://capezzana.it/prodotti/
  ('Tenuta di Capezzana', 'Villa di Capezzana Carmignano 10 Anni', 'Carmignano, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://capezzana.it/prodotti/
  ('Tenuta di Capezzana', 'UCB Ugo Contini Bonacossi', 'Toscana, Tuscany, Italy', NULL, 'Red', 'red'),  -- https://capezzana.it/prodotti/
  ('Tenuta di Capezzana', 'Vin Ruspo', 'Carmignano, Tuscany, Italy', NULL, 'Rosé', 'rosé'),  -- https://capezzana.it/prodotti/
  ('Tenuta di Capezzana', 'Vin Santo di Carmignano', 'Carmignano, Tuscany, Italy', NULL, 'Sweet', NULL)  -- https://capezzana.it/prodotti/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
