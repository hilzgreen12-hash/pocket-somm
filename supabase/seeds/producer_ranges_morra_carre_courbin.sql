-- Producer ranges, researched 2026-12-06. Idempotent.

-- ---- DIEGO MORRA (Verduno, Piedmont) ----
-- Every row is on the producer's own site, morrawines.com/category/vini/ (pages
-- 1-4), per-wine URL on each row; most also on langhe.net / visitlmr.it /
-- falstaff.com. Left out: Vermouth Rosso di Torino "Il Beato" (not a wine).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on the producer''s own site 2026-12-06 (URL in supabase/seeds/producer_ranges_morra_carre_courbin.sql)'
from (values
  ('Diego Morra', 'Barolo Monvigliero', 'Barolo, Verduno, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://morrawines.com/barolo-monvigliero/
  ('Diego Morra', 'Barolo San Lorenzo di Verduno', 'Barolo, Verduno, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://morrawines.com/barolo-docg-san-lorenzo-di-verduno/
  ('Diego Morra', 'Barolo del Comune di Verduno', 'Barolo, Verduno, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://morrawines.com/barolo-docg-del-comune-di-verduno/
  ('Diego Morra', 'Barolo Zinzasco', 'Barolo, Verduno, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://morrawines.com/barolo-zinzasco/
  ('Diego Morra', 'Verduno Pelaverga', 'Verduno Pelaverga, Piedmont, Italy', 'Pelaverga', 'Red', 'red'),  -- https://morrawines.com/pelaverga/
  ('Diego Morra', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://morrawines.com/dolcetto-dalba/
  ('Diego Morra', 'Barbera d''Alba La Controra', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://morrawines.com/barbera-dalba/
  ('Diego Morra', 'Barbera d''Alba Superiore Le Schiene', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://morrawines.com/barbera-dalba-doc-superiore-le-schiene/
  ('Diego Morra', 'Langhe Nebbiolo Il Sarto', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://morrawines.com/nebbiolo-ilsarto/
  ('Diego Morra', 'Langhe Rosato', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Rosé', 'rosé'),  -- https://morrawines.com/rosato/ (100% Nebbiolo per Vinitaly profile)
  ('Diego Morra', 'Langhe Chardonnay', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white'),  -- https://morrawines.com/chardonnay/
  ('Diego Morra', 'Nebbiolo d''Alba Spumante Rosato Metodo Classico Avantu''', 'Nebbiolo d''Alba, Piedmont, Italy', 'Nebbiolo', 'Sparkling', 'rosé')  -- https://morrawines.com/nebbiolo-dalba-doc-spumante-rosato-metodo-classico-avantu/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- Diego Morra makes no Barbaresco (none on the producer's 13-wine list or any
-- third-party page) — the old seed row was wrong.
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made: Diego Morra (Verduno) lists no Barbaresco on morrawines.com or any third-party page (checked 2026-12-06)'
where producer = 'Diego Morra' and wine_name = 'Barbaresco';

-- ---- DOMAINE CARRÉ-COURBIN (Beaune; Volnay holdings) ----
-- No domaine website exists; latest vintages found are early 2000s and a forum
-- thread (c. 2010) says the domaine stopped. Kept for older bottles in cellars.
-- Each wine is named in a Jancis Robinson tasting note.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Domaine Carré-Courbin', 'Volnay Vieilles Vignes', 'Volnay, Côte de Beaune, Burgundy, France', 'Pinot Noir', 'Red', 'red', 'verified', 'Critic tasting notes 2003 + 2004: jancisrobinson.com/tastings/187795 and /183903'),
  ('Domaine Carré-Courbin', 'Volnay 1er Cru Taille Pieds', 'Volnay, Côte de Beaune, Burgundy, France', 'Pinot Noir', 'Red', 'red', 'verified', 'Critic tasting note 2004: jancisrobinson.com/tastings/183902'),
  ('Domaine Carré-Courbin', 'Volnay Les Lurets', 'Volnay, Côte de Beaune, Burgundy, France', 'Pinot Noir', 'Red', 'red', 'verified', 'Critic tasting note 2003: jancisrobinson.com/tastings/187794'),
  ('Domaine Carré-Courbin', 'Volnay 1er Cru Clos de la Cave des Ducs', 'Volnay, Côte de Beaune, Burgundy, France', 'Pinot Noir', 'Red', 'red', 'needs_review', '2001 named in Jancis Robinson notes (search summary only, page not read); iDealwine lists a 1997 "Volnay 1er Cru Clos des Ducs Carré Courbin" — likely the same wine')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- KUMEU RIVER (Kumeu, Auckland, New Zealand) ----
-- Every row on the producer's own shop, kumeuriver.co.nz/collections (read
-- 2026-12-06); Hunting Hill Pinot Noir from the producer's own blog post
-- kumeuriver.co.nz/blogs/news/the-distinct-differences-between-hunting-hill-and-rays-road-pinot-noir.
-- Magnums and mixed six-packs are formats, not separate wines.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on the producer''s own site 2026-12-06 (URL in supabase/seeds/producer_ranges_morra_carre_courbin.sql)'
from (values
  ('Kumeu River', 'Maté''s Vineyard Chardonnay', 'Kumeu, Auckland, New Zealand', 'Chardonnay', 'White', 'white'),  -- /collections/single-vineyard-wines/products/kumeu-river-mates-vineyard-chardonnay
  ('Kumeu River', 'Hunting Hill Chardonnay', 'Kumeu, Auckland, New Zealand', 'Chardonnay', 'White', 'white'),  -- /products/kumeu-river-hunting-hill-chardonnay
  ('Kumeu River', 'Coddington Chardonnay', 'Kumeu, Auckland, New Zealand', 'Chardonnay', 'White', 'white'),  -- /products/kumeu-river-coddington-chardonnay
  ('Kumeu River', 'Rays Road Chardonnay', 'Hawke''s Bay, New Zealand', 'Chardonnay', 'White', 'white'),  -- /products/rays-road-chardonnay
  ('Kumeu River', 'Rays Road Pinot Noir', 'Hawke''s Bay, New Zealand', 'Pinot Noir', 'Red', 'red'),  -- /products/kumeu-river-rays-rd-pinot-noir
  ('Kumeu River', 'Hunting Hill Pinot Noir', 'Kumeu, Auckland, New Zealand', 'Pinot Noir', 'Red', 'red'),  -- producer blog (see header)
  ('Kumeu River', 'Estate Chardonnay', 'Kumeu, Auckland, New Zealand', 'Chardonnay', 'White', 'white'),  -- /collections/estate-wines/products/estate-chardonnay
  ('Kumeu River', 'Estate Pinot Gris', 'Kumeu, Auckland, New Zealand', 'Pinot Gris', 'White', 'white'),  -- /products/kumeu-river-estate-pinot-gris
  ('Kumeu River', 'Village Chardonnay', 'Kumeu, Auckland, New Zealand', 'Chardonnay', 'White', 'white'),  -- /collections/kumeu-village-wines/products/kumeu-village-chardonnay
  ('Kumeu River', 'Village Pinot Noir', 'Kumeu, Auckland, New Zealand', 'Pinot Noir', 'Red', 'red'),  -- /products/kumeu-village-pinot-noir
  ('Kumeu River', 'Village Pinot Gris', 'Kumeu, Auckland, New Zealand', 'Pinot Gris', 'White', 'white'),  -- /products/kumeu-village-pinot-gris
  ('Kumeu River', 'Kumeu Crémant', 'Kumeu, Auckland, New Zealand', null, 'Sparkling', 'white'),  -- /collections/cremant/products/kumeu-cremant
  ('Kumeu River', 'Kumeu Crémant Rosé', 'Kumeu, Auckland, New Zealand', null, 'Sparkling', 'rosé'),  -- /products/kumeu-cremant-rose
  ('Kumeu River', 'Kumeu Crémant Blanc de Blancs', 'Kumeu, Auckland, New Zealand', 'Chardonnay', 'Sparkling', 'white')  -- /products/kumeu-cremant-blanc-de-blancs
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';
