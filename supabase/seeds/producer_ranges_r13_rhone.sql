-- ---- Domaine Pierre Usseglio (Châteauneuf-du-Pape) ----
-- https://www.justerinis.com/fine-wines/france/rhone/pierre-usseglio/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Pierre Usseglio', 'Châteauneuf-du-Pape Réserve des Deux Frères', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/france/rhone/pierre-usseglio/
  ('Domaine Pierre Usseglio', 'Cuvée de Mon Aïeul', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/france/rhone/pierre-usseglio/ -- upgrade
  ('Domaine Pierre Usseglio', 'Châteauneuf-du-Pape Blanc', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio -- upgrade
  ('Domaine Pierre Usseglio', 'Châteauneuf-du-Pape Cuvée du Cinquantenaire', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Marc Sorrel (Hermitage) ----
-- https://www.justerinis.com/fine-wines/france/rhone/marc-sorrel
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Marc Sorrel', 'Hermitage Le Gréal', 'Hermitage, Rhône, France', NULL, 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/france/rhone/marc-sorrel -- upgrade
  ('Domaine Marc Sorrel', 'Hermitage Les Rocoules', 'Hermitage, Rhône, France', NULL, 'White', 'white')  -- https://www.justerinis.com/fine-wines/france/rhone/marc-sorrel -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine André Perret (Condrieu / Saint-Joseph) ----
-- https://www.justerinis.com/fine-wines/france/rhone/andre-perret
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine André Perret', 'Condrieu', 'Condrieu, Rhône, France', 'Viognier', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/france/rhone/andre-perret -- upgrade
  ('Domaine André Perret', 'Condrieu Clos Chanson', 'Condrieu, Rhône, France', 'Viognier', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/france/rhone/andre-perret -- upgrade
  ('Domaine André Perret', 'Condrieu Coteau du Chéry', 'Condrieu, Rhône, France', 'Viognier', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/france/rhone/andre-perret -- upgrade
  ('André Perret', 'Condrieu', 'Condrieu, Rhône, France', 'Viognier', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/france/rhone/andre-perret -- upgrade
  ('André Perret', 'Condrieu Coteau du Chéry', 'Condrieu, Rhône, France', 'Viognier', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/france/rhone/andre-perret -- upgrade
  ('Domaine André Perret', 'Saint-Joseph', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/france/rhone/andre-perret
  ('Domaine André Perret', 'Saint-Joseph Les Grisières', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/france/rhone/andre-perret
  ('Domaine André Perret', 'Saint-Joseph Blanc', 'Saint-Joseph, Rhône, France', NULL, 'White', 'white')  -- https://www.justerinis.com/fine-wines/france/rhone/andre-perret
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine du Vieux Télégraphe (Châteauneuf-du-Pape) ----
-- https://www.justerinis.com/fine-wines/france/rhone/domaine-du-vieux-telegraphe
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine du Vieux Télégraphe', 'Télégramme', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red')  -- https://www.justerinis.com/fine-wines/france/rhone/domaine-du-vieux-telegraphe -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Thierry Allemand (Cornas) ----
-- https://www.justerinis.com/fine-wines/france/rhone/thierry-allemand
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Thierry Allemand', 'Reynard', 'Cornas, Rhône, France', 'Syrah', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/france/rhone/thierry-allemand -- upgrade
  ('Thierry Allemand', 'Chaillot', 'Cornas, Rhône, France', 'Syrah', 'Red', 'red')  -- https://www.justerinis.com/fine-wines/france/rhone/thierry-allemand -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Clos des Papes (Châteauneuf-du-Pape) ----
-- https://www.justerinis.com/fine-wines/france/rhone/paul-avril
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Clos des Papes', 'Clos des Papes', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/france/rhone/paul-avril -- upgrade
  ('Clos des Papes', 'Clos des Papes Blanc', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'White', 'white')  -- https://www.justerinis.com/fine-wines/france/rhone/paul-avril -- upgrade
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Pierre Coursodon (Saint-Joseph) ----
-- https://www.domaine-coursodon.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Pierre Coursodon', 'L''Olivaie', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.domaine-coursodon.com/ -- upgrade
  ('Domaine Pierre Coursodon', 'La Sensonne', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.domaine-coursodon.com/ -- upgrade
  ('Domaine Pierre Coursodon', 'Le Paradis Saint-Pierre', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.domaine-coursodon.com/ -- upgrade
  ('Domaine Pierre Coursodon', 'Le Paradis Saint-Pierre Blanc', 'Saint-Joseph, Rhône, France', NULL, 'White', 'white'),  -- https://www.domaine-coursodon.com/
  ('Domaine Pierre Coursodon', 'Silice', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.domaine-coursodon.com/
  ('Domaine Pierre Coursodon', 'Silice Blanc', 'Saint-Joseph, Rhône, France', NULL, 'White', 'white')  -- https://www.domaine-coursodon.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Clusel-Roch (Côte-Rôtie / Condrieu) ----
-- https://www.clusel-roch.fr/les-vins
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Clusel-Roch', 'Côte-Rôtie Les Grandes Places', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.clusel-roch.fr/les-vins -- upgrade
  ('Domaine Clusel-Roch', 'Côte-Rôtie Les Schistes', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.clusel-roch.fr/les-vins
  ('Domaine Clusel-Roch', 'Côte-Rôtie La Viallière', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.clusel-roch.fr/les-vins
  ('Domaine Clusel-Roch', 'Côte-Rôtie Le Champon', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.clusel-roch.fr/les-vins
  ('Domaine Clusel-Roch', 'Côte-Rôtie Les Cinq Lieux', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.clusel-roch.fr/les-vins
  ('Domaine Clusel-Roch', 'Condrieu Verchery', 'Condrieu, Rhône, France', NULL, 'White', 'white')  -- https://www.clusel-roch.fr/les-vins
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Garon (Ampuis) ----
-- https://domainegaron.fr/nos-vins/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Garon', 'Condrieu Carmen', 'Condrieu, Rhône, France', NULL, 'White', 'white'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Condrieu La Vieille Maison', 'Condrieu, Rhône, France', NULL, 'White', 'white'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Saint-Joseph Agricolis', 'Saint-Joseph, Rhône, France', 'Roussanne, Marsanne', 'White', 'white'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Hermitage Fossyl', 'Hermitage, Rhône, France', NULL, 'White', 'white'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Saint-Péray Amadelphe', 'Saint-Péray, Rhône, France', 'Marsanne, Roussanne', 'White', 'white'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Crozes-Hermitage Around the Rhône', 'Crozes-Hermitage, Rhône, France', 'Syrah', 'Red', 'red'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Saint-Joseph Agricola', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Hermitage Colysée', 'Hermitage, Rhône, France', NULL, 'Red', 'red'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Cornas Les Prés', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Côte-Rôtie La Triote', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Côte-Rôtie Lancement', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Côte-Rôtie Le Combard', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Côte-Rôtie Les Rochins', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://domainegaron.fr/nos-vins/
  ('Domaine Garon', 'Côte-Rôtie Sybarine', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red')  -- https://domainegaron.fr/nos-vins/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Château-Grillet (Château-Grillet) ----
-- https://chateau-grillet.com/les-vins/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Château-Grillet', 'Château-Grillet', 'Château-Grillet, Rhône, France', 'Viognier', 'White', 'white'),  -- https://chateau-grillet.com/les-vins/ -- upgrade
  ('Château-Grillet', 'Condrieu La Carthery', 'Condrieu, Rhône, France', 'Viognier', 'White', 'white')  -- https://chateau-grillet.com/les-vins/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine de Cristia (Châteauneuf-du-Pape) ----
-- https://www.cristia.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine de Cristia', 'Châteauneuf-du-Pape', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.cristia.com/ -- upgrade
  ('Domaine de Cristia', 'Châteauneuf-du-Pape Blanc', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'White', 'white'),  -- https://www.cristia.com/ -- upgrade
  ('Domaine de Cristia', 'Châteauneuf-du-Pape Renaissance', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.cristia.com/ -- upgrade
  ('Domaine de Cristia', 'Châteauneuf-du-Pape Vieilles Vignes', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red')  -- https://www.cristia.com/nos-vins
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Guillaume Gilles (Cornas) ----
-- https://www.rosenthalwinemerchant.com/growers/guillaume-gilles-569/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Guillaume Gilles', 'Cornas', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/guillaume-gilles-569/
  ('Guillaume Gilles', 'Cornas Nouvelle R Les Rieux', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/guillaume-gilles-569/
  ('Guillaume Gilles', 'Saint-Péray', 'Saint-Péray, Rhône, France', NULL, 'White', 'white'),  -- https://www.rosenthalwinemerchant.com/growers/guillaume-gilles-569/
  ('Guillaume Gilles', 'Côtes du Rhône Les Peyrouses Rouge', 'Côtes du Rhône, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/guillaume-gilles-569/
  ('Guillaume Gilles', 'Côtes du Rhône Les Peyrouses Blanc', 'Côtes du Rhône, Rhône, France', NULL, 'White', 'white')  -- https://www.rosenthalwinemerchant.com/growers/guillaume-gilles-569/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Levet (Côte-Rôtie) ----
-- https://www.rosenthalwinemerchant.com/growers/vignobles-levet-772/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Levet', 'Côte-Rôtie', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/vignobles-levet-772/ -- upgrade
  ('Domaine Levet', 'Côte-Rôtie La Chavaroche', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/vignobles-levet-772/ -- upgrade
  ('Bernard Levet', 'Côte-Rôtie La Chavaroche', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/vignobles-levet-772/ -- upgrade
  ('Domaine Levet', 'Côte-Rôtie Les Journaries', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/vignobles-levet-772/
  ('Domaine Levet', 'Condrieu', 'Condrieu, Rhône, France', NULL, 'White', 'white')  -- https://www.rosenthalwinemerchant.com/growers/vignobles-levet-772/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Lionnet (Cornas) ----
-- https://www.rosenthalwinemerchant.com/growers/domaine-lionnet-79420/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Lionnet', 'Cornas Terre Brûlée', 'Cornas, Rhône, France', 'Syrah', 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/domaine-lionnet-79420/ -- upgrade
  ('Domaine Lionnet', 'Cornas Pur Granit', 'Cornas, Rhône, France', 'Syrah', 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/domaine-lionnet-79420/
  ('Domaine Lionnet', 'Cornas Chaillot', 'Cornas, Rhône, France', 'Syrah', 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/domaine-lionnet-79420/
  ('Domaine Lionnet', 'Saint-Joseph Blanc Pierre Blanche', 'Saint-Joseph, Rhône, France', NULL, 'White', 'white'),  -- https://www.rosenthalwinemerchant.com/growers/domaine-lionnet-79420/
  ('Domaine Lionnet', 'Saint-Joseph Rouge Terre Neuve', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/domaine-lionnet-79420/
  ('Domaine Lionnet', 'Vin de France Rien Que du Carignan', 'Rhône, France', 'Carignan', 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/domaine-lionnet-79420/
  ('Domaine Lionnet', 'Vin de France Rien Que du Mourvèdre', 'Rhône, France', 'Mourvèdre', 'Red', 'red')  -- https://www.rosenthalwinemerchant.com/growers/domaine-lionnet-79420/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Bois de Boursan (Châteauneuf-du-Pape) ----
-- https://www.rosenthalwinemerchant.com/growers/bois-de-boursan-134/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Bois de Boursan', 'Châteauneuf-du-Pape Tradition', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/bois-de-boursan-134/
  ('Bois de Boursan', 'Châteauneuf-du-Pape Cuvée des Félix', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/bois-de-boursan-134/
  ('Bois de Boursan', 'Châteauneuf-du-Pape Blanc', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'White', 'white')  -- https://www.rosenthalwinemerchant.com/growers/bois-de-boursan-134/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine du Gour de Chaule (Gigondas) ----
-- https://www.rosenthalwinemerchant.com/growers/domaine-gour-de-chaule-84063/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine du Gour de Chaule', 'Gigondas Cuvée Les Jardinières', 'Gigondas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/domaine-gour-de-chaule-84063/
  ('Domaine du Gour de Chaule', 'Gigondas La Numéro Huit', 'Gigondas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/domaine-gour-de-chaule-84063/
  ('Domaine du Gour de Chaule', 'Gigondas Rosé', 'Gigondas, Rhône, France', NULL, 'Rosé', 'rosé'),  -- https://www.rosenthalwinemerchant.com/growers/domaine-gour-de-chaule-84063/
  ('Domaine du Gour de Chaule', 'Côtes du Rhône La Vigneronne', 'Côtes du Rhône, Rhône, France', NULL, 'Red', 'red')  -- https://www.rosenthalwinemerchant.com/growers/domaine-gour-de-chaule-84063/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Xavier Gérard (Côte-Rôtie / Condrieu) ----
-- https://www.rosenthalwinemerchant.com/growers/xavier-gerard-64536/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Xavier Gérard', 'Côte-Rôtie', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/xavier-gerard-64536/ -- upgrade
  ('Domaine Xavier Gérard', 'Côte-Rôtie La Landonne', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/xavier-gerard-64536/
  ('Domaine Xavier Gérard', 'Côte-Rôtie Mollard', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/xavier-gerard-64536/
  ('Domaine Xavier Gérard', 'Condrieu L''Arbuel', 'Condrieu, Rhône, France', NULL, 'White', 'white'),  -- https://www.rosenthalwinemerchant.com/growers/xavier-gerard-64536/
  ('Domaine Xavier Gérard', 'Condrieu Côte Châtillon', 'Condrieu, Rhône, France', NULL, 'White', 'white'),  -- https://www.rosenthalwinemerchant.com/growers/xavier-gerard-64536/
  ('Domaine Xavier Gérard', 'Condrieu Marmouzin', 'Condrieu, Rhône, France', NULL, 'White', 'white'),  -- https://www.rosenthalwinemerchant.com/growers/xavier-gerard-64536/
  ('Domaine Xavier Gérard', 'Saint-Joseph Le Blanchard', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/xavier-gerard-64536/
  ('Domaine Xavier Gérard', 'Saint-Joseph Lacombe Saint Pierre', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.rosenthalwinemerchant.com/growers/xavier-gerard-64536/
  ('Domaine Xavier Gérard', 'Collines Rhodaniennes Viognier Le Replat', 'Collines Rhodaniennes, Rhône, France', 'Viognier', 'White', 'white')  -- https://www.rosenthalwinemerchant.com/growers/xavier-gerard-64536/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Montirius (Vacqueyras / Gigondas) ----
-- https://www.flintwines.com/producers/domaine-montirius
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Montirius', 'Gigondas Le Clos', 'Gigondas, Rhône, France', 'Grenache, Mourvèdre', 'Red', 'red'),  -- https://www.flintwines.com/producers/domaine-montirius -- upgrade
  ('Domaine Montirius', 'Gigondas La Tour', 'Gigondas, Rhône, France', 'Grenache, Mourvèdre', 'Red', 'red'),  -- https://www.flintwines.com/producers/domaine-montirius
  ('Domaine Montirius', 'Gigondas Terre des Aînés', 'Gigondas, Rhône, France', 'Grenache, Mourvèdre', 'Red', 'red'),  -- https://www.flintwines.com/producers/domaine-montirius
  ('Domaine Montirius', 'Vacqueyras Le Clos', 'Vacqueyras, Rhône, France', 'Grenache, Syrah', 'Red', 'red'),  -- https://www.flintwines.com/producers/domaine-montirius -- upgrade
  ('Domaine Montirius', 'Vacqueyras Le Village', 'Vacqueyras, Rhône, France', 'Grenache, Syrah', 'Red', 'red'),  -- https://www.flintwines.com/producers/domaine-montirius
  ('Domaine Montirius', 'Vacqueyras Garrigues', 'Vacqueyras, Rhône, France', 'Grenache, Syrah', 'Red', 'red'),  -- https://www.flintwines.com/producers/domaine-montirius
  ('Domaine Montirius', 'Vacqueyras Saurels', 'Vacqueyras, Rhône, France', 'Grenache Blanc, Roussanne, Bourboulenc', 'White', 'white'),  -- https://www.flintwines.com/producers/domaine-montirius
  ('Domaine Montirius', 'Côtes du Rhône Les Muse Papilles', 'Côtes du Rhône, Rhône, France', 'Grenache, Syrah', 'Red', 'red'),  -- https://www.flintwines.com/producers/domaine-montirius
  ('Domaine Montirius', 'Côtes du Rhône Les Muse Papilles Blanc', 'Côtes du Rhône, Rhône, France', 'Clairette, Roussanne, Grenache Blanc', 'White', 'white')  -- https://www.flintwines.com/producers/domaine-montirius
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Dard et Ribo (Crozes-Hermitage) ----
-- https://www.louisdressner.com/producers/dard%20&%20ribo
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Dard et Ribo', 'Crozes Hermitage', 'Crozes-Hermitage, Rhône, France', 'Syrah', 'Red', 'red'),  -- https://www.louisdressner.com/producers/dard%20&%20ribo -- upgrade
  ('Dard et Ribo', 'Crozes Hermitage Blanc', 'Crozes-Hermitage, Rhône, France', 'Roussanne, Marsanne', 'White', 'white'),  -- https://www.louisdressner.com/producers/dard%20&%20ribo -- upgrade
  ('Dard et Ribo', 'Hermitage', 'Hermitage, Rhône, France', 'Syrah', 'Red', 'red'),  -- https://www.louisdressner.com/producers/dard%20&%20ribo -- upgrade
  ('Dard et Ribo', 'Hermitage Blanc', 'Hermitage, Rhône, France', NULL, 'White', 'white'),  -- https://www.louisdressner.com/producers/dard%20&%20ribo
  ('Dard et Ribo', 'Saint-Joseph Rouge', 'Saint-Joseph, Rhône, France', 'Syrah', 'Red', 'red'),  -- https://www.louisdressner.com/producers/dard%20&%20ribo
  ('Dard et Ribo', 'Saint-Joseph Blanc', 'Saint-Joseph, Rhône, France', 'Roussanne', 'White', 'white'),  -- https://www.louisdressner.com/producers/dard%20&%20ribo
  ('Dard et Ribo', 'Crozes-Hermitage C''est le Printemps', 'Crozes-Hermitage, Rhône, France', 'Syrah', 'Red', 'red'),  -- https://www.louisdressner.com/producers/dard%20&%20ribo
  ('Dard et Ribo', 'Crozes-Hermitage Les Baties', 'Crozes-Hermitage, Rhône, France', 'Syrah', 'Red', 'red'),  -- https://www.louisdressner.com/producers/dard%20&%20ribo
  ('Dard et Ribo', 'Crozes-Hermitage Les Karrières', 'Crozes-Hermitage, Rhône, France', 'Marsanne', 'White', 'white')  -- https://www.louisdressner.com/producers/dard%20&%20ribo
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine de la Vieille Julienne (Châteauneuf-du-Pape) ----
-- https://www.vieillejulienne.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine de la Vieille Julienne', 'Châteauneuf-du-Pape Les Trois Sources', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.vieillejulienne.com/ -- upgrade
  ('Domaine de la Vieille Julienne', 'Châteauneuf-du-Pape Les Hauts-Lieux', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.vieillejulienne.com/
  ('Domaine de la Vieille Julienne', 'Côtes du Rhône Clavin', 'Côtes du Rhône, Rhône, France', NULL, 'Red', 'red'),  -- https://www.vieillejulienne.com/
  ('Domaine de la Vieille Julienne', 'Côtes du Rhône Clavin Blanc', 'Côtes du Rhône, Rhône, France', NULL, 'White', 'white')  -- https://www.vieillejulienne.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Clos Saint-Jean (Châteauneuf-du-Pape) ----
-- https://closstjean.fr/vins/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Clos Saint-Jean', 'Châteauneuf-du-Pape', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://closstjean.fr/vins/ -- upgrade
  ('Clos Saint-Jean', 'Châteauneuf-du-Pape La Combe des Fous', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://closstjean.fr/vins/ -- upgrade
  ('Clos Saint-Jean', 'Châteauneuf-du-Pape Sanctus Sanctorum', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://closstjean.fr/vins/
  ('Clos Saint-Jean', 'Châteauneuf-du-Pape Blanc', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'White', 'white')  -- https://closstjean.fr/vins/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Raymond Usseglio (Châteauneuf-du-Pape) ----
-- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Raymond Usseglio', 'Châteauneuf-du-Pape', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio -- upgrade
  ('Domaine Raymond Usseglio', 'Cuvée Impériale', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio -- upgrade
  ('Domaine Raymond Usseglio', 'Châteauneuf-du-Pape La Part des Anges', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio
  ('Domaine Raymond Usseglio', 'Châteauneuf-du-Pape Les Apôtres', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio
  ('Domaine Raymond Usseglio', 'Châteauneuf-du-Pape Blanc', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio
  ('Domaine Raymond Usseglio', 'Châteauneuf-du-Pape Pure Roussanne', 'Châteauneuf-du-Pape, Rhône, France', 'Roussanne', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio
  ('Domaine Raymond Usseglio', 'Côtes du Rhône Les Claux', 'Côtes du Rhône, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio
  ('Domaine Raymond Usseglio', 'Côtes du Rhône Les Claux Blanc', 'Côtes du Rhône, Rhône, France', NULL, 'White', 'white')  -- https://www.idealwine.com/en/buy-wine/domain-Raymond%20Usseglio
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Charvin (Châteauneuf-du-Pape) ----
-- https://www.idealwine.com/en/buy-wine/domain-Charvin
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Charvin', 'Châteauneuf-du-Pape', 'Châteauneuf-du-Pape, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Charvin -- upgrade
  ('Domaine Charvin', 'Côtes du Rhône', 'Côtes du Rhône, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Charvin -- upgrade
  ('Domaine Charvin', 'Côtes du Rhône Blanc', 'Côtes du Rhône, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Charvin
  ('Domaine Charvin', 'Côtes du Rhône Rosé', 'Côtes du Rhône, Rhône, France', NULL, 'Rosé', 'rosé'),  -- https://www.idealwine.com/en/buy-wine/domain-Charvin
  ('Domaine Charvin', 'Côtes du Rhône Damon', 'Côtes du Rhône, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Charvin
  ('Domaine Charvin', 'Principauté d''Orange A Côté', 'Principauté d''Orange, Rhône, France', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Charvin
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Gourt de Mautens (Rasteau) ----
-- https://www.idealwine.com/en/buy-wine/domain-Gourt%20de%20Mautens
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Gourt de Mautens', 'Rasteau', 'Rasteau, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Gourt%20de%20Mautens -- upgrade
  ('Domaine Gourt de Mautens', 'Rasteau Blanc', 'Rasteau, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Gourt%20de%20Mautens
  ('Domaine Gourt de Mautens', 'Vaucluse Rouge', 'Vaucluse, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Gourt%20de%20Mautens
  ('Domaine Gourt de Mautens', 'Vaucluse Blanc', 'Vaucluse, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Gourt%20de%20Mautens
  ('Domaine Gourt de Mautens', 'Rasteau Vin Doux Naturel', 'Rasteau, Rhône, France', NULL, 'Fortified', NULL)  -- https://www.idealwine.com/en/buy-wine/domain-Gourt%20de%20Mautens
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Gangloff (Côte-Rôtie / Condrieu) ----
-- https://www.idealwine.com/en/buy-wine/domain-Gangloff
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Gangloff', 'Côte-Rôtie', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Gangloff -- upgrade
  ('Domaine Gangloff', 'La Barbarine', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Gangloff -- upgrade
  ('Domaine Gangloff', 'Côte-Rôtie La Sereine Noire', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Gangloff
  ('Domaine Gangloff', 'Côte-Rôtie Côte Rozier', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Gangloff
  ('Domaine Gangloff', 'Condrieu', 'Condrieu, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Gangloff
  ('Yves Gangloff', 'Condrieu', 'Condrieu, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Gangloff -- upgrade
  ('Domaine Gangloff', 'Saint-Joseph', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Gangloff
  ('Domaine Gangloff', 'Saint-Joseph Blanc', 'Saint-Joseph, Rhône, France', NULL, 'White', 'white')  -- https://www.idealwine.com/en/buy-wine/domain-Gangloff
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Bernard Faurie (Hermitage) ----
-- https://www.idealwine.com/en/buy-wine/domain-Bernard%20Faurie
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Bernard Faurie', 'Hermitage Blanc', 'Hermitage, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Bernard%20Faurie -- upgrade
  ('Bernard Faurie', 'Hermitage Greffieux-Bessards', 'Hermitage, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Bernard%20Faurie -- upgrade
  ('Bernard Faurie', 'Hermitage', 'Hermitage, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Bernard%20Faurie
  ('Bernard Faurie', 'Hermitage Les Bessards', 'Hermitage, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Bernard%20Faurie
  ('Bernard Faurie', 'Hermitage Bessards Méal', 'Hermitage, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Bernard%20Faurie
  ('Bernard Faurie', 'Saint-Joseph', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Bernard%20Faurie
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Jean-Louis Chave (Hermitage) ----
-- https://www.idealwine.com/en/buy-wine/domain-Jean-Louis%20Chave
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Jean-Louis Chave', 'Hermitage', 'Hermitage, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Jean-Louis%20Chave -- upgrade
  ('Jean-Louis Chave', 'Hermitage Blanc', 'Hermitage, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Jean-Louis%20Chave -- upgrade
  ('Jean-Louis Chave', 'Cuvée Cathelin', 'Hermitage, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Jean-Louis%20Chave -- upgrade
  ('Domaine Jean-Louis Chave', 'Hermitage Vin de Paille', 'Hermitage, Rhône, France', NULL, 'Sweet', NULL)  -- https://www.idealwine.com/en/buy-wine/domain-Jean-Louis%20Chave
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Gonon (Saint-Joseph) ----
-- https://www.idealwine.com/en/buy-wine/domain-Gonon
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Gonon', 'Les Oliviers', 'Saint-Joseph, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Gonon -- upgrade
  ('Domaine Gonon', 'Saint-Joseph Vieilles Vignes', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Gonon
  ('Domaine Gonon', 'Vin de France Chasselas', 'Rhône, France', 'Chasselas', 'White', 'white')  -- https://www.idealwine.com/en/buy-wine/domain-Gonon
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Patrick et Christophe Bonnefond (Côte-Rôtie / Condrieu) ----
-- https://idealwine.com/en/buy-wine/domain-Domaine%20Bonnefond
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Patrick et Christophe Bonnefond', 'Condrieu', 'Condrieu, Rhône, France', NULL, 'White', 'white'),  -- https://idealwine.com/en/buy-wine/domain-Domaine%20Bonnefond -- upgrade
  ('Patrick et Christophe Bonnefond', 'Côte-Rôtie Côte Rozier', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://idealwine.com/en/buy-wine/domain-Domaine%20Bonnefond -- upgrade
  ('Patrick et Christophe Bonnefond', 'Côte Rozier', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://idealwine.com/en/buy-wine/domain-Domaine%20Bonnefond -- upgrade
  ('Patrick et Christophe Bonnefond', 'Côte-Rôtie Les Rochains', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://idealwine.com/en/buy-wine/domain-Domaine%20Bonnefond -- upgrade
  ('Patrick et Christophe Bonnefond', 'Les Rochains', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://idealwine.com/en/buy-wine/domain-Domaine%20Bonnefond -- upgrade
  ('Patrick et Christophe Bonnefond', 'Condrieu Côte Châtillon', 'Condrieu, Rhône, France', NULL, 'White', 'white'),  -- https://idealwine.com/en/buy-wine/domain-Domaine%20Bonnefond
  ('Patrick et Christophe Bonnefond', 'Côte-Rôtie Colline de Couzou', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red'),  -- https://idealwine.com/en/buy-wine/domain-Domaine%20Bonnefond
  ('Patrick et Christophe Bonnefond', 'Côte-Rôtie', 'Côte-Rôtie, Rhône, France', NULL, 'Red', 'red')  -- https://idealwine.com/en/buy-wine/domain-Domaine%20Bonnefond
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine du Tunnel (Cornas / Saint-Péray) ----
-- https://www.idealwine.com/en/buy-wine/domain-Tunnel
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine du Tunnel', 'Condrieu', 'Condrieu, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel -- upgrade
  ('Domaine du Tunnel', 'Cornas', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel -- upgrade
  ('Domaine du Tunnel', 'Cornas Vin Noir', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel -- upgrade
  ('Domaine du Tunnel', 'Vin Noir', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel -- upgrade
  ('Domaine du Tunnel', 'Cornas Pur Noir', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel
  ('Domaine du Tunnel', 'Saint-Péray Roussanne', 'Saint-Péray, Rhône, France', 'Roussanne', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel
  ('Domaine du Tunnel', 'Saint-Péray Marsanne', 'Saint-Péray, Rhône, France', 'Marsanne', 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel
  ('Domaine du Tunnel', 'Saint-Péray Prestige', 'Saint-Péray, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel
  ('Domaine du Tunnel', 'Saint-Péray Pur Blanc', 'Saint-Péray, Rhône, France', NULL, 'White', 'white'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel
  ('Domaine du Tunnel', 'Saint-Joseph', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel
  ('Domaine du Tunnel', 'Saint-Joseph Peygros', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel
  ('Domaine du Tunnel', 'Vin de France Argonier', 'Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel
  ('Domaine du Tunnel', 'Vin de France Argonier Rosé', 'Rhône, France', NULL, 'Rosé', 'rosé')  -- https://www.idealwine.com/en/buy-wine/domain-Tunnel
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Domaine Franck Balthazar (Cornas) ----
-- https://www.idealwine.com/en/buy-wine/domain-Franck%20Balthazar
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Domaine Franck Balthazar', 'Cornas', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Franck%20Balthazar
  ('Domaine Franck Balthazar', 'Cornas Chaillot', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Franck%20Balthazar
  ('Domaine Franck Balthazar', 'Cornas Cuvée Casimir Balthazar', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Franck%20Balthazar
  ('Domaine Franck Balthazar', 'Cornas Cuvée Sans Soufre', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Franck%20Balthazar
  ('Domaine Franck Balthazar', 'Cornas Juliette', 'Cornas, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Franck%20Balthazar
  ('Domaine Franck Balthazar', 'Crozes-Hermitage', 'Crozes-Hermitage, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Franck%20Balthazar
  ('Domaine Franck Balthazar', 'Côtes du Rhône', 'Côtes du Rhône, Rhône, France', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Franck%20Balthazar
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- Hervé Souhaut / Domaine Romaneaux-Destezet (Ardèche) ----
-- https://www.idealwine.com/en/buy-wine/domain-Herv%C3%A9%20Souhaut
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select distinct on (public._catalog_merge_key(p, w)) p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-09 (URL in supabase/seeds/producer_ranges_r13_rhone.sql)'
from (values
  ('Hervé Souhaut', 'La Souteronne', 'Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Herv%C3%A9%20Souhaut -- upgrade
  ('Hervé Souhaut', 'Saint-Joseph', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Herv%C3%A9%20Souhaut
  ('Hervé Souhaut', 'Saint-Joseph Sainte Épine', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Herv%C3%A9%20Souhaut
  ('Hervé Souhaut', 'Saint-Joseph Clos des Cessieux', 'Saint-Joseph, Rhône, France', NULL, 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Herv%C3%A9%20Souhaut
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
