-- Champagne Charles Heidsieck (Reims), 2026-12-14, owner request (range was wrong; "Blanc des Millénaires Collection Crayères" missing).
-- Sources:
--   https://www.charlesheidsieck.com/en/ (house range: Non-vintage / Vintage / Prestige menus)
--   https://charlesheidsieck.com/en/wines/brut-reserve , /rose-reserve , /blanc-de-blancs (relaunched 2018)
--   https://charlesheidsieck.com/en/wines/brut-millesime-2018 , /rose-millesime-2018
--   https://charlesheidsieck.com/en/wines/blanc-des-millenaires-2014 , /blanc-des-millenaires-2017 (10 editions: 1983, 1985, 1990, 1995, 1996, 2004, 2006, 2007, 2014, 2017)
--   https://charlesheidsieck.com/en/wines/coteaux-champenois-ambonnay (Coteaux Champenois Red Ambonnay 2022, Pinot Noir)
--   https://charlesheidsieck.com/en/wines/soul-charles (blend of 37 wines, 1937–2020)
--   https://charlesheidsieck.com/en/wines/crayeres-collection-2025 , /la-collection-crayeres-2026 (Collection Crayères editions)
--   https://www.vinmonopolet.no/Land/Frankrike/Champagne/Charles-Heidsieck-Collection-Cray%C3%A8res-Blanc-des-Millenaires-1985/p/20053101
--   https://www.millesima-usa.com/champagne-charles-heidsieck-millesime-brut-collection-crayeres-1995.html
--   https://www.millesima-usa.com/champagne-charles-heidsieck-millesime-brut-collection-crayeres-rose-1985.html
--   https://hedonism.co.uk/product/charles-heidsieck-la-collection-crayeres-brut-millesime-1981
--   https://www.wineinvestment.com/learn/magazine/2018/10/charles-heidsieck-releases-limited-edition-blanc-des-millenaires-cases/
--   https://worldoffinewine.com/news-features/charles-heidsieck-collection-crayres-underground-treasures-5987088 (Mis en Cave, Champagne Charlie history)
--   https://thefinestbubble.com/champagne-charles-heidsieck-cuvee-champagne-charlie-base-vintage-2016-nv-75cl
--   https://www.decanter.com/premium/relaunch-charles-heidsieck-mis-en-cave-champagnes-447432
-- Label guide:
--   * "Collection Crayères" (also "La Collection Crayères") is NOT a wine: it is the house's library-release
--     programme (from Nov 2017) of old vintages kept in the Reims chalk crayères, re-released late-disgorged.
--     The bottle label carries the cuvée too: Collection Crayères Millésimé Brut (1981, 1982, 1985, 1989, 1995,
--     1996, 2000, 2006), Collection Crayères Blanc des Millénaires (1983, 1985, 1990, 1995, 1996, 2004, 2006 jeroboams),
--     Collection Crayères Rosé (1985, 1996), plus Champagne Charlie 1982/1985 and Champagne Royale 1981.
--   * Current Blanc des Millénaires releases (2014, 2017) are labelled plain "Blanc des Millénaires"; the
--     "Collection Crayères" wording is only on the library re-releases of old vintages.
--   * "Brut Réserve Mis en Cave en <year>" (1997–c.2012 front label) = today's "Brut Réserve" (Mis en Cave now on back label).
--   * "Champagne Charlie": prestige cuvée 1979–1985 (vintage-dated); revived 2022 as multi-vintage "Cuvée Champagne Charlie" (base 2016).
--   * "The Ultimate Collection" = gift set of 18 Brut Réserve bottles (Mis en Cave 1986–2018), packaging not a cuvée.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on charlesheidsieck.com plus merchant/critic pages 2026-12-14 (supabase/seeds/producer_charles_heidsieck.sql)'
from (values
  ('Charles Heidsieck', 'Brut Réserve', 'Reims, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Charles Heidsieck', 'Brut Réserve Mis en Cave', 'Reims, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'white'),
  ('Charles Heidsieck', 'Rosé Réserve', 'Reims, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay/Meunier', 'Sparkling', 'rosé'),
  ('Charles Heidsieck', 'Blanc de Blancs', 'Reims, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Charles Heidsieck', 'Brut Millésimé', 'Reims, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Charles Heidsieck', 'Rosé Millésimé', 'Reims, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),
  ('Charles Heidsieck', 'Blanc des Millénaires', 'Reims, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Charles Heidsieck', 'Blanc des Millénaires Collection Crayères', 'Reims, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Charles Heidsieck', 'Millésimé Brut Collection Crayères', 'Reims, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Charles Heidsieck', 'Rosé Millésimé Collection Crayères', 'Reims, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'rosé'),
  ('Charles Heidsieck', 'Champagne Charlie', 'Reims, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'white'),
  ('Charles Heidsieck', 'The Soul of Charles', 'Reims, Montagne de Reims, Champagne, France', NULL, 'Sparkling', 'white'),
  ('Charles Heidsieck', 'Coteaux Champenois Ambonnay', 'Ambonnay, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Red', 'red')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
