-- Round 12 (southfrance), 2026-12-07: web-confirmed producer ranges (source URL on every row). LOADED 2026-12-07.
-- ---- DOMAINE TEMPIER (Bandol) ----
-- https://www.domainetempier.com/en/wines
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Domaine Tempier', 'Bandol Rouge', 'Bandol, Provence, France', NULL, 'Red', 'red'),  -- https://www.domainetempier.com/en/wines -- upgrade
  ('Domaine Tempier', 'Bandol Rosé', 'Bandol, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.domainetempier.com/en/wines -- upgrade
  ('Domaine Tempier', 'Bandol Blanc', 'Bandol, Provence, France', NULL, 'White', 'white'),  -- https://www.domainetempier.com/en/wines
  ('Domaine Tempier', 'Cabassaou', 'Bandol, Provence, France', NULL, 'Red', 'red'),  -- https://www.domainetempier.com/en/wines -- upgrade
  ('Domaine Tempier', 'La Tourtine', 'Bandol, Provence, France', NULL, 'Red', 'red'),  -- https://www.domainetempier.com/en/wines -- upgrade
  ('Domaine Tempier', 'La Migoua', 'Bandol, Provence, France', NULL, 'Red', 'red')  -- https://www.domainetempier.com/en/wines -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU PRADEAUX (Bandol) ----
-- https://www.rosenthalwinemerchant.com/growers/chateau-pradeaux-57286/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Château Pradeaux', 'Bandol Rouge', 'Bandol, Provence, France', 'Mourvèdre', 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/chateau-pradeaux-57286/ -- upgrade
  ('Château Pradeaux', 'Bandol Rosé', 'Bandol, Provence, France', 'Cinsault, Mourvèdre', 'Rosé', 'rosé'),  -- https://www.rosenthalwinemerchant.com/growers/chateau-pradeaux-57286/ -- upgrade
  ('Château Pradeaux', 'Bandol Rouge Cuvée Longue Garde', 'Bandol, Provence, France', 'Mourvèdre', 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/chateau-pradeaux-57286/
  ('Château Pradeaux', 'Bandol Rouge Les Lys', 'Bandol, Provence, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/chateau-pradeaux-57286/
  ('Château Pradeaux', 'Vesprée Bandol Rosé', 'Bandol, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.rosenthalwinemerchant.com/growers/chateau-pradeaux-57286/
  ('Château Pradeaux', 'Côtes de Provence Rosé', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé')  -- https://www.rosenthalwinemerchant.com/growers/chateau-pradeaux-57286/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU DE PIBARNON (Bandol) ----
-- https://www.skurnik.com/?p=232032
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Château de Pibarnon', 'Bandol Rosé', 'Bandol, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.skurnik.com/?p=232032 -- upgrade
  ('Château de Pibarnon', 'Bandol Rouge', 'Bandol, Provence, France', NULL, 'Red', 'red'),  -- https://www.skurnik.com/?p=232032
  ('Château de Pibarnon', 'Bandol Blanc', 'Bandol, Provence, France', NULL, 'White', 'white'),  -- https://www.skurnik.com/?p=232032
  ('Château de Pibarnon', 'Bandol Rosé Nuances', 'Bandol, Provence, France', NULL, 'Rosé', 'rosé')  -- https://www.skurnik.com/?p=232032
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU SIMONE (Palette) ----
-- https://www.skurnik.com/producer/chateau-simone/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Château Simone', 'Palette Blanc', 'Palette, Provence, France', 'Clairette, Grenache Blanc, Ugni Blanc', 'White', 'white'),  -- https://www.skurnik.com/producer/chateau-simone/ -- upgrade
  ('Château Simone', 'Palette Rouge', 'Palette, Provence, France', 'Grenache, Mourvèdre', 'Red', 'red')  -- https://www.skurnik.com/producer/chateau-simone/ -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU MINUTY (Côtes de Provence) ----
-- https://www.vinatis.com/minuty-chateau-minuty
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Château Minuty', 'M de Minuty', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.vinatis.com/minuty-chateau-minuty -- upgrade
  ('Château Minuty', 'Minuty Prestige', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.vinatis.com/minuty-chateau-minuty -- upgrade
  ('Château Minuty', '281 Rosé', 'Côtes de Provence, Provence, France', 'Grenache', 'Rosé', 'rosé')  -- https://www.vinatis.com/minuty-chateau-minuty -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINES OTT (Provence) ----
-- https://www.domaines-ott.com/en/wines
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Domaines Ott', 'Clos Mireille', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.domaines-ott.com/en/wines -- upgrade
  ('Domaines Ott', 'Château Romassan', 'Bandol, Provence, France', NULL, 'Rosé', 'rosé')  -- https://www.domaines-ott.com/en/wines -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU LÉOUBE (Côtes de Provence) ----
-- https://www.abelandcole.co.uk/love-by-leoube-rouge-chateau-leoube?cid=8578
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Château Léoube', 'Love by Léoube Rouge', 'Provence, France', 'Grenache, Syrah, Cabernet Sauvignon, Mourvèdre, Cinsault', 'Red', 'red')  -- https://www.abelandcole.co.uk/love-by-leoube-rouge-chateau-leoube?cid=8578
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU PEYRASSOL (Côtes de Provence) ----
-- https://www.peyrassol.com/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Château Peyrassol', 'Château Peyrassol', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.peyrassol.com/en/
  ('Château Peyrassol', 'Le Clos Peyrassol', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.peyrassol.com/en/
  ('Château Peyrassol', 'La Bastide Peyrassol', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.peyrassol.com/en/
  ('Château Peyrassol', '1204', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.peyrassol.com/en/
  ('Château Peyrassol', 'Les Commandeurs', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.peyrassol.com/en/
  ('Château Peyrassol', '#Lou', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé')  -- https://www.peyrassol.com/en/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU SAINTE MARGUERITE (Côtes de Provence Cru Classé) ----
-- https://www.12bouteilles.com/fr/519-chateau-sainte-marguerite
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Château Sainte Marguerite', 'Symphonie', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.12bouteilles.com/fr/519-chateau-sainte-marguerite -- upgrade
  ('Château Sainte Marguerite', 'Fantastique', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé')  -- https://www.12bouteilles.com/fr/519-chateau-sainte-marguerite -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MAISON MIRABEAU (Provence) ----
-- https://www.maisonmirabeau.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Mirabeau', 'X', 'Coteaux d''Aix-en-Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.maisonmirabeau.com/ -- upgrade
  ('Mirabeau', 'Pure Provence Rosé', 'Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.maisonmirabeau.com/
  ('Mirabeau', 'Classic Provence Rosé', 'Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.maisonmirabeau.com/
  ('Mirabeau', 'La Réserve Provence Rosé', 'Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.maisonmirabeau.com/
  ('Mirabeau', 'Etoile Rosé', 'Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.maisonmirabeau.com/
  ('Mirabeau', 'One Day Rosé', 'Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.maisonmirabeau.com/
  ('Mirabeau', 'Pret A Porter Rosé', 'Provence, France', NULL, 'Rosé', 'rosé')  -- https://www.maisonmirabeau.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MAS DE DAUMAS GASSAC (Languedoc) ----
-- https://www.bbr.com/producer-1721-mas-de-daumas-gassac
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Mas de Daumas Gassac', 'Mas de Daumas Gassac Rouge', 'Pays de l''Hérault, Languedoc, France', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://www.bbr.com/producer-1721-mas-de-daumas-gassac -- upgrade
  ('Mas de Daumas Gassac', 'Mas de Daumas Gassac Blanc', 'Pays de l''Hérault, Languedoc, France', 'Chardonnay, Viognier', 'White', 'white'),  -- https://www.bbr.com/producer-1721-mas-de-daumas-gassac -- upgrade
  ('Mas de Daumas Gassac', 'Cuvée Émile Peynaud', 'Pays de l''Hérault, Languedoc, France', NULL, 'Red', 'red')  -- https://www.bbr.com/producer-1721-mas-de-daumas-gassac
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE DE L'HORTUS (Pic Saint-Loup) ----
-- https://www.vinatis.com/maisons/domaine-de-l-hortus
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Domaine de l''Hortus', 'Grande Cuvée Rouge', 'Pic Saint-Loup, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.vinatis.com/maisons/domaine-de-l-hortus -- upgrade
  ('Domaine de l''Hortus', 'Pic Saint-Loup Grande Cuvée', 'Pic Saint-Loup, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.vinatis.com/maisons/domaine-de-l-hortus -- upgrade
  ('Domaine de l''Hortus', 'Grande Cuvée Blanc', 'Val de Montferrand, Languedoc, France', 'Chardonnay', 'White', 'white'),  -- https://www.vinatis.com/maisons/domaine-de-l-hortus -- upgrade
  ('Domaine de l''Hortus', 'Bergerie de l''Hortus Rouge', 'Pic Saint-Loup, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.vinatis.com/maisons/domaine-de-l-hortus
  ('Domaine de l''Hortus', 'Bergerie de l''Hortus Blanc', 'Val de Montferrand, Languedoc, France', NULL, 'White', 'white'),  -- https://www.vinatis.com/maisons/domaine-de-l-hortus
  ('Domaine de l''Hortus', 'Dit de l''Hortus L''Ombrée', 'Pic Saint-Loup, Languedoc, France', 'Syrah', 'Red', 'red')  -- https://www.vinatis.com/maisons/domaine-de-l-hortus
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE GAUBY (Roussillon) ----
-- https://www.thewinesociety.com/product/domaine-gauby-les-calcinaires-rouge-cotes-catalanes-2023-en.aspx
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Domaine Gauby', 'Les Calcinaires Rouge', 'Côtes Catalanes, Roussillon, France', NULL, 'Red', 'red'),  -- https://www.thewinesociety.com/product/domaine-gauby-les-calcinaires-rouge-cotes-catalanes-2023-en.aspx
  ('Domaine Gauby', 'Les Calcinaires Blanc', 'Côtes Catalanes, Roussillon, France', NULL, 'White', 'white'),  -- https://www.thewinesociety.com/product/domaine-gauby-les-calcinaires-rouge-cotes-catalanes-2023-en.aspx -- upgrade
  ('Domaine Gauby', 'La Muntada', 'Côtes du Roussillon Villages, Roussillon, France', 'Carignan, Grenache, Syrah', 'Red', 'red')  -- https://www.thewinesociety.com/product/domaine-gauby-les-calcinaires-rouge-cotes-catalanes-2023-en.aspx -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE GAUBY (Roussillon) - Vieilles Vignes ----
-- https://www.thewinesociety.com/in-bond/first-release-domaine-gauby-2024-23/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Domaine Gauby', 'Vieilles Vignes Rouge', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://www.thewinesociety.com/in-bond/first-release-domaine-gauby-2024-23/ -- upgrade
  ('Domaine Gauby', 'Vieilles Vignes Blanc', 'Roussillon, France', NULL, 'White', 'white')  -- https://www.thewinesociety.com/in-bond/first-release-domaine-gauby-2024-23/ -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU MONTUS / ALAIN BRUMONT (Madiran) ----
-- https://www.brumont.fr/en/presentation
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Château Montus', 'Prestige', 'Madiran, South West France, France', 'Tannat', 'Red', 'red'),  -- https://www.brumont.fr/en/presentation -- upgrade
  ('Château Montus', 'La Tyre', 'Madiran, South West France, France', NULL, 'Red', 'red'),  -- https://www.brumont.fr/en/presentation -- upgrade
  ('Alain Brumont', 'Torus', 'Madiran, South West France, France', NULL, 'Red', 'red')  -- https://www.brumont.fr/en/presentation
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU DU CÈDRE (Cahors) ----
-- https://www.chateauducedre.com/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Château du Cèdre', 'Charly', 'Cahors, South West France, France', 'Malbec', 'Red', 'red')  -- https://www.chateauducedre.com/en/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE TARIQUET (Côtes de Gascogne) ----
-- https://www.tariquet.com/en/our-wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance.sql)'
from (values
  ('Domaine de Tariquet', 'Classic', 'Côtes de Gascogne, South West France, France', 'Ugni Blanc, Colombard, Gros Manseng, Sauvignon Blanc', 'White', 'white'),  -- https://www.tariquet.com/en/our-wines/ -- upgrade
  ('Domaine de Tariquet', 'Premières Grives', 'Côtes de Gascogne, South West France, France', 'Gros Manseng', 'White', 'white'),  -- https://www.tariquet.com/en/our-wines/ -- upgrade
  ('Domaine de Tariquet', 'Dernières Grives', 'Côtes de Gascogne, South West France, France', 'Petit Manseng', 'Sweet', NULL),  -- https://www.tariquet.com/en/our-wines/ -- upgrade
  ('Domaine de Tariquet', 'Sauvignon', 'Côtes de Gascogne, South West France, France', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.tariquet.com/en/our-wines/
  ('Domaine de Tariquet', 'Chardonnay', 'Côtes de Gascogne, South West France, France', 'Chardonnay', 'White', 'white'),  -- https://www.tariquet.com/en/our-wines/
  ('Domaine de Tariquet', 'St-Amand Le Blanc', 'Côtes de Gascogne, South West France, France', 'Chardonnay, Gros Manseng, Sauvignon Blanc', 'White', 'white'),  -- https://www.tariquet.com/en/our-wines/
  ('Domaine de Tariquet', 'St-Amand Le Rosé', 'Côtes de Gascogne, South West France, France', 'Syrah, Marselan, Malbec', 'Rosé', 'rosé'),  -- https://www.tariquet.com/en/our-wines/
  ('Domaine de Tariquet', 'St-Amand Le Rouge', 'Côtes de Gascogne, South West France, France', 'Pinot Noir, Syrah', 'Red', 'red'),  -- https://www.tariquet.com/en/our-wines/
  ('Domaine de Tariquet', 'St-Amand Les Bulles', 'Comté Tolosan, South West France, France', 'Chenin Blanc, Chardonnay', 'Sparkling', 'white')  -- https://www.tariquet.com/en/our-wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

