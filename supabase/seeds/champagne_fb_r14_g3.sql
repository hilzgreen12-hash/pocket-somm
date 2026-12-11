-- Champagne catalogue round 14, group 3 (The Finest Bubble house list), 2026-12-11.
-- Houses: Jacquesson, Jérôme Prévost, Krug, Lanson, Laurent-Perrier, Leclerc Briant, Louis Roederer,
-- Marguet, Moët & Chandon, Nicolas Maillart, Palmer & Co, Penet-Chardonnet. Missing cuvées only; one row per cuvée.
-- No additions needed (range already complete in catalogue): Jérôme Prévost, Laurent-Perrier, Leclerc Briant, Nicolas Maillart.
-- Sources:
--   Jacquesson: https://champagnejacquesson.com/en/manifeste-des-700 ; https://champagnejacquesson.com/en/oenotheque/2025 ;
--     https://champagnejacquesson.com/wp-content/uploads/2026/04/JACQUESSON-PROGRAMME-2026-EN-final.pdf (749, 744 DT) ;
--     https://closdesmillesimes.com/30520-clos-des-millesimes-champagne-jacquesson---cuvee-n--741-dt-degorgement-tardif.html
--   Jérôme Prévost: https://www.frw.co.uk/product/612ec2800100000000010f97/nv-jerome-prevost-la-closerie-fac-simile-rose-jerome-prevost
--   Krug: https://www.krug.com/en-gb/champagne/krug-clos-dambonnay-rose-2008
--   Lanson: https://lanson.com/en/ (range menu) ; https://lanson.com/en/products/le-black-reserve
--   Laurent-Perrier: https://www.laurent-perrier.com/en/
--   Leclerc Briant: https://www.leclercbriant.fr/en/vins
--   Louis Roederer: https://www.louis-roederer.com/en/wines ; https://louis-roederer.com/en/collection245 ;
--     https://www.louis-roederer.com/en/vintage-late-release ; https://www.millesima-usa.com/champagne-louis-roederer-collection-248-0000.html
--   Marguet: https://champagne-marguet.fr/en/champagne/ ; https://champagne-marguet.fr/en/champagne/sapience-oenotheque/
--   Moët & Chandon: https://www.moet.com/en-gb ; https://www.falstaff.com/en/news/moet-chandon-debuts-reserve-imperiale-in-the-uk
--   Nicolas Maillart: https://champagne-maillart.fr/en/
--   Palmer & Co: https://thefinestbubble.com/champagne/brands/champagne-palmer+%26+co
--   Penet-Chardonnet / Alexandre Penet: https://www.bbr.com/producer-938-champagne-penet-chardonnet ;
--     https://www.avenuedesvins.fr/en/shop/la-maison-penet ; https://fr.gaultmillau.com/en/wineries/alexandre-penet/premier-cru-rose-bsa ;
--     https://fr.gaultmillau.com/fr/wineries/alexandre-penet/grand-cru-brut-nature-bsa ; https://fr.gaultmillau.com/en/wineries/penet-chardonnet/terroiressence-rose-bsa

-- Jacquesson
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on Jacquesson site 2026 programme (champagnejacquesson.com 2026 range PDF) + Clos des Millésimes 2026-12-11 (supabase/seeds/champagne_fb_r14_g3.sql)'
from (values
  ('Jacquesson', 'Cuvée 749', 'Dizy, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Jacquesson', 'Cuvée 744 Dégorgement Tardif', 'Dizy, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Jacquesson', 'Cuvée 741 Dégorgement Tardif', 'Dizy, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Krug
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on krug.com (Krug Clos d''Ambonnay Rosé 2008 page) 2026-12-11 (supabase/seeds/champagne_fb_r14_g3.sql)'
from (values
  ('Krug', 'Clos d''Ambonnay Rosé', 'Ambonnay, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Lanson
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on lanson.com (Le Black Réserve product page) 2026-12-11 (supabase/seeds/champagne_fb_r14_g3.sql)'
from (values
  ('Lanson', 'Le Black Réserve', 'Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Louis Roederer
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on louis-roederer.com (Collection 245, Vintage/Rosé/Cristal Late Release pages) + Millesima (Collection 248) 2026-12-11 (supabase/seeds/champagne_fb_r14_g3.sql)'
from (values
  ('Louis Roederer', 'Collection 245', 'Reims, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Louis Roederer', 'Collection 248', 'Reims, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Louis Roederer', 'Vintage Late Release', 'Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Louis Roederer', 'Rosé Late Release', 'Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),
  ('Louis Roederer', 'Cristal Late Release', 'Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Marguet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on champagne-marguet.fr (Sapience Oenothèque page) 2026-12-11 (supabase/seeds/champagne_fb_r14_g3.sql)'
from (values
  ('Marguet', 'Sapience Oenothèque Premier Cru', 'Ambonnay, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Moët & Chandon
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on Falstaff + The Drinks Business (Réserve Impériale UK launch, 2022) 2026-12-11 (supabase/seeds/champagne_fb_r14_g3.sql)'
from (values
  ('Moët & Chandon', 'Réserve Impériale', 'Épernay, Champagne, France', 'Pinot Noir/Meunier/Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Palmer & Co
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on The Finest Bubble Palmer & Co brand page (Collection Vintage / Collection Blanc de Blancs) 2026-12-11 (supabase/seeds/champagne_fb_r14_g3.sql)'
from (values
  ('Palmer & Co.', 'Collection Vintage', 'Reims, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Palmer & Co.', 'Collection Blanc de Blancs', 'Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Penet-Chardonnet / Alexandre Penet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on Berry Bros & Rudd producer page, Avenue des Vins (La Maison Penet), Gault&Millau 2026-12-11 (supabase/seeds/champagne_fb_r14_g3.sql)'
from (values
  ('Penet-Chardonnet', 'Terroir & Sens Blanc de Blancs Grand Cru', 'Verzy, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Penet-Chardonnet', 'Terroir & Sens Rosé Grand Cru', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),
  ('Penet-Chardonnet', 'TerroirEscence Grand Cru', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Penet-Chardonnet', 'TerroirEscence Rosé Grand Cru', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),
  ('Penet-Chardonnet', 'Hypothesis Grand Cru Extra Brut', 'Verzy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Alexandre Penet', 'Extra Brut', 'Verzy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Alexandre Penet', 'Premier Cru Rosé Extra Brut', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir/Meunier/Chardonnay', 'Sparkling', 'rosé'),
  ('Alexandre Penet', 'Grand Cru Blanc de Noirs Brut Nature', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Alexandre Penet', 'Premier Cru Blanc de Blancs Extra Brut', 'Verzy, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Alexandre Penet', 'Millésime Extra Brut', 'Verzy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
