-- Champagne catalogue round 14, group 1 (missing cuvées only), 2026-12-11.
-- Never-invent rule: every row below is a cuvée named on a real producer / merchant / critic page.
-- Sources per house:
--   André Jacquart: https://www.champagne-andre-jacquart.com/ (cuvee_vertus-experience-extra-brut, cuvee_rose-experience-extra-brut),
--                   https://fr.gaultmillau.com/en/wineries/andre-jacquart
--   Armand de Brignac: https://armanddebrignac.com/wp-content/uploads/2016/11/Champagne-Armand-de-Brignac-Blanc-de-Noirs-Assemblage-Three.pdf,
--                   https://prnewswire.com/news-releases/champagne-armand-de-brignac-debuts-blanc-de-noirs-assemblage-three-300912474.html
--   Barons de Rothschild: https://www.champagne-bdr.com/wp-content/uploads/2023/03/Technical-sheet-BDR-EXTRA-BRUT.pdf
--   Bérêche & Fils: https://thefinestbubble.com/champagne-bereche-et-fils-millesime-extra-brut-une-champagne-2015-75cl,
--                   https://sf.flatiron-wines.com/products/bereche-et-fils-champagne-extra-brut-une-2015
--   Billecart-Salmon: https://www.champagne-billecart.fr/en/les-rendez-vous/meunier-extra-brut, .../pinot-noir-extra-brut,
--                   .../rdv-4-chardonnay-extra-brut, .../cinq-pinot-noir-extra-brut, .../rdv-6-chardonnay-extra-brut,
--                   .../rdv-7-meunier, .../rdv-8-meunier
--   Bollinger: https://www.champagne-bollinger.com/en/wine/pn-vz16, https://www.champagne-bollinger.com/en/wine/pn-tx20/,
--                   https://www.ocado.com/products/bollinger-pnvz19/570388011
--   Charles Heidsieck: https://charlesheidsieck.com/en/wines/soul-charles
--   Ayala, Champagne Le Mesnil, Delamotte, Deutz, Devaux: no missing cuvées found (ranges checked on
--                   champagne-ayala.fr, bbr.com/producer-8000-le-mesnil, champagne-delamotte.com, champagne-deutz.com, champagne-devaux.com).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on the producer site / merchant pages 2026-12-11 (supabase/seeds/champagne_fb_r14_g1.sql)'
from (values
  ('Champagne André Jacquart', 'Vertus Experience Premier Cru Blanc de Blancs Extra Brut', 'Vertus, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Champagne André Jacquart', 'Rosé Experience Extra Brut', 'Vertus, Côte des Blancs, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),
  ('Armand de Brignac', 'Blanc de Noirs Assemblage No. 3', 'Reims, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Barons de Rothschild', 'Extra Brut', 'Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),
  ('Bérêche & Fils', 'Une Champagne Extra Brut', 'Ludes, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Billecart-Salmon', 'Les Rendez-Vous N°1 Meunier Extra Brut', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Billecart-Salmon', 'Les Rendez-Vous N°2 Pinot Noir Extra Brut', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Billecart-Salmon', 'Les Rendez-Vous N°4 Chardonnay Extra Brut', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Billecart-Salmon', 'Les Rendez-Vous Cinq Pinot Noir Extra Brut', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Billecart-Salmon', 'Les Rendez-Vous N°6 Chardonnay Extra Brut', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Billecart-Salmon', 'Les Rendez-Vous N°7 Meunier', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Billecart-Salmon', 'Les Rendez-Vous N°8 Meunier', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Bollinger', 'PN VZ16', 'Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Bollinger', 'PN VZ19', 'Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Bollinger', 'PN TX20', 'Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Charles Heidsieck', 'The Soul of Charles', 'Reims, Montagne de Reims, Champagne, France', NULL, 'Sparkling', NULL)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
