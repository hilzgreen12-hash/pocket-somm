-- Round 12 (england_sherry_alsace), 2026-12-07: web-confirmed producer ranges (source URL on every row). LOADED 2026-12-07.
-- ---- NYETIMBER (Sussex, England) ----
-- https://www.nyetimber.com/our-wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Nyetimber', 'Classic Cuvée', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.nyetimber.com/our-wines/
  ('Nyetimber', 'Rosé', 'Sussex, England', NULL, 'Sparkling', 'rosé'),  -- upgrade https://www.nyetimber.com/our-wines/
  ('Nyetimber', 'Cuvée Chérie', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- https://www.nyetimber.com/our-wines/
  ('Nyetimber', 'Blanc de Blancs', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.nyetimber.com/our-wines/
  ('Nyetimber', 'Tillington Single Vineyard', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.nyetimber.com/our-wines/
  ('Nyetimber', '1086', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- https://www.nyetimber.com/our-wines/
  ('Nyetimber', '1086 Rosé', 'Sussex, England', NULL, 'Sparkling', 'rosé')  -- https://www.nyetimber.com/our-wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHAPEL DOWN (Kent, England) ----
-- https://www.chapeldown.com/shop/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Chapel Down', 'Brut', 'Kent, England', NULL, 'Sparkling', 'white'),  -- https://www.chapeldown.com/shop/
  ('Chapel Down', 'Rosé', 'Kent, England', NULL, 'Sparkling', 'rosé'),  -- https://www.chapeldown.com/shop/
  ('Chapel Down', 'Grand Reserve', 'Kent, England', NULL, 'Sparkling', 'white'),  -- https://www.chapeldown.com/shop/
  ('Chapel Down', 'Bacchus', 'Kent, England', 'Bacchus', 'White', 'white'),  -- upgrade https://www.chapeldown.com/shop/
  ('Chapel Down', 'English Rosé', 'Kent, England', NULL, 'Rosé', 'rosé'),  -- https://www.chapeldown.com/shop/
  ('Chapel Down', 'Flint Dry', 'Kent, England', NULL, 'White', 'white'),  -- upgrade https://www.chapeldown.com/shop/
  ('Chapel Down', 'Chardonnay', 'Kent, England', 'Chardonnay', 'White', 'white')  -- https://www.chapeldown.com/shop/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- RIDGEVIEW (Sussex, England) ----
-- https://www.ridgeview.co.uk/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Ridgeview', 'Bloomsbury', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.ridgeview.co.uk/shop
  ('Ridgeview', 'Cavendish', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.ridgeview.co.uk/shop
  ('Ridgeview', 'Fitzrovia Rosé', 'Sussex, England', NULL, 'Sparkling', 'rosé'),  -- upgrade https://www.ridgeview.co.uk/shop
  ('Ridgeview', 'Rosé de Noirs', 'Sussex, England', NULL, 'Sparkling', 'rosé'),  -- https://www.ridgeview.co.uk/shop
  ('Ridgeview', 'Blanc de Noirs', 'Sussex, England', 'Pinot', 'Sparkling', 'white'),  -- https://www.ridgeview.co.uk/shop
  ('Ridgeview', 'Blanc de Blancs', 'Sussex, England', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.ridgeview.co.uk/shop
  ('Ridgeview', 'Still English Rosé', 'Sussex, England', NULL, 'Rosé', 'rosé'),  -- https://www.ridgeview.co.uk/shop
  ('Ridgeview', 'Sparkling Red Reserve', 'Sussex, England', NULL, 'Sparkling', 'white')  -- https://www.ridgeview.co.uk/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HAMBLEDON VINEYARD (Hampshire, England) ----
-- https://www.hambledonvineyard.co.uk/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Hambledon Vineyard', 'Classic Cuvée', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.hambledonvineyard.co.uk/shop
  ('Hambledon Vineyard', 'Classic Cuvée Rosé', 'Hampshire, England', NULL, 'Sparkling', 'rosé'),  -- https://www.hambledonvineyard.co.uk/shop
  ('Hambledon Vineyard', 'Blanc de Blancs Cuvée', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- https://www.hambledonvineyard.co.uk/shop
  ('Hambledon Vineyard', 'Première Cuvée', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.hambledonvineyard.co.uk/shop
  ('Hambledon Vineyard', 'Première Cuvée Rosé', 'Hampshire, England', NULL, 'Sparkling', 'rosé')  -- https://www.hambledonvineyard.co.uk/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- WISTON ESTATE (Sussex, England) ----
-- https://www.wistonestate.com/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Wiston Estate', 'Brut', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.wistonestate.com/shop
  ('Wiston Estate', 'Blanc de Blancs', 'Sussex, England', 'Chardonnay', 'Sparkling', 'white'),  -- upgrade https://www.wistonestate.com/shop
  ('Wiston Estate', 'Rosé', 'Sussex, England', NULL, 'Sparkling', 'rosé'),  -- upgrade https://www.wistonestate.com/shop
  ('Wiston Estate', 'Cuvée', 'Sussex, England', 'Chardonnay, Pinot Noir, Pinot Meunier', 'Sparkling', 'white'),  -- upgrade https://www.wistonestate.com/shop
  ('Wiston Estate', 'Blanc de Noirs', 'Sussex, England', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.wistonestate.com/shop
  ('Wiston Estate', 'Tank Five Chardonnay', 'Sussex, England', 'Chardonnay', 'White', 'white'),  -- https://www.wistonestate.com/shop
  ('Wiston Estate', 'The Twenty Six Pinot Noir', 'Sussex, England', 'Pinot Noir', 'Red', 'red'),  -- https://www.wistonestate.com/shop
  ('Wiston Estate', 'Fifty Summers Rosé', 'Sussex, England', NULL, 'Rosé', 'rosé')  -- https://www.wistonestate.com/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GUSBOURNE (Kent, England) ----
-- https://www.gusbourne.com/wines
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Gusbourne', 'Brut Reserve', 'Kent, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.gusbourne.com/wines
  ('Gusbourne', 'Rosé', 'Kent, England', NULL, 'Sparkling', 'rosé'),  -- upgrade https://www.gusbourne.com/wines
  ('Gusbourne', 'Blanc de Blancs', 'Kent, England', 'Chardonnay', 'Sparkling', 'white'),  -- upgrade https://www.gusbourne.com/wines
  ('Gusbourne', 'Blanc de Noirs', 'Kent, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.gusbourne.com/wines
  ('Gusbourne', 'Fifty One Degrees North', 'Kent, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.gusbourne.com/wines
  ('Gusbourne', 'Oak Reserve', 'Kent, England', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.gusbourne.com/wines
  ('Gusbourne', 'Brut Reserve Late Disgorged', 'Kent, England', NULL, 'Sparkling', 'white'),  -- https://www.gusbourne.com/wines
  ('Gusbourne', 'Blanc de Blancs Late Disgorged', 'Kent, England', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.gusbourne.com/wines
  ('Gusbourne', 'Blanc de Meuniers Boot Hill Vineyard', 'Kent, England', 'Pinot Meunier', 'Sparkling', 'white'),  -- https://www.gusbourne.com/wines
  ('Gusbourne', 'Blanc de Blancs Butness Vineyard', 'Kent, England', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.gusbourne.com/wines
  ('Gusbourne', 'Blanc de Blancs Commanders Vineyard', 'Kent, England', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.gusbourne.com/wines
  ('Gusbourne', 'Agrafe', 'Kent, England', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.gusbourne.com/wines
  ('Gusbourne', 'Reserve Rosé', 'Kent, England', 'Pinot Noir', 'Rosé', 'rosé'),  -- https://www.gusbourne.com/wines
  ('Gusbourne', 'Chardonnay', 'Kent, England', 'Chardonnay', 'White', 'white'),  -- upgrade https://www.gusbourne.com/wines
  ('Gusbourne', 'Chardonnay Boot Hill Vineyard', 'Kent, England', 'Chardonnay', 'White', 'white'),  -- https://www.gusbourne.com/wines
  ('Gusbourne', 'Pinot Noir Boot Hill Vineyard', 'Kent, England', 'Pinot Noir', 'Red', 'red'),  -- https://www.gusbourne.com/wines
  ('Gusbourne', 'Pinot Noir', 'Kent, England', 'Pinot Noir', 'Red', 'red'),  -- upgrade https://www.gusbourne.com/wines
  ('Gusbourne', 'Pinot Meunier Mill Hill East', 'Kent, England', 'Pinot Meunier', 'Red', 'red')  -- https://www.gusbourne.com/wines
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- RATHFINNY WINE ESTATE (Sussex, England) ----
-- https://www.rathfinnyestate.com/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Rathfinny Wine Estate', 'Classic Cuvée', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.rathfinnyestate.com/shop
  ('Rathfinny Wine Estate', 'Rosé', 'Sussex, England', NULL, 'Sparkling', 'rosé'),  -- https://www.rathfinnyestate.com/shop
  ('Rathfinny Wine Estate', 'Blanc de Blancs', 'Sussex, England', 'Chardonnay', 'Sparkling', 'white'),  -- upgrade https://www.rathfinnyestate.com/shop
  ('Rathfinny Wine Estate', 'Blanc de Noirs', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.rathfinnyestate.com/shop
  ('Rathfinny Wine Estate', 'Cradle Valley Pinot Gris', 'Sussex, England', 'Pinot Gris', 'White', 'white'),  -- https://www.rathfinnyestate.com/shop
  ('Rathfinny Wine Estate', 'Cradle Valley Rosé', 'Sussex, England', NULL, 'Rosé', 'rosé'),  -- https://www.rathfinnyestate.com/shop
  ('Rathfinny Wine Estate', 'Cradle Valley Chardonnay', 'Sussex, England', 'Chardonnay', 'White', 'white'),  -- upgrade https://www.rathfinnyestate.com/shop
  ('Rathfinny Wine Estate', 'Cradle Valley Pinot Noir Précoce', 'Sussex, England', 'Pinot Noir Précoce', 'Red', 'red'),  -- https://www.rathfinnyestate.com/shop
  ('Rathfinny Wine Estate', 'Cradle Valley Reserve Chardonnay', 'Sussex, England', 'Chardonnay', 'White', 'white')  -- https://www.rathfinnyestate.com/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HATTINGLEY VALLEY (Hampshire, England) ----
-- https://www.hattingleyvalley.com/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Hattingley Valley', 'Classic Reserve', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.hattingleyvalley.com/shop
  ('Hattingley Valley', 'Rosé', 'Hampshire, England', NULL, 'Sparkling', 'rosé'),  -- upgrade https://www.hattingleyvalley.com/shop
  ('Hattingley Valley', 'Blanc de Blancs', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.hattingleyvalley.com/shop
  ('Hattingley Valley', 'Entice', 'Hampshire, England', NULL, 'Sweet', NULL)  -- https://www.hattingleyvalley.com/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CAMEL VALLEY (Cornwall, England) ----
-- https://www.camelvalley.com/shop/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Camel Valley', 'Cornwall Brut', 'Cornwall, England', NULL, 'Sparkling', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Pinot Noir Rosé Brut', 'Cornwall, England', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Annie''s Anniversary Brut', 'Cornwall, England', NULL, 'Sparkling', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'White Pinot Noir Brut', 'Cornwall, England', 'Pinot Noir', 'Sparkling', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Cuvée Raymond Blanc de Noir', 'Cornwall, England', NULL, 'Sparkling', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Sparkling Red', 'Cornwall, England', NULL, 'Sparkling', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Chardonnay Brut', 'Cornwall, England', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Sparkling Demi-Sec', 'Cornwall, England', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Bacchus Dry', 'Cornwall, England', 'Bacchus', 'White', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Atlantic Dry', 'Cornwall, England', NULL, 'White', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Still Chardonnay', 'Cornwall, England', 'Chardonnay', 'White', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Darnibole Bacchus', 'Cornwall, England', 'Bacchus', 'White', 'white'),  -- https://www.camelvalley.com/shop/
  ('Camel Valley', 'Still Pinot Noir', 'Cornwall, England', 'Pinot Noir', 'Red', 'red')  -- https://www.camelvalley.com/shop/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- COATES & SEELY (Hampshire, England) ----
-- https://www.coatesandseely.com/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Coates & Seely', 'Brut Reserve', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.coatesandseely.com/shop
  ('Coates & Seely', 'Rosé', 'Hampshire, England', NULL, 'Sparkling', 'rosé'),  -- upgrade https://www.coatesandseely.com/shop
  ('Coates & Seely', 'La Perfide Rosé', 'Hampshire, England', NULL, 'Sparkling', 'rosé'),  -- https://www.coatesandseely.com/shop
  ('Coates & Seely', 'La Perfide Blanc de Noirs', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- https://www.coatesandseely.com/shop
  ('Coates & Seely', 'La Perfide Blanc de Blancs', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.coatesandseely.com/shop
  ('Coates & Seely', 'Blanc de Blancs', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.coatesandseely.com/shop
  ('Coates & Seely', 'Late Disgorged Brut Reserve', 'Hampshire, England', NULL, 'Sparkling', 'white')  -- https://www.coatesandseely.com/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- EXTON PARK (Hampshire, England) ----
-- https://www.extonparkvineyard.com/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Exton Park', 'RB23 Rosé', 'Hampshire, England', NULL, 'Sparkling', 'rosé'),  -- https://www.extonparkvineyard.com/shop
  ('Exton Park', 'RB32 Brut', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- https://www.extonparkvineyard.com/shop
  ('Exton Park', 'RB28 Blanc de Noirs', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- https://www.extonparkvineyard.com/shop
  ('Exton Park', 'RB45 Blanc de Blancs', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- https://www.extonparkvineyard.com/shop
  ('Exton Park', 'Reserve Blend Demi Sec', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- https://www.extonparkvineyard.com/shop
  ('Exton Park', 'Cuvée M. Isaac Blanc de Blancs', 'Hampshire, England', NULL, 'Sparkling', 'white'),  -- https://www.extonparkvineyard.com/shop
  ('Exton Park', 'Blanc de Blancs', 'Hampshire, England', NULL, 'Sparkling', 'white')  -- upgrade https://www.extonparkvineyard.com/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BALFOUR WINERY (Kent, England) ----
-- https://www.balfourwinery.com/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Balfour Winery', 'Nannette''s Rosé', 'Kent, England', NULL, 'Rosé', 'rosé'),  -- upgrade https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Balfour Brut Rosé', 'Kent, England', NULL, 'Sparkling', 'rosé'),  -- upgrade https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Balfour Blanc de Blancs', 'Kent, England', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Balfour Blanc de Noirs', 'Kent, England', NULL, 'Sparkling', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Liberty''s Bacchus', 'Kent, England', 'Bacchus', 'White', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Luke''s Pinot Noir', 'Kent, England', 'Pinot Noir', 'Red', 'red'),  -- upgrade https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Skye''s Chardonnay', 'Kent, England', 'Chardonnay', 'White', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Chardonnay 76', 'Kent, England', 'Chardonnay', 'White', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Cuvée Owen Erland Elias', 'Kent, England', 'Chardonnay', 'Sparkling', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Rosé de Meunier', 'Kent, England', 'Pinot Meunier', 'Sparkling', 'rosé'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Leslie''s Rosé', 'Kent, England', NULL, 'Sparkling', 'rosé'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Red Miller', 'Kent, England', 'Pinot Meunier', 'Red', 'red'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Leslie''s Brut', 'Kent, England', NULL, 'Sparkling', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Leslie''s Gold', 'Kent, England', NULL, 'Sparkling', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Leslie''s Reserve Red', 'Kent, England', NULL, 'Sparkling', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Cinque Ports', 'Kent, England', NULL, 'White', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Albariño', 'Kent, England', 'Albariño', 'White', 'white'),  -- https://www.balfourwinery.com/shop
  ('Balfour Winery', 'Scout''s Sauvignon Blanc', 'Kent, England', 'Sauvignon Blanc', 'White', 'white')  -- https://www.balfourwinery.com/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BOLNEY WINE ESTATE (Sussex, England) ----
-- https://bolneywineestate.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Bolney Wine Estate', 'Bubbly', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- https://bolneywineestate.com/
  ('Bolney Wine Estate', 'Cuvée Noir', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- https://bolneywineestate.com/
  ('Bolney Wine Estate', 'Pinot Gris', 'Sussex, England', 'Pinot Gris', 'White', 'white')  -- upgrade https://bolneywineestate.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BLACK CHALK (Hampshire, England) ----
-- https://www.blackchalkwine.co.uk/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Black Chalk', 'Classic', 'Hampshire, England', NULL, 'Sparkling', 'white')  -- upgrade https://www.blackchalkwine.co.uk/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- HARROW & HOPE (Buckinghamshire, England) ----
-- https://www.harrowandhope.com/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Harrow & Hope', 'Brut Reserve', 'Buckinghamshire, England', NULL, 'Sparkling', 'white'),  -- https://www.harrowandhope.com/shop
  ('Harrow & Hope', 'Brut Rosé', 'Buckinghamshire, England', NULL, 'Sparkling', 'rosé'),  -- https://www.harrowandhope.com/shop
  ('Harrow & Hope', 'Pinot Noir Rosé', 'Buckinghamshire, England', 'Pinot Noir', 'Sparkling', 'rosé'),  -- https://www.harrowandhope.com/shop
  ('Harrow & Hope', 'Blanc de Blancs', 'Buckinghamshire, England', NULL, 'Sparkling', 'white'),  -- https://www.harrowandhope.com/shop
  ('Harrow & Hope', 'Blanc de Noirs', 'Buckinghamshire, England', NULL, 'Sparkling', 'white')  -- https://www.harrowandhope.com/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DIGBY FINE ENGLISH (Sussex, England) ----
-- https://www.digby-fine-english.com/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Digby Fine English', 'Reserve Brut', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- https://www.digby-fine-english.com/shop
  ('Digby Fine English', 'Blanc de Blancs Brut', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- https://www.digby-fine-english.com/shop
  ('Digby Fine English', 'Rosé Brut', 'Sussex, England', NULL, 'Sparkling', 'rosé'),  -- upgrade https://www.digby-fine-english.com/shop
  ('Digby Fine English', 'Non Vintage Brut', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- https://www.digby-fine-english.com/shop
  ('Digby Fine English', 'Leander Pink', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.digby-fine-english.com/shop
  ('Digby Fine English', 'Reserve Library Release', 'Sussex, England', NULL, 'Sparkling', 'white')  -- https://www.digby-fine-english.com/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LANGHAM WINE ESTATE (Dorset, England) ----
-- https://www.langhamwine.co.uk/shop
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Langham Wine Estate', 'Culver Classic Cuvée', 'Dorset, England', NULL, 'Sparkling', 'white'),  -- https://www.langhamwine.co.uk/shop
  ('Langham Wine Estate', 'Corallian Classic Cuvée', 'Dorset, England', NULL, 'Sparkling', 'white'),  -- https://www.langhamwine.co.uk/shop
  ('Langham Wine Estate', 'Rosé', 'Dorset, England', NULL, 'Sparkling', 'rosé'),  -- https://www.langhamwine.co.uk/shop
  ('Langham Wine Estate', 'Blanc de Blancs', 'Dorset, England', NULL, 'Sparkling', 'white'),  -- https://www.langhamwine.co.uk/shop
  ('Langham Wine Estate', 'Blanc de Noirs', 'Dorset, England', NULL, 'Sparkling', 'white')  -- https://www.langhamwine.co.uk/shop
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SUGRUE SOUTH DOWNS (Sussex, England) ----
-- https://www.sugruesouthdowns.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Sugrue South Downs', 'The Trouble with Dreams', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- https://www.sugruesouthdowns.com/
  ('Sugrue South Downs', 'Cuvée Dr Brendan O''Regan', 'Sussex, England', NULL, 'Sparkling', 'white'),  -- upgrade https://www.sugruesouthdowns.com/
  ('Sugrue South Downs', 'Cuvée Boz Mount Harry Blanc de Blancs', 'Sussex, England', NULL, 'Sparkling', 'white')  -- https://www.sugruesouthdowns.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DANBURY RIDGE (Essex, England) ----
-- https://www.danburyridge.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Danbury Ridge', 'Spar Hill Vineyard Chardonnay', 'Essex, England', 'Chardonnay', 'White', 'white'),  -- https://www.danburyridge.com/
  ('Danbury Ridge', 'River Valley Vineyard Pinot Noir', 'Essex, England', 'Pinot Noir', 'Red', 'red'),  -- https://www.danburyridge.com/
  ('Danbury Ridge', 'Sleipnir Block Pinot Noir', 'Essex, England', 'Pinot Noir', 'Red', 'red'),  -- https://www.danburyridge.com/
  ('Danbury Ridge', 'Solstice', 'Essex, England', NULL, 'Sparkling', 'white')  -- https://www.danburyridge.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FERNANDO DE CASTILLA (Jerez, Andalucía) ----
-- https://www.fernandodecastilla.com/en/wines
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Fernando de Castilla', 'Antique Amontillado', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Classic Amontillado', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Classic Cream', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Antique Fino', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Classic Fino', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Antique Oloroso', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Classic Oloroso', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Singular Oloroso', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Antique Palo Cortado', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Antique Pedro Ximénez', 'Jerez, Andalucía', 'Pedro Ximénez', 'Fortified', NULL),  -- upgrade https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Classic Pedro Ximénez', 'Jerez, Andalucía', 'Pedro Ximénez', 'Fortified', NULL),  -- https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Singular Pedro Ximénez', 'Jerez, Andalucía', 'Pedro Ximénez', 'Fortified', NULL),  -- https://www.fernandodecastilla.com/en/wines
  ('Fernando de Castilla', 'Classic Manzanilla', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL)  -- upgrade https://www.fernandodecastilla.com/en/wines
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LUSTAU (Jerez, Andalucía) ----
-- https://lustau.es/en/our-collection/almacenistas/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Lustau', 'Almacenista Fino del Puerto', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://lustau.es/en/our-collection/almacenistas/
  ('Lustau', 'Almacenista Amontillado del Puerto', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://lustau.es/en/our-collection/almacenistas/
  ('Lustau', 'Almacenista Oloroso Pata de Gallina', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://lustau.es/en/our-collection/almacenistas/
  ('Lustau', 'Almacenista Oloroso del Puerto', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://lustau.es/en/our-collection/almacenistas/
  ('Lustau', 'Almacenista Amontillado del Castillo', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- https://lustau.es/en/our-collection/almacenistas/
  ('Lustau', 'Almacenista Manzanilla Pasada de Sanlúcar', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- https://lustau.es/en/our-collection/almacenistas/
  ('Lustau', 'Almacenista Amontillado de Sanlúcar', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL)  -- https://lustau.es/en/our-collection/almacenistas/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BODEGAS TRADICIÓN (Jerez, Andalucía) ----
-- https://www.justerinis.com/fine-wines/spain/andalucia/bodegas-tradicion
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Bodegas Tradición', 'Fino', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.justerinis.com/fine-wines/spain/andalucia/bodegas-tradicion
  ('Bodegas Tradición', 'Amontillado VORS', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.justerinis.com/fine-wines/spain/andalucia/bodegas-tradicion
  ('Bodegas Tradición', 'Oloroso VORS', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.justerinis.com/fine-wines/spain/andalucia/bodegas-tradicion
  ('Bodegas Tradición', 'Palo Cortado VORS', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.justerinis.com/fine-wines/spain/andalucia/bodegas-tradicion
  ('Bodegas Tradición', 'Pedro Ximénez VOS', 'Jerez, Andalucía', 'Pedro Ximénez', 'Fortified', NULL),  -- https://www.justerinis.com/fine-wines/spain/andalucia/bodegas-tradicion
  ('Bodegas Tradición', 'Cream VOS', 'Jerez, Andalucía', NULL, 'Fortified', NULL)  -- https://www.justerinis.com/fine-wines/spain/andalucia/bodegas-tradicion
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VALDESPINO (Jerez, Andalucía) ----
-- https://www.libertywines.co.uk/our-producers/GVA07ES-valdespino-premium-collection
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Valdespino', 'Inocente Fino', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.libertywines.co.uk/our-producers/GVA07ES-valdespino-premium-collection
  ('Valdespino', 'Tío Diego Amontillado', 'Jerez, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.libertywines.co.uk/our-producers/GVA07ES-valdespino-premium-collection
  ('Valdespino', 'Deliciosa Manzanilla', 'Sanlúcar de Barrameda, Andalucía', NULL, 'Fortified', NULL),  -- upgrade https://www.libertywines.co.uk/our-producers/GVA07ES-valdespino-premium-collection
  ('Valdespino', 'Palo Cortado Single Cask', 'Jerez, Andalucía', NULL, 'Fortified', NULL)  -- https://www.libertywines.co.uk/our-producers/GVA07ES-valdespino-premium-collection
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE ZIND-HUMBRECHT (Alsace, France) ----
-- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Domaine Zind-Humbrecht', 'Pinot Noir Heimbourg', 'Alsace, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Zind', 'Alsace, France', NULL, 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Auxerrois Rotenberg', 'Alsace, France', 'Auxerrois', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Auxerrois Clos Windsbuhl', 'Alsace, France', 'Auxerrois', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Muscat Turckheim', 'Alsace, France', 'Muscat', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Riesling Turckheim', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Riesling Roche Granitique', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Riesling Roche Volcanique', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Riesling Clos Windsbuhl', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Riesling Grand Cru Hengst', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Sommerberg Riesling Grand Cru', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Riesling Grand Cru Wineck Schlossberg', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Riesling Grand Cru Rangen de Thann Clos Saint Urbain', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Pinot Gris Turckheim', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Pinot Gris Roche Calcaire', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Pinot Gris Roche Volcanique', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Pinot Gris Heimbourg', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Pinot Gris Clos Jebsal', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Pinot Gris Clos Windsbuhl', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Gewurztraminer Turckheim', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Gewurztraminer Roche Calcaire', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Gewurztraminer Clos Windsbuhl', 'Alsace, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Hengst Gewurztraminer Grand Cru', 'Alsace Grand Cru, France', 'Gewurztraminer', 'White', 'white'),  -- upgrade https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
  ('Domaine Zind-Humbrecht', 'Gewurztraminer Rangen de Thann Clos Saint-Urbain Grand Cru', 'Alsace Grand Cru, France', 'Gewurztraminer', 'White', 'white')  -- upgrade https://www.zindhumbrecht.fr/fr/3-nos-vins-d-alsace-en-bio-dynamie
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- JOSMEYER (Alsace, France) ----
-- https://www.domaine-josmeyer.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Josmeyer', 'Fleur de Lotus', 'Alsace, France', NULL, 'White', 'white'),  -- https://www.domaine-josmeyer.com/
  ('Josmeyer', 'Pinot Gris Le Fromenteau', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.domaine-josmeyer.com/
  ('Josmeyer', 'Riesling Le Dragon', 'Alsace, France', 'Riesling', 'White', 'white'),  -- https://www.domaine-josmeyer.com/
  ('Josmeyer', 'Riesling Grand Cru Brand', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.domaine-josmeyer.com/
  ('Josmeyer', 'Riesling Le Kottabe', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.domaine-josmeyer.com/
  ('Josmeyer', 'Pinot Noir', 'Alsace, France', 'Pinot Noir', 'Red', 'red')  -- https://www.domaine-josmeyer.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE WEINBACH (Alsace, France) ----
-- https://www.justerinis.com/fine-wines/france/alsace/domaine-weinbach
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_england_sherry_alsace.sql)'
from (values
  ('Domaine Weinbach', 'Pinot Blanc', 'Alsace, France', 'Pinot Blanc', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/france/alsace/domaine-weinbach
  ('Domaine Weinbach', 'Pinot Noir Clos des Capucins', 'Alsace, France', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/france/alsace/domaine-weinbach
  ('Domaine Weinbach', 'Riesling Clos des Capucins', 'Alsace, France', 'Riesling', 'White', 'white'),  -- upgrade https://www.justerinis.com/fine-wines/france/alsace/domaine-weinbach
  ('Domaine Weinbach', 'Pinot Gris Clos des Capucins', 'Alsace, France', 'Pinot Gris', 'White', 'white'),  -- upgrade https://www.justerinis.com/fine-wines/france/alsace/domaine-weinbach
  ('Domaine Weinbach', 'Riesling Grand Cru Schlossberg Cuvée Sainte Catherine', 'Alsace Grand Cru, France', 'Riesling', 'White', 'white')  -- upgrade https://www.justerinis.com/fine-wines/france/alsace/domaine-weinbach
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
