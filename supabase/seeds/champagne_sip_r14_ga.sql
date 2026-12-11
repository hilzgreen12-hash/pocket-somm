-- SIP Champagnes growers, group A (round 14), 2026-12-11, owner request.
-- One row per cuvée: vintages, base years, disgorgements and edition numbers stripped from names.
-- Feed: https://sipchampagnes.com/products.json (vendor + title), product pages at https://sipchampagnes.com/products/<handle>.
-- Sources per producer:
--   Caillez Lemaire: sipchampagnes.com/products/caillez-lemaire-* ; https://fr.gaultmillau.com/en/wineries/caillez-lemaire
--   Alexis (Alexis Leconte, Troissy): sipchampagnes.com/products/champagne-alexis-* ; https://fr.gaultmillau.com/en/wineries/a-leconte ; https://www.bowlerwine.com/producer/alexis-leconte
--   Famille Delouvin: sipchampagnes.com/products/famille-delouvin-* ; https://fr.gaultmillau.com/en/wineries/delouvin-nowack
--   Goutorbe-Bouillot: sipchampagnes.com/products/goutorbe-bouillot-* + /products/clos-de-monnaies-2012 ; https://www.systembolaget.se/9040801 ; https://www.lapassionduvin.com/champagne/45385-champagne-goutorbe-bouillot-a-damery
--   Henriet-Bazin: sipchampagnes.com/products/henriet-bazin-* ; https://fr.gaultmillau.com/en/wineries/henriet-bazin
--   Herbert & Co.: sipchampagnes.com/products/herbert-co-* ; https://fr.gaultmillau.com/en/wineries/herbert---co
--   Didier Herbert (same Rilly-la-Montagne family; older label, sold by SIP): sipchampagnes.com/products/didier-herbert-* ; https://fr.gaultmillau.com/en/wineries/champagne-didier-herbert
--   Jean Velut: sipchampagnes.com/products/jean-velut-* ; https://fr.gaultmillau.com/en/wineries/jean-velut
--   Jean-Philippe Trousset: sipchampagnes.com/products/jean-philippe-trousset-meunier-extra-brut , /products/jean-phillippe-trousset-rose-extra-brut ; https://www.falstaff.com/en/wines/champagne-jean-philippe-trousset-champagne-trousset-terre-dhistoire-premier-cru-les-mesneux-brut-nv
--   Oudiette: sipchampagnes.com/products/oudiette-* ; https://thatcherswine.com/collections/oudiette ; https://www.idealwine.com/en/wine-prices/504680------Bottle-Champagne-Champagne-Blanc-de-Noirs-Extra-Brut-HSS-Les-Hautes-Sources-Souris-Oudiette-sparkling-white
--   Oudiette x Filles: sipchampagnes.com/products/oudiette-x-filles-* , /products/oudiette-et-filles-uni-terre ; https://www.xtrawine.com/products/oudiette-filles-champagne-uni-terre-extra-brut
--   Paul Clouet: sipchampagnes.com/products/paul-clouet-* ; https://fr.gaultmillau.com/en/wineries/paul-clouet
--   Perrine Fresne: sipchampagnes.com/products/perrine-fresne-* ; https://www.thewhiskyexchange.com/p/67172 ; https://hedonism.co.uk/product/perrine-fresne-sarmate
--   Pertois-Lebrun: sipchampagnes.com/products/pertois-lebrun-* ; https://fr.gaultmillau.com/en/wineries/pertois-lebrun
--   Pierre Legras: sipchampagnes.com/products/pierre-legras-* ; https://fr.gaultmillau.com/en/wineries/pierre-legras
--   Remy Lequeux-Mercier: sipchampagnes.com/products/remy-lequeux-mercier-* ; https://bottleofitaly.com/en/cantine/lequeuxmercier
--   William Saintot: sipchampagnes.com/products/william-saintot-* , /products/tortelue ; https://fr.gaultmillau.com/en/wineries/william-saintot
--   Tom Gauditiabois: sipchampagnes.com/products/tom-gauditiabois-e03 ; https://bottleofitaly.com/en/cantine/tom-gauditiabois ; https://leonandsonwine.com/products/2020-tom-gauditiabois-exploration-8-brut-nature-champagne-france
-- Grape left NULL where the pages disagree or don't state it (e.g. Goutorbe-Bouillot Rétrospective has two different blends; Oudiette x Filles Composition 50/50 Chardonnay with Meunier vs Pinot Noir).

