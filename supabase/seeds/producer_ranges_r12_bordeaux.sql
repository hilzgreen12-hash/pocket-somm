-- Round 12 (bordeaux), 2026-12-07: web-confirmed producer ranges (source URL on every row). LOADED 2026-12-07.
-- ---- CHÂTEAU BEYCHEVELLE (SAINT-JULIEN) ----
-- https://www.beychevelle.com/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Château Beychevelle', 'Amiral de Beychevelle', 'Saint-Julien, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.beychevelle.com/en/
  ('Château Beychevelle', 'Brulières de Beychevelle', 'Haut-Médoc, Bordeaux, France', NULL, 'Red', 'red')  -- https://www.beychevelle.com/en/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU MONTROSE (SAINT-ESTÈPHE) ----
-- https://www.chateau-montrose.com/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Château Montrose', 'Montrose Blanc', 'Bordeaux, France', NULL, 'White', 'white')  -- https://www.chateau-montrose.com/en/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CHÂTEAU SOCIANDO-MALLET (HAUT-MÉDOC) ----
-- https://www.sociandomallet.com/en/the-wines.aspx
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Château Sociando-Mallet', 'La Demoiselle de Sociando-Mallet', 'Haut-Médoc, Bordeaux', NULL, 'Red', 'red')  -- upgrade https://www.sociandomallet.com/en/the-wines.aspx
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DOMAINES HENRI MARTIN (SAINT-JULIEN / HAUT-MÉDOC) ----
-- https://www.domaines-henri-martin.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Château Saint-Pierre', 'Esprit de Saint-Pierre', 'Saint-Julien, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.domaines-henri-martin.com/
  ('Château Bel Air Gloria', NULL, 'Haut-Médoc, Bordeaux', NULL, 'Red', 'red')  -- upgrade https://www.domaines-henri-martin.com/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ÉTABLISSEMENTS JEAN-PIERRE MOUEIX (POMEROL / SAINT-ÉMILION / LALANDE-DE-POMEROL) ----
