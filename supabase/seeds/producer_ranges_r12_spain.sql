-- Round 12 (spain), 2026-12-07: web-confirmed producer ranges (source URL on every row). LOADED 2026-12-07.
-- ---- Torre de Oña (La Rioja Alta group) (Rioja Alavesa) ----
-- https://www.riojalta.com/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Torre de Oña', 'Finca San Martín', 'Rioja, Spain', 'Tempranillo', 'Red', 'red'),  -- https://www.riojalta.com/en/wines_torre-de-ona/finca-san-martin/
  ('Torre de Oña', 'Finca Martelo', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.riojalta.com/en/wines_torre-de-ona/martelo/
  ('Torre de Oña', 'El Camino', 'Rioja, Spain', NULL, 'Red', 'red')  -- https://www.riojalta.com/en/wines_torre-de-ona/el-camino/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Bodegas Áster (La Rioja Alta group) (Ribera del Duero) ----
-- https://www.riojalta.com/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Bodegas Áster', 'Áster', 'Ribera del Duero, Castilla y León, Spain', 'Tinto Fino', 'Red', 'red'),  -- https://www.riojalta.com/en/wines_aster/aster/
  ('Bodegas Áster', 'Finca El Otero', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.riojalta.com/en/wines_aster/aster-finca-el-otero/ -- upgrade
  ('Bodegas Áster', 'Áster El Espino', 'Ribera del Duero, Castilla y León, Spain', NULL, 'Red', 'red')  -- https://www.riojalta.com/en/wines_aster/aster-el-espino/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARQUÉS DE MURRIETA (Logroño, Rioja) ----
-- https://www.marquesdemurrieta.com/en
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Marqués de Murrieta', 'Castillo Ygay Gran Reserva Especial', 'Rioja', NULL, 'Red', 'red'),  -- https://www.marquesdemurrieta.com/en/pages/castillo-ygay-tinto-gran-reserva-especial -- upgrade
  ('Marqués de Murrieta', 'Castillo Ygay Gran Reserva Especial Blanco', 'Rioja', NULL, 'White', 'white'),  -- https://www.marquesdemurrieta.com/en/pages/castillo-ygay-blanco-gran-reserva-especial-1986 -- upgrade
  ('Marqués de Murrieta', 'Gran Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.marquesdemurrieta.com/en/pages/marques-de-murrieta-gran-reserva -- upgrade
  ('Marqués de Murrieta', 'Reserva', 'Rioja', NULL, 'Red', 'red'),  -- https://www.marquesdemurrieta.com/en/pages/marques-de-murrieta-reserva -- upgrade
  ('Marqués de Murrieta', 'Capellanía', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://www.marquesdemurrieta.com/en/pages/capellania-reserva
  ('Marqués de Murrieta', 'Dalmau', 'Rioja, Spain', 'Tempranillo, Cabernet Sauvignon, Graciano', 'Red', 'red'),  -- https://www.marquesdemurrieta.com/en/pages/dalmau-reserva
  ('Marqués de Murrieta', 'Primer Rosé', 'Rioja, Spain', 'Mazuelo', 'Rosé', 'rosé')  -- https://www.marquesdemurrieta.com/en/pages/primer-rose
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CONTINO (CVNE) (Laserna, Rioja Alavesa) ----
-- https://cvne.com/en/wineries/vinedos-del-contino/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Contino', 'Graciano', 'Rioja, Spain', 'Graciano', 'Red', 'red'),  -- https://cvne.com/en/wines/contino-graciano/ -- upgrade
  ('Contino', 'Gran Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://cvne.com/en/wines/contino-gran-reserva/ -- upgrade
  ('Contino', 'Viña del Olivo', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://cvne.com/en/wines/contino-vina-del-olivo/ -- upgrade
  ('Contino', 'Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://cvne.com/en/wines/contino-reserva/
  ('Contino', 'Blanco', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://cvne.com/en/wines/contino-white/
  ('Contino', 'Rosado', 'Rioja, Spain', NULL, 'Rosé', 'rosé'),  -- https://cvne.com/en/wines/contino-rose/
  ('Contino', 'Mazuelo', 'Rioja, Spain', 'Mazuelo', 'Red', 'red'),  -- https://cvne.com/en/wines/contino-mazuelo/
  ('Contino', 'Garnacha', 'Rioja, Spain', 'Garnacha', 'Red', 'red')  -- https://cvne.com/en/wines/contino-garnacha/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CVNE (Haro, Rioja) ----
-- https://cvne.com/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('CVNE', 'Corona Gran Reserva', 'Rioja, Spain', 'Viura', 'White', 'white'),  -- https://cvne.com/en/wines/corona/
  ('CVNE', 'Monopole Clásico Gran Reserva', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://cvne.com/en/wines/monopole-clasico-gran-reserva/
  ('CVNE', 'Asúa Crianza', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://cvne.com/en/wines/asua-crianza/
  ('CVNE', 'Asúa Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://cvne.com/en/wines/asua-reserva/
  ('CVNE', 'Asúa Gran Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://cvne.com/en/wines/asua-gran-reserva/
  ('CVNE', 'Asúa Blanco Barrel Fermented', 'Rioja, Spain', NULL, 'White', 'white')  -- https://cvne.com/en/wines/asua-blanco-barrel-fermented/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- REMÍREZ DE GANUZA (Samaniego, Rioja Alavesa) ----
-- https://remirezdeganuza.com/vinos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Remírez de Ganuza', 'Remírez de Ganuza Reserva', 'Rioja', NULL, 'Red', 'red'),  -- https://remirezdeganuza.com/vinos/remirez-ganuza-reserva/ -- upgrade
  ('Remírez de Ganuza', 'Remírez de Ganuza Gran Reserva', 'Rioja', NULL, 'Red', 'red'),  -- https://remirezdeganuza.com/vinos/remirez-de-ganuza-gran-reserva/ -- upgrade
  ('Remírez de Ganuza', 'Fincas de Ganuza', 'Rioja', 'Tempranillo, Graciano', 'Red', 'red'),  -- https://remirezdeganuza.com/vinos/fincas-ganuza/ -- upgrade
  ('Remírez de Ganuza', 'Trasnocho', 'Rioja', NULL, 'Red', 'red'),  -- https://remirezdeganuza.com/vinos/trasnocho/ -- upgrade
  ('Remírez de Ganuza', 'Erre Punto', 'Rioja', NULL, 'Red', 'red'),  -- https://remirezdeganuza.com/vinos/erre-punto/ -- upgrade
  ('Remírez de Ganuza', 'Remírez de Ganuza Blanco Reserva', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://remirezdeganuza.com/vinos/remirez-ganuza-blanco-reserva/
  ('Remírez de Ganuza', 'Blanco Gran Reserva Olagar', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://remirezdeganuza.com/vinos/blanco-gran-reserva-olagar/
  ('Remírez de Ganuza', 'UV', 'Rioja, Spain', 'Tempranillo', 'Red', 'red'),  -- https://remirezdeganuza.com/vinos/uv/
  ('Remírez de Ganuza', 'Iraila', 'Rioja, Spain', 'Garnacha', 'Red', 'red'),  -- https://remirezdeganuza.com/vinos/iraila/
  ('Remírez de Ganuza', 'María', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://remirezdeganuza.com/vinos/maria/
  ('Remírez de Ganuza', 'Viña Coqueta', 'Rioja, Spain', 'Tempranillo, Graciano', 'Red', 'red')  -- https://remirezdeganuza.com/vinos/vina-coqueta/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- RODA (Haro, Rioja) ----
-- https://www.roda.es/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Roda', 'Roda Reserva', 'Rioja', NULL, 'Red', 'red'),  -- https://www.roda.es/en/our-wines/roda -- upgrade
  ('Roda', 'Roda I Reserva', 'Rioja', NULL, 'Red', 'red'),  -- https://www.roda.es/en/our-wines/roda-i -- upgrade
  ('Roda', 'Cirsion', 'Rioja', NULL, 'Red', 'red'),  -- https://www.roda.es/en/our-wines/cirsion -- upgrade
  ('Roda', 'Sela', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.roda.es/en/our-wines/sela
  ('Roda', 'Roda I Blanco', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://www.roda.es/en/our-wines/roda-i-blanco
  ('Roda', 'Perdigón Rosado Reserva', 'Rioja, Spain', NULL, 'Rosé', 'rosé')  -- https://www.roda.es/en/our-wines/perdigon-rosado-reserva
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ARTADI (Laguardia, Rioja Alavesa) ----
-- https://artadi.com/vinos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Artadi', 'Viñas de Gain', 'Rioja', NULL, 'Red', 'red'),  -- https://artadi.com/vinos/ -- upgrade
  ('Artadi', 'La Poza de Ballesteros', 'Rioja', NULL, 'Red', 'red'),  -- https://artadi.com/vinos/ -- upgrade
  ('Artadi', 'Viñas de Gain Blanco', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://artadi.com/vinos/
  ('Artadi', 'Valdeginés', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://artadi.com/vinos/
  ('Artadi', 'La Hoya', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://artadi.com/vinos/
  ('Artadi', 'Quintanilla', 'Rioja, Spain', NULL, 'Red', 'red')  -- https://artadi.com/vinos/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BENJAMÍN ROMEO / BODEGA CONTADOR (San Vicente de la Sonsierra, Rioja) ----
-- https://www.bodegacontador.com/es/nuestros-vinos
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Benjamín Romeo', 'Contador', 'Rioja', NULL, 'Red', 'red'),  -- https://www.bodegacontador.com/es/vinos/contador/ -- upgrade
  ('Benjamín Romeo', 'La Cueva del Contador', 'Rioja', NULL, 'Red', 'red'),  -- https://www.bodegacontador.com/es/vinos/la-cueva-del-contador/ -- upgrade
  ('Benjamín Romeo', 'Predicador', 'Rioja', NULL, 'Red', 'red'),  -- https://www.bodegacontador.com/es/vinos/predicador-tinto/ -- upgrade
  ('Benjamín Romeo', 'Predicador Blanco', 'Rioja', NULL, 'White', 'white'),  -- https://www.bodegacontador.com/es/vinos/predicador-blanco/ -- upgrade
  ('Benjamín Romeo', 'Qué Bonito Cacareaba', 'Rioja', NULL, 'White', 'white')  -- https://www.bodegacontador.com/es/vinos/que-bonito-cacareaba/ -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BODEGAS MURIEL (Elciego, Rioja Alavesa) ----
-- https://www.bodegasmuriel.com/es/nuestros-vinos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Bodegas Muriel', 'Reserva', 'Rioja', NULL, 'Red', 'red'),  -- https://www.bodegasmuriel.com/es/nuestros-vinos/muriel -- upgrade
  ('Bodegas Muriel', 'Gran Reserva', 'Rioja', NULL, 'Red', 'red'),  -- https://www.bodegasmuriel.com/es/nuestros-vinos/muriel -- upgrade
  ('Bodegas Muriel', 'Crianza', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.bodegasmuriel.com/es/nuestros-vinos/muriel
  ('Bodegas Muriel', 'Blanco', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://www.bodegasmuriel.com/es/nuestros-vinos/muriel
  ('Bodegas Muriel', 'Blanco Gran Reserva', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://www.bodegasmuriel.com/es/nuestros-vinos/muriel
  ('Bodegas Muriel', 'Rosado', 'Rioja, Spain', NULL, 'Rosé', 'rosé'),  -- https://www.bodegasmuriel.com/es/nuestros-vinos/muriel
  ('Bodegas Muriel', 'Viña Muriel Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.bodegasmuriel.com/es/nuestros-vinos/vina-muriel
  ('Bodegas Muriel', 'Viña Muriel Gran Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.bodegasmuriel.com/es/nuestros-vinos/vina-muriel
  ('Bodegas Muriel', 'Viña Muriel Blanco Reserva', 'Rioja, Spain', NULL, 'White', 'white')  -- https://www.bodegasmuriel.com/es/nuestros-vinos/vina-muriel
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARQUÉS DE RISCAL (Elciego, Rioja Alavesa / Rueda) ----
-- https://www.marquesderiscal.com/en/our-wines
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Marqués de Riscal', 'Barón de Chirel', 'Rioja, Spain', 'Tempranillo', 'Red', 'red'),  -- https://www.marquesderiscal.com/en/baron-de-chirel -- upgrade
  ('Marqués de Riscal', 'Barón de Chirel Rioja Viñas Centenarias', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.marquesderiscal.com/baron-de-chirel-rioja-vinas-centenarias1
  ('Marqués de Riscal', 'Frank Gehry Selection', 'Rioja, Spain', 'Tempranillo', 'Red', 'red'),  -- https://www.marquesderiscal.com/en/frank-gehry-selection
  ('Marqués de Riscal', 'Tapias de Marqués de Riscal', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.marquesderiscal.com/en/tapias-de-marques-de-riscal
  ('Marqués de Riscal', 'Finca Torrea', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.marquesderiscal.com/en/finca-torrea
  ('Marqués de Riscal', 'XR Rosé', 'Rioja, Spain', NULL, 'Rosé', 'rosé'),  -- https://www.marquesderiscal.com/en/xr-rose
  ('Marqués de Riscal', 'Limousin Gran Vino de Rueda', 'Rueda, Castilla y León, Spain', NULL, 'White', 'white'),  -- https://www.marquesderiscal.com/en/marques-de-riscal-limousin
  ('Marqués de Riscal', 'Verdejo Sobre Lías Finas', 'Rueda, Castilla y León, Spain', 'Verdejo', 'White', 'white')  -- https://www.marquesderiscal.com/marques-de-riscal-verdejo-sobre-lias-finas1
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SIERRA CANTABRIA (Eguren family) (San Vicente de la Sonsierra, Rioja) ----
-- https://sierracantabria.com/vinos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Sierra Cantabria', 'Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/sierra-cantabria/reserva/
  ('Sierra Cantabria', 'Crianza', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/sierra-cantabria/crianza/
  ('Sierra Cantabria', 'Garnacha', 'Rioja, Spain', 'Garnacha', 'Red', 'red'),  -- https://sierracantabria.com/bodegas/sierra-cantabria/garnacha/
  ('Sierra Cantabria', 'XF', 'Rioja, Spain', 'Garnacha, Tempranillo', 'Red', 'red'),  -- https://sierracantabria.com/bodegas/sierra-cantabria/xf/
  ('Sierra Cantabria', 'Blanco', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://sierracantabria.com/bodegas/sierra-cantabria/blanco/
  ('Sierra Cantabria', 'Rosado', 'Rioja, Spain', NULL, 'Rosé', 'rosé')  -- https://sierracantabria.com/bodegas/sierra-cantabria/rosado/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VIÑEDOS SIERRA CANTABRIA (Eguren family) (San Vicente de la Sonsierra, Rioja) ----
-- https://sierracantabria.com/vinos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Viñedos Sierra Cantabria', 'Amancio', 'Rioja', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/vinedos-sierra-cantabria/amancio/ -- upgrade
  ('Viñedos Sierra Cantabria', 'Cuvée', 'Rioja', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/vinedos-sierra-cantabria/cuvee/ -- upgrade
  ('Viñedos Sierra Cantabria', 'Finca El Bosque', 'Rioja', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/vinedos-sierra-cantabria/finca-el-bosque/ -- upgrade
  ('Viñedos Sierra Cantabria', 'Organza', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://sierracantabria.com/bodegas/vinedos-sierra-cantabria/organza/
  ('Viñedos Sierra Cantabria', 'Reserva Única', 'Rioja, Spain', 'Tempranillo, Graciano', 'Red', 'red'),  -- https://sierracantabria.com/bodegas/vinedos-sierra-cantabria/reserva-unica/
  ('Viñedos Sierra Cantabria', 'CVC 88', 'Rioja, Spain', 'Tempranillo', 'Red', 'red')  -- https://sierracantabria.com/bodegas/vinedos-sierra-cantabria/cvc-88/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SEÑORÍO DE SAN VICENTE (Eguren family) (San Vicente de la Sonsierra, Rioja) ----
-- https://sierracantabria.com/vinos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Señorío de San Vicente', 'San Vicente', 'Rioja', NULL, 'Red', 'red')  -- https://sierracantabria.com/bodegas/senorio-de-san-vicente/san-vicente/ -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VIÑEDOS DE PÁGANOS (Eguren family) (Páganos, Laguardia, Rioja Alavesa) ----
-- https://sierracantabria.com/vinos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Viñedos de Páganos', 'El Puntido', 'Rioja', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/vinedos-de-paganos/el-puntido/ -- upgrade
  ('Viñedos de Páganos', 'La Nieta', 'Rioja', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/vinedos-de-paganos/la-nieta/ -- upgrade
  ('Viñedos de Páganos', 'El Puntido Gran Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/vinedos-de-paganos/el-puntido-gran-reserva/
  ('Viñedos de Páganos', 'Calados del Puntido', 'Rioja, Spain', NULL, 'Red', 'red')  -- https://sierracantabria.com/bodegas/vinedos-de-paganos/calados-del-puntido/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TESO LA MONJA (Eguren family) (Toro) ----
-- https://sierracantabria.com/vinos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Teso La Monja', 'Teso La Monja', 'Toro, Spain', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/teso-la-monja/teso-la-monja/ -- upgrade
  ('Teso La Monja', 'Alabaster', 'Toro, Castilla y León', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/teso-la-monja/albaster/ -- upgrade
  ('Teso La Monja', 'Victorino', 'Toro, Castilla y León', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/teso-la-monja/victorino/ -- upgrade
  ('Teso La Monja', 'Almirez', 'Toro, Spain', NULL, 'Red', 'red'),  -- https://sierracantabria.com/bodegas/teso-la-monja/almirez/ -- upgrade
  ('Teso La Monja', 'Romanico', 'Toro, Spain', NULL, 'Red', 'red')  -- https://sierracantabria.com/bodegas/teso-la-monja/romantico/ -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TELMO RODRÍGUEZ (Lanciego (Rioja) / Toro / Rueda) ----
-- https://www.telmorodriguez.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Telmo Rodríguez', 'Lanzaga', 'Rioja', NULL, 'Red', 'red'),  -- https://www.telmorodriguez.com/bodega-lanzaga-en -- upgrade
  ('Telmo Rodríguez', 'LZ', 'Rioja', NULL, 'Red', 'red'),  -- https://www.telmorodriguez.com/bodega-lanzaga-en -- upgrade
  ('Telmo Rodríguez', 'Corriente', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.telmorodriguez.com/bodega-lanzaga-en
  ('Telmo Rodríguez', 'Las Beatas', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.telmorodriguez.com/bodega-lanzaga-en
  ('Telmo Rodríguez', 'Tabuérniga', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.telmorodriguez.com/bodega-lanzaga-en
  ('Telmo Rodríguez', 'El Velado', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.telmorodriguez.com/bodega-lanzaga-en
  ('Telmo Rodríguez', 'La Estrada', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.telmorodriguez.com/bodega-lanzaga-en
  ('Telmo Rodríguez', 'Dehesa Gago', 'Toro, Spain', NULL, 'Red', 'red'),  -- https://www.telmorodriguez.com/gago-viticultores-de-toro-en -- upgrade
  ('Telmo Rodríguez', 'Gago', 'Toro, Castilla y León, Spain', NULL, 'Red', 'red'),  -- https://www.telmorodriguez.com/gago-viticultores-de-toro-en
  ('Telmo Rodríguez', 'Pago La Jara', 'Toro, Castilla y León, Spain', NULL, 'Red', 'red'),  -- https://www.telmorodriguez.com/gago-viticultores-de-toro-en
  ('Telmo Rodríguez', 'Basa', 'Rueda, Castilla y León, Spain', 'Verdejo', 'White', 'white'),  -- https://www.telmorodriguez.com/basa-blancos-de-rueda-en
  ('Telmo Rodríguez', 'El Transistor', 'Rueda, Castilla y León, Spain', NULL, 'White', 'white')  -- https://www.telmorodriguez.com/basa-blancos-de-rueda-en
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PALACIOS REMONDO (Alfaro, Rioja Oriental) ----
-- https://mistermeister.de/en/3_bodegas-palacios-remondo
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Palacios Remondo', 'La Montesa', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://mistermeister.de/en/3_bodegas-palacios-remondo -- upgrade
  ('Palacios Remondo', 'La Vendimia', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://mistermeister.de/en/3_bodegas-palacios-remondo -- upgrade
  ('Palacios Remondo', 'Propiedad', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://mistermeister.de/en/3_bodegas-palacios-remondo -- upgrade
  ('Palacios Remondo', 'Quiñón de Valmira', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://mistermeister.de/en/3_bodegas-palacios-remondo -- upgrade
  ('Palacios Remondo', 'Plácet Valtomelloso', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://mistermeister.de/en/3_bodegas-palacios-remondo -- upgrade
  ('Palacios Remondo', 'Quiñón de Valdelareina', 'Rioja, Spain', NULL, 'Red', 'red')  -- https://mistermeister.de/en/3_bodegas-palacios-remondo
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FAUSTINO (Oyón, Rioja Alavesa) ----
-- https://www.bodegasfaustino.com/es/nuestros-vinos
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Faustino', 'Faustino Art Collection Crianza', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.bodegasfaustino.com/es/vinos/faustino-art-collection-crianza
  ('Faustino', 'Faustino Art Collection Rosado', 'Rioja, Spain', NULL, 'Rosé', 'rosé'),  -- https://www.bodegasfaustino.com/es/vinos/faustino-art-collection-rosado
  ('Faustino', 'Legado Faustino Crianza', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.bodegasfaustino.com/es/vinos/legado-faustino-crianza
  ('Faustino', 'Legado Faustino Blanco', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://www.bodegasfaustino.com/es/vinos/legado-faustino-blanco
  ('Faustino', 'Faustino VII Blanco Semidulce', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://www.bodegasfaustino.com/es/vinos/faustino-vii-blanco-semidulce
  ('Faustino', 'Faustino Crianza Edición Limitada', 'Rioja, Spain', NULL, 'Red', 'red')  -- https://www.bodegasfaustino.com/es/vinos/faustino-crianza-edicion-limitada
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BARON DE LEY (Mendavia, Rioja Oriental) ----
-- https://www.vino.com/en/wine-producer/bar%c3%b3n-de-ley
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Baron de Ley', 'Blanco', 'Rioja, Spain', NULL, 'White', 'white'),  -- https://www.vino.com/en/wine-producer/bar%c3%b3n-de-ley
  ('Baron de Ley', 'Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.vino.com/en/wine-producer/bar%c3%b3n-de-ley
  ('Baron de Ley', 'Gran Reserva', 'Rioja, Spain', NULL, 'Red', 'red'),  -- https://www.vino.com/en/wine-producer/bar%c3%b3n-de-ley
  ('Baron de Ley', 'Finca Monasterio', 'Rioja, Spain', NULL, 'Red', 'red')  -- https://www.vino.com/en/wine-producer/bar%c3%b3n-de-ley
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BODEGAS ONTAÑÓN (Logroño, Rioja) ----
-- https://www.ontanon.es/los-vinos/coleccion-clasicos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Bodegas Ontañón', 'Ontañón Crianza', 'Rioja', NULL, 'Red', 'red'),  -- https://www.ontanon.es/los-vinos/coleccion-clasicos/ -- upgrade
  ('Bodegas Ontañón', 'Reserva', 'Rioja', NULL, 'Red', 'red'),  -- https://www.ontanon.es/los-vinos/coleccion-clasicos/ -- upgrade
  ('Bodegas Ontañón', 'Gran Reserva', 'Rioja', NULL, 'Red', 'red'),  -- https://www.ontanon.es/los-vinos/coleccion-clasicos/ -- upgrade
  ('Bodegas Ontañón', 'Viura', 'Rioja, Spain', 'Viura', 'White', 'white'),  -- https://www.ontanon.es/los-vinos/coleccion-clasicos/
  ('Bodegas Ontañón', 'Clarete', 'Rioja, Spain', NULL, 'Rosé', 'rosé'),  -- https://www.ontanon.es/los-vinos/coleccion-clasicos/
  ('Bodegas Ontañón', 'Rosado de Lágrima', 'Rioja, Spain', NULL, 'Rosé', 'rosé')  -- https://www.ontanon.es/los-vinos/coleccion-clasicos/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMINIO DE PINGUS (Quintanilla de Onésimo, Ribera del Duero) ----
-- https://www.luxuriousdrinks.com/en/brands/dominio-de-pingus/?mode=list
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Dominio de Pingus', 'Pingus', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.luxuriousdrinks.com/en/brands/dominio-de-pingus/?mode=list -- upgrade
  ('Dominio de Pingus', 'Flor de Pingus', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.luxuriousdrinks.com/en/brands/dominio-de-pingus/?mode=list -- upgrade
  ('Dominio de Pingus', 'PSI', 'Ribera del Duero', NULL, 'Red', 'red')  -- https://www.luxuriousdrinks.com/en/brands/dominio-de-pingus/?mode=list -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HACIENDA MONASTERIO (Pesquera de Duero, Ribera del Duero) ----
-- https://www.bbr.com/producer-5486-bodegas-hacienda-monasterio
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Hacienda Monasterio', 'Hacienda Monasterio', 'Ribera del Duero, Spain', NULL, 'Red', 'red'),  -- https://www.bbr.com/producer-5486-bodegas-hacienda-monasterio -- upgrade
  ('Hacienda Monasterio', 'Hacienda Monasterio Reserva', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.bbr.com/producer-5486-bodegas-hacienda-monasterio -- upgrade
  ('Hacienda Monasterio', 'Hacienda Monasterio Reserva Especial', 'Ribera del Duero, Spain', NULL, 'Red', 'red')  -- https://www.bbr.com/producer-5486-bodegas-hacienda-monasterio -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- AALTO (Quintanilla de Arriba, Ribera del Duero) ----
-- https://aalto.es/los-vinos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Aalto', 'Aalto', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://aalto.es/los-vinos/ -- upgrade
  ('Aalto', 'Aalto PS', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://aalto.es/los-vinos/ -- upgrade
  ('Aalto', 'Blanco de Parcela', 'Ribera del Duero, Castilla y León, Spain', NULL, 'White', 'white')  -- https://aalto.es/los-vinos/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TINTO PESQUERA (Familia Fernández Rivera) (Pesquera de Duero, Ribera del Duero) ----
-- https://familiafernandezrivera.com/en/bodegas/tinto-pesquera/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Bodegas Tinto Pesquera', 'Tinto Pesquera Crianza', 'Ribera del Duero, Spain', NULL, 'Red', 'red'),  -- https://familiafernandezrivera.com/tienda-online/vinos/tinto-pesquera/tinto-pesquera-crianza-2021/ -- upgrade
  ('Bodegas Tinto Pesquera', 'Tinto Pesquera Reserva', 'Ribera del Duero, Spain', NULL, 'Red', 'red'),  -- https://familiafernandezrivera.com/tienda-online/vinos/tinto-pesquera/tinto-pesquera-reserva-2020/ -- upgrade
  ('Bodegas Tinto Pesquera', 'Janus Gran Reserva', 'Ribera del Duero, Spain', NULL, 'Red', 'red'),  -- https://familiafernandezrivera.com/tienda-online/vinos/tinto-pesquera/tinto-pesquera-janus-gran-reserva-2018/ -- upgrade
  ('Bodegas Tinto Pesquera', 'Tinto Pesquera Millenium Gran Reserva', 'Ribera del Duero, Castilla y León, Spain', NULL, 'Red', 'red'),  -- https://familiafernandezrivera.com/tienda-online/vinos/tinto-pesquera/tinto-pesquera-millenium-gran-reserva-2018/
  ('Bodegas Tinto Pesquera', 'Tinto Pesquera Albillo Mayor', 'Ribera del Duero, Castilla y León, Spain', 'Albillo Mayor', 'White', 'white')  -- https://familiafernandezrivera.com/tienda-online/vinos/tinto-pesquera/tinto-pesquera-albillo-mayor-2022/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CONDADO DE HAZA (Familia Fernández Rivera) (Roa, Ribera del Duero) ----
-- https://familiafernandezrivera.com/en/bodegas/tinto-pesquera/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Bodegas Condado de Haza', 'Condado de Haza Reserva', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://familiafernandezrivera.com/tienda-online/vinos/condado-de-haza/condado-de-haza-reserva-2019/ -- upgrade
  ('Bodegas Condado de Haza', 'Alenza Gran Reserva', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://familiafernandezrivera.com/tienda-online/vinos/condado-de-haza/alenza-gran-reserva-2018/ -- upgrade
  ('Bodegas Condado de Haza', '20 Aldeas', 'Ribera del Duero, Castilla y León, Spain', NULL, 'Red', 'red')  -- https://familiafernandezrivera.com/tienda-online/vinos/condado-de-haza/20-aldeas-2021/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ABADÍA RETUERTA (Sardón de Duero, VT Castilla y León) ----
-- https://abadia-retuerta.com/en/cellar/our-wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Bodegas Abadía Retuerta', 'Selección Especial', 'Ribera del Duero, Spain', NULL, 'Red', 'red'),  -- https://abadia-retuerta.com/en/cellar/our-wines/ -- upgrade
  ('Bodegas Abadía Retuerta', 'Pago Negralada', 'Ribera del Duero, Spain', NULL, 'Red', 'red'),  -- https://abadia-retuerta.com/en/cellar/our-wines/ -- upgrade
  ('Bodegas Abadía Retuerta', 'Pago Valdebellón', 'Ribera del Duero, Spain', NULL, 'Red', 'red'),  -- https://abadia-retuerta.com/en/cellar/our-wines/ -- upgrade
  ('Bodegas Abadía Retuerta', 'Pago Garduña', 'Sardón de Duero, Castilla y León, Spain', 'Syrah', 'Red', 'red'),  -- https://abadia-retuerta.com/en/producto/pago-garduna/
  ('Bodegas Abadía Retuerta', 'Cuvée Palomar', 'Sardón de Duero, Castilla y León, Spain', NULL, 'Red', 'red'),  -- https://abadia-retuerta.com/en/producto/cuvee-palomar/
  ('Bodegas Abadía Retuerta', 'LeDomaine White', 'Sardón de Duero, Castilla y León, Spain', NULL, 'White', 'white')  -- https://abadia-retuerta.com/en/producto/ledomaine-white/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ARZUAGA NAVARRO (Quintanilla de Onésimo, Ribera del Duero) ----
-- https://www.timelesswines.com/wineries/arzuaga
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Bodegas Arzuaga Navarro', 'Arzuaga Crianza', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.timelesswines.com/wineries/arzuaga -- upgrade
  ('Bodegas Arzuaga Navarro', 'Arzuaga Reserva', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.timelesswines.com/wineries/arzuaga -- upgrade
  ('Bodegas Arzuaga Navarro', 'Arzuaga Gran Reserva', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.timelesswines.com/wineries/arzuaga -- upgrade
  ('Bodegas Arzuaga Navarro', 'Gran Arzuaga', 'Ribera del Duero, Spain', NULL, 'Red', 'red'),  -- https://www.timelesswines.com/wineries/arzuaga -- upgrade
  ('Bodegas Arzuaga Navarro', 'La Planta', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.timelesswines.com/wineries/arzuaga -- upgrade
  ('Bodegas Arzuaga Navarro', 'Arzuaga Reserva Especial', 'Ribera del Duero, Castilla y León, Spain', NULL, 'Red', 'red'),  -- https://www.timelesswines.com/wineries/arzuaga
  ('Bodegas Arzuaga Navarro', 'Ladera del Norte', 'Ribera del Duero, Castilla y León, Spain', NULL, 'Red', 'red')  -- https://www.timelesswines.com/wineries/arzuaga
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VIÑA SASTRE (Bodegas Hermanos Sastre) (La Horra, Ribera del Duero) ----
-- https://www.vinasastre.com/es/nuestros-vinos
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Bodegas Hermanos Sastre', 'Pesus', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.vinasastre.com/es/vinos-de-parcela -- upgrade
  ('Bodegas Hermanos Sastre', 'Regina Vides', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.vinasastre.com/es/vinos-de-parcela -- upgrade
  ('Bodegas Hermanos Sastre', 'Pago de Santa Cruz', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.vinasastre.com/es/vinos-de-parcela -- upgrade
  ('Bodegas Hermanos Sastre', 'Pago de Santa Cruz Gran Reserva', 'Ribera del Duero, Castilla y León, Spain', NULL, 'Red', 'red'),  -- https://www.vinasastre.com/es/vinos-de-parcela
  ('Bodegas Hermanos Sastre', 'Viña Sastre Crianza', 'Ribera del Duero', NULL, 'Red', 'red'),  -- https://www.vinasastre.com/es/vinos-de-pueblo -- upgrade
  ('Bodegas Hermanos Sastre', 'Viña Sastre Roble', 'Ribera del Duero, Castilla y León, Spain', NULL, 'Red', 'red'),  -- https://www.vinasastre.com/es/vinos-de-pueblo
  ('Bodegas Hermanos Sastre', 'Viña Sastre Rosado', 'Ribera del Duero, Castilla y León, Spain', NULL, 'Rosé', 'rosé')  -- https://www.vinasastre.com/es/vinos-de-pueblo
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- NUMANTHIA (Valdefinjas, Toro) ----
-- https://www.numanthia.com/en-ww/our-wines
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Numanthia', 'Termes', 'Toro, Castilla y León', 'Tinta de Toro', 'Red', 'red'),  -- https://www.numanthia.com/en-ww/our-wines -- upgrade
  ('Numanthia', 'Numanthia', 'Toro, Castilla y León', 'Tinta de Toro', 'Red', 'red'),  -- https://www.numanthia.com/en-ww/our-wines -- upgrade
  ('Numanthia', 'Termanthia', 'Toro, Castilla y León', 'Tinta de Toro', 'Red', 'red')  -- https://www.numanthia.com/en-ww/our-wines -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JOSÉ PARIENTE (La Seca, Rueda) ----
-- https://josepariente.com/los-vinos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('José Pariente', 'Verdejo', 'Rueda, Spain', 'Verdejo', 'White', 'white'),  -- https://josepariente.com/los-vinos/ -- upgrade
  ('José Pariente', 'Sauvignon Blanc', 'Rueda, Spain', 'Sauvignon Blanc', 'White', 'white'),  -- https://josepariente.com/los-vinos/ -- upgrade
  ('José Pariente', 'Fermentado en Barrica', 'Rueda, Castilla y León, Spain', 'Verdejo', 'White', 'white'),  -- https://josepariente.com/los-vinos/
  ('José Pariente', 'Las Comas', 'Rueda, Castilla y León, Spain', 'Verdejo', 'White', 'white'),  -- https://josepariente.com/los-vinos/
  ('José Pariente', 'Finca La Medina', 'Rueda, Castilla y León, Spain', 'Verdejo', 'White', 'white'),  -- https://josepariente.com/los-vinos/
  ('José Pariente', 'Victoria', 'Rueda, Castilla y León, Spain', 'Garnacha, Tempranillo, Viognier', 'Rosé', 'rosé'),  -- https://josepariente.com/los-vinos/
  ('José Pariente', 'Apasionado', 'Rueda, Castilla y León, Spain', 'Sauvignon Blanc', 'Sweet', NULL),  -- https://josepariente.com/los-vinos/
  ('José Pariente', '25 Años', 'Rueda, Castilla y León, Spain', 'Verdejo', 'White', 'white')  -- https://josepariente.com/los-vinos/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BELONDRADE (La Seca, Rueda) ----
-- https://belondrade.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_spain.sql)'
from (values
  ('Belondrade', 'Belondrade y Lurton', 'Rueda, Castilla y León', 'Verdejo', 'White', 'white'),  -- https://belondrade.com/belondrade-y-lurton -- upgrade
  ('Belondrade', 'Apolonia', 'Rueda, Castilla y León, Spain', 'Verdejo', 'White', 'white'),  -- https://belondrade.com/belondrade-apolonia
  ('Belondrade', 'Clarisa', 'Rueda, Castilla y León, Spain', 'Syrah', 'Rosé', 'rosé'),  -- https://belondrade.com/belondrade-clarisa
  ('Belondrade', 'Les Parcelles', 'Rueda, Castilla y León, Spain', 'Verdejo', 'White', 'white')  -- https://belondrade.com/belondrade-les-parcelles
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
