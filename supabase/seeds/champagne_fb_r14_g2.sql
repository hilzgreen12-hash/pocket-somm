-- Champagne catalogue round 14, group 2 (The Finest Bubble brand sweep), 2026-12-11.
-- Only cuvées confirmed on a real page; one row per cuvée (not per vintage/disgorgement).
-- Houses with no missing cuvées (no rows here): Egly-Ouriet, Eric Rodez, Ruinart.
-- Sources per house:
--   Dhondt-Grellet: https://thefinestbubble.com/champagne/brands/champagne-dhondt-grellet
--                   https://grandcruselections.com/champagne-dhondt-grellet-new
--                   https://fr.gaultmillau.com/fr/wineries/dhondt-grellet/prestige-du-moulin-bsa
--   Dom Pérignon:   https://www.idealwine.com/uk/wine-prices/115344-1993-Bottle-Champagne-Moet-Chandon-Dom-Perignon-Oenotheque-Sparkling-Rose.jsp
--   Ruinart:        https://www.ruinart.com/ (range checked, nothing missing)
--   Alexandre Bonnet: https://www.alexandrebonnet.com/les-vins-du-domaine ; https://fr.gaultmillau.com/en/wineries/alexandre-bonnet
--   Drappier:       https://www.champagne-drappier.com/fr/les-cuvees-drappier/ ; https://www.champagne-drappier.com/fr/les-ephemeres/
--                   https://fr.gaultmillau.com/en/wineries/drappier
--   Egly-Ouriet:    https://thefinestbubble.com/champagne/brands/champagne-egly-ouriet (range checked, nothing missing)
--   Eric Rodez:     https://www.champagne-rodez.com/notre-production/ (range checked, nothing missing)
--   Gosset:         https://www.champagne-gosset.com/nos-vins-de-champagne/
--                   https://fr.gaultmillau.com/fr/wineries/gosset/12-ans-de-cave-a-minima-bsa
--                   https://www.bbr.com/products-39080-champagne-gosset-15-ans-de-cave-brut
--                   https://fr.gaultmillau.com/fr/wineries/gosset/extra-brut-bsa-gosset
--                   https://www.wine.com/product/gosset-grand-blanc-de-noirs-extra-brut/135960
--   Henri Giraud:   https://thefinestbubble.com/champagne/brands/champagne-henri-giraud
--                   https://www.thewhiskyexchange.com/P-30489.aspx (Code Noir)
--                   https://harveynichols.com/henri-giraud/dame-jane-rose-champagne-nv-858047-na-77485
--   Henriot:        https://www.champagne-henriot.com/ ; https://fr.gaultmillau.com/en/wineries/henriot
--   Jacques Lassaigne: https://www.idealwine.com/uk/domain/2328-Jacques-Lassaigne.jsp
--   Jacques Selosse: https://fr.gaultmillau.com/fr/wineries/jacques-selosse ; https://www.rarewineco.com/trade/selosse-champagne/

