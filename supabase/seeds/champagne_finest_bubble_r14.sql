-- Champagne grower/house ranges (round 14, The Finest Bubble producers), 2026-12-11, owner request.
-- One row per cuvée (no vintages, editions, base years or disgorgement numbers in names).
-- Sources per producer:
--   Carbon: https://www.champagnecarbon.com/ (own shop: Brut, Rosé, Blanc de Blancs Grand Cru, Blanc de Noirs, ƎB.01, ƎB.02 Chiron 300+, Bolide);
--           https://thefinestbubble.com/champagne/brands/champagne-carbon
--   Girard-Bonnet: https://thefinestbubble.com/champagne/brands/champagne-girard-bonnet;
--           https://closcachet.com.au/blogs/news/champagne-girard-bonnet-new-cuvees (importer);
--           https://www.skurnik.com/sku/mon-village-blanc-de-blancs-grand-cru-extra-brut-champagne-girard-bonnet;
--           https://www.skurnik.com/sku/caferlane-blanc-de-blancs-grand-cru-extra-brut-champagne-girard-bonnet/;
--           https://www.skurnik.com/sku/les-mussettes-blanc-de-blancs-grand-cru-extra-brut-champagne-girard-bonnet-4/;
--           https://www.saratogawine.com/product/girard-bonnet-champagne-extra-brut-blanc-de-blancs-grand-cru-a-deux-pas-nv-750ml
--   Yann Alexandre: https://thefinestbubble.com/champagne/brands/champagne-yann+alexandre;
--           https://fr.gaultmillau.com/wineries/yann-alexandre (no producer site found)
--   Domaine La Borderie: https://thefinestbubble.com/champagne/brands/champagne-domaine+la+borderie;
--           https://fr.gaultmillau.com/en/wineries/domaine-la-borderie
--   Charles Dufour: https://fr.gaultmillau.com/en/wineries/charles-dufour;
--           https://www.lebendigeweine.de/en/charles-dufour/ (Vin de Comptoir Blanc, Coteaux Champenois);
--           https://leonandsonwine.com/collections/french-wine/products/nv-charles-dufour-bulles-de-comptoir-13-extra-brut-champagne-france
--           (not stocked by The Finest Bubble)
--   Rare Champagne: https://www.rare-champagne.com/millesimes ; https://thefinestbubble.com/champagne/brands/champagne-champagne+rare
--   Fleur de Miraval: https://thefinestbubble.com/champagne/brands/champagne-fleur+de+miraval;
--           https://www.bbr.com/products-10008127518-champagne-fleur-de-miraval-rose-extra-brut;
--           https://www.decanter.com/wine-news/brad-pitt-launches-a-champagne-cuvee-named-petite-fleur-512935
--   Minière F&R: https://www.grandcruselections.com/champagne-miniere-new (US importer);
--           https://thefinestbubble.com/champagne/brands/champagne-miniere
--   Telmont: https://www.champagne-telmont.com (own site: Réserve Brut, Réserve Rosé, Réserve de la Terre (+ Rosé),
--           Blanc de Blancs, Blanc de Noirs, Confidential Cuvée, Vinothèque); https://thefinestbubble.com/champagne/brands/champagne-champagne+telmont
--   Vazart-Coquart: https://thefinestbubble.com/champagne/brands/champagne-vazart-coquart;
--           https://fr.gaultmillau.com/en/wineries/vazart-coquart
--   Roger Coulon: https://www.premiumgrandscrus.com/en/343_champagne-roger-coulon;
--           https://sur-la-pointe.com/blog/2025/03/05/portrait-champagne-roger-coulon/;
--           https://thefinestbubble.com/champagne/brands/champagne-roger+coulon
--   Roses de Jeanne (Cédric Bouchard): https://www.polanerselections.com/?p=24887 (US importer);
--           https://thefinestbubble.com/champagne/brands/champagne-cedric+bouchard
--   Pascal Agrapart: https://www.polanerselections.com/?p=24819 (US importer, full range);
--           https://thefinestbubble.com/champagne/brands/champagne-pascal+agrapart;
--           https://www.frw.co.uk/editorial/champagne-agrapart-pioneer-of-terroir-expression
-- Left out (not confirmed as current named cuvées): Rare Le Secret / Le Contraste / Les Jardins (one-off editions),
-- Telmont lieux-dits (not named), Vazart-Coquart 82/xx and Le Millésime 1990, La Borderie Les Devoix (colour/style unclear),
-- Yann Alexandre Le Vignoble / Millésimé, Charles Dufour #Rosexpress, Roses de Jeanne Côte de Béchalin.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on producer sites / The Finest Bubble / importer pages 2026-12-11 (sources per producer in supabase/seeds/champagne_finest_bubble_r14.sql)'
from (values
  -- Carbon
  ('Carbon', 'Brut', 'Champagne, France', 'Chardonnay/Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Carbon', 'Rosé', 'Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Carbon', 'Blanc de Blancs Grand Cru', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Carbon', 'Blanc de Noirs', 'Champagne, France', NULL, 'Sparkling', 'white'),
  ('Carbon', 'EB.01', 'Champagne, France', NULL, 'Sparkling', NULL),
  ('Carbon', 'EB.02 Chiron 300+', 'Champagne, France', NULL, 'Sparkling', NULL),
  ('Carbon', 'Bolide', 'Champagne, France', NULL, 'Sparkling', NULL),
  -- Girard-Bonnet
  ('Girard-Bonnet', 'A Mi-Chemin', 'Le Mesnil-sur-Oger, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Girard-Bonnet', 'Mon Village', 'Le Mesnil-sur-Oger, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Girard-Bonnet', 'Au Bout du Chemin', 'Vertus, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Girard-Bonnet', 'Recueil Extrait', 'Le Mesnil-sur-Oger, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Girard-Bonnet', 'Les Mussettes', 'Le Mesnil-sur-Oger, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Girard-Bonnet', 'Caferlane', 'Oger, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Girard-Bonnet', 'À Deux Pas', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  -- Yann Alexandre
  ('Yann Alexandre', 'Blanc de Blancs', 'Courmas, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Yann Alexandre', 'Blanches Terres', 'Courmas, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),
  ('Yann Alexandre', 'Courmas', 'Courmas, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Yann Alexandre', 'Sous les Roses', 'Courmas, Montagne de Reims, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Yann Alexandre', 'Terre des Clos', 'Courmas, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', NULL),
  ('Yann Alexandre', 'Roche Mère', 'Courmas, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Yann Alexandre', 'Grande Réserve', 'Courmas, Montagne de Reims, Champagne, France', NULL, 'Sparkling', NULL),
  ('Yann Alexandre', 'Noir', 'Courmas, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Yann Alexandre', 'Sucré Noir', 'Courmas, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  -- Domaine La Borderie
  ('Domaine La Borderie', 'Trois Contrées', 'Bar-sur-Seine, Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay/Pinot Blanc', 'Sparkling', 'white'),
  ('Domaine La Borderie', 'Douce Folie', 'Bar-sur-Seine, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  ('Domaine La Borderie', 'De Quoi Te Mêles-Tu ?', 'Bar-sur-Seine, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Domaine La Borderie', 'Val Moré', 'Bar-sur-Seine, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Domaine La Borderie', 'La Confluente', 'Bar-sur-Seine, Côte des Bar, Champagne, France', 'Chardonnay/Pinot Blanc', 'Sparkling', 'white'),
  -- Charles Dufour
  ('Charles Dufour', 'Bulles de Comptoir', 'Landreville, Côte des Bar, Champagne, France', 'Pinot Noir/Chardonnay/Pinot Blanc', 'Sparkling', 'white'),
  ('Charles Dufour', 'Vin de Comptoir Blanc Coteaux Champenois', 'Landreville, Côte des Bar, Champagne, France', NULL, 'White', 'white'),
  -- Rare Champagne
  ('Rare Champagne', 'Rare Millésime', 'Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),
  ('Rare Champagne', 'Rare Rosé Millésime', 'Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),
  -- Fleur de Miraval
  ('Fleur de Miraval', 'Exclusivement Rosé', 'Le Mesnil-sur-Oger, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),
  ('Fleur de Miraval', 'Petite Fleur', 'Le Mesnil-sur-Oger, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),
  -- Minière F&R
  ('Champagne Minière F & R', 'Influence', 'Hermonville, Massif de Saint-Thierry, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Champagne Minière F & R', 'Influence Rosé', 'Hermonville, Massif de Saint-Thierry, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'rosé'),
  ('Champagne Minière F & R', 'Absolu Blanc de Blancs', 'Hermonville, Massif de Saint-Thierry, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Champagne Minière F & R', 'Brut Zéro', 'Hermonville, Massif de Saint-Thierry, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Champagne Minière F & R', 'Les Moineaux', 'Hermonville, Massif de Saint-Thierry, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Champagne Minière F & R', 'Les Voirmissa', 'Hermonville, Massif de Saint-Thierry, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Champagne Minière F & R', 'Symbiose', 'Hermonville, Massif de Saint-Thierry, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Champagne Minière F & R', 'La Vigne à Alfred', 'Hermonville, Massif de Saint-Thierry, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Champagne Minière F & R', 'Mes Premiers Francs de Pied', 'Hermonville, Massif de Saint-Thierry, Champagne, France', 'Meunier/Chardonnay', 'Sparkling', 'white'),
  -- Telmont
  ('Champagne Telmont', 'Réserve Brut', 'Damery, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Telmont', 'Réserve Rosé', 'Damery, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Champagne Telmont', 'Réserve de la Terre', 'Damery, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Champagne Telmont', 'Réserve de la Terre Rosé', 'Damery, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Champagne Telmont', 'Blanc de Blancs', 'Damery, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Champagne Telmont', 'Blanc de Noirs', 'Damery, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Telmont', 'Confidential Cuvée', 'Damery, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', NULL),
  ('Champagne Telmont', 'Vinothèque', 'Damery, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', NULL),
  -- Vazart-Coquart
  ('Vazart-Coquart & Fils', 'Brut Réserve Blanc de Blancs', 'Chouilly, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Vazart-Coquart & Fils', 'Blanc de Blancs Extra Brut', 'Chouilly, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Vazart-Coquart & Fils', 'Grand Bouquet', 'Chouilly, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Vazart-Coquart & Fils', 'Spécial Club', 'Chouilly, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Vazart-Coquart & Fils', 'Chouilly Grand Cru TC', 'Chouilly, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Vazart-Coquart & Fils', 'Cuvée Camille', 'Chouilly, Côte des Blancs, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', NULL),
  -- Roger Coulon
  ('Roger Coulon', 'Heri-Hodie', 'Vrigny, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Roger Coulon', 'L''Hommée', 'Vrigny, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),
  ('Roger Coulon', 'Rosélie', 'Vrigny, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'rosé'),
  ('Roger Coulon', 'Esprit de Vrigny', 'Vrigny, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Roger Coulon', 'Millésime Blanc de Noirs', 'Vrigny, Montagne de Reims, Champagne, France', 'Pinot Noir/Meunier', 'Sparkling', 'white'),
  ('Roger Coulon', 'Les Hauts Partas', 'Chouilly, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Roger Coulon', 'Continuum', 'Vrigny, Montagne de Reims, Champagne, France', NULL, 'Sparkling', NULL),
  ('Roger Coulon', 'Coteaux Champenois Vrigny Rouge', 'Vrigny, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red'),
  ('Roger Coulon', 'Coteaux Champenois Coulommes-la-Montagne Rouge', 'Coulommes-la-Montagne, Montagne de Reims, Champagne, France', 'Meunier', 'Red', 'red'),
  -- Roses de Jeanne (Cédric Bouchard)
  ('Cédric Bouchard', 'Val Vilaine', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Cédric Bouchard', 'Les Ursules', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Cédric Bouchard', 'La Haute-Lemblée', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Cédric Bouchard', 'La Bolorée', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Blanc', 'Sparkling', 'white'),
  ('Cédric Bouchard', 'Le Creux d''Enfer', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  ('Cédric Bouchard', 'Le Creux d''Enfer Blanc de Noirs', 'Celles-sur-Ource, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  -- Pascal Agrapart
  ('Agrapart & Fils', '7 Crus', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),
  ('Agrapart & Fils', 'Terroirs', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Agrapart & Fils', 'Complantée', 'Avize, Côte des Blancs, Champagne, France', 'Pinot Noir/Meunier/Pinot Blanc/Arbane/Petit Meslier/Chardonnay', 'Sparkling', 'white'),
  ('Agrapart & Fils', 'Minéral', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Agrapart & Fils', 'Avizoise', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Agrapart & Fils', 'Vénus', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Agrapart & Fils', 'Expérience', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Agrapart & Fils', 'Rosé', 'Avize, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Agrapart & Fils', 'Avenay Blanc de Noirs', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Agrapart & Fils', 'Pinot d''Avenay Coteaux Champenois', 'Avenay-Val-d''Or, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Red', 'red')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
