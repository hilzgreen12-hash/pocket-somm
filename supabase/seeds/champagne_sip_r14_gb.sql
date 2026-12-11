-- Champagne growers from SIP Champagnes (UK importer), group B, 2026-12-11, round 14.
-- Source for every row: https://sipchampagnes.com/products.json (vendor + title + product notes),
-- product pages at https://sipchampagnes.com/products/<handle>:
--   A. Levasseur (Cuchery): a-levasseur-blanc-de-terroir-2017, a-levasseur-noir-de-terroir-2017,
--     a-levasseur-le-pinot-noir-magnum, a-levasseur-le-meunier-2018-magnum, a-levasseur-le-chardonnay-2018-magnum,
--     a-levasseur-brut-rose, a-levasseur-trait-de-saison
--   Adrien Renoir / Vincent Renoir (Verzy): adrien-renoir-les-vignes-goisses, adrien-renoir-les-epinettes,
--     adrien-renoir-les-montants, vincent-renoir-brut-tradition (father's label, same estate)
--   André Heucq (Cuisles): andre-heucq-histoires-hi-viii, andre-heucq-heritage-2013, andre-heucq-heritage-assemblage
--   Antoine Bouvet (Mareuil-sur-Aÿ / Avenay-Val-d'Or / Bisseuil): antoine-bouvet-2014 (no cuvée name on page)
--   Barrat-Masson (Villenauxe-la-Grande): barrat-masson-la-grande-homee, barrat-masson-nuances-de-carnoie,
--     barrat-masson-fleur-de-craie, barrat-masson-les-margannes
--   Beaugrand (Montgueux): beaugrand-blanc-de-blancs, beaugrand-carte-blanche-non-dose, beaugrand-gustave-beaugrand,
--     beaugrand-2008-blanc-de-blancs-magnum-non-dose, beaugrand-2008-blanc-de-blancs-magnum-brut
--   Carré Frères (Trépail / Verzy): carre-freres-le-champ-des-maladries-2021, carre-freres-les-maladries,
--     carre-freres-le-champ-jeanvrai
--   Caze-Thibaut (Châtillon-sur-Marne): caze-thibaut-les-chemin-des-plants-2017, caze-thibaut-les-leriens-2017,
--     caze-thibaut-jossias-rose, caze-thibaut-les-fourches-2016, caze-thibaut-naturellement
--   Leriche (Vandières): champagne-leriche-prestige, champagne-leriche-meunier
--   Demière (Fleury-la-Rivière): demiere-lysandre-12-meunier-brut-nature, demiere-lysandre-12, demiere-oenoteck-no-1,
--     demiere-vintage-2009, demiere-essens-blanc-meunier, demiere-egregor
--   Domaine des Tuileries (Venteuil): domaine-des-tuileries-les-crayeres-2019, domaine-des-tuileries-clos-du-chateau,
--     domaine-des-tuileries-acacia, domaine-des-tuileries-empreintes
--   Emilien Allouchery: emilien-allouchery-la-scene-2019, emilien-allouchery-le-repertoire, emilien-allouchery-la-repetition
--   Guenin (Essoyes): guenin-vers-le-bois, guenin-liliale, guenin-enver-de-val-desseaux, guenin-effloraison
--   Jean Josselin (Gyé-sur-Seine): jean-josselin-les-blancs, jean-josselin-cuvee-des-jean
--   Julien Prelat (Celles-sur-Ource): julien-prelat-la-lemblee, julien-prelat-les-cotes, julien-prelat-chantemerle,
--     julien-prelat-presle
-- Vintages, base years, edition numbers and bottle sizes stripped from names. Mixed cases
-- (Caze-Thibaut "Exploration", Barrat-Masson "Les Margannes Collection Case") skipped as not cuvées.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Grower range, confirmed on SIP Champagnes product pages 2026-12-11 (supabase/seeds/champagne_sip_r14_gb.sql)'
from (values
  ('A. Levasseur', 'Blanc de Terroir', 'Cuchery, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('A. Levasseur', 'Noir de Terroir', 'Cuchery, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('A. Levasseur', 'Pinot Noir Fût de Chêne', 'Cuchery, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('A. Levasseur', 'Meunier Fût de Chêne', 'Cuchery, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('A. Levasseur', 'Chardonnay Fût de Chêne', 'Cuchery, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('A. Levasseur', 'Extrait Gourmand Rosé Brut', 'Cuchery, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('A. Levasseur', 'Trait de Saison', 'Cuchery, Vallée de la Marne, Champagne, France', 'Chardonnay, Pinot Noir, Meunier', 'Sparkling', 'white'),
  ('Adrien Renoir', 'Les Vignes Goisses', 'Verzy, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Adrien Renoir', 'Les Epinettes', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Adrien Renoir', 'Les Montants', 'Verzy, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Vincent Renoir', 'Brut Tradition', 'Verzy, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('André Heucq', 'Histoires', 'Cuisles, Vallée de la Marne, Champagne, France', 'Meunier, Pinot Noir', 'Sparkling', 'white'),
  ('André Heucq', 'Heritage', 'Cuisles, Vallée de la Marne, Champagne, France', 'Chardonnay, Pinot Noir, Meunier', 'Sparkling', 'white'),
  ('André Heucq', 'Heritage Assemblage', 'Cuisles, Vallée de la Marne, Champagne, France', 'Chardonnay, Pinot Noir, Meunier', 'Sparkling', 'white'),
  ('Antoine Bouvet', NULL, 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  ('Barrat-Masson', 'La Grande Homée', 'Villenauxe-la-Grande, Côte de Sézanne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Barrat-Masson', 'Nuances de Carnoie', 'Villenauxe-la-Grande, Côte de Sézanne, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'white'),
  ('Barrat-Masson', 'Fleur de Craie', 'Villenauxe-la-Grande, Côte de Sézanne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Barrat-Masson', 'Les Margannes', 'Villenauxe-la-Grande, Côte de Sézanne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Beaugrand', 'Blanc de Blancs', 'Montgueux, Aube, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Beaugrand', 'Blanc de Blancs Non Dosé', 'Montgueux, Aube, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Beaugrand', 'Carte Blanche Non Dosé', 'Montgueux, Aube, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Beaugrand', 'Gustave Beaugrand', 'Montgueux, Aube, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Carré Frères', 'Le Champ des Maladries', 'Trépail, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  ('Carré Frères', 'Les Maladries', 'Verzy, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Carré Frères', 'Le Champ Jéanvrai', 'Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Caze-Thibaut', 'Le Chemin des Plants', 'Châtillon-sur-Marne, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Caze-Thibaut', 'Les Leriens', 'Châtillon-sur-Marne, Vallée de la Marne, Champagne, France', 'Chardonnay, Meunier, Pinot Noir', 'Sparkling', 'white'),
  ('Caze-Thibaut', 'Jossias Rosé', 'Châtillon-sur-Marne, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  ('Caze-Thibaut', 'Les Fourches', 'Châtillon-sur-Marne, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Caze-Thibaut', 'Naturellement', 'Châtillon-sur-Marne, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Leriche', 'Prestige', 'Vandières, Vallée de la Marne, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  ('Leriche', 'Meunier', 'Vandières, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Demière', 'Lysandre Meunier Brut Nature', 'Fleury-la-Rivière, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Demière', 'Lysandre 3 Cépages', 'Fleury-la-Rivière, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Demière', 'Oenoteck', 'Fleury-la-Rivière, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Demière', 'Vintage', 'Fleury-la-Rivière, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Demière', 'Es''Sens Blanc Meunier', 'Fleury-la-Rivière, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Demière', 'Egrég''Or', 'Fleury-la-Rivière, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Domaine des Tuileries', 'Les Crayères', 'Venteuil, Vallée de la Marne, Champagne, France', 'Pinot Noir, Chardonnay, Meunier', 'Sparkling', 'white'),
  ('Domaine des Tuileries', 'Clos du Château', 'Venteuil, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Domaine des Tuileries', 'Acacia', 'Venteuil, Vallée de la Marne, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Domaine des Tuileries', 'Empreintes', 'Venteuil, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Emilien Allouchery', 'La Scène', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Emilien Allouchery', 'Le Répertoire', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Emilien Allouchery', 'La Répétition', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Guenin', 'Vers le Bois', 'Essoyes, Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Guenin', 'Liliale', 'Essoyes, Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Guenin', 'Envers de Val Desseaux', 'Essoyes, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Guenin', 'Effloraison', 'Essoyes, Côte des Bar, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  ('Jean Josselin', 'Les Blancs', 'Gyé-sur-Seine, Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jean Josselin', 'Cuvée des Jean', 'Gyé-sur-Seine, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Julien Prelat', 'La Lemblée', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Blanc', 'Sparkling', 'white'),
  ('Julien Prelat', 'Les Côtes', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Gris', 'Sparkling', 'white'),
  ('Julien Prelat', 'Chantemerle', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Julien Prelat', 'Presle', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
