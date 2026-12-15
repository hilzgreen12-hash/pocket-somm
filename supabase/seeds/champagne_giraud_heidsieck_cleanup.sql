-- Henri Giraud + Charles Heidsieck clean-up (owner-approved 2026-12-15).
-- Run AFTER producer_henri_giraud.sql and producer_charles_heidsieck.sql.
-- Henri Giraud: old label names kept as aliases (recognised on scans, left out of the producer range).
update public.wines_catalog set verification_status = 'verified', verified_at = now(),
  verification_notes = case wine_name
    when 'Esprit de Giraud Brut' then 'Former / alternative label name of Henri Giraud Esprit Nature (owner 2026-12-15)'
    when 'MV Aÿ Grand Cru' then 'Former / alternative label name of Henri Giraud Fût de Chêne — newer labels read "Aÿ Grand Cru MV18" (owner 2026-12-15)'
  end
where producer = 'Henri Giraud' and wine_name in ('Esprit de Giraud Brut', 'MV Aÿ Grand Cru');
-- Renamed (the seed adds the correct names) and the ratafia removed — only where the new row exists.
delete from public.wine_vintage_facts f using public.wines_catalog c
 where f.search_key = c.search_key and c.producer = 'Henri Giraud'
   and (c.wine_name = 'Soléra S'
     or (c.wine_name = 'PR90 Perpetual Reserve' and exists (select 1 from public.wines_catalog k where k.producer = 'Henri Giraud' and k.wine_name = 'PR Perpetual Reserve'))
     or (c.wine_name = 'Rosé Argonne' and exists (select 1 from public.wines_catalog k where k.producer = 'Henri Giraud' and k.wine_name = 'Argonne Rosé')));
delete from public.wines_catalog c
 where c.producer = 'Henri Giraud'
   and (c.wine_name = 'Soléra S'
     or (c.wine_name = 'PR90 Perpetual Reserve' and exists (select 1 from public.wines_catalog k where k.producer = 'Henri Giraud' and k.wine_name = 'PR Perpetual Reserve'))
     or (c.wine_name = 'Rosé Argonne' and exists (select 1 from public.wines_catalog k where k.producer = 'Henri Giraud' and k.wine_name = 'Argonne Rosé')));
-- Charles Heidsieck: "Collection Crayères" is a range name, not a wine; Ambonnay region.
update public.wines_catalog set verification_status = 'implausible',
  verification_notes = 'Range name (library re-releases), not a wine — every bottle also names its cuvée (owner 2026-12-15)'
where producer = 'Charles Heidsieck' and wine_name = 'Collection Crayères';
update public.wines_catalog set region = 'Ambonnay, Montagne de Reims, Champagne, France'
where producer = 'Charles Heidsieck' and wine_name = 'Coteaux Champenois Ambonnay';
-- Rebuild these producers' ranges with the corrected catalogue.
delete from public.producer_range_cache where cache_key ilike '%giraud%' or cache_key ilike '%charles heidsieck%';

-- Brut Réserve Mis en Cave kept as an old label name (applied 2026-12-15).
update public.wines_catalog set verification_notes = 'Former / alternative label name of Charles Heidsieck Brut Réserve (front-label wording c.1997–2012; owner 2026-12-15)'
where producer = 'Charles Heidsieck' and wine_name = 'Brut Réserve Mis en Cave';
