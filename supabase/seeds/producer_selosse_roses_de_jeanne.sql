-- Jacques Selosse (Avize) and Cédric Bouchard Roses de Jeanne (Celles-sur-Ource), 2026-12-15, owner request.
-- Sources, Selosse:
--   https://fr.gaultmillau.com/en/wineries/jacques-selosse (Initial, V.O., Millésime, Exquise, Substance, Rosé, Lieux-Dits Sous le Mont / Aÿ La Côte Faron / Le Bout du Clos Ambonnay / Les Carelles)
--   https://www.bbr.com/producer-3645-jacques-selosse (six lieux-dits: Chemin de Châlons, Sous le Mont, Bout du Clos, Côte Faron, Carelles, Chantereines; Les Carelles = Le Mesnil-sur-Oger)
--   https://bibendum.com.au/products/jacques-selosse-a%D3%B1-grand-cru-la-cote-faron-base-tbc-disg-jan-2022 (La Côte Faron "formerly known as Contraste")
--   https://v1.vinous.com/articles/selosse-substance-retrospective-oct-2017 (Substance was called Origine until 1998; Chantereines is in Avize)
-- Sources, Roses de Jeanne:
--   https://www.polanerselections.com/?p=24887 (US importer: Val Vilaine, Les Ursules, Haute-Lemblée, Bolorée, Creux d'Enfer Rosé, Creux d'Enfer Blanc de Noirs; Presle traded away)
--   https://www.vinetrail.co.uk/growers/roses-de-jeanne-cedric-bouchard (UK importer: + Presle and Côte de Béchalin, last vintage 2020; RDJ N°01–04; La Haie de Brune, Molesme)
--   https://www.bbr.com/products-59654-2011-champagne-roses-de-jeanne-cote-de-bechalin-domaine-cedric-bouchard
--   https://www.bbr.com/products-44254-2013-champagne-roses-de-jeanne-presle-cedric-bouchard
--   https://idealwine.com/en/buy-a-wine/2369963-1-bottle-Roses-de-Jeanne-Cuvee-Inedite-RDJ-numero-1-Cedric-Bouchard-Sparkling-white
--   https://www.idealwine.com/en/wine-prices/503646-2019-Bottle-Burgundy-Vin-de-France-La-Haie-de-Brune-Cedric-Bouchard-red
--   https://www.zafferanoandco.com/post/wine-pairing-champagne-roses-de-jeanne-c%C3%B4te-de-val-vilaine-vv-r23-blanc-de-noirs-brut-nature (VV/R23 = Val Vilaine, récolte 2023)
-- Label guide:
--   Selosse: Contraste = old name of Lieux-Dits La Côte Faron (Aÿ); Origine = old name (pre-1998) of Substance.
--     Substance and the six Lieux-Dits are soleras (no vintage). Millésime is the only vintage-dated wine.
--   Roses de Jeanne: label code = cuvée initials / R + two-digit harvest (récolte) year. Every cuvée is a
--     single harvest with no reserve wine, so the R-number IS the vintage: VV/R23 = Côte de Val Vilaine 2023,
--     UR/R21 = Les Ursules 2021, HL/R21 = La Haute-Lemblée 2021, BO/R21 = La Bolorée 2021,
--     CE/R21 = Le Creux d'Enfer 2021, BE/R.. = Côte de Béchalin. Older bottles carry a plain vintage instead.
--   "Val Vilaine" (Polaner, Vine Trail) and "Côte de Val Vilaine" (BBR, iDealwine) are the same wine; pre-2012 it was "Inflorescence Val Vilaine".
--   Haute-Lemblée is also spelt "La Haute Lemblé" (BBR, Vine Trail).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on importer/critic pages 2026-12-15 (supabase/seeds/producer_selosse_roses_de_jeanne.sql)'
from (values
  ('Jacques Selosse', 'Initial', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Version Originale', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Millésime', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Substance', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Origine', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Exquise', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Rosé', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay, Pinot Noir', 'Sparkling', 'rosé'),
  ('Jacques Selosse', 'Lieux-Dits Les Chantereines', 'Avize, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Lieux-Dits Chemin de Châlons', 'Cramant, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Lieux-Dits Les Carelles', 'Le Mesnil-sur-Oger, Côte des Blancs, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Lieux-Dits Sous le Mont', 'Mareuil-sur-Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Lieux-Dits La Côte Faron', 'Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Contraste', 'Aÿ, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Jacques Selosse', 'Lieux-Dits Le Bout du Clos', 'Ambonnay, Montagne de Reims, Champagne, France', 'Pinot Noir, Chardonnay', 'Sparkling', 'white'),
  ('Cédric Bouchard Roses de Jeanne', 'Côte de Val Vilaine', 'Polisy, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Cédric Bouchard Roses de Jeanne', 'Côte de Béchalin', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Cédric Bouchard Roses de Jeanne', 'Les Ursules', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Cédric Bouchard Roses de Jeanne', 'Presle', 'Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Cédric Bouchard Roses de Jeanne', 'La Haute-Lemblée', 'Côte des Bar, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Cédric Bouchard Roses de Jeanne', 'La Bolorée', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Blanc', 'Sparkling', 'white'),
  ('Cédric Bouchard Roses de Jeanne', 'Le Creux d''Enfer', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'rosé'),
  ('Cédric Bouchard Roses de Jeanne', 'Le Creux d''Enfer Blanc de Noirs', 'Celles-sur-Ource, Côte des Bar, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Cédric Bouchard Roses de Jeanne', 'RDJ', 'Côte des Bar, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Cédric Bouchard', 'La Haie de Brune', 'Molesme, Burgundy, France', 'Pinot Noir', 'Red', 'red')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
