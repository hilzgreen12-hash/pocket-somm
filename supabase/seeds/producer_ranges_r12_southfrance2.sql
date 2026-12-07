-- Round 12 (southfrance2), 2026-12-07: web-confirmed producer ranges (source URL on every row). LOADED 2026-12-07.
-- ---- MAS JULLIEN (Terrasses du Larzac) ----
-- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Mas Jullien', 'Carlan', 'Terrasses du Larzac, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp -- upgrade
  ('Mas Jullien', 'Depierre', 'Terrasses du Larzac, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp -- upgrade
  ('Mas Jullien', 'Les Etats d''Âme', 'Terrasses du Larzac, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp -- upgrade
  ('Mas Jullien', 'Lous Rougeos', 'Terrasses du Larzac, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp
  ('Mas Jullien', 'Autour de Jonquières', 'Terrasses du Larzac, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp
  ('Mas Jullien', 'La Brune', 'Terrasses du Larzac, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp
  ('Mas Jullien', 'Les Cailloutis', 'Terrasses du Larzac, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp
  ('Mas Jullien', 'Olivier Jullien Rouge', 'Terrasses du Larzac, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp
  ('Mas Jullien', 'Olivier Jullien Blanc', 'Pays d''Hérault, Languedoc, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp
  ('Mas Jullien', 'Vin d''une Nuit', 'Languedoc, France', NULL, 'Rosé', 'rosé')  -- https://www.idealwine.com/uk/domain/5565-Mas-Jullien.jsp
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE PEYRE ROSE (Languedoc) ----
-- https://www.idealwine.com/en/buy-wine/domain-Peyre%20Rose
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Domaine Peyre Rose', 'Clos des Cistes', 'Languedoc, Coteaux du Languedoc', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Peyre%20Rose -- upgrade
  ('Domaine Peyre Rose', 'Syrah Léone', 'Languedoc, Coteaux du Languedoc', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Peyre%20Rose -- upgrade
  ('Domaine Peyre Rose', 'Marlène n°3', 'Coteaux du Languedoc, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Peyre%20Rose
  ('Domaine Peyre Rose', 'Oro', 'Coteaux du Languedoc, Languedoc, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Peyre%20Rose
  ('Domaine Peyre Rose', 'Belle', 'Vin de France, Languedoc, France', NULL, 'Rosé', 'rosé')  -- https://www.idealwine.com/en/buy-wine/domain-Peyre%20Rose
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE DE LA GRANGE DES PÈRES (Languedoc) ----
-- https://www.idealwine.com/en/buy-wine/domain-Grange%20des%20P%C3%A8res
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Domaine de la Grange des Pères', 'La Grange des Pères Rouge', 'Pays de l''Hérault, Languedoc', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Grange%20des%20P%C3%A8res -- upgrade
  ('Domaine de la Grange des Pères', 'La Grange des Pères Blanc', 'Pays de l''Hérault, Languedoc', NULL, 'White', 'white')  -- https://www.idealwine.com/en/buy-wine/domain-Grange%20des%20P%C3%A8res -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE D'AUPILHAC (Montpeyroux) ----
-- https://www.idealwine.com/en/buy-wine/domain-Aupilhac
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Domaine d''Aupilhac', 'Montpeyroux Rouge', 'Montpeyroux, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Aupilhac -- upgrade
  ('Domaine d''Aupilhac', 'Le Carignan', 'Montpeyroux, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Aupilhac -- upgrade
  ('Domaine d''Aupilhac', 'Les Cocalières', 'Montpeyroux, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Aupilhac -- upgrade
  ('Domaine d''Aupilhac', 'Les Cocalières Blanc', 'Languedoc, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Aupilhac
  ('Domaine d''Aupilhac', 'Lou Maset', 'Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Aupilhac
  ('Domaine d''Aupilhac', 'Le Cinsault', 'Vin de France, Languedoc, France', 'Cinsault', 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Aupilhac
  ('Domaine d''Aupilhac', 'La Boda', 'Montpeyroux, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Aupilhac
  ('Domaine d''Aupilhac', 'Le Clos', 'Montpeyroux, Languedoc, France', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Aupilhac
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU DE LA NÉGLY (La Clape) ----
-- https://www.idealwine.com/en/buy-wine/domain-La%20N%C3%A9gly
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Château de la Negly', 'La Côte Languedoc Rouge', 'La Clape, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-La%20N%C3%A9gly -- upgrade
  ('Château de la Negly', 'Clos des Truffiers', 'La Clape, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-La%20N%C3%A9gly
  ('Château de la Negly', 'La Falaise', 'La Clape, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-La%20N%C3%A9gly
  ('Château de la Negly', 'La Porte du Ciel', 'La Clape, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-La%20N%C3%A9gly
  ('Château de la Negly', 'L''Ancely', 'La Clape, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-La%20N%C3%A9gly
  ('Château de la Negly', 'La Brise Marine', 'La Clape, Languedoc, France', NULL, 'White', 'white')  -- https://www.idealwine.com/en/buy-wine/domain-La%20N%C3%A9gly
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CLOS DES FÉES (Roussillon) ----
-- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Clos des Fées', 'Le Clos des Fées', 'Côtes du Roussillon Villages', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees -- upgrade
  ('Clos des Fées', 'Vieilles Vignes', 'Côtes du Roussillon Villages', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees -- upgrade
  ('Clos des Fées', 'La Petite Sibérie', 'Côtes du Roussillon Villages', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees -- upgrade
  ('Clos des Fées', 'Les Sorcières Rouge', 'Côtes du Roussillon, Roussillon, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees
  ('Clos des Fées', 'Les Sorcières Blanc', 'Côtes du Roussillon, Roussillon, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees
  ('Clos des Fées', 'L''Apprentie Sorcière', 'Côtes du Roussillon, Roussillon, France', NULL, 'Rosé', 'rosé'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees
  ('Clos des Fées', 'De Battre Mon Coeur S''est Arrêté', 'Côtes Catalanes, Roussillon, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees
  ('Clos des Fées', 'Un Faune avec son Fifre', 'Côtes Catalanes, Roussillon, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees
  ('Clos des Fées', 'Modeste', 'Côtes Catalanes, Roussillon, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees
  ('Clos des Fées', 'Vieilles Vignes Blanc', 'Côtes Catalanes, Roussillon, France', NULL, 'White', 'white')  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20des%20Fees
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MAS AMIEL (Maury) ----
-- https://www.idealwine.com/en/buy-wine/domain-Mas%20Amiel
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Mas Amiel', 'Maury Vintage', 'Maury, Roussillon', NULL, 'Fortified', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Mas%20Amiel -- upgrade
  ('Mas Amiel', 'Maury Vintage Réserve', 'Maury, Roussillon, France', NULL, 'Fortified', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Mas%20Amiel
  ('Mas Amiel', 'Maury 20 Ans d''Âge', 'Maury, Roussillon, France', NULL, 'Fortified', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Mas%20Amiel
  ('Mas Amiel', 'Maury 30 Ans d''Âge', 'Maury, Roussillon, France', NULL, 'Fortified', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Mas%20Amiel
  ('Mas Amiel', 'Maury 40 Ans d''Âge', 'Maury, Roussillon, France', NULL, 'Fortified', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Mas%20Amiel
  ('Mas Amiel', 'Maury Sec Altitude 433M', 'Maury, Roussillon, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Mas%20Amiel
  ('Mas Amiel', 'Maury Sec Vers le Nord', 'Maury, Roussillon, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Mas%20Amiel
  ('Mas Amiel', 'Altaïr', 'Côtes du Roussillon, Roussillon, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Mas%20Amiel
  ('Mas Amiel', 'Muscat de Rivesaltes', 'Muscat de Rivesaltes, Roussillon, France', NULL, 'Sweet', NULL)  -- https://www.idealwine.com/en/buy-wine/domain-Mas%20Amiel
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE LAFAGE (Roussillon) ----
-- https://domaine-lafage.com/en/our-wines/reds/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Domaine Lafage', 'Nicolas', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Léa', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Cayrol', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Narassa', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Le Vignon', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Les Onze Terrasses', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Authentique', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Cabirau Rouge', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Arqueta', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Chimères', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Double Passage', 'Roussillon, France', NULL, 'Red', 'red'),  -- https://domaine-lafage.com/en/our-wines/reds/
  ('Domaine Lafage', 'Cadireta', 'Roussillon, France', NULL, 'White', 'white'),  -- https://domaine-lafage.com/en/our-wines/whites/
  ('Domaine Lafage', 'Cabirau Blanc', 'Roussillon, France', NULL, 'White', 'white'),  -- https://domaine-lafage.com/en/our-wines/whites/
  ('Domaine Lafage', 'Cantaca', 'Roussillon, France', NULL, 'White', 'white'),  -- https://domaine-lafage.com/en/our-wines/whites/
  ('Domaine Lafage', 'Miraflors', 'Roussillon, France', NULL, 'Rosé', 'rosé'),  -- https://domaine-lafage.com/en/our-wines/roses/
  ('Domaine Lafage', 'Gallica', 'Roussillon, France', NULL, 'Rosé', 'rosé'),  -- https://domaine-lafage.com/en/our-wines/roses/
  ('Domaine Lafage', 'Maury Grenat', 'Maury, Roussillon, France', NULL, 'Fortified', NULL),  -- https://domaine-lafage.com/en/our-wines/sweet-wines/
  ('Domaine Lafage', 'Ambré Hors d''Âge', 'Roussillon, France', NULL, 'Fortified', NULL)  -- https://domaine-lafage.com/en/our-wines/sweet-wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ARROGANT FROG / DOMAINES PAUL MAS (Languedoc) ----
-- https://www.paulmas.com/en/brands-signatures/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Arrogant Frog', 'Chardonnay Viognier', 'Pays d''Oc, Languedoc, France', 'Chardonnay, Viognier', 'White', 'white'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Arrogant Frog', 'Château Arrogant Frog Limoux Rouge', 'Limoux, Languedoc, France', NULL, 'Red', 'red'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Arrogant Frog', 'Château Arrogant Frog Limoux Blanc', 'Limoux, Languedoc, France', NULL, 'White', 'white'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Côté Mas Rouge', 'Pays d''Oc, Languedoc, France', 'Syrah, Grenache', 'Red', 'red'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Côté Mas Blanc', 'Pays d''Oc, Languedoc, France', 'Sauvignon Blanc, Vermentino', 'White', 'white'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Côté Mas Rosé Aurore', 'Pays d''Oc, Languedoc, France', NULL, 'Rosé', 'rosé'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Réserve Viognier', 'Pays d''Oc, Languedoc, France', 'Viognier', 'White', 'white'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Réserve Chardonnay', 'Pays d''Oc, Languedoc, France', 'Chardonnay', 'White', 'white'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Vermentino', 'Pays d''Oc, Languedoc, France', 'Vermentino', 'White', 'white'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Merlot', 'Pays d''Oc, Languedoc, France', 'Merlot', 'Red', 'red'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Vignes de Nicole Cabernet Sauvignon Syrah', 'Pays d''Oc, Languedoc, France', 'Cabernet Sauvignon, Syrah', 'Red', 'red'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Vignes de Nicole Cabernet Sauvignon Merlot', 'Pays d''Oc, Languedoc, France', 'Cabernet Sauvignon, Merlot', 'Red', 'red'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Vignes de Nicole Assemblage Blanc', 'Pays d''Oc, Languedoc, France', 'Chardonnay, Viognier', 'White', 'white'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Vignes de Nicole Rosé', 'Pays d''Oc, Languedoc, France', NULL, 'Rosé', 'rosé'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Cuvée Secrète Syrah', 'Pays d''Oc, Languedoc, France', 'Syrah', 'Red', 'red'),  -- https://www.paulmas.com/en/brands-signatures/
  ('Paul Mas', 'Cuvée Secrète Pinot Noir', 'Pays d''Oc, Languedoc, France', 'Pinot Noir', 'Red', 'red')  -- https://www.paulmas.com/en/brands-signatures/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU PAUL MAS (Pézenas) ----
-- https://www.paulmas.com/en/domains/chateau-paul-mas/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Château Paul Mas', 'Belluguette', 'Languedoc, France', NULL, 'White', 'white')  -- https://www.paulmas.com/en/domains/chateau-paul-mas/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- AIX / MAISON SAINT AIX (Coteaux d'Aix-en-Provence) ----
-- https://www.aixrose.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('AIX', 'Rosé', 'Côtes de Provence, Provence, France', NULL, 'Rosé', 'rosé'),  -- https://www.aixrose.com/ -- upgrade
  ('AIX', 'White', 'Provence, France', NULL, 'White', 'white')  -- https://www.aixrose.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU VIGNELAURE (Coteaux d'Aix-en-Provence) ----
-- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Vignelaure
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Château Vignelaure', 'Rouge', 'Coteaux d''Aix-en-Provence', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Vignelaure -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU MIRAVAL (Côtes de Provence) ----
-- https://www.idealwine.com/en/buy-wine/domain-Miraval
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Château Miraval', 'Miraval Rosé', 'Côtes de Provence', NULL, 'Rosé', 'rosé'),  -- https://www.idealwine.com/en/buy-wine/domain-Miraval -- upgrade
  ('Château Miraval', 'Miraval Blanc', 'Côtes de Provence', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Miraval -- upgrade
  ('Château Miraval', 'Studio by Miraval Rosé', 'Côtes de Provence', NULL, 'Rosé', 'rosé')  -- https://www.idealwine.com/en/buy-wine/domain-Miraval -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU DU CÈDRE (Cahors) - full range ----
-- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20du%20C%C3%A8dre
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Château du Cèdre', NULL, 'Cahors, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20du%20C%C3%A8dre
  ('Château du Cèdre', 'Le Cèdre', 'Cahors', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20du%20C%C3%A8dre -- upgrade
  ('Château du Cèdre', 'GC', 'Cahors', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20du%20C%C3%A8dre -- upgrade
  ('Château du Cèdre', 'Héritage', 'Cahors, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20du%20C%C3%A8dre
  ('Château du Cèdre', 'Juveniles', 'Cahors, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20du%20C%C3%A8dre
  ('Château du Cèdre', 'Le Cèdre Blanc', 'Côtes du Lot, South West France, France', NULL, 'White', 'white')  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20du%20C%C3%A8dre
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU LAGRÉZETTE (Cahors) ----
-- https://www.idealwine.com/en/buy-wine/domain-Lagrezette
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Château Lagrézette', NULL, 'Cahors', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Lagrezette -- upgrade
  ('Château Lagrezette', 'Dame Honneur', 'Cahors', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Lagrezette -- upgrade
  ('Château Lagrézette', 'Le Pigeonnier', 'Cahors', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Lagrezette -- upgrade
  ('Château Lagrézette', 'Paragon', 'Cahors, South West France, France', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Lagrezette
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CLOS TRIGUEDINA (Cahors) ----
-- https://www.idealwine.com/en/buy-wine/domain-Clos%20Triguedina
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Clos Triguedina', NULL, 'Cahors', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20Triguedina -- upgrade
  ('Clos Triguedina', 'Prince Probus', 'Cahors', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20Triguedina -- upgrade
  ('Clos Triguedina', 'New Black Wine', 'Cahors, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20Triguedina
  ('Clos Triguedina', 'Au Coin du Bois', 'Cahors, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20Triguedina
  ('Clos Triguedina', 'Petites Cailles', 'Cahors, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20Triguedina
  ('Clos Triguedina', 'Les Galets', 'Cahors, South West France, France', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20Triguedina
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU DE CHAMBERT (Cahors) ----
-- https://www.chateaudechambert.com/en/wines-grand-vin.html
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Château de Chambert', 'Grand Vin', 'Cahors, South West France, France', 'Malbec', 'Red', 'red'),  -- https://www.chateaudechambert.com/en/wines-grand-vin.html
  ('Château de Chambert', 'Cuvée Orphée', 'Cahors, South West France, France', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20de%20Chambert
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU BOUSCASSÉ / ALAIN BRUMONT (Madiran) ----
-- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Bouscass%C3%A9
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Château Bouscassé', NULL, 'Madiran', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Bouscass%C3%A9 -- upgrade
  ('Château Bouscassé', 'Vieilles Vignes', 'Madiran', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Bouscass%C3%A9 -- upgrade
  ('Château Bouscassé', 'Brumaire', 'Pacherenc du Vic-Bilh, South West France, France', NULL, 'Sweet', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Bouscass%C3%A9
  ('Château Bouscassé', 'Vendémiaire', 'Pacherenc du Vic-Bilh, South West France, France', NULL, 'Sweet', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Bouscass%C3%A9
  ('Château Bouscassé', 'Frimaire', 'Pacherenc du Vic-Bilh, South West France, France', NULL, 'Sweet', NULL)  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Bouscass%C3%A9
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINE CAUHAPÉ (Jurançon) ----
-- https://www.idealwine.com/en/buy-wine/domain-Cauhap%C3%A9
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Domaine Cauhapé', 'Geyser', 'Jurançon, South West France, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Cauhap%C3%A9
  ('Domaine Cauhapé', 'La Canopée', 'Jurançon, South West France, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Cauhap%C3%A9
  ('Domaine Cauhapé', 'Sève d''Automne', 'Jurançon, South West France, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Cauhap%C3%A9
  ('Domaine Cauhapé', 'Ballet d''Octobre', 'Jurançon, South West France, France', NULL, 'Sweet', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Cauhap%C3%A9
  ('Domaine Cauhapé', 'Symphonie de Novembre', 'Jurançon, South West France, France', NULL, 'Sweet', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Cauhap%C3%A9
  ('Domaine Cauhapé', 'Noblesse du Temps', 'Jurançon, South West France, France', NULL, 'Sweet', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Cauhap%C3%A9
  ('Domaine Cauhapé', 'Quintessence du Petit Manseng', 'Jurançon, South West France, France', 'Petit Manseng', 'Sweet', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Cauhap%C3%A9
  ('Domaine Cauhapé', 'Quatuor', 'Jurançon, South West France, France', NULL, 'Sweet', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Cauhap%C3%A9
  ('Domaine Cauhapé', 'Folie de Janvier', 'Jurançon, South West France, France', NULL, 'Sweet', NULL)  -- https://www.idealwine.com/en/buy-wine/domain-Cauhap%C3%A9
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CLOS UROULAT (Jurançon) ----
-- https://www.idealwine.com/en/buy-wine/domain-Clos%20Uroulat
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Clos Uroulat', NULL, 'Jurançon, South West France, France', NULL, 'Sweet', NULL),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20Uroulat
  ('Clos Uroulat', 'La Petite Hours', 'Jurançon, South West France, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20Uroulat
  ('Clos Uroulat', 'Cuvée Marie', 'Jurançon, South West France, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20Uroulat
  ('Clos Uroulat', 'Gemini', 'Vin de France, South West France, France', NULL, 'White', 'white')  -- https://www.idealwine.com/en/buy-wine/domain-Clos%20Uroulat
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU TOUR DES GENDRES (Bergerac) ----
-- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Tour%20des%20Gendres
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Château Tour des Gendres', 'La Gloire de Mon Père', 'Bergerac', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Tour%20des%20Gendres -- upgrade
  ('Château Tour des Gendres', 'Moulin des Dames', 'Bergerac Sec', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Tour%20des%20Gendres -- upgrade
  ('Château Tour des Gendres', 'Cantalouette', 'Bergerac, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Tour%20des%20Gendres
  ('Château Tour des Gendres', 'Les Anciens Francs', 'Bergerac, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Tour%20des%20Gendres
  ('Château Tour des Gendres', 'Cuvée des Conti', 'Bergerac, South West France, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Tour%20des%20Gendres
  ('Château Tour des Gendres', 'Parcellaire Les Gendres', 'Côtes de Bergerac, South West France, France', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Ch%C3%A2teau%20Tour%20des%20Gendres
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ELIAN DA ROS (Côtes du Marmandais) ----
-- https://www.idealwine.com/en/buy-wine/domain-Elian%20Da%20Ros
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Elian Da Ros', 'Clos Baquey', 'Côtes du Marmandais, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Elian%20Da%20Ros
  ('Elian Da Ros', 'Le Vin est une Fête', 'Côtes du Marmandais, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Elian%20Da%20Ros
  ('Elian Da Ros', 'Chante Coucou', 'Côtes du Marmandais, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Elian%20Da%20Ros
  ('Elian Da Ros', 'Le Vignoble d''Élian', 'Côtes du Marmandais, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Elian%20Da%20Ros
  ('Elian Da Ros', 'Abouriou', 'Côtes du Marmandais, South West France, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Elian%20Da%20Ros
  ('Elian Da Ros', 'Coucou Blanc', 'Côtes du Marmandais, South West France, France', NULL, 'White', 'white')  -- https://www.idealwine.com/en/buy-wine/domain-Elian%20Da%20Ros
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PLAIMONT (Saint Mont / Gascogne) ----
-- https://www.plaimont.com/fr/vignobles/cuvees-phares
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_southfrance2.sql)'
from (values
  ('Plaimont', 'Le Faîte', 'Saint Mont, South West France, France', NULL, 'Red', 'red'),  -- https://www.plaimont.com/fr/vignobles/cuvees-phares
  ('Plaimont', 'Monastère', 'Saint Mont, South West France, France', NULL, 'Red', 'red'),  -- https://www.plaimont.com/fr/vignobles/cuvees-phares
  ('Plaimont', 'Colombelle', 'Côtes de Gascogne, South West France, France', NULL, 'White', 'white'),  -- https://www.plaimont.com/fr/vignobles/cuvees-phares
  ('Plaimont', 'Cépages d''Auteurs Rouge', 'Saint Mont, South West France, France', NULL, 'Red', 'red'),  -- https://www.plaimont.com/en/
  ('Plaimont', 'Colombard de Vieilles Vignes', 'Côtes de Gascogne, South West France, France', 'Colombard', 'White', 'white'),  -- https://www.plaimont.com/en/
  ('Plaimont', 'Gratitude', 'Côtes de Gascogne, South West France, France', NULL, 'Red', 'red')  -- https://www.plaimont.com/en/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