-- Caillez Lemaire
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Gault&Millau (fr.gaultmillau.com/en/wineries/caillez-lemaire) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Caillez Lemaire', 'Jadis', 'Damery, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Caillez Lemaire', 'Pur Meunier', 'Damery, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Caillez Lemaire', 'Éclats', 'Damery, Vallée de la Marne, Champagne, France', 'Chardonnay/Meunier/Pinot Noir', 'Sparkling', 'white'),
  ('Caillez Lemaire', 'Chardonnay de la Vallée', 'Damery, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Caillez Lemaire', 'Reflets', 'Damery, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Caillez Lemaire', 'Tendres Reflets', 'Damery, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Caillez Lemaire', 'Rosé', 'Damery, Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir', 'Sparkling', 'rosé')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Alexis
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages, Gault&Millau (wineries/a-leconte) and Bowler Wine importer page 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Alexis', 'Totem', 'Troissy, Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Alexis', 'La Terre Mère', 'Troissy, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Alexis', 'Arietis', 'Troissy, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Alexis', 'Ageius', 'Troissy, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Alexis', 'Achillea', 'Troissy, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Alexis', 'Aria', 'Troissy, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Alexis', 'Les Coteaux d''Onésime', 'Troissy, Vallée de la Marne, Champagne, France', 'Meunier', 'Red', 'red')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Famille Delouvin
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Gault&Millau (wineries/delouvin-nowack) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Famille Delouvin', 'Fauve', 'Vandières, Vallée de la Marne, Champagne, France', 'Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Famille Delouvin', 'Fauve Obsidienne', 'Vandières, Vallée de la Marne, Champagne, France', 'Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Famille Delouvin', 'Semper Fidelis', 'Vandières, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Famille Delouvin', 'Meunier Perpétuel', 'Vandières, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Famille Delouvin', 'Sauvage', 'Vandières, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Famille Delouvin', 'Bis Repetita', 'Vandières, Vallée de la Marne, Champagne, France', 'Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Famille Delouvin', 'Les Chaillets', 'Vandières, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Famille Delouvin', 'L''Arpent Rouge', 'Vandières, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Famille Delouvin', 'La Blême', 'Vandières, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Goutorbe-Bouillot
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages, Systembolaget and La Passion du Vin (Champ de Craie) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Goutorbe-Bouillot', 'Reflets de Rivière', 'Damery, Vallée de la Marne, Champagne, France', 'Meunier/Chardonnay/Pinot Noir', 'Sparkling', 'white'),
  ('Goutorbe-Bouillot', 'Clos de Monnaies', 'Damery, Vallée de la Marne, Champagne, France', 'Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Goutorbe-Bouillot', 'Noir Coteaux', 'Damery, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Goutorbe-Bouillot', 'Rétrospective', 'Damery, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Goutorbe-Bouillot', 'Champ de Craie', 'Damery, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Henriet-Bazin
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Gault&Millau (wineries/henriet-bazin) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Henriet-Bazin', 'Blanc de Blancs', 'Villers-Marmery, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Henriet-Bazin', 'Gaston & Louise', 'Villers-Marmery, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Henriet-Bazin', 'Arsène', 'Villers-Marmery, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Henriet-Bazin', 'Cuvée Marie-Amélie', 'Villers-Marmery, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Henriet-Bazin', 'Sélection de Parcelles', 'Villers-Marmery, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),
  ('Henriet-Bazin', 'Blanc de Noirs', 'Villers-Marmery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Henriet-Bazin', 'Blanc de Noirs Pinot Meunier', 'Villers-Marmery, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Henriet-Bazin', 'Millésime Carte Or', 'Villers-Marmery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Henriet-Bazin', 'Rosé', 'Villers-Marmery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Herbert & Co.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Gault&Millau (wineries/herbert---co) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Herbert & Co.', '1000% Chardonnay', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Herbert & Co.', '1000% Pinot Noir', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Herbert & Co.', '1000% Meunier', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Herbert & Co.', 'Cuve X', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Herbert & Co.', 'Ultrablue', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),
  ('Herbert & Co.', 'Cuve 4', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Didier Herbert
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Gault&Millau (wineries/champagne-didier-herbert) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Didier Herbert', 'Les Coutures', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Didier Herbert', 'Grand Cru Pinot Noir', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Didier Herbert', 'Pinot Noir', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Didier Herbert', 'Meunier', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Didier Herbert', 'Cuve 4', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Didier Herbert', 'Grande Réserve', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Didier Herbert', 'Rosé', 'Rilly-la-Montagne, Montagne de Reims, Champagne, France', 'Meunier/Pinot Noir', 'Sparkling', 'rosé')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Jean Velut
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Gault&Millau (wineries/jean-velut) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Jean Velut', 'Lumière et Craie', 'Montgueux, Aube, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jean Velut', 'Témoignage', 'Montgueux, Aube, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jean Velut', 'L''Oubliée', 'Montgueux, Aube, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jean Velut', 'Patience', 'Montgueux, Aube, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jean Velut', 'Premier Temps', 'Montgueux, Aube, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),
  ('Jean Velut', 'Noir de Craie', 'Montgueux, Aube, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Jean Velut', 'Rosé', 'Montgueux, Aube, Champagne, France', NULL, 'Sparkling', 'rosé')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Jean-Philippe Trousset
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Falstaff (Terre d''Histoire) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Jean-Philippe Trousset', 'Meunier Extra Brut', 'Les Mesneux, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Jean-Philippe Trousset', 'Rosé Extra Brut', 'Les Mesneux, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'rosé'),
  ('Jean-Philippe Trousset', 'Terre d''Histoire', 'Les Mesneux, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Oudiette
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages, Thatcher''s Wine and iDealwine 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Oudiette', 'Les Gras d''Huile', 'Beaunay, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Oudiette', 'Les Caourdets', 'Beaunay, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Oudiette', 'Les Bas Vigny', 'Beaunay, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Oudiette', 'Les Hautes Sources Souris', 'Beaunay, Côte des Blancs, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Oudiette', 'Rosé d''Infusion', 'Beaunay, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'rosé')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Oudiette x Filles
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages, Xtrawine and Vins et Millésimes 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Oudiette x Filles', 'Uni Terre', 'Beaunay, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Oudiette x Filles', 'Composition', 'Beaunay, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Oudiette x Filles', 'Les Sablonnières', 'Beaunay, Côte des Blancs, Champagne, France', 'Pinot Noir', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Paul Clouet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Gault&Millau (wineries/paul-clouet) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Paul Clouet', 'Sélection Grande Réserve', 'Bouzy, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Paul Clouet', 'Prestige', 'Bouzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Paul Clouet', 'Bouzy MV', 'Bouzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Paul Clouet', 'Bouzy Vintage', 'Bouzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Paul Clouet', 'Les Chantereines', 'Bouzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  ('Paul Clouet', 'Bouzy Rouge', 'Bouzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Perrine Fresne
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages, The Whisky Exchange and Hedonism 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Perrine Fresne', 'Sarmate', 'Sermiers, Montagne de Reims, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Perrine Fresne', 'Sarmate Perpétuelle', 'Sermiers, Montagne de Reims, Champagne, France', 'Meunier/Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Perrine Fresne', 'Les Basses Croix Blanc de Meunier', 'Sermiers, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Perrine Fresne', 'Les Noues Rosé de Sermiers', 'Sermiers, Montagne de Reims, Champagne, France', 'Meunier/Chardonnay', 'Sparkling', 'rosé'),
  ('Perrine Fresne', 'Les Noues Rosé de Saignée', 'Sermiers, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'rosé'),
  ('Perrine Fresne', 'Le Mahomet Rosé de Saignée', 'Sermiers, Montagne de Reims, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'rosé')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Pertois-Lebrun
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Gault&Millau (wineries/pertois-lebrun) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Pertois-Lebrun', 'L''Extravertie', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pertois-Lebrun', 'L''Ambitieuse', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pertois-Lebrun', 'L''Égoïste', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pertois-Lebrun', 'Derrière le Mont Aigu', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pertois-Lebrun', 'Le Fond du Bateau', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pertois-Lebrun', 'Les Chétillons', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pertois-Lebrun', 'Millésime', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pertois-Lebrun', 'Exaltation', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pertois-Lebrun', 'Instant Brut', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pertois-Lebrun', 'Nuances', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Pierre Legras
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Gault&Millau (wineries/pierre-legras) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Pierre Legras', 'Coste Beert', 'Chouilly, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Legras', 'Monographie', 'Chouilly, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Legras', 'Idée de Voyage', 'Chouilly, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Legras', 'Millésime', 'Chouilly, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Legras', 'Orior', 'Chouilly, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Remy Lequeux-Mercier
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Bottle of Italy 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Remy Lequeux-Mercier', 'Millésime', 'Passy-sur-Marne, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Remy Lequeux-Mercier', 'G4.2', 'Passy-sur-Marne, Vallée de la Marne, Champagne, France', 'Meunier/Pinot Noir', 'Sparkling', 'white'),
  ('Remy Lequeux-Mercier', 'Les Heurtebises', 'Passy-sur-Marne, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- William Saintot
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages and Gault&Millau (wineries/william-saintot) 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('William Saintot', 'Prestige', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('William Saintot', 'Blanc de Blancs', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('William Saintot', 'Blanc de Noirs', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('William Saintot', 'Tortelue', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('William Saintot', 'Meunier de mes Grand-Pères', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('William Saintot', 'La Roseraie', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'rosé'),
  ('William Saintot', 'Millésime', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('William Saintot', 'Trilogie', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('William Saintot', 'Séduction', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Tom Gauditiabois
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product page, Bottle of Italy and Leon & Son 2026-12-11 (supabase/seeds/champagne_sip_r14_ga.sql)'
from (values
  ('Tom Gauditiabois', 'Exploration', 'Chézy-sur-Marne, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