-- Dhondt-Grellet
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on The Finest Bubble and Gault&Millau 2026-12-11 (supabase/seeds/champagne_fb_r14_g2.sql)'
from (values
  ('Dhondt-Grellet', 'Dans un Premier Temps', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Dhondt-Grellet', 'Prestige du Moulin', 'Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Dom Pérignon
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Former name of P2 Rosé (pre-2014 releases), confirmed on iDealwine/Vinous 2026-12-11 (supabase/seeds/champagne_fb_r14_g2.sql)'
from (values
  ('Dom Pérignon', 'Rosé Oenothèque', 'Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Alexandre Bonnet (Les Riceys)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on alexandrebonnet.com and Gault&Millau 2026-12-11 (supabase/seeds/champagne_fb_r14_g2.sql)'
from (values
  ('Alexandre Bonnet', 'Rosé', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  ('Alexandre Bonnet', 'Blanc de Noirs Les Vignes Blanches', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Alexandre Bonnet', 'Blanc de Noirs Hardy', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Alexandre Bonnet', 'Blanc de Noirs La Forêt', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Alexandre Bonnet', 'Les Contrées Rosé de Macération', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  ('Alexandre Bonnet', 'Les Contrées 7 Cépages', 'Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir/Meunier/Chardonnay/Pinot Blanc/Pinot Gris/Arbane/Petit Meslier', 'Sparkling', 'white'),
  ('Alexandre Bonnet', 'Rosé des Riceys La Forêt', 'Rosé des Riceys, Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Rosé', 'rosé'),
  ('Alexandre Bonnet', 'Coteaux Champenois Rouge', 'Coteaux Champenois, Les Riceys, Côte des Bar, Champagne, France', 'Pinot Noir', 'Red', 'red'),
  ('Alexandre Bonnet', 'Coteaux Champenois Blanc', 'Coteaux Champenois, Les Riceys, Côte des Bar, Champagne, France', NULL, 'White', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Drappier (limited "Éphémères" and library releases)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Drappier Éphémères / Oenothèque releases, confirmed on champagne-drappier.com and Gault&Millau 2026-12-11 (supabase/seeds/champagne_fb_r14_g2.sql)'
from (values
  ('Drappier', 'Père Pinot', 'Urville, Côte des Bar, Champagne, France', NULL, 'Sparkling', NULL),
  ('Drappier', 'Trop m''en Faut !', 'Urville, Côte des Bar, Champagne, France', NULL, 'Sparkling', NULL),
  ('Drappier', 'Immersion Brut Nature', 'Urville, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Drappier', 'Immersion Carte d''Or', 'Urville, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Drappier', 'Perpétuité Coteaux Champenois Blanc', 'Coteaux Champenois, Urville, Côte des Bar, Champagne, France', NULL, 'White', 'white'),
  ('Drappier', 'Permission Coteaux Champenois Rouge', 'Coteaux Champenois, Urville, Côte des Bar, Champagne, France', NULL, 'Red', 'red'),
  ('Drappier', 'Réserve de l''Oenothèque', 'Urville, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Gosset (Aÿ house; not the grower Gosset-Brabant)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Gosset range, confirmed on Gault&Millau, Berry Bros and Wine.com 2026-12-11 (supabase/seeds/champagne_fb_r14_g2.sql)'
from (values
  ('Gosset', '12 Ans de Cave a Minima', 'Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Gosset', '15 Ans de Cave a Minima', 'Aÿ, Vallée de la Marne, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),
  ('Gosset', 'Extra Brut', 'Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Gosset', 'Grand Blanc de Noirs', 'Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Henri Giraud
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Henri Giraud range, confirmed on The Whisky Exchange and Harvey Nichols 2026-12-11 (supabase/seeds/champagne_fb_r14_g2.sql)'
from (values
  ('Henri Giraud', 'Code Noir', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Henri Giraud', 'Dame-Jane Rosé', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'rosé')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Henriot
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Past Henriot cuvée (bicentenary release), confirmed on Gault&Millau 2026-12-11 (supabase/seeds/champagne_fb_r14_g2.sql)'
from (values
  ('Henriot', 'Cuvée du Bicentenaire', 'Reims, Champagne, France', NULL, 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Jacques Lassaigne (Montgueux)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Lassaigne cuvées, confirmed on iDealwine producer listing 2026-12-11 (supabase/seeds/champagne_fb_r14_g2.sql)'
from (values
  ('Jacques Lassaigne', 'Grain de Beauté', 'Montgueux, Côte des Bar, Champagne, France', NULL, 'Sparkling', NULL),
  ('Jacques Lassaigne', 'Bésame Mucho', 'Montgueux, Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jacques Lassaigne', 'Les Papilles Insolites', 'Montgueux, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Jacques Lassaigne', 'Coteaux Champenois Haut Revers du Chutat', 'Coteaux Champenois, Montgueux, Champagne, France', NULL, NULL, NULL),
  ('Jacques Lassaigne', 'Coteaux Champenois Chères Vignes', 'Coteaux Champenois, Montgueux, Champagne, France', NULL, NULL, NULL)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Jacques Selosse: canonical names for the three Lieux-Dits not yet held under "Lieux-Dits <name>"
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Selosse Lieux-Dits (canonical name), confirmed on Gault&Millau and Rare Wine Co 2026-12-11 (supabase/seeds/champagne_fb_r14_g2.sql)'
from (values
  ('Jacques Selosse', 'Lieux-Dits Sous le Mont', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Lieux-Dits Les Chantereines', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Lieux-Dits Chemin de Châlons', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