-- https://www.moueix.com/en/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Château Chantalouette', NULL, 'Pomerol, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.moueix.com/en/
  ('Château Juguet', NULL, 'Saint-Émilion, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.moueix.com/en/
  ('Château Barrail du Blanc', NULL, 'Saint-Émilion, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.moueix.com/en/
  ('Haut Roc Blanquant', NULL, 'Saint-Émilion, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.moueix.com/en/
  ('Château La Mission', NULL, 'Lalande-de-Pomerol, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.moueix.com/en/
  ('Château Pindefleurs', NULL, 'Saint-Émilion Grand Cru Classé, Bordeaux', NULL, 'Red', 'red')  -- upgrade https://www.moueix.com/en/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MÉDOC SECOND WINES (BORDEAUX TRADITION SECOND-WINE LIST) ----
-- https://www.bordeaux-tradition.com/en/classement/second-wine/ ; https://www.bordeaux-tradition.com/en/classement/second-wine/page/2/ ; https://www.bordeaux-tradition.com/en/classement/second-wine/page/3/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Château Desmirail', 'Origine de Desmirail', 'Margaux, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/classement/second-wine/
  ('Château Haut-Bages Libéral', 'La Chapelle de Haut-Bages Libéral', 'Pauillac, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/classement/second-wine/
  ('Château Labégorce', 'Zédé de Labégorce', 'Margaux, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/classement/second-wine/
  ('Château Grand Puy Ducasse', 'Prélude à Grand Puy Ducasse', 'Pauillac, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/classement/second-wine/
  ('Château de Retout', 'Esperance du Retout', 'Haut-Médoc, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/classement/second-wine/
  ('Château Pédesclaux', 'Fleur de Pédesclaux', 'Pauillac, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/classement/second-wine/page/2/
  ('Château Potensac', 'Chapelle de Potensac', 'Médoc, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/classement/second-wine/page/2/
  ('Château du Tertre', 'Les Hauts du Tertre', 'Margaux, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/classement/second-wine/page/3/
  ('Château Cantenac Brown', 'Brio de Cantenac Brown', 'Margaux, Bordeaux', NULL, 'Red', 'red')  -- upgrade https://www.bordeaux-tradition.com/en/classement/second-wine/page/3/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- RIGHT BANK SECOND WINES (BORDEAUX TRADITION SECOND-WINE LIST) ----
-- https://www.bordeaux-tradition.com/en/classement/second-wine/ ; https://www.bordeaux-tradition.com/en/vins/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Château La Gaffelière', 'Clos La Gaffelière', 'Saint-Émilion, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/classement/second-wine/
  ('Château Chauvin', 'Folie de Chauvin', 'Saint-Émilion Grand Cru, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/classement/second-wine/
  ('Château Clinet', 'By Clinet', 'Pomerol, Bordeaux, France', NULL, 'Red', 'red')  -- https://www.bordeaux-tradition.com/en/vins/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MÉDOC CHÂTEAUX (BORDEAUX TRADITION CATALOGUE) ----
-- https://www.bordeaux-tradition.com/en/vins/ ; https://www.bordeaux-tradition.com/en/vins/page/5/ ; https://www.bordeaux-tradition.com/en/vins/page/8/ ; https://www.bordeaux-tradition.com/en/vins/page/10/ ; https://www.bordeaux-tradition.com/en/vins/page/13/ ; https://www.bordeaux-tradition.com/en/vins/page/15/ ; https://www.bordeaux-tradition.com/en/vins/page/19/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Château La Tour Carnet', 'Blanc de la Tour Carnet', 'Bordeaux, France', NULL, 'White', 'white'),  -- https://www.bordeaux-tradition.com/en/vins/
  ('Château Citran', NULL, 'Haut-Médoc, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/5/
  ('Château Clément-Pichon', NULL, 'Haut-Médoc, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/5/
  ('Château Fourcas Dupré', NULL, 'Listrac-Médoc, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/8/
  ('Château Fonréaud', NULL, 'Listrac-Médoc, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/8/
  ('Château Haut-Marbuzet', NULL, 'Saint-Estèphe, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/10/
  ('Château Lalande Borie', NULL, 'Saint-Julien, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/vins/page/13/
  ('Château Monbrison', NULL, 'Margaux, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/15/
  ('Château Tour de Pez', NULL, 'Saint-Estèphe, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/vins/page/19/
  ('Château Tour des Termes', NULL, 'Saint-Estèphe, Bordeaux, France', NULL, 'Red', 'red')  -- https://www.bordeaux-tradition.com/en/vins/page/19/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PESSAC-LÉOGNAN & GRAVES (BORDEAUX TRADITION CATALOGUE) ----
-- https://www.bordeaux-tradition.com/en/vins/page/4/ ; https://www.bordeaux-tradition.com/en/vins/page/13/ ; https://www.bordeaux-tradition.com/en/vins/page/14/ ; https://www.bordeaux-tradition.com/en/vins/page/16/ ; https://www.bordeaux-tradition.com/en/vins/page/17/ ; https://www.bordeaux-tradition.com/en/vins/page/21/ ; https://www.bordeaux-tradition.com/en/vins/page/2/ ; https://www.bordeaux-tradition.com/en/vins/page/20/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Château Bouscaut', NULL, 'Pessac-Léognan, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/4/
  ('Château Bouscaut', 'Château Bouscaut Blanc', 'Pessac-Léognan, Bordeaux', NULL, 'White', 'white'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/4/
  ('Château Larrivet Haut-Brion', NULL, 'Pessac-Léognan, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/13/
  ('Château Landiras', NULL, 'Graves, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/13/
  ('Château Lespault-Martillac', 'Blanc', 'Pessac-Léognan, Bordeaux, France', NULL, 'White', 'white'),  -- https://www.bordeaux-tradition.com/en/vins/page/14/
  ('Château Olivier', NULL, 'Pessac-Léognan, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/16/
  ('Château Pontac Monplaisir', NULL, 'Pessac-Léognan, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/vins/page/17/
  ('Château Pontac Monplaisir', 'Blanc', 'Pessac-Léognan, Bordeaux, France', NULL, 'White', 'white'),  -- https://www.bordeaux-tradition.com/en/vins/page/17/
  ('Clos Marsalette', NULL, 'Pessac-Léognan, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/vins/page/21/
  ('Clos Marsalette', 'Blanc', 'Pessac-Léognan, Bordeaux, France', NULL, 'White', 'white'),  -- https://www.bordeaux-tradition.com/en/vins/page/21/
  ('Domaine de la Solitude', NULL, 'Pessac-Léognan, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/21/
  ('Domaine de la Solitude', 'Domaine de la Solitude Blanc', 'Pessac-Léognan, Bordeaux', NULL, 'White', 'white'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/21/
  ('Domaine de la Solitude', 'Chapelle de la Solitude Rouge', 'Graves, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/vins/page/2/
  ('Domaine de la Solitude', 'Chapelle de la Solitude Blanc', 'Graves, Bordeaux, France', NULL, 'White', 'white'),  -- https://www.bordeaux-tradition.com/en/vins/page/2/
  ('Clos des Lunes', 'Lune Blanche', 'Bordeaux, France', NULL, 'White', 'white'),  -- https://www.bordeaux-tradition.com/en/vins/page/20/
  ('Clos des Lunes', 'Lune d''Argent', 'Bordeaux, France', NULL, 'White', 'white'),  -- https://www.bordeaux-tradition.com/en/vins/page/20/
  ('Clos des Lunes', 'Lune d''Or', 'Bordeaux, France', NULL, 'White', 'white')  -- https://www.bordeaux-tradition.com/en/vins/page/20/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- RIGHT BANK CHÂTEAUX (BORDEAUX TRADITION CATALOGUE) ----
-- https://www.bordeaux-tradition.com/en/vins/page/6/ ; https://www.bordeaux-tradition.com/en/vins/page/7/ ; https://www.bordeaux-tradition.com/en/vins/page/12/ ; https://www.bordeaux-tradition.com/en/vins/page/19/ ; https://www.bordeaux-tradition.com/en/vins/page/20/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Château Dassault', NULL, 'Saint-Émilion Grand Cru, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/6/
  ('Château Annereaux', NULL, 'Lalande-de-Pomerol, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/7/
  ('Château La Pointe', NULL, 'Pomerol, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/12/
  ('Château La Rose Figeac', NULL, 'Pomerol, Bordeaux, France', NULL, 'Red', 'red'),  -- https://www.bordeaux-tradition.com/en/vins/page/12/
  ('Château Taillefer', NULL, 'Pomerol, Bordeaux', NULL, 'Red', 'red'),  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/19/
  ('Château Yon-Figeac', NULL, 'Saint-Émilion Grand Cru, Bordeaux', NULL, 'Red', 'red')  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/20/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SAUTERNES (BORDEAUX TRADITION CATALOGUE) ----
-- https://www.bordeaux-tradition.com/en/vins/page/21/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on a producer/merchant page 2026-12-07 (URL in supabase/seeds/producer_ranges_r12_bordeaux.sql)'
from (values
  ('Clos Haut-Peyraguey', NULL, 'Sauternes, Bordeaux', NULL, 'Sweet', NULL)  -- upgrade https://www.bordeaux-tradition.com/en/vins/page/21/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
