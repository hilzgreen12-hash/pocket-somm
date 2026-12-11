-- Champagne catalogue round 14, group 4 (missing cuvées only), 2026-12-11.
-- Houses reviewed: Perrier-Jouët, Philipponnat, Pierre Gimonnet & Fils, Pierre Péters, Piper-Heidsieck,
-- Pol Roger, Pommery, Salon, Suenen, Taittinger, Ulysse Collin, Veuve Clicquot, Vilmart & Cie.
-- Houses with no missing cuvées: Perrier-Jouët, Salon, Ulysse Collin, Veuve Clicquot, Vilmart & Cie.
-- Sources per house:
--   Philipponnat: https://www.philipponnat.com/en/our-wines/ ;
--     https://www.idealwine.com/en/buy-a-wine/2521526-1-bottle-Coteaux-Champenois-Mareuil-Philipponnat-2022-Red ;
--     https://www.frw.co.uk/editorial/Clos-Des-Goisses (L.V. late-disgorged Clos des Goisses)
--   Pierre Gimonnet & Fils: https://www.champagne-gimonnet.com/cuvees/ ;
--     https://www.skurnik.com/sku/champagne-brut-paradoxe-p-gimonnet-et-fils-2-3-3
--   Pierre Péters: https://www.champagne-peters.com/fr/cuvees ;
--     https://www.bbr.com/products-11221-champagne-pierre-peters-rose-d-albane
--   Piper-Heidsieck: https://www.piper-heidsieck.com/en/wine/coteaux-champenois/
--   Pol Roger: https://www.polroger.com/en/champagnes/ (Édition Vinothèque range)
--   Pommery: https://www.champagnepommery.com/ ; https://www.wine.com/product/pommery-brut-rose/1772 ;
--     https://www.falstaff.com/en/wines/champagne-pommery-pommery-springtime-rose-brut ;
--     https://tastingbook.com/wine/pommery/wintertime_nv10
--   Suenen: https://www.bibendum.com.au/pages/suenen ;
--     https://www.bibendum.com.au/collections/suenen/products/champagne-suenen-montigny-sur-vesle-la-grande-vigne-meunier-2017-disg-jun-23
--   Taittinger: https://www.taittinger.com/en/champagnes ;
--     https://www.tannico.it/en/champagne-brut-collection-1998-taittinger.html
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), n
from (values
  ('Philipponnat', 'Coteaux Champenois Mareuil Rouge', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Red', 'red', 'Champagne round 14 g4, confirmed 2026-12-11 via idealwine.com / loegismose.dk listings (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Philipponnat', 'Clos des Goisses L.V.', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Champagne round 14 g4, confirmed 2026-12-11 via frw.co.uk Clos des Goisses editorial + Decanter (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Pierre Gimonnet & Fils', 'Paradoxe 1er Cru Brut', 'Cuis Premier Cru, Côte des Blancs, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Champagne round 14 g4, confirmed 2026-12-11 via skurnik.com (US importer) (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Pierre Péters', 'Rosé for Albane', 'Le Mesnil-sur-Oger Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay/Meunier', 'Sparkling', 'rosé', 'Champagne round 14 g4, confirmed 2026-12-11 via bbr.com + flatiron-wines.com (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Piper-Heidsieck', 'Hors-Série Coteaux Champenois Aÿ', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'White', 'white', 'Champagne round 14 g4, confirmed 2026-12-11 on piper-heidsieck.com/en/wine/coteaux-champenois (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Piper-Heidsieck', 'Hors-Série Coteaux Champenois Ambonnay', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'White', 'white', 'Champagne round 14 g4, confirmed 2026-12-11 on piper-heidsieck.com/en/wine/coteaux-champenois (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Pol Roger', 'Rosé Vintage Vinothèque', 'Épernay, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé', 'Champagne round 14 g4, confirmed 2026-12-11 on polroger.com/en/champagnes (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Pol Roger', 'Blanc de Blancs Vintage Vinothèque', 'Épernay, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Champagne round 14 g4, confirmed 2026-12-11 on polroger.com/en/champagnes (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Pol Roger', 'Cuvée Sir Winston Churchill Vinothèque', 'Épernay, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white', 'Champagne round 14 g4, confirmed 2026-12-11 on polroger.com/en/champagnes (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Pommery', 'Brut Rosé Royal', 'Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'rosé', 'Champagne round 14 g4, confirmed 2026-12-11 via wine.com listing (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Pommery', 'Springtime Rosé', 'Reims, Champagne, France', NULL, 'Sparkling', 'rosé', 'Champagne round 14 g4, confirmed 2026-12-11 via falstaff.com + tastingbook.com (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Pommery', 'Wintertime Blanc de Noirs', 'Reims, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white', 'Champagne round 14 g4, confirmed 2026-12-11 via tastingbook.com + enviedechamp.com (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Suenen', 'Le Mont Aigu', 'Chouilly Grand Cru, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white', 'Champagne round 14 g4, confirmed 2026-12-11 via bibendum.com.au (importer) + lapassionduvin.com (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Suenen', 'La Grande Vigne', 'Montigny-sur-Vesle, Massif de Saint-Thierry, Champagne, France', 'Meunier', 'Sparkling', 'white', 'Champagne round 14 g4, confirmed 2026-12-11 via bibendum.com.au (importer) + vinmonopolet.no (supabase/seeds/champagne_fb_r14_g4.sql)'),
  ('Taittinger', 'Collection', 'Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white', 'Champagne round 14 g4, confirmed 2026-12-11 via tannico.it + resident.com (artist-label vintage series) (supabase/seeds/champagne_fb_r14_g4.sql)')
) as v(p, w, r, g, s, c, n)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
