-- Producer range: Champagne Pierre Paillard (Bouzy, Montagne de Reims).
-- Every row confirmed 2026-12-06 on the producer's own site
-- (champagne-pierre-paillard.com, "Les vins" menu + Terroir de Bouzy /
-- Montagne de Reims / Coteaux Champenois pages) and cross-checked against the
-- US importer Skurnik (skurnik.com/producer/champagne-pierre-paillard/).
-- Vintage-less like the rest of the catalogue: Les Parcelles / Les Terres Roses
-- are numbered editions (XIX, XX, XXI, XXII...), the rest are vintage wines.
-- Left out: Verzy Grand Cru (official site: "disponible en 2027", not released).
-- Idempotent.

insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on the producer''s own site 2026-12-06 (URL in supabase/seeds/producer_range_pierre_paillard.sql)'
from (values
  -- https://www.champagne-pierre-paillard.com/terroir-de-bouzy/
  ('Pierre Paillard', 'Les Parcelles Bouzy Grand Cru Extra Brut', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Pierre Paillard', 'Les Terres Roses Bouzy Grand Cru Rosé Extra Brut', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay/Pinot Noir', 'Sparkling', 'rosé'),
  ('Pierre Paillard', 'Les Maillerettes Bouzy Grand Cru Blanc de Noirs', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Pierre Paillard', 'Les Mottelettes Bouzy Grand Cru Blanc de Blancs', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Chardonnay', 'Sparkling', 'white'),
  ('Pierre Paillard', 'La Grande Récolte Bouzy Grand Cru', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir/Chardonnay', 'Sparkling', 'white'),
  ('Pierre Paillard', 'Bouzy Grand Cru Blanc de Noirs', 'Bouzy Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  -- https://www.champagne-pierre-paillard.com/montagne-de-reims/
  ('Pierre Paillard', 'Verzenay Grand Cru Blanc de Noirs', 'Verzenay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Pierre Paillard', 'Ambonnay Grand Cru Blanc de Noirs', 'Ambonnay Grand Cru, Montagne de Reims, Champagne, France', 'Pinot Noir', 'Sparkling', 'white'),
  ('Pierre Paillard', 'Ludes Premier Cru Blanc de Noirs', 'Ludes Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  ('Pierre Paillard', 'Taissy Premier Cru Blanc de Noirs', 'Taissy Premier Cru, Montagne de Reims, Champagne, France', 'Meunier', 'Sparkling', 'white'),
  -- https://www.champagne-pierre-paillard.com/coteaux-champenois/
  ('Pierre Paillard', 'Coteaux Champenois Bouzy Rouge Les Mignottes', 'Coteaux Champenois, Bouzy, Champagne, France', 'Pinot Noir', 'Red', 'red')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Wrong row added by a Wine Intel lookup on 2026-11-25: Les Mottelettes is a
-- Bouzy Chardonnay (Blanc de Blancs), not an Ambonnay Blanc de Noirs.
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Wrong identity: producer site says Les Mottelettes is Bouzy Blanc de Blancs (Chardonnay). Replaced by "Les Mottelettes Bouzy Grand Cru Blanc de Blancs" (2026-12-06)'
where id = 'c6b82137-8d45-4b17-83cf-cf59801fa072';
