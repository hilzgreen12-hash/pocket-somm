-- Round 12 (sherry_alsace2), 2026-12-07: web-confirmed producer ranges (source URL on every row). LOADED 2026-12-07.
-- ---- BARBADILLO (Sanlúcar de Barrameda, Andalucía) ----
-- https://www.barbadillo.com/en/wines/sherries/page/2
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Bodegas Barbadillo', 'Reliquia Amontillado', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.barbadillo.com/en/wines/sherries/page/2
  ('Bodegas Barbadillo', 'Reliquia Oloroso', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.barbadillo.com/en/wines/sherries/page/2
  ('Bodegas Barbadillo', 'Reliquia Palo Cortado', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.barbadillo.com/en/wines/sherries/page/2
  ('Barbadillo', 'Reliquia Pedro Ximénez', 'Sanlúcar de Barrameda, Andalucía', 'Pedro Ximénez', 'Fortified', NULL),  -- https://www.barbadillo.com/en/wines/sherries/page/2
  ('Bodegas Barbadillo', 'Eva Cream', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.barbadillo.com/en/wines/sherries/page/3
  ('Barbadillo', 'La Cilla', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.barbadillo.com/en/wines/sherries/page/3
  ('Barbadillo', 'Laura', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.barbadillo.com/en/wines/sherries/page/3
  ('Barbadillo', 'Criadera Selection Amontillado', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.barbadillo.com/en/wines/sherries
  ('Barbadillo', 'Criadera Selection Oloroso', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.barbadillo.com/en/wines/sherries
  ('Barbadillo', 'Criadera Selection Palo Cortado', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.barbadillo.com/en/wines/sherries
  ('Barbadillo', 'Manzanilla Muy Fina', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.barbadillo.com/en/wines/manzanillas
  ('Barbadillo', 'Príncipe Amontillado', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/bodegas-barbadillo/
  ('Barbadillo', 'Obispo Gascón Palo Cortado', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/bodegas-barbadillo/
  ('Barbadillo', 'Cuco Oloroso', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/bodegas-barbadillo/
  ('Barbadillo', 'Solear Manzanilla', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/bodegas-barbadillo/
  ('Bodegas Barbadillo', 'Pastora', 'Manzanilla, Sanlúcar de Barrameda', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/bodegas-barbadillo/
  ('Barbadillo', 'Príncipe Amontillado VORS', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/bodegas-barbadillo/
  ('Barbadillo', 'Obispo Gascón Palo Cortado VORS', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/bodegas-barbadillo/
  ('Barbadillo', 'Cuco Oloroso VORS', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/bodegas-barbadillo/
  ('Barbadillo', 'Nave Trinidad Manzanilla en Rama', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/bodegas-barbadillo/
  ('Barbadillo', 'Arboledilla Levante Manzanilla', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/bodegas-barbadillo/
  ('Barbadillo', 'Arboledilla Poniente Manzanilla', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL)  -- https://www.vinissimus.com/en/winery/bodegas-barbadillo/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HIDALGO-LA GITANA (Sanlúcar de Barrameda, Andalucía) ----
-- https://www.vinissimus.com/en/winery/bodegas-hidalgo-la-gitana
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Hidalgo-La Gitana', 'La Gitana Manzanilla', 'Sanlúcar de Barrameda, Spain', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/bodegas-hidalgo-la-gitana
  ('Hidalgo-La Gitana', 'Pastrana Manzanilla Pasada', 'Sanlúcar de Barrameda, Spain', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/bodegas-hidalgo-la-gitana
  ('Hidalgo-La Gitana', 'Faraón Oloroso', 'Sanlúcar de Barrameda, Spain', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/bodegas-hidalgo-la-gitana
  ('Hidalgo-La Gitana', 'Napoleón Amontillado', 'Sanlúcar de Barrameda, Spain', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/bodegas-hidalgo-la-gitana
  ('Hidalgo La Gitana', 'La Gitana en Rama', 'Manzanilla, Sanlúcar de Barrameda', NULL, 'Fortified', NULL)  -- upgrade https://www.vinissimus.com/en/winery/bodegas-hidalgo-la-gitana
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- OSBORNE (El Puerto de Santa María, Andalucía) ----
-- https://www.vinissimus.com/en/winery/osborne/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Osborne', 'Pedro Ximénez 1827', 'Jerez, Andalucía', 'Pedro Ximénez', 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/osborne/
  ('Osborne', 'Fino Quinta', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/osborne/
  ('Osborne', 'Sibarita Oloroso VORS', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/osborne/
  ('Osborne', 'Capuchino Palo Cortado VORS', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/osborne/
  ('Osborne', 'Venerable Pedro Ximénez VORS', 'Jerez, Andalucía', 'Pedro Ximénez', 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/osborne/
  ('Osborne', 'Rare Sherry Solera India Oloroso', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/osborne/
  ('Osborne', 'Rare Sherry Solera PΔP Palo Cortado', 'Jerez, Andalucía', NULL, 'Fortified', NULL)  -- https://www.vinissimus.com/en/winery/osborne/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- WILLIAMS & HUMBERT (Jerez, Andalucía) ----
-- https://www.vinissimus.com/en/winery/williams-humbert/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Williams & Humbert', 'Jalifa Amontillado VORS', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/williams-humbert/
  ('Williams & Humbert', 'Canasta Cream', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.vinissimus.com/en/winery/williams-humbert/
  ('Williams & Humbert', 'Cedro Pedro Ximénez', 'Jerez, Andalucía', 'Pedro Ximénez', 'Fortified', NULL)  -- https://www.vinissimus.com/en/winery/williams-humbert/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SANDEMAN (Jerez, Andalucía) ----
-- https://www.sandeman.com/sherry-wine/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Sandeman', 'Don Fino', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.sandeman.com/sherry-wine/
  ('Sandeman', 'Armada Superior Cream', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.sandeman.com/sherry-wine/
  ('Sandeman', 'Royal Ambrosante Pedro Ximénez 20 Years', 'Jerez, Andalucía', 'Pedro Ximénez', 'Fortified', NULL)  -- https://www.sandeman.com/sherry-wine/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LUSTAU (Jerez, Andalucía) ----
-- https://www.vinissimus.com/en/winery/emilio-lustau/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Lustau', 'Río Viejo Oloroso', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/emilio-lustau/
  ('Lustau', 'Candela Cream', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/emilio-lustau/
  ('Lustau', '3 en Rama Fino de Jerez', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/emilio-lustau/
  ('Lustau', '3 en Rama Fino Puerto de Santa María', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/emilio-lustau/
  ('Lustau', '3 en Rama Manzanilla de Sanlúcar', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL)  -- https://www.vinissimus.com/en/winery/emilio-lustau/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- EQUIPO NAVAZOS (Jerez, Andalucía) ----
-- https://www.vinissimus.com/en/winery/equipo-navazos/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Equipo Navazos', 'La Bota de Fino 124', 'Andalucía, Spain', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/equipo-navazos/
  ('Equipo Navazos', 'La Bota de Fino 135', 'Andalucía, Spain', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/equipo-navazos/
  ('Equipo Navazos', 'La Bota de Amontillado 128', 'Andalucía, Spain', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/equipo-navazos/
  ('Equipo Navazos', 'La Bota de Amontillado Viejísimo 125', 'Andalucía, Spain', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/equipo-navazos/
  ('Equipo Navazos', 'La Bota de Manzanilla Pasada 129', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://www.vinissimus.com/en/winery/equipo-navazos/
  ('Equipo Navazos', 'La Bota de Oloroso Montilla 116', 'Montilla-Moriles, Andalucía', NULL, 'Fortified', NULL)  -- https://www.vinissimus.com/en/winery/equipo-navazos/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- EL MAESTRO SIERRA (Jerez, Andalucía) ----
-- https://www.maestrosierra.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Bodegas El Maestro Sierra', 'Fino', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.maestrosierra.com/
  ('Bodegas El Maestro Sierra', 'Palo Cortado', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.maestrosierra.com/
  ('Bodegas El Maestro Sierra', 'Pedro Ximénez', 'Jerez, Andalucía', 'Pedro Ximénez', 'Fortified', NULL),  -- upgrade https://www.maestrosierra.com/
  ('Bodegas El Maestro Sierra', 'Amontillado 12 Años', 'Jerez, Andalucía', 'Palomino', 'Fortified', NULL),  -- upgrade https://www.maestrosierra.com/amontillado-2/
  ('Bodegas El Maestro Sierra', 'Oloroso 15 Años', 'Jerez, Andalucía', 'Palomino', 'Fortified', NULL),  -- https://www.maestrosierra.com/oloroso-2/
  ('Bodegas El Maestro Sierra', 'Amontillado 1830', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.maestrosierra.com/
  ('Bodegas El Maestro Sierra', 'Oloroso 1/14', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.maestrosierra.com/
  ('Bodegas El Maestro Sierra', 'Oloroso 1/7', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.maestrosierra.com/
  ('Bodegas El Maestro Sierra', 'Pedro Ximénez de Anticuario', 'Jerez, Andalucía', 'Pedro Ximénez', 'Fortified', NULL),  -- https://www.maestrosierra.com/
  ('Bodegas El Maestro Sierra', 'Medium', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.maestrosierra.com/
  ('Bodegas El Maestro Sierra', 'Cream', 'Jerez, Andalucía', NULL, 'Fortified', NULL)  -- https://www.maestrosierra.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARCEL DEISS (Bergheim, Alsace) ----
-- https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Marcel Deiss', 'Grasberg', 'Alsace, France', NULL, 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Burlenberg', 'Alsace, France', NULL, 'Red', 'red'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Burg', 'Alsace, France', NULL, 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Langenberg', 'Alsace, France', NULL, 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Engelgarten', 'Alsace, France', NULL, 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Mambourg', 'Alsace, France', NULL, 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Schoenenbourg', 'Alsace, France', NULL, 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Altenberg de Bergheim', 'Alsace, France', NULL, 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Schlossberg', 'Alsace Grand Cru, France', NULL, 'White', 'white'),  -- https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Schoffweg', 'Alsace, France', NULL, 'White', 'white'),  -- https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Ribeauvillé', 'Alsace, France', NULL, 'White', 'white'),  -- https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Complantation', 'Alsace, France', NULL, 'White', 'white'),  -- https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Gruenspiel Rouge', 'Alsace, France', NULL, 'Red', 'red'),  -- https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Riesling', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Pinot Gris', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
  ('Marcel Deiss', 'Gewurztraminer', 'Alsace, France', 'Gewurztraminer', 'White', 'white')  -- https://www.vinissimus.com/en/winery/domaine-marcel-deiss/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ALBERT MANN (Wettolsheim, Alsace) ----
-- https://www.albertmann.com/les-vins-domaine-albert-mann
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Albert Mann', 'Gewurztraminer Grand Cru Furstentum', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Gewurztraminer Grand Cru Steingrubler', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Pinot Blanc Auxerrois', 'Alsace, France', NULL, 'White', 'white'),  -- upgrade https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Pinot Gris Grand Cru Furstentum', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Riesling Grand Cru Furstentum', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Riesling Grand Cru Schlossberg', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Crémant d''Alsace Extra Brut', 'Alsace, France', NULL, 'Sparkling', 'white'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Muscat', 'Alsace, France', NULL, 'White', 'white'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Pinot Gris', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Gewurztraminer', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Pinot Gris Cuvée Albert', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Riesling Cuvée Albert', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Riesling Rosenberg', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Pinot Noir Clos de la Faille', 'Alsace, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Pinot Noir Grand H', 'Alsace Grand Cru, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Pinot Noir Grand P', 'Alsace, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Pinot Noir Les Saintes Claires', 'Alsace, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Riesling Grand Cru Wineck-Schlossberg', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Riesling Rosenberg Vendanges Tardives', 'Alsace, France', 'Riesling', 'Sweet', NULL),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Gewurztraminer Grand Cru Furstentum Vendanges Tardives', 'Alsace Grand Cru, France', 'Gewurztraminer', 'Sweet', NULL),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Gewurztraminer Grand Cru Furstentum Sélection de Grains Nobles', 'Alsace Grand Cru, France', 'Gewurztraminer', 'Sweet', NULL),  -- https://www.albertmann.com/les-vins-domaine-albert-mann
  ('Albert Mann', 'Pinot Gris Grand Cru Hengst Sélection de Grains Nobles', 'Alsace Grand Cru, France', 'Pinot Gris', 'Sweet', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Mann
  ('Albert Mann', 'Riesling L''Épicentre', 'Alsace, France', 'Riesling', 'White', 'white')  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Mann
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE OSTERTAG (Epfig, Alsace) ----
-- https://www.idealwine.com/en/buy-wine/domain-Ostertag
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Domaine Ostertag', 'Gewurztraminer Fronholz', 'Alsace', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Muscat Fronholz', 'Alsace, France', NULL, 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Pinot Blanc Barriques', 'Alsace, France', 'Pinot Blanc', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Pinot Gris Barriques', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Pinot Gris Fronholz', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Pinot Gris Zellberg', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Pinot Noir Fronholz', 'Alsace, France', 'Pinot Noir', 'Red', 'red'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Riesling Fronholz', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Riesling Heissenberg', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Riesling Grand Cru Muenchberg', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Riesling Muenchberg Grand Cru Vendanges Tardives', 'Alsace, France', 'Riesling', 'Sweet', NULL),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Pinot Gris Muenchberg Grand Cru', 'Alsace Grand Cru, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Riesling Clos Mathis', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Pinot Noir Les Jardins', 'Alsace, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Pinot Blanc Les Jardins', 'Alsace, France', 'Pinot Blanc', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Pinot Gris Les Jardins', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Riesling Vignoble d''E', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Ostertag
  ('Domaine Ostertag', 'Gewurztraminer Fronholz Vendanges Tardives', 'Alsace, France', 'Gewurztraminer', 'Sweet', NULL)  -- https://www.idealwine.com/en/buy-wine/domain-Ostertag
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ALBERT BOXLER (Niedermorschwihr, Alsace) ----
-- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Albert Boxler', 'Crémant d''Alsace Brut', 'Alsace, France', NULL, 'Sparkling', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Riesling Réserve', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Riesling Grand Cru Brand', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Pinot Gris Grand Cru Brand', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Riesling Grand Cru Sommerberg Jeunes Vignes', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Riesling Grand Cru Sommerberg E', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Riesling Grand Cru Sommerberg Vanne', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Pinot Blanc', 'Alsace, France', 'Pinot Blanc', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Gewurztraminer Réserve', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Gewurztraminer', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Pinot Gris Réserve', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Pinot Gris', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Pinot Noir Wibtal', 'Alsace, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
  ('Albert Boxler', 'Gewurztraminer Pfoeller Vendanges Tardives', 'Alsace, France', 'Gewurztraminer', 'Sweet', NULL)  -- https://www.idealwine.com/en/buy-wine/domain-Albert-Boxler
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LÉON BEYER (Eguisheim, Alsace) ----
-- https://www.vinissimus.com/en/winery/leon-beyer/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Léon Beyer', 'Gewurztraminer', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/leon-beyer/
  ('Léon Beyer', 'Riesling', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/leon-beyer/
  ('Léon Beyer', 'Pinot Gris', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/leon-beyer/
  ('Léon Beyer', 'Gewurztraminer Comtes d''Eguisheim', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/leon-beyer/
  ('Léon Beyer', 'Pinot Gris Cuvée des Comtes d''Eguisheim', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/leon-beyer/
  ('Léon Beyer', 'Riesling Cuvée des Écaillers', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/leon-beyer/
  ('Domaine Léon Beyer', 'Crémant d''Alsace Brut', 'Alsace, France', NULL, 'Sparkling', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/leon-beyer/
  ('Léon Beyer', 'Gewurztraminer Vendanges Tardives', 'Alsace, France', 'Gewurztraminer', 'Sweet', NULL),  -- https://www.vinissimus.com/en/winery/leon-beyer/
  ('Léon Beyer', 'Pinot Gris Réserve', 'Alsace, France', 'Pinot Gris', 'White', 'white')  -- https://www.vinissimus.com/en/winery/leon-beyer/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARC KREYDENWEISS (Andlau, Alsace) ----
-- https://www.vinissimus.com/en/winery/marc-kreydenweiss/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Marc Kreydenweiss', 'Clos du Val d''Eléon', 'Alsace, France', NULL, 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Clos Rebberg Riesling', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Gewurztraminer Kritt', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Pinot Blanc Kritt', 'Alsace, France', 'Pinot Blanc', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Pinot Gris Grand Cru Moenchberg', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Pinot Gris Lerchenberg', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Riesling Grand Cru Kastelberg', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Riesling Grand Cru Wiebelsberg', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Riesling Au Dessus de la Loi', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Clos Rebgarten', 'Alsace, France', NULL, 'White', 'white'),  -- https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Lune à Boire Blanc', 'Alsace, France', NULL, 'White', 'white'),  -- https://www.vinissimus.com/en/winery/marc-kreydenweiss/
  ('Marc Kreydenweiss', 'Lune à Boire Rouge', 'Alsace, France', NULL, 'Red', 'red')  -- https://www.vinissimus.com/en/winery/marc-kreydenweiss/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE SCHOFFIT (Colmar, Alsace) ----
-- https://www.vinissimus.com/en/winery/domaine-schoffit/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Domaine Schoffit', 'Riesling Grand Cru Rangen de Thann Clos Saint-Théobald', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-schoffit/
  ('Domaine Schoffit', 'Pinot Gris Grand Cru Rangen de Thann Clos Saint-Théobald', 'Alsace, France', 'Pinot Gris', 'White', 'white')  -- upgrade https://www.vinissimus.com/en/winery/domaine-schoffit/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE BOTT-GEYL (Beblenheim, Alsace) ----
-- https://www.vinissimus.com/en/winery/domaine-bott-geyl/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Domaine Bott-Geyl', 'Gewurztraminer Sonnenglanz Grand Cru', 'Alsace Grand Cru, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-bott-geyl/
  ('Domaine Bott-Geyl', 'Gewurztraminer Furstentum Grand Cru', 'Alsace Grand Cru, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-bott-geyl/
  ('Domaine Bott-Geyl', 'Riesling Les Éléments', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.vinissimus.com/en/winery/domaine-bott-geyl/
  ('Domaine Bott-Geyl', 'Muscat Les Éléments', 'Alsace, France', NULL, 'White', 'white'),  -- https://www.vinissimus.com/en/winery/domaine-bott-geyl/
  ('Domaine Bott-Geyl', 'Gewurztraminer Les Éléments', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- https://www.vinissimus.com/en/winery/domaine-bott-geyl/
  ('Domaine Bott-Geyl', 'Riesling Schlossberg Grand Cru', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- https://www.vinissimus.com/en/winery/domaine-bott-geyl/
  ('Domaine Bott-Geyl', 'Riesling Sporen Grand Cru', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- https://www.vinissimus.com/en/winery/domaine-bott-geyl/
  ('Domaine Bott-Geyl', 'Riesling Grafenreben', 'Alsace, France', 'Riesling', 'White', 'white')  -- https://www.vinissimus.com/en/winery/domaine-bott-geyl/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE BARMÈS-BUECHER (Wettolsheim, Alsace) ----
-- https://boutique.barmes-buecher.com/grands-crus.html
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Barmès-Buecher', 'Gewurztraminer Grand Cru Hengst', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://boutique.barmes-buecher.com/grands-crus.html
  ('Domaine Barmès-Buecher', 'Riesling Grand Cru Steingrubler', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- upgrade https://boutique.barmes-buecher.com/grands-crus.html
  ('Domaine Barmes-Buecher', 'Gewurztraminer Pfersigberg Grand Cru', 'Alsace Grand Cru, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://boutique.barmes-buecher.com/grands-crus.html
  ('Domaine Barmes-Buecher', 'Gewurztraminer Steingrubler', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://boutique.barmes-buecher.com/grands-crus.html
  ('Domaine Barmès-Buecher', 'Gewurztraminer Grand Cru Hengst Vendanges Tardives', 'Alsace Grand Cru, France', 'Gewurztraminer', 'Sweet', NULL),  -- https://boutique.barmes-buecher.com/grands-crus.html
  ('Domaine Barmes-Buecher', 'Pinot Gris Rosenberg', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://boutique.barmes-buecher.com/vins-de-terroir.html
  ('Domaine Barmès-Buecher', 'Riesling Rosenberg', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://boutique.barmes-buecher.com/vins-de-terroir.html
  ('Domaine Barmès-Buecher', 'Gewurztraminer Rosenberg', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- https://boutique.barmes-buecher.com/vins-de-terroir.html
  ('Domaine Barmès-Buecher', 'Pinot Blanc Rosenberg', 'Alsace, France', 'Pinot Blanc', 'White', 'white'),  -- https://boutique.barmes-buecher.com/vins-de-terroir.html
  ('Domaine Barmès-Buecher', 'Sylvaner Rosenberg', 'Alsace, France', 'Sylvaner', 'White', 'white'),  -- https://boutique.barmes-buecher.com/vins-de-terroir.html
  ('Domaine Barmès-Buecher', 'Riesling Leimental', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://boutique.barmes-buecher.com/vins-de-terroir.html
  ('Domaine Barmès-Buecher', 'Riesling Clos Sand', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://boutique.barmes-buecher.com/vins-de-terroir.html
  ('Domaine Barmès-Buecher', 'Crémant d''Alsace Brut Nature', 'Alsace, France', NULL, 'Sparkling', 'white'),  -- https://boutique.barmes-buecher.com/cremant.html
  ('Domaine Barmès-Buecher', 'Pinot Noir Coteaux Calcaire', 'Alsace, France', 'Pinot Noir', 'Red', 'red')  -- https://boutique.barmes-buecher.com/pinot-noir.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PAUL BLANCK (Kientzheim, Alsace) ----
-- https://www.skurnik.com/producer/paul-blanck-et-fils/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Paul Blanck', 'Riesling Grand Cru Schlossberg', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.skurnik.com/producer/paul-blanck-et-fils/
  ('Domaine Paul Blanck', 'Pinot Blanc', 'Alsace, France', 'Pinot Blanc', 'White', 'white'),  -- upgrade https://www.skurnik.com/producer/paul-blanck-et-fils/
  ('Paul Blanck', 'Riesling Classique', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.skurnik.com/producer/paul-blanck-et-fils/
  ('Paul Blanck', 'Gewurztraminer Classique', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- https://www.skurnik.com/producer/paul-blanck-et-fils/
  ('Paul Blanck', 'Pinot Gris Classique', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.skurnik.com/producer/paul-blanck-et-fils/
  ('Paul Blanck', 'Pinot Noir Classique', 'Alsace, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.skurnik.com/producer/paul-blanck-et-fils/
  ('Paul Blanck', 'Pinot Gris Patergarten', 'Alsace, France', 'Pinot Gris', 'White', 'white')  -- https://www.skurnik.com/producer/paul-blanck-et-fils/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE ROLLY GASSMANN (Rorschwihr, Alsace) ----
-- https://www.libertywines.co.uk/our-producers/GRL02FR-domaine-rolly-gassmann
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Domaine Rolly Gassmann', 'Sylvaner Réserve Millésime', 'Alsace, France', 'Sylvaner', 'White', 'white'),  -- https://www.libertywines.co.uk/our-producers/GRL02FR-domaine-rolly-gassmann
  ('Domaine Rolly Gassmann', 'Pinot Gris Brandhurst de Bergheim', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.libertywines.co.uk/our-producers/GRL02FR-domaine-rolly-gassmann
  ('Domaine Rolly Gassmann', 'Riesling Kappelweg de Rorschwihr', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.libertywines.co.uk/our-producers/GRL02FR-domaine-rolly-gassmann
  ('Domaine Rolly Gassmann', 'Riesling Silberberg de Rorschwihr', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.libertywines.co.uk/our-producers/GRL02FR-domaine-rolly-gassmann
  ('Domaine Rolly Gassmann', 'Gewurztraminer Kappelweg de Rorschwihr', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- https://www.libertywines.co.uk/our-producers/GRL02FR-domaine-rolly-gassmann
  ('Domaine Rolly Gassmann', 'Pinot Gris Réserve Rolly Gassmann', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.libertywines.co.uk/our-producers/GRL02FR-domaine-rolly-gassmann
  ('Domaine Rolly Gassmann', 'Riesling de Rorschwihr Cuvée Yves Vendanges Tardives', 'Alsace, France', 'Riesling', 'Sweet', NULL),  -- https://www.libertywines.co.uk/our-producers/GRL02FR-domaine-rolly-gassmann
  ('Domaine Rolly Gassmann', 'Gewurztraminer Oberer Weingarten de Rorschwihr Vendanges Tardives', 'Alsace, France', 'Gewurztraminer', 'Sweet', NULL)  -- https://www.libertywines.co.uk/our-producers/GRL02FR-domaine-rolly-gassmann
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE KUENTZ-BAS (Husseren-les-Châteaux, Alsace) ----
-- https://www.kuentz-bas.fr/en/31-gamme-trois-chateaux-grands-crus
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_sherry_alsace2.sql)'
from (values
  ('Domaine Kuentz-Bas', 'Riesling Pfersigberg Grand Cru', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.kuentz-bas.fr/en/31-gamme-trois-chateaux-grands-crus
  ('Domaine Kuentz-Bas', 'Gewurztraminer Pfersigberg Grand Cru', 'Alsace Grand Cru, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.kuentz-bas.fr/en/31-gamme-trois-chateaux-grands-crus
  ('Kuentz-Bas', 'Geisberg Riesling Grand Cru', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.kuentz-bas.fr/en/31-gamme-trois-chateaux-grands-crus
  ('Domaine Kuentz-Bas', 'Muscat Pfersigberg Grand Cru', 'Alsace Grand Cru, France', NULL, 'White', 'white'),  -- https://www.kuentz-bas.fr/en/31-gamme-trois-chateaux-grands-crus
  ('Domaine Kuentz-Bas', 'Riesling Eichberg Grand Cru', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- https://www.kuentz-bas.fr/en/31-gamme-trois-chateaux-grands-crus
  ('Domaine Kuentz-Bas', 'Pinot Gris Eichberg Grand Cru', 'Alsace Grand Cru, France', 'Pinot Gris', 'White', 'white'),  -- https://www.kuentz-bas.fr/en/31-gamme-trois-chateaux-grands-crus
  ('Domaine Kuentz-Bas', 'Pinot Gris Cuvée Caroline Vendanges Tardives', 'Alsace, France', 'Pinot Gris', 'Sweet', NULL),  -- https://www.kuentz-bas.fr/en/12-vendanges-tardives-selections-de-grains-nobles
  ('Domaine Kuentz-Bas', 'Gewurztraminer Cuvée Caroline Vendanges Tardives', 'Alsace, France', 'Gewurztraminer', 'Sweet', NULL),  -- https://www.kuentz-bas.fr/en/12-vendanges-tardives-selections-de-grains-nobles
  ('Domaine Kuentz-Bas', 'Muscat Cuvée Jérémy Sélection de Grains Nobles', 'Alsace, France', NULL, 'Sweet', NULL),  -- https://www.kuentz-bas.fr/en/12-vendanges-tardives-selections-de-grains-nobles
  ('Domaine Kuentz-Bas', 'Pinot Gris Cuvée Jérémy Sélection de Grains Nobles', 'Alsace, France', 'Pinot Gris', 'Sweet', NULL)  -- https://www.kuentz-bas.fr/en/12-vendanges-tardives-selections-de-grains-nobles
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

