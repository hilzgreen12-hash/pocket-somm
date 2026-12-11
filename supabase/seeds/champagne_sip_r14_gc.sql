-- Champagne growers sold by SIP Champagnes, group C (round 14), 2026-12-11.
-- Part 1 = producers new to the catalogue; Part 2 = producers with few/unverified rows
-- (Part 2 uses the existing catalogue producer spelling; the loader skips exact duplicates).
-- One row per cuvée: vintages, base years and disgorgements stripped. Grape only where a page states it.
-- Sources (SIP feed = https://sipchampagnes.com/products.json, product pages at /products/<handle>):
--   Maurice Grumier: SIP /products/grumier-solera; https://fr.gaultmillau.com/en/wineries/maurice-grumier
--   Maurice Vesselle: SIP /products/maurice-vesselle-les-hauts-chemins-2011; https://fr.gaultmillau.com/en/wineries/maurice-vesselle
--   Pernet et Pernet: SIP /products/pernet-et-pernet-chardonnay; https://www.parisgourmand.com/shopping-fetes/champagne-pernet-pernet-pour-des-fetes-petillantes.html
--   Pierre Deville: SIP /products/pierre-deville-les-copins, -copin-pinot-noir, -primitiff, -chardonnay; https://fr.gaultmillau.com/en/wineries/pierre-deville
--   Richard Royer: SIP /products/richard-royer-cuvee-melle-jeanne-2015; https://fr.gaultmillau.com/en/wineries/richard-royer
--   Rousseaux-Batteux: SIP /products/rousseaux-batteux-* (11 products)
--   Simon Rion: SIP /products/simon-rion-*; https://fr.gaultmillau.com/en/wineries/simon-rion
--   Thierry Fournier: SIP /products/thierry-fournier-chardonnay; https://fr.gaultmillau.com/en/wineries/thierry-fournier; https://cellarhand.com.au/producers/thierry-fournier
--   Didier Herbert: SIP /products/didier-herbert-*; https://fr.gaultmillau.com/en/wineries/champagne-didier-herbert
--   Jules Brochet: SIP /products/jules-brochet-premice; https://essiavellan.com/?p=13695
--   Laurent Bénard: SIP /products/laurent-benard-vibrato-2012, -vibrato-2013; https://fr.gaultmillau.com/en/wineries/laurent-benard
--   Leclere-Minard: SIP /products/leclere-minard-la-trame-noir; https://www.lapassionduvin.com/champagne/53761-champagne-leclere-minard-coulomme-la-montagne;
--                   https://www.mareehaute.vin/en-eu/products/coteaux-champenois-rouge-la-trame-rouge-2020-champagne-leclere-minard
--   Trousset-Guillemart: SIP /products/trousset-guillemart-blanc-de-noirs, -anna-t-signature
--   Xavier Leconte: https://fr.gaultmillau.com/en/wineries/xavier-leconte
--   Marx-Coutelas & Fils: https://www.gallienoteca.com/en/8701-champagne-tradition-marx-coutelas-fils-.html;
--                         https://www.gallienoteca.com/en/8702-champagne-les-barils-marx-coutelas-fils-2019.html
--   Champagne Bertrand-Delespierre: SIP /products/bertrand-delespierre-*; https://www.callmewine.com/en/bertrand-delespierre-B2777.htm
--   Pierre Brocard: SIP /products/brocard-pierre-legaree-2014; https://fr.gaultmillau.com/en/wineries/champagne-pierre-brocard
--   Gaspard Brochet: SIP /products/gaspard-brochet-*; https://www.polanerselections.com/?p=46548
--   Perseval-Farge: SIP /products/perseval-farge-*; https://fr.gaultmillau.com/en/wineries/perseval-farge
--   Champagne Louis Brochet: SIP /products/louis-brochet-*; https://fr.gaultmillau.com/en/wineries/louis-brochet
--   Champagne Dosnon: SIP /products/dosnon-*; https://fr.gaultmillau.com/en/wineries/dosnon
--   Thomas Perseval: SIP /products/thomas-perseval-tradition, -grande-cuvee; https://fr.gaultmillau.com/en/wineries/thomas-perseval
--   Pierre Callot: SIP /products/pierre-callot-clos-jacquin, -grand-cru-blanc-du-blancs; https://fr.gaultmillau.com/en/wineries/pierre-callot-et-fils
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on SIP Champagnes product pages / Gault&Millau / importer pages 2026-12-11 (supabase/seeds/champagne_sip_r14_gc.sql)'
from (values
  -- ===== Part 1 =====
  -- Maurice Grumier (Venteuil)
  ('Maurice Grumier', 'Solera sur Bois', 'Venteuil, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Grumier', 'Les Plates Pierres', 'Venteuil, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Grumier', 'Ô Ma Vallée', 'Venteuil, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Grumier', 'Cuvée Amand', 'Venteuil, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Grumier', 'Les Blancs de Venteuil', 'Venteuil, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Maurice Grumier', 'Réserve Perpétuelle', 'Venteuil, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Grumier', 'Cœur de Rosé', 'Venteuil, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Maurice Grumier', 'Les Rosiers', 'Venteuil, Vallée de la Marne, Champagne, France', 'Pinot Noir', NULL, 'rosé'),
  ('Maurice Grumier', 'Instant Nature', 'Venteuil, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Grumier', 'Blanc de Noirs', 'Venteuil, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Grumier', 'Millésime', 'Venteuil, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  -- Maurice Vesselle (Bouzy)
  ('Maurice Vesselle', 'Cuvée Réservée', 'Bouzy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Vesselle', 'Cuvée Réservée Extra Brut', 'Bouzy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Vesselle', 'Rosé', 'Bouzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  ('Maurice Vesselle', 'Millésime', 'Bouzy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Vesselle', 'Les Hauts Chemins', 'Bouzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Maurice Vesselle', 'Collection', 'Bouzy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Maurice Vesselle', 'Bouzy Rouge', 'Bouzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red'),
  -- Pernet et Pernet
  ('Pernet et Pernet', 'L''Ambonnay Chardonnay', 'Ambonnay, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pernet et Pernet', 'Ambonnay Blanc de Noirs', 'Ambonnay, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Pernet et Pernet', 'Vertus Les Herbevoies', 'Vertus, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Pernet et Pernet', 'Blanc de Blancs Premier Cru', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  -- Pierre Deville (Verzy)
  ('Pierre Deville', 'Les Copins 50/50', 'Verzy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Pierre Deville', 'Copin Pinot Noir', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Pierre Deville', 'Copin Chardonnay', 'Verzy, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Deville', 'Primitif', 'Verzy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Pierre Deville', 'Rosé de Macération', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  -- Richard Royer (Balnot-sur-Laignes)
  ('Richard Royer', 'Cuvée Melle Jeanne', 'Balnot-sur-Laignes, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Richard Royer', 'Miss Suzi', 'Balnot-sur-Laignes, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Richard Royer', 'Originel', 'Balnot-sur-Laignes, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Richard Royer', 'Caractère', 'Balnot-sur-Laignes, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Richard Royer', 'Réserve', 'Balnot-sur-Laignes, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Richard Royer', 'Rosé', 'Balnot-sur-Laignes, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'rosé'),
  -- Rousseaux-Batteux (Verzenay)
  ('Rousseaux-Batteux', 'Blanc de Noirs', 'Verzenay, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Rousseaux-Batteux', 'Verzenay Les Potences', 'Verzenay, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Rousseaux-Batteux', 'Verzenay Les Chauffours', 'Verzenay, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Rousseaux-Batteux', 'Verzenay Les Grandes Voyettes', 'Verzenay, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Rousseaux-Batteux', 'Louvois Le Mont', 'Louvois, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Rousseaux-Batteux', 'Celles-les-Condé Les Echaudées', 'Celles-lès-Condé, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Rousseaux-Batteux', 'Verzy Les Champs Brûlés Rosé de Saignée', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  ('Rousseaux-Batteux', 'Cuvée Ephemere', 'Verzenay, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Rousseaux-Batteux', 'Cuve No.9', 'Verzenay, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Rousseaux-Batteux', 'Coteaux Champenois Verzy Rouge', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red'),
  -- Simon Rion (Courmas)
  ('Simon Rion', 'Originel', 'Courmas, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Simon Rion', 'Réserve', 'Courmas, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Simon Rion', 'Éclat 2 Cépages', 'Courmas, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  ('Simon Rion', 'Larmes de Chardonnay', 'Courmas, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Simon Rion', 'Blanc de Blancs', 'Courmas, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Simon Rion', 'Blanc de Noirs', 'Courmas, Montagne de Reims, Champagne, France', 'Pinot Noir, Meunier', 'Sparkling', 'white'),
  -- Thierry Fournier (Festigny)
  ('Thierry Fournier', 'Chardonnay', 'Festigny, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Thierry Fournier', 'Réserve', 'Festigny, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Thierry Fournier', 'Blanc de Blancs', 'Festigny, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Thierry Fournier', 'Rosé', 'Festigny, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'rosé'),
  -- Jules Brochet (Taissy)
  ('Jules Brochet', 'Prémices', 'Taissy, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  ('Jules Brochet', 'Albane', 'Taissy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', NULL),
  ('Jules Brochet', 'Autochtone', 'Taissy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', NULL),
  ('Jules Brochet', 'Les Survivants', 'Taissy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', NULL),
  ('Jules Brochet', 'Éole', 'Taissy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', NULL),
  ('Jules Brochet', 'Coteaux Champenois Blanc', 'Taissy, Montagne de Reims, Champagne, France', NULL, 'White', 'white'),
  -- Laurent Bénard (Mareuil-sur-Aÿ)
  ('Laurent Bénard', 'Vibrato', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Laurent Bénard', 'Vibratis', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Laurent Bénard', 'La Clé des Sept Arpents', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  -- Leclere-Minard (Coulommes-la-Montagne)
  ('Leclere-Minard', 'La Trame Noire', 'Coulommes-la-Montagne, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Leclere-Minard', 'Frimas', 'Coulommes-la-Montagne, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Leclere-Minard', 'La Règle d''Or', 'Coulommes-la-Montagne, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Leclere-Minard', 'Coteaux Champenois Blanc Le Chemin des Roses', 'Courmas, Montagne de Reims, Champagne, France', 'Meunier', 'White', 'white'),
  ('Leclere-Minard', 'Coteaux Champenois Rouge La Trame Rouge', 'Coulommes-la-Montagne, Montagne de Reims, Champagne, France', 'Meunier', 'Red', 'red'),
  -- Trousset-Guillemart (Les Mesneux)
  ('Trousset-Guillemart', 'Blanc de Noirs', 'Les Mesneux, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Trousset-Guillemart', 'Anna T. Signature', 'Les Mesneux, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  -- Xavier Leconte (Troissy)
  ('Xavier Leconte', 'L''Héritage de Xavier', 'Troissy, Vallée de la Marne, Champagne, France', 'Pinot Noir, Meunier', 'Sparkling', 'white'),
  ('Xavier Leconte', 'Le Charme d''Anaïs', 'Troissy, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Xavier Leconte', 'Scellés 2 Terroirs', 'Troissy, Vallée de la Marne, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  ('Xavier Leconte', 'Scellés de Terroirs Les Cotéas', 'Troissy, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Xavier Leconte', 'Scellés de Terroirs Le Clos de Poiloux', 'Troissy, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Xavier Leconte', 'Scellés de Terroirs Meunier La Croisette', 'Troissy, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Xavier Leconte', 'Signature du Hameau', 'Troissy, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Xavier Leconte', 'Secret de Femme', 'Troissy, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Xavier Leconte', 'Saignée 2 Terroirs', 'Troissy, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Xavier Leconte', 'Les Coteaux d''Aimé', 'Troissy, Vallée de la Marne, Champagne, France', NULL, NULL, NULL),
  ('Xavier Leconte', 'Les Reflets de Sylvie', 'Troissy, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Xavier Leconte', 'Hygge', 'Troissy, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Xavier Leconte', 'L''Intuition d''Alexis', 'Troissy, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Xavier Leconte', 'Prestige', 'Troissy, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  -- Marx-Coutelas & Fils (Venteuil)
  ('Marx-Coutelas & Fils', 'Tradition', 'Venteuil, Vallée de la Marne, Champagne, France', 'Pinot Noir, Meunier, Chardonnay', 'Sparkling', 'white'),
  ('Marx-Coutelas & Fils', 'Les Barils', 'Venteuil, Vallée de la Marne, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  -- ===== Part 2 (existing catalogue spellings) =====
  -- Champagne Bertrand-Delespierre (Chamery)
  ('Champagne Bertrand-Delespierre', 'Origines Croisées', 'Chamery, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  ('Champagne Bertrand-Delespierre', 'Chardonnay des Terres Amoureuses', 'Chamery, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Champagne Bertrand-Delespierre', 'Saignée des Terres Amoureuses', 'Chamery, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  ('Champagne Bertrand-Delespierre', 'Enfant de la Montagne', 'Chamery, Montagne de Reims, Champagne, France', 'Pinot Noir, Meunier, Chardonnay', 'Sparkling', 'white'),
  ('Champagne Bertrand-Delespierre', 'Enfant de la Montagne Rosé', 'Chamery, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay, Meunier', 'Sparkling', 'rosé'),
  ('Champagne Bertrand-Delespierre', 'L''Âme 3 Cépages', 'Chamery, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay, Meunier', 'Sparkling', 'white'),
  ('Champagne Bertrand-Delespierre', 'Coteaux Champenois Rouge Les Hautes Vignes', 'Chamery, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red'),
  -- Pierre Brocard (Celles-sur-Ource)
  ('Pierre Brocard', 'Tradition', 'Celles-sur-Ource, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Pierre Brocard', 'L''Égarée', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'white'),
  ('Pierre Brocard', 'Contrée Noire', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  -- Gaspard Brochet (Écueil)
  ('Gaspard Brochet', '333', 'Écueil, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay, Meunier', 'Sparkling', 'white'),
  ('Gaspard Brochet', '333 Rosé', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Gaspard Brochet', 'Lion', 'Écueil, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Gaspard Brochet', 'La Pie', 'Écueil, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Gaspard Brochet', 'L''Âne', 'Écueil, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  ('Gaspard Brochet', 'Le Renard', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Gaspard Brochet', 'L''Ecureuil', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Gaspard Brochet', 'Coteaux Champenois Chardonnay Les Plantes', 'Écueil, Montagne de Reims, Champagne, France', 'Chardonnay', 'White', 'white'),
  -- Perseval-Farge (Chamery)
  ('Perseval-Farge', 'Cuvée Jean-Baptiste', 'Chamery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Perseval-Farge', 'C de Chardonnay', 'Chamery, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Perseval-Farge', 'C de Pinot', 'Chamery, Montagne de Reims, Champagne, France', 'Pinot Noir, Meunier', 'Sparkling', 'white'),
  ('Perseval-Farge', 'C de Rosé', 'Chamery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Perseval-Farge', 'C de Nature', 'Chamery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Perseval-Farge', 'C de Réserve', 'Chamery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Perseval-Farge', 'Les Goulats', 'Chamery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Perseval-Farge', 'Les Spectres', 'Chamery, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Perseval-Farge', 'Terre de Sables', 'Chamery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Perseval-Farge', 'La Pucelle', 'Chamery, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Perseval-Farge', 'Coteaux Champenois Blanc', 'Chamery, Montagne de Reims, Champagne, France', NULL, 'White', 'white'),
  -- Champagne Louis Brochet (Écueil)
  ('Champagne Louis Brochet', 'Extra Noir', 'Écueil, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'Extra Blanc', 'Écueil, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'Brut Héritage', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'Extra-Brut Héritage', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'Rosé Héritage', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Champagne Louis Brochet', 'Rosé Millésimé', 'Écueil, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'rosé'),
  ('Champagne Louis Brochet', 'HBH', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'Alain', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'Adèle', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'Réserve Perpétuelle', 'Écueil, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'Dizygotes 1 Tirage Liège', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'Dizygotes 2 Tirage Capsule', 'Écueil, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'La Jacquessonne Blanc de Meunier', 'Écueil, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Champagne Louis Brochet', 'Coteaux Champenois Écueil Blanc Les Plantes', 'Écueil, Montagne de Reims, Champagne, France', 'Chardonnay', 'White', 'white'),
  ('Champagne Louis Brochet', 'Coteaux Champenois Villers-aux-Nœuds Rouge Le Mont Benoit', 'Villers-aux-Nœuds, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red'),
  -- Champagne Dosnon (Avirey-Lingey)
  ('Champagne Dosnon', 'Récolte Noire', 'Avirey-Lingey, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Champagne Dosnon', 'Récolte Noire Zéro Dosage', 'Avirey-Lingey, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Champagne Dosnon', 'Récolte Blanche', 'Avirey-Lingey, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Dosnon', 'Ephémère', 'Avirey-Lingey, Côte des Bar, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Champagne Dosnon', 'Cuvée Alliae', 'Avirey-Lingey, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Dosnon', 'Cuvée Alliae Collection', 'Avirey-Lingey, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Dosnon', 'Origin.al', 'Avirey-Lingey, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Champagne Dosnon', 'Henri Dosnon', 'Avirey-Lingey, Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  -- Thomas Perseval (Chamery)
  ('Thomas Perseval', 'Tradition', 'Chamery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Thomas Perseval', 'Grande Cuvée', 'Chamery, Montagne de Reims, Champagne, France', 'Pinot Noir, Meunier, Chardonnay', 'Sparkling', 'white'),
  ('Thomas Perseval', 'Rosé', 'Chamery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Thomas Perseval', 'Le Village', 'Chamery, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Thomas Perseval', 'La Pucelle', 'Chamery, Montagne de Reims, Champagne, France', 'Meunier, Pinot Noir', 'Sparkling', 'white'),
  ('Thomas Perseval', 'Le Hazat', 'Chamery, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  -- Pierre Callot (Avize)
  ('Pierre Callot', 'Clos Jacquin', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Callot', 'Grand Cru Blanc de Blancs', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Callot', 'Blanc de Blancs Premier Cru', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Callot', 'Les Avats', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Callot', 'Les Chênes', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Callot', 'Le Chemin de Paradis', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Callot', 'Diversité', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Callot', 'Diversité Rosé', 'Avize, Côte des Blancs, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Pierre Callot', 'Grauves Réserve', 'Grauves, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
