-- Champagne Henri Giraud (Aÿ, Vallée de la Marne), 2026-12-14, owner request.
-- The producer site (henri-giraud.fr) refused connections on 2026-12-14, so every row below is
-- confirmed on merchant / critic pages instead:
--   https://pepites-en-champagne.fr/en/champagne-henri-giraud (current range, Fût de Chêne MV 17/19/20, MV Rosé, Dame Jane)
--   https://www.glengarrywines.co.nz/brands/henri%20giraud (Esprit, Blanc de Craie, PR 90-21, PR Rosé, Aÿ Blanc de Blancs, Coteaux Champenois)
--   https://www.decanter.com/wine-reviews/search/henri-giraud/2 (Argonne / Argonne Rosé, MV Rosé, Froides Terres, Croix Courcelles)
--   https://fr.gaultmillau.com/en/wineries/henri-giraud (Esprit Nature, Hommage au Pinot Noir, MV20, PR90/21, Blanc de Craie)
--   https://www.frw.co.uk/product/612ec280010000000005afe7/nv-henri-giraud-grand-cru-ay-fut-de-chene-mv18-henri-giraud
--   https://www.frw.co.uk/product/65240e2fc851def014dcdd5d/ay-grand-cru-fut-de-chene-rose-mv-henri-giraud
--   https://frw.co.uk/product/612ec280010000000004e35c/2008-henri-giraud-argonne-rose-henri-giraud
--   https://www.frw.co.uk/product/685e491829ebbefcd35f63a1/2004-henri-giraud-grand-cru-ay-arro-henri-giraud
--   https://www.frw.co.uk/product/671a6e99549d46c32f05e02c/nv-henri-giraud-perpetual-reserve-90-20-henri-giraud
--   https://www.frw.co.uk/editorial/four-centuries-of-champagne-henri-giraud (vintage Fût de Chêne became Argonne from 2002)
--   https://www.tatlerasia.com/profile/henri-giraud-ay-grand-cru-brut-mv18-nv (Fût de Chêne now labelled "MV" + base year)
--   https://wineindustryadvisor.com/2023/04/18/the-first-henri-giraud-100-perpetual-reserve-champagne-is-born/ (PR 90-19)
--   https://www.thewhiskyexchange.com/p/45620/henri-giraud-esprit-nature-champagne (Esprit Nature replaced Esprit Brut)
--   https://www.thewhiskyexchange.com/P-30489.aspx (Code Noir), https://www.selfridges.com/IE/en/product/henri-giraud-code-noir-rose-nv-750ml_414-2001295-TOP00722723/
--   https://www.thewhiskyexchange.com/P-30490.aspx (Hommage à François Hémart), https://www.enviedechamp.com/en/champagnes-arretes/485-cuvee-esprit-rose.html
--   https://www.jamessuckling.com/tasting-notes/186863/henri-giraud-champagne-ay-grand-cru-blanc-de-blancs-brut-2013
--   https://www.comptoirdesmillesimes.com/blog/en/?p=6529 (Blanc de Craie 100% Chardonnay, Hommage 100% Pinot Noir)
--
-- LABEL GUIDE
--   MVnn  = "multi-vintage": base year 20nn (two-thirds) + one-third perpetual reserve begun 1990.
--           MV15 = 2015 base, MV16 = 2016 base, MV18 = 2018 base, MV Rosé (2019 base). Editions, not separate wines.
--   Fût de Chêne = the non-vintage Aÿ Grand Cru MV. Newer labels drop "Fût de Chêne" and read "Aÿ Grand Cru MV18" etc.
--           -> all the same wine ("MV Aÿ Grand Cru" = Fût de Chêne). Old vintage-dated Fût de Chêne (1990–2001) became Argonne from 2002.
--   Fût de Chêne Rosé = "MV Rosé" / "Aÿ Grand Cru Fût de Chêne Rosé MV" (MV + house Coteaux Champenois red).
--   PR 90-nn = "Perpetual Reserve": a 100% reserve wine from soleras begun in 1990, last harvest 20nn
--           (PR 90-19 first release, 90-20, 90-21; also written "PR 19/90", "PR18-90 MV"). Editions of one wine. A PR Rosé also exists.
--   Argonne / Argonne Rosé = vintage-dated top cuvées (new Argonne oak); Arro 2004 was the one-off precursor of Argonne Rosé.
--   Esprit Nature replaced Esprit Brut (sold as "Esprit de Giraud"); "Esprit Nature G" and gift boxes are the same wine.
--   Hommage au Pinot Noir (100% PN, from 2020) replaced both Code Noir (100% PN) and Hommage à François Hémart (~70 PN / 30 CH).
--   Dame-Jane is a rosé (amphora-aged). Soléra S / Ratafia Champenois Solera is a ratafia, not a wine: deliberately not listed.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on merchant and critic pages 2026-12-14 (supabase/seeds/producer_henri_giraud.sql)'
from (values
  ('Henri Giraud', 'Esprit Nature', 'Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Henri Giraud', 'Esprit Rosé', 'Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Henri Giraud', 'Blanc de Craie', 'Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Henri Giraud', 'Hommage au Pinot Noir', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Henri Giraud', 'Hommage à François Hémart', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Henri Giraud', 'Code Noir', 'Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Henri Giraud', 'Code Noir Rosé', 'Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Henri Giraud', 'Dame-Jane Rosé', 'Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),
  ('Henri Giraud', 'Fût de Chêne', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Henri Giraud', 'Fût de Chêne Rosé', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Henri Giraud', 'Argonne', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Henri Giraud', 'Argonne Rosé', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Henri Giraud', 'Arro', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Henri Giraud', 'Aÿ Grand Cru Blanc de Blancs', 'Aÿ Grand Cru, Vallée de la Marne, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Henri Giraud', 'PR Perpetual Reserve', 'Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Henri Giraud', 'PR Perpetual Reserve Rosé', 'Champagne, France', NULL, 'Sparkling', 'rosé'),
  ('Henri Giraud', 'Coteaux Champenois Aÿ Rouge Grand Cru Cuvée des Froides Terres', 'Coteaux Champenois, Aÿ Grand Cru, Champagne, France', 'Pinot Noir', 'Red', 'red'),
  ('Henri Giraud', 'Coteaux Champenois Aÿ Blanc Grand Cru Cuvée de Croix Courcelles', 'Coteaux Champenois, Aÿ Grand Cru, Champagne, France', 'Chardonnay', 'White', 'white')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
