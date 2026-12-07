-- Italian producer ranges (round 10), researched 2026-12-06. Idempotent.
-- Every row was read on a fetched page: the producer's own range page, or (when the
-- site could not be read) two independent importer / merchant / critic pages. URLs per
-- row; abbreviations in a row comment refer to the SITE line of its producer group.
-- Wines seen on only one page are in the 'needs_review' inserts (on conflict do nothing).
-- Verified rows upgrade an existing non-verified row with the same search_key and also
-- refresh its region / grape / style / colour from the page (several old rows had a wrong
-- grape or a bare 'Barolo, Piedmont' region). Already-verified rows are left untouched.
-- Skipped throughout: vermouth, grappa, olive oil, spirits.

-- ---- BARTOLO MASCARELLO ----
-- Sources: none readable — used two-source rule (idealwine.com producer page + callmewine.com producer page; delectable for Freisa)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Bartolo Mascarello', 'Barolo', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Bartolo%20Mascarello + https://www.callmewine.com/en/bartolo-mascarello-B184.htm
  ('Bartolo Mascarello', 'Barbera d''Alba', 'Barbera d''Alba, Barolo, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Bartolo%20Mascarello + https://www.callmewine.com/en/bartolo-mascarello-B184.htm
  ('Bartolo Mascarello', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Barolo, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Bartolo%20Mascarello + https://www.callmewine.com/en/bartolo-mascarello-B184.htm
  ('Bartolo Mascarello', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.idealwine.com/en/buy-wine/domain-Bartolo%20Mascarello + https://www.callmewine.com/en/bartolo-mascarello-B184.htm
  ('Bartolo Mascarello', 'Langhe Freisa', 'Langhe, Piedmont, Italy', 'Freisa', 'Red', 'red')  -- https://www.idealwine.com/en/buy-wine/domain-Bartolo%20Mascarello + https://www.delectable.com/wine/cantina-bartolo-mascarello/langhe-freisa/--
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Bartolo Mascarello: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Bartolo Mascarello', 'Barolo Riserva Cannubi', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Old/historic bottling seen only in idealwine price-estimate list https://www.idealwine.com/en/buy-wine/domain-Bartolo%20Mascarello')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- CASTELLO DI VERDUNO ----
-- Sources: castellodiverduno.com not readable (SSL error) — used two-source rule (polanerselections.com, us.callmewine.com, justerinis.com, stradadelbarolo.it)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Castello di Verduno', 'Barolo', 'Barolo, Verduno, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://polanerselections.com/?p=24976 + https://us.callmewine.com/winery/castello-di-verduno-B115.htm
  ('Castello di Verduno', 'Barolo Monvigliero', 'Barolo, Verduno, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://us.callmewine.com/winery/castello-di-verduno-B115.htm + https://www.justerinis.com/fine-wines/italy/piedmont/castello-di-verduno
  ('Castello di Verduno', 'Barolo Riserva Monvigliero', 'Barolo, Verduno, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://polanerselections.com/?p=24976 + https://us.callmewine.com/winery/castello-di-verduno-B115.htm
  ('Castello di Verduno', 'Barolo Massara', 'Barolo, Verduno, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/italy/piedmont/castello-di-verduno + https://www.stradadelbarolo.it/en/members/castello-di-verduno/
  ('Castello di Verduno', 'Barbaresco', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://polanerselections.com/?p=24976 + https://us.callmewine.com/winery/castello-di-verduno-B115.htm
  ('Castello di Verduno', 'Barbaresco Rabajà', 'Barbaresco, Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://polanerselections.com/?p=24976 + https://us.callmewine.com/winery/castello-di-verduno-B115.htm
  ('Castello di Verduno', 'Barbaresco Rabajà-Bas', 'Barbaresco, Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://us.callmewine.com/winery/castello-di-verduno-B115.htm + https://www.justerinis.com/fine-wines/italy/piedmont/castello-di-verduno
  ('Castello di Verduno', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://polanerselections.com/?p=24976 + https://www.stradadelbarolo.it/en/members/castello-di-verduno/
  ('Castello di Verduno', 'Verduno Pelaverga Basadone', 'Verduno Pelaverga, Verduno, Piedmont, Italy', 'Pelaverga', 'Red', 'red')  -- https://polanerselections.com/?p=24976 + https://us.callmewine.com/winery/castello-di-verduno-B115.htm
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Castello di Verduno: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Castello di Verduno', 'Dolcetto d''Alba Campot', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red', 'needs_review', 'Named Campot only on https://us.callmewine.com/winery/castello-di-verduno-B115.htm (stradadelbarolo lists an unnamed Dolcetto d''Alba)'),
  ('Castello di Verduno', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red', 'needs_review', 'Only on https://www.stradadelbarolo.it/en/members/castello-di-verduno/')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- LUIGI BAUDANA ----
-- Sources: https://www.baudana.it/vini/ (linked from gdvajra.it); cross-checked https://www.libertywines.co.uk/our-producers/GLB04IT-luigi-baudana
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Luigi Baudana', 'Barolo Baudana', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.baudana.it/vino/barolo-docg-baudana/
  ('Luigi Baudana', 'Barolo Cerretta', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.baudana.it/vino/barolo-docg-cerretta/
  ('Luigi Baudana', 'Barolo del Comune di Serralunga d''Alba', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.baudana.it/vino/barolo-docg-del-comune-di-serralunga-dalba/
  ('Luigi Baudana', 'Langhe Bianco Dragon', 'Langhe, Serralunga d''Alba, Piedmont, Italy', 'Chardonnay, Sauvignon Blanc, Nascetta, Riesling', 'White', 'white')  -- https://www.baudana.it/vino/langhe-doc-bianco-dragon/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LORENZO ACCOMASSO ----
-- Sources: none readable (no producer website) — used two-source rule (rare.wine importer page, vino.com, frw.co.uk, delectable.com)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Lorenzo Accomasso', 'Barolo Riserva Rocchette', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.rare.wine/producer/accomasso-barolo/ + https://www.frw.co.uk/product/612ec280010000000004f3a0/2008-barolo-rocchette-riserva-lorenzo-accomasso + https://www.vino.com/en/dettaglio/barolo-docg-riserva-vigneto-rocchette-accomasso-2015.html
  ('Lorenzo Accomasso', 'Barolo Riserva Rocche dell''Annunziata', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- https://www.vino.com/en/dettaglio/barolo-docg-riserva-rocche-dellannunziata-accomasso-2017.html + https://delectable.com/wine/lorenzo-accomasso/rocche-dellannunziata-riserva-barolo-nebbiolo/2006
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Lorenzo Accomasso: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Lorenzo Accomasso', 'Langhe Nebbiolo', 'Langhe, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', '2020 for sale on importer page https://www.rare.wine/producer/accomasso-barolo/ (one source)'),
  ('Lorenzo Accomasso', 'Barolo Rocchette', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Non-riserva Vigna Rocchette seen only in search-result URL titles (Flatiron 2012, leonandsonwine 2013) — pages rate-limited, not read; e.g. https://nyc.flatiron-wines.com/products/lorenzo-accomasso-barolo-vigna-rocchette-2012-gdpcell-cnsn')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- BREZZA ----
-- Sources: https://www.brezza.it/vini/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Brezza', 'Barolo', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.brezza.it/vini/barolo-docg/
  ('Brezza', 'Barolo Cannubi', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.brezza.it/vini/barolo-docg-cannubi/
  ('Brezza', 'Barolo Castellero', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.brezza.it/vini/barolo-docg-castellero/
  ('Brezza', 'Barolo Sarmassa', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.brezza.it/vini/barolo-docg-sarmassa/
  ('Brezza', 'Barolo Riserva Sarmassa Vigna Bricco', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.brezza.it/vini/barolo-riserva-docg-sarmassa-vigna-bricco/
  ('Brezza', 'Nebbiolo d''Alba Vigna Santa Rosalia', 'Nebbiolo d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.brezza.it/vini/nebbiolo-dalba-doc-vigna-santa-rosalia/
  ('Brezza', 'Barbera d''Alba Superiore', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.brezza.it/vini/barbera-dalba-doc-superiore/
  ('Brezza', 'Barbera d''Alba Vigna Santa Rosalia', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.brezza.it/vini/barbera-dalba-doc-vigna-santa-rosalia/
  ('Brezza', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.brezza.it/vini/dolcetto-dalba-doc/
  ('Brezza', 'Langhe Freisa', 'Langhe, Piedmont, Italy', 'Freisa', 'Red', 'red'),  -- https://www.brezza.it/vini/langhe-doc-freisa/
  ('Brezza', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.brezza.it/vini/langhe-doc-nebbiolo/
  ('Brezza', 'Langhe Rosato', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Rosé', 'rosé'),  -- https://www.brezza.it/vini/langhe-doc-rosato/
  ('Brezza', 'Langhe Chardonnay', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white')  -- https://www.brezza.it/vini/langhe-doc-chardonnay/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GIANNI GAGLIARDO ----
-- Sources: https://gagliardo.it/i-nostri-vini/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Gianni Gagliardo', 'Barolo', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/barolo-docg/
  ('Gianni Gagliardo', 'Barolo Serra dei Turchi', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/barolo-docg-serra-dei-turchi/
  ('Gianni Gagliardo', 'Barolo Lazzarito Vigna Preve', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/barolo-docg-lazzarito-vigna-preve/
  ('Gianni Gagliardo', 'Barolo Mosconi', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/barolo-docg-mosconi/
  ('Gianni Gagliardo', 'Barolo Monvigliero', 'Barolo, Verduno, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/barolo-docg-monvigliero/
  ('Gianni Gagliardo', 'Barolo Castelletto', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/barolo-docg-castelletto-2013/
  ('Gianni Gagliardo', 'Barolo Fossati', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/barolo-docg-fossati/
  ('Gianni Gagliardo', 'Barolo del Comune di Monforte d''Alba', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/barolo-docg-monforte/
  ('Gianni Gagliardo', 'Barolo del Comune di La Morra', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/barolo-docg-la-morra/
  ('Gianni Gagliardo', 'Dolcetto d''Alba Paulin', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://gagliardo.it/dolcetto-dalba-doc-paulin/
  ('Gianni Gagliardo', 'Langhe Nebbiolo Dabatiè', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/langhe-nebbiolo-doc-dabatie-2021/
  ('Gianni Gagliardo', 'Nebbiolo d''Alba Superiore San Ponzio', 'Nebbiolo d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://gagliardo.it/nebbiolo-dalba-superiore-san-ponzio-2015/
  ('Gianni Gagliardo', 'Barbera d''Alba Superiore La Matta', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://gagliardo.it/barbera-dalba-superiore-2021-la-matta/
  ('Gianni Gagliardo', 'Roero Arneis', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://gagliardo.it/roero-arneis-docg-2018/
  ('Gianni Gagliardo', 'Langhe Favorita Fallegro', 'Langhe, Piedmont, Italy', 'Favorita', 'White', 'white')  -- https://gagliardo.it/fallegro-langhe-favorita-doc/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CA' VIOLA ----
-- Sources: https://www.caviola.com/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Ca'' Viola', 'Barolo Caviòt', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.caviola.com/caviot/
  ('Ca'' Viola', 'Barolo Sottocastello di Novello', 'Barolo, Novello, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.caviola.com/sottocastello-di-novello/
  ('Ca'' Viola', 'Barolo Riserva Sottocastello di Novello', 'Barolo, Novello, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.caviola.com/sottocastello-di-novello-riserva/
  ('Ca'' Viola', 'Barbaresco Matthias', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.caviola.com/matthias/
  ('Ca'' Viola', 'Langhe Nebbiolo Rangone', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.caviola.com/rangone/
  ('Ca'' Viola', 'Barbera d''Alba Bric du Luv', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.caviola.com/bric-du-luv/
  ('Ca'' Viola', 'Barbera d''Alba Brichet', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.caviola.com/brichet/
  ('Ca'' Viola', 'Dolcetto d''Alba Barturot', 'Dolcetto d''Alba, Montelupo Albese, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.caviola.com/barturot/
  ('Ca'' Viola', 'Dolcetto d''Alba Vilot', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.caviola.com/vilot/
  ('Ca'' Viola', 'Langhe Rosato Rita', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Rosé', 'rosé'),  -- https://www.caviola.com/rita/
  ('Ca'' Viola', 'Langhe Riesling Clem', 'Langhe, Piedmont, Italy', 'Riesling', 'White', 'white'),  -- https://www.caviola.com/clem/
  ('Ca'' Viola', 'Langhe Arneis Sirena', 'Langhe, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://www.caviola.com/sirena/
  ('Ca'' Viola', 'Langhe Chardonnay Filosofia', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white')  -- https://www.caviola.com/filosofia/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MAURO VEGLIO ----
-- Sources: https://mauroveglio.com/i-nostri-vini/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Mauro Veglio', 'Barolo', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.mauroveglio.com/i-nostri-vini/barolo-docg/
  ('Mauro Veglio', 'Barolo Arborina', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.mauroveglio.com/i-nostri-vini/barolo-docg-arborina/
  ('Mauro Veglio', 'Barolo Gattera', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.mauroveglio.com/i-nostri-vini/barolo-docg-gattera/
  ('Mauro Veglio', 'Barolo Castelletto', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.mauroveglio.com/i-nostri-vini/barolo-docg-castelletto/
  ('Mauro Veglio', 'Barolo del Comune di Serralunga d''Alba', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.mauroveglio.com/i-nostri-vini/barolo-docg-del-comune-di-serralunga/
  ('Mauro Veglio', 'Barolo Paiagallo', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.mauroveglio.com/i-nostri-vini/barolo-docg-paiagallo/
  ('Mauro Veglio', 'Barolo Rocche dell''Annunziata', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.mauroveglio.com/i-nostri-vini/barolo-docg-rocche-dellannunziata/
  ('Mauro Veglio', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.mauroveglio.com/i-nostri-vini/dolcetto-dalba-doc/
  ('Mauro Veglio', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.mauroveglio.com/i-nostri-vini/barbera-dalba-doc/
  ('Mauro Veglio', 'Barbera d''Alba Cascina Nuova', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.mauroveglio.com/i-nostri-vini/barbera-dalba-doc-cascina-nuova/
  ('Mauro Veglio', 'Langhe Nebbiolo Angelo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- https://www.mauroveglio.com/i-nostri-vini/langhe-doc-nebbiolo-angelo/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CASCINA FONTANA ----
-- Sources: none (no producer site found) — used two-source rule (US importer https://grandcruselections.com/cascina-fontana + UK merchant https://www.bbr.com/producer-1819-cascina-fontana)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Cascina Fontana', 'Barolo', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://grandcruselections.com/cascina-fontana + https://www.bbr.com/producer-1819-cascina-fontana
  ('Cascina Fontana', 'Barolo del Comune di Castiglione Falletto', 'Barolo, Castiglione Falletto, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://grandcruselections.com/cascina-fontana + https://www.bbr.com/producer-1819-cascina-fontana
  ('Cascina Fontana', 'Barolo del Comune di Monforte d''Alba', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://grandcruselections.com/cascina-fontana + https://www.bbr.com/producer-1819-cascina-fontana
  ('Cascina Fontana', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://grandcruselections.com/cascina-fontana + https://www.bbr.com/producer-1819-cascina-fontana
  ('Cascina Fontana', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red')  -- https://grandcruselections.com/cascina-fontana + https://www.bbr.com/producer-1819-cascina-fontana
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Cascina Fontana: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Cascina Fontana', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red', 'needs_review', 'Only read on importer page https://grandcruselections.com/cascina-fontana')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- CAPPELLANO ----
-- Sources: none (no producer website) — used two-source rule (frw.co.uk producer page, vino.com, callmewine.com, lapassionduvin.com)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Cappellano', 'Barolo Otin Fiorin Piè Rupestris', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.frw.co.uk/producer/612ec280060000000000069d/cappellano + https://www.callmewine.com/en/barolo-otin-fiorin-pie-rupestris-cappellano-2020-P58944.htm + https://www.vino.com/en/dettaglio/barolo-docg-otin-fiorin-pie-rupestris-cappellano-2017.html (search title)
  ('Cappellano', 'Barolo Otin Fiorin Piè Franco', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.frw.co.uk/producer/612ec280060000000000069d/cappellano + https://www.vino.com/en/dettaglio/barolo-docg-otin-fiorin-pie-franco-cappellano-2017.html?vpro=1
  ('Cappellano', 'Barolo Chinato', 'Barolo Chinato, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Fortified', 'red')  -- https://www.frw.co.uk/producer/612ec280060000000000069d/cappellano + https://www.lapassionduvin.com/vins-ditalie/29591-cappellano-barolo
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Cappellano: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Cappellano', 'Nebbiolo d''Alba', 'Nebbiolo d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only on https://www.frw.co.uk/producer/612ec280060000000000069d/cappellano (vinfolio.com page is the same text, not independent)'),
  ('Cappellano', 'Barbera d''Alba Gabutti', 'Barbera d''Alba, Serralunga d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red', 'needs_review', 'FRW says Barbera d''Alba from Gabutti cru made up to and incl. 2020; from 2021 Barbera sourced in Roero — https://www.frw.co.uk/producer/612ec280060000000000069d/cappellano')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- MARCHESI DI GRÉSY ----
-- Sources: https://www.marchesidigresy.com/i-vini (full range page; grappa and imported wines skipped)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Marchesi di Grésy', 'Barbaresco Martinenga', 'Barbaresco, Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Barbaresco Martinenga Gaiun', 'Barbaresco, Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Barbaresco Riserva Martinenga Camp Gros', 'Barbaresco, Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Langhe Nebbiolo Martinenga', 'Langhe, Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Dolcetto d''Alba Monte Aribaldo', 'Dolcetto d''Alba, Treiso, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Barbera d''Asti', 'Barbera d''Asti, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Barbera d''Asti Monte Colombo', 'Barbera d''Asti, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Langhe Rosso Villa Martis', 'Langhe, Piedmont, Italy', null, 'Red', 'red'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Langhe Rosso Virtus', 'Langhe, Piedmont, Italy', null, 'Red', 'red'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Monferrato Rosso Merlot daSolo', 'Monferrato, Piedmont, Italy', 'Merlot', 'Red', 'red'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Langhe Sauvignon', 'Langhe, Piedmont, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Langhe Chardonnay', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Langhe Chardonnay Grésy', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Langhe Bianco Villa Giulia', 'Langhe, Piedmont, Italy', null, 'White', 'white'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Moscato d''Asti La Serra', 'Moscato d''Asti, Piedmont, Italy', 'Moscato Bianco', 'Sparkling', 'white'),  -- https://www.marchesidigresy.com/i-vini
  ('Marchesi di Grésy', 'Piemonte Moscato Passito L''Altro', 'Piemonte, Piedmont, Italy', 'Moscato Bianco', 'White', 'white')  -- https://www.marchesidigresy.com/i-vini
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GIULIA NEGRI ----
-- Sources: https://www.giulianegri.com/it/vini
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Giulia Negri', 'Barolo La Tartufaia', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.giulianegri.com/it/barolo-latartufaia
  ('Giulia Negri', 'Barolo Serradenari', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.giulianegri.com/it/barolo-serradenari
  ('Giulia Negri', 'Barolo Marassio', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.giulianegri.com/it/barolo-marassio
  ('Giulia Negri', 'Langhe Nebbiolo Pian delle Mole', 'Langhe, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.giulianegri.com/it/langhe-nebbiolo-piandellemole
  ('Giulia Negri', 'Langhe Chardonnay La Tartufaia', 'Langhe, La Morra, Piedmont, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.giulianegri.com/it/langhe-chardonnay-latartufaia
  ('Giulia Negri', 'Langhe Pinot Nero La Tartufaia', 'Langhe, La Morra, Piedmont, Italy', 'Pinot Nero', 'Red', 'red'),  -- https://www.giulianegri.com/it/langhe-pinotnero-latartufaia
  ('Giulia Negri', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red')  -- https://www.giulianegri.com/it/barbera-dalba
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DIEGO CONTERNO ----
-- Sources: none readable (diegoconterno.it returned 503) — used two-source rule: North Berkeley Imports https://www.northberkeleyimports.com/wordpress/?p=7141 + Decanter reviews https://www.decanter.com/wine-reviews/search/diego-conterno/page/1/2/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Diego Conterno', 'Barolo Ginestra', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- NBI + Decanter
  ('Diego Conterno', 'Barolo Le Coste di Monforte', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- NBI + Decanter
  ('Diego Conterno', 'Barolo', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- NBI + Decanter
  ('Diego Conterno', 'Barbera d''Alba Ferrione', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- NBI + Decanter
  ('Diego Conterno', 'Langhe Nebbiolo Baluma', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- NBI + Decanter (Decanter also shows older vintages labelled Nebbiolo d'Alba Baluma)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Diego Conterno: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Diego Conterno', 'Barolo del Comune di Monforte d''Alba', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only seen on North Berkeley Imports https://www.northberkeleyimports.com/wordpress/?p=7141 (Pajana + Gris)'),
  ('Diego Conterno', 'Langhe Nascetta', 'Langhe, Piedmont, Italy', 'Nascetta', 'White', 'white', 'needs_review', 'Only read on North Berkeley Imports https://www.northberkeleyimports.com/wordpress/?p=7141'),
  ('Diego Conterno', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red', 'needs_review', 'Only read on North Berkeley Imports https://www.northberkeleyimports.com/wordpress/?p=7141')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- GARESIO ----
-- Sources: https://www.garesiovini.it/i-nostri-vini
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Garesio', 'Barolo Cerretta', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.garesiovini.it/barolo-cerretta-docg-2015
  ('Garesio', 'Barolo Cerretta Riserva', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.garesiovini.it/copia-di-barolo-cerretta-docg-1
  ('Garesio', 'Barolo Gianetto', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.garesiovini.it/barolo-gianetto-docg
  ('Garesio', 'Barolo del Comune di Serralunga d''Alba', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.garesiovini.it/barolo-serralunga-d-alba-docg
  ('Garesio', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.garesiovini.it/langhe-doc-nebbiolo
  ('Garesio', 'Nizza', 'Nizza, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.garesiovini.it/nizza-docg-2017
  ('Garesio', 'Nizza Riserva', 'Nizza, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.garesiovini.it/nizza-docg-riserva-2015
  ('Garesio', 'Barbera d''Asti', 'Barbera d''Asti, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.garesiovini.it/barbera-d-asti-docg
  ('Garesio', 'Alta Langa Pas Dosé', 'Alta Langa, Piedmont, Italy', 'Pinot Nero', 'Sparkling', 'white'),  -- https://www.garesiovini.it/spumante-metodo-classico-pas-dose
  ('Garesio', 'Monferrato Bianco Resilio', 'Monferrato, Piedmont, Italy', 'Sauvignon Blanc', 'White', 'white')  -- https://www.garesiovini.it/resilio-monferratobianco
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FERDINANDO PRINCIPIANO ----
-- Sources: none readable (ferdinandoprincipiano.it has no wine list; Italy distributor lescaves.it) — used two-source rule: Callmewine https://www.callmewine.com/en/ferdinando-principiano-B711.htm, Falstaff https://www.falstaff.com/en/wineries/principiano-ferdinando, Decanter https://www.decanter.com/wine-reviews/search/ferdinando-principiano/page/1/2/, BBR https://www.bbr.com/products-20068138103-2006-barolo-cru-ravera-monforte-d-alba-ferdinando-principiano, Chambers St https://chambersstwines.com/blogs/articles/ferdinando-principiano
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Ferdinando Principiano', 'Barolo Serralunga', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- Callmewine ("Barolo di Serralunga") + Decanter + Chambers St (reuses existing row)
  ('Ferdinando Principiano', 'Barolo Ravera', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- Callmewine ("Ravera di Monforte") + Falstaff + BBR
  ('Ferdinando Principiano', 'Barolo Boscareto', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- Falstaff + Decanter
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Ferdinando Principiano: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Ferdinando Principiano', 'Barbera d''Alba La Romualda', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red', 'needs_review', 'Only Falstaff https://www.falstaff.com/en/wineries/principiano-ferdinando'),
  ('Ferdinando Principiano', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red', 'needs_review', 'Only Callmewine https://www.callmewine.com/en/ferdinando-principiano-B711.htm'),
  ('Ferdinando Principiano', 'Langhe Nebbiolo Coste', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only Decanter https://www.decanter.com/wine-reviews/search/ferdinando-principiano/page/1/2/'),
  ('Ferdinando Principiano', 'Dolcetto d''Alba Sant''Anna', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red', 'needs_review', 'Only Decanter https://www.decanter.com/wine-reviews/search/ferdinando-principiano/page/1/2/'),
  ('Ferdinando Principiano', 'Langhe Bianco', 'Langhe, Piedmont, Italy', 'Timorasso', 'White', 'white', 'needs_review', 'Only Callmewine https://www.callmewine.com/en/ferdinando-principiano-B711.htm (100% Timorasso)'),
  ('Ferdinando Principiano', 'Alta Langa Leonardo', 'Alta Langa, Piedmont, Italy', 'Pinot Nero, Chardonnay', 'Sparkling', 'white', 'needs_review', 'Only Callmewine https://www.callmewine.com/en/ferdinando-principiano-B711.htm')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- GIOVANNI ALMONDO ----
-- Sources: https://giovannialmondo.com (range on home page, per-wine pages under /prodotto/)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Giovanni Almondo', 'Roero Arneis Bricco delle Ciliegie', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://giovannialmondo.com/prodotto/roero-arneis-docg-bricco-delle-ciliegie-ita/
  ('Giovanni Almondo', 'Roero Arneis Vigne Sparse', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://giovannialmondo.com/prodotto/roero-arneis-docg-vigne-sparse-ita/
  ('Giovanni Almondo', 'Roero Arneis Le Rive del Bricco', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://giovannialmondo.com/prodotto/roero-arneis-docg-le-rive-del-bricco-ita/
  ('Giovanni Almondo', 'Langhe Riesling Sassi e Sabbia', 'Langhe, Piedmont, Italy', 'Riesling', 'White', 'white'),  -- https://giovannialmondo.com/prodotto/sassiesabbia/
  ('Giovanni Almondo', 'Roero', 'Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://giovannialmondo.com/prodotto/roero-docg-ita/
  ('Giovanni Almondo', 'Roero Bric Valdiana', 'Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://giovannialmondo.com/prodotto/roero-docg-bric-valdiana/
  ('Giovanni Almondo', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://giovannialmondo.com/prodotto/langhe-nebbiolo-doc/
  ('Giovanni Almondo', 'Langhe Freisa', 'Langhe, Piedmont, Italy', 'Freisa', 'Red', 'red'),  -- https://giovannialmondo.com/prodotto/langhe-freisa-doc-ita/
  ('Giovanni Almondo', 'Barbera d''Alba Valbianchera', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red')  -- https://giovannialmondo.com/prodotto/valbianchera-barbera-dalba-doc/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Giovanni Almondo: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Giovanni Almondo', 'Fosso della Rosa', 'Roero, Piedmont, Italy', 'Brachetto', 'Red', 'red', 'needs_review', 'On own site https://giovannialmondo.com/prodotto/fossorosa/ but page gives no grape/style; English URL slug says brachetto-fosso-della-rosa — confirm grape, colour, sweetness')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- MATTEO CORREGGIA ----
-- Sources: https://www.matteocorreggia.com/vini-del-roero/ (+ per-wine pages under /i-nostri-vini/)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Matteo Correggia', 'Roero', 'Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.matteocorreggia.com/i-nostri-vini/roero/ (reuses existing row)
  ('Matteo Correggia', 'Roero Roche d''Ampsej', 'Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.matteocorreggia.com/i-nostri-vini/roero-riserva-roche-d-ampsej/ (reuses existing row; label is 'Roero Riserva Ròche d''Ampsèj')
  ('Matteo Correggia', 'Roero Riserva La Val dei Preti', 'Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.matteocorreggia.com/i-nostri-vini/la-val-dei-preti/
  ('Matteo Correggia', 'Roero Arneis', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://www.matteocorreggia.com/i-nostri-vini/roero-arneis/
  ('Matteo Correggia', 'Roero Arneis La Val dei Preti', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://www.matteocorreggia.com/i-nostri-vini/arneis-la-val-dei-preti/
  ('Matteo Correggia', 'Langhe Sauvignon', 'Langhe, Piedmont, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.matteocorreggia.com/i-nostri-vini/langhe-sauvignon/
  ('Matteo Correggia', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.matteocorreggia.com/i-nostri-vini/barbera-alba/
  ('Matteo Correggia', 'Barbera d''Alba Marun', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.matteocorreggia.com/i-nostri-vini/marun/
  ('Matteo Correggia', 'APAPÀ', 'Vino Rosso, Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.matteocorreggia.com/i-nostri-vini/apapa/ (amphora Nebbiolo, labelled Vino Rosso)
  ('Matteo Correggia', 'Le Marne Grigie', 'Roero, Piedmont, Italy', 'Cabernet Sauvignon, Merlot, Petit Verdot, Syrah, Cabernet Franc', 'Red', 'red'),  -- https://www.matteocorreggia.com/i-nostri-vini/marne-grigie/
  ('Matteo Correggia', 'Alta Langa Severina Extra Brut', 'Alta Langa, Piedmont, Italy', 'Pinot Nero, Chardonnay', 'Sparkling', 'white'),  -- https://www.matteocorreggia.com/i-nostri-vini/severina-alta-langa-extra-brut/
  ('Matteo Correggia', 'Alta Langa Severina Rosé Extra Brut', 'Alta Langa, Piedmont, Italy', 'Pinot Nero, Chardonnay', 'Sparkling', 'rosé')  -- https://www.matteocorreggia.com/i-nostri-vini/severina-alta-langa-rose-extra-brut/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Matteo Correggia: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Matteo Correggia', 'Anthos', 'Roero, Piedmont, Italy', 'Brachetto', 'Red', 'red', 'needs_review', 'Wine is on own site https://www.matteocorreggia.com/i-nostri-vini/anthos/ but page only says aromatic red grape — Brachetto not confirmed; also a separate dried-grape version https://www.matteocorreggia.com/i-nostri-vini/anthos-vino-rosso-uve-appassite/')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- SILVIO GRASSO ----
-- Sources: https://www.silviograsso.com (shop/catalogue only lists 4 wines) + two-source for crus: Decanter https://www.decanter.com/wine-reviews/search/silvio-grasso/2/ + Skurnik https://www.skurnik.com/producer/silvio-grasso/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Silvio Grasso', 'Barolo Giachini', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.silviograsso.com/catalogo/Barolo-Giachini-p529050267 (reuses existing row)
  ('Silvio Grasso', 'Barolo Bricco Luciani', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- Decanter + Skurnik (reuses existing row)
  ('Silvio Grasso', 'Barolo Ciabot Manzoni', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- Decanter + Skurnik
  ('Silvio Grasso', 'Langhe Nebbiolo Peirass', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.silviograsso.com/catalogo/Langhe-Nebbiolo-Peirass-p529032225
  ('Silvio Grasso', 'Langhe Dolcetto', 'Langhe, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.silviograsso.com/catalogo/Langhe-Dolcetto-p529012438
  ('Silvio Grasso', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red')  -- https://www.silviograsso.com/catalogo/Barbera-dAlba-p529045763
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Silvio Grasso: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Silvio Grasso', 'Barolo', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only Skurnik https://www.skurnik.com/producer/silvio-grasso/ (2021, 2022)'),
  ('Silvio Grasso', 'Barolo Bricco Manzoni', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only Decanter 2022 review https://www.decanter.com/wine-reviews/search/silvio-grasso/2/ — may be a renamed Ciabot Manzoni')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- LE PIANE ----
-- Sources: none readable (lepiane.com is a 'Coming Soon' placeholder) — used two-source rule: Superiore.de https://superiore.de/en/wine/piedmont/le-piane, Callmewine https://www.callmewine.com/en/le-piane-B112.htm, K&L blog https://onthetrail.klwines.com/on-the-trail-blog/alto-piemonte-nebbiolo
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Le Piane', 'Boca', 'Boca, Piedmont, Italy', 'Nebbiolo, Vespolina', 'Red', 'red'),  -- Superiore.de + Callmewine + K&L (reuses existing row)
  ('Le Piane', 'Piane', 'Vino Rosso, Boca, Piedmont, Italy', 'Croatina, Vespolina', 'Red', 'red')  -- Superiore.de ('Piane' Vino Rosso, Croatina/Vespolina) + K&L ('Le Piane' Croatina, old vines) (reuses existing row; GRAPE CORRECTED from Nebbiolo/Vespolina)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Le Piane: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Le Piane', 'Colline Novaresi Nebbiolo Mimmo', 'Colline Novaresi, Piedmont, Italy', 'Nebbiolo, Croatina, Vespolina', 'Red', 'red', 'needs_review', 'Only read on Superiore.de https://superiore.de/en/wine/piedmont/le-piane (Flatiron also sells Mimmo per search, page 429)'),
  ('Le Piane', 'La Maggiorina', 'Vino Rosso, Boca, Piedmont, Italy', 'Croatina, Nebbiolo, Vespolina', 'Red', 'red', 'needs_review', 'Only read on Superiore.de https://superiore.de/en/wine/piedmont/le-piane (field blend incl. Erbaluce, Malvasia, Durasa etc.)'),
  ('Le Piane', 'Boca Plinius III', 'Boca, Piedmont, Italy', 'Nebbiolo, Vespolina', 'Red', 'red', 'needs_review', 'Only Superiore.de https://superiore.de/en/wine/piedmont/le-piane'),
  ('Le Piane', 'Eós', 'Vino Bianco, Boca, Piedmont, Italy', 'Erbaluce', 'White', 'white', 'needs_review', 'Only Superiore.de https://superiore.de/en/wine/piedmont/le-piane')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- VALLANA ----
-- Sources: https://www.vallanawines.com/vini (no per-wine pages; all wines on this one page)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Vallana', 'Boca', 'Boca, Piedmont, Italy', 'Nebbiolo, Vespolina', 'Red', 'red'),  -- https://www.vallanawines.com/vini (reuses existing row)
  ('Vallana', 'Gattinara', 'Gattinara, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.vallanawines.com/vini (reuses existing row)
  ('Vallana', 'Colline Novaresi Spanna', 'Colline Novaresi, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.vallanawines.com/vini
  ('Vallana', 'Colline Novaresi Spanna Cuvée Bernardo Vallana', 'Colline Novaresi, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.vallanawines.com/vini
  ('Vallana', 'Colline Novaresi Nebbiolo Campi Raudii', 'Colline Novaresi, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.vallanawines.com/vini (Skurnik same name)
  ('Vallana', 'Colline Novaresi Nebbiolo Il Rosato', 'Colline Novaresi, Piedmont, Italy', 'Nebbiolo', 'Rosé', 'rosé'),  -- https://www.vallanawines.com/vini
  ('Vallana', 'Piemonte Barbera', 'Piemonte, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.vallanawines.com/vini
  ('Vallana', 'Colline Novaresi Bianco Innominato', 'Colline Novaresi, Piedmont, Italy', 'Erbaluce', 'White', 'white')  -- https://www.vallanawines.com/vini (site says "the only white grape permitted" in Alto Piemonte DOCs = Erbaluce)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Vallana: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Vallana', 'Metodo Classico Rosé', 'Piedmont, Italy', 'Nebbiolo', 'Sparkling', 'rosé', 'needs_review', 'On own site https://www.vallanawines.com/vini but grape not stated — Nebbiolo is an assumption, confirm')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- MARCO MARENGO ----
-- Sources: none found (no official site located) — used two-source rule: Bottle of Italy https://bottleofitaly.com/en-us/cantine/mario-marengo + Justerini & Brooks https://www.justerinis.com/fine-wines/italy/piedmont/marco-marengo
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Marco Marengo', 'Barolo Brunate Riserva', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- BoI + J&B (reuses existing row)
  ('Marco Marengo', 'Barolo Brunate', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- BoI + J&B
  ('Marco Marengo', 'Barolo Bricco delle Viole', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- BoI + J&B ('Bricco Viole')
  ('Marco Marengo', 'Barolo', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- BoI + J&B
  ('Marco Marengo', 'Nebbiolo d''Alba Valmaggiore', 'Nebbiolo d''Alba, Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- BoI + J&B
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Marco Marengo: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Marco Marengo', 'Nebbiolo d''Alba', 'Nebbiolo d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only J&B https://www.justerinis.com/fine-wines/italy/piedmont/marco-marengo — may be the Valmaggiore'),
  ('Marco Marengo', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only Bottle of Italy https://bottleofitaly.com/en-us/cantine/mario-marengo'),
  ('Marco Marengo', 'Barbera d''Alba Vigna Pugnane', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red', 'needs_review', 'Only Bottle of Italy https://bottleofitaly.com/en-us/cantine/mario-marengo'),
  ('Marco Marengo', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red', 'needs_review', 'Only Bottle of Italy https://bottleofitaly.com/en-us/cantine/mario-marengo'),
  ('Marco Marengo', 'Barolo Stefano', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only Bottle of Italy https://bottleofitaly.com/en-us/cantine/mario-marengo (2021)')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- SAN FEREOLO ----
-- Sources: none readable (sanfereolo.com refuses connection) — used two-source rule: Wine Anorak https://wineanorak.com/italy/san_fereolo.htm, Cream Wine https://creamwine.com/brand.php?id=1165, Hi-Time Wine https://www.hitimewine.net/san-fereolo-2021-valdiba-dogliani-dolcetto-302193, Delectable https://delectable.com/wine/san-fereolo/valdiba-dolcetto-di-dogliani, Systembolaget https://www.systembolaget.se/produkt/vin/x-9422501/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('San Fereolo', 'Dogliani Superiore San Fereolo', 'Dogliani, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- Cream Wine (Dogliani Superiore DOCG) + Wine Anorak (San Fereolo Dogliani DOCG, Dolcetto) — the estate's flagship
  ('San Fereolo', 'Dogliani Valdibà', 'Dogliani, Piedmont, Italy', 'Dolcetto', 'Red', 'red')  -- Hi-Time Wine + Delectable
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- San Fereolo: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('San Fereolo', 'Langhe Rosso Austri', 'Langhe, Piedmont, Italy', 'Barbera', 'Red', 'red', 'needs_review', 'Only read on Systembolaget https://www.systembolaget.se/produkt/vin/x-9422501/ (Barbera; DOC not stated there, search snippets say Langhe Rosso)'),
  ('San Fereolo', 'Langhe Bianco Coste di Riavolo', 'Langhe, Piedmont, Italy', 'Riesling, Gewürztraminer', 'White', 'white', 'needs_review', 'Only Wine Anorak 2006 vintage https://wineanorak.com/italy/san_fereolo.htm (spelled there Costi di Riavole) — check current name/spelling and whether still made')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- CASCINA VAL DEL PRETE ----
-- Sources: https://valdelprete.com/i-vini/ (single page, no per-wine URLs)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Cascina Val del Prete', 'Roero Arneis Luèt', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://valdelprete.com/i-vini/
  ('Cascina Val del Prete', 'Barbera d''Alba Serra de'' Gatti', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://valdelprete.com/i-vini/
  ('Cascina Val del Prete', 'Barbera d''Alba Superiore Carolina', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://valdelprete.com/i-vini/
  ('Cascina Val del Prete', 'Nebbiolo d''Alba', 'Nebbiolo d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://valdelprete.com/i-vini/
  ('Cascina Val del Prete', 'Roero Bricco Medica', 'Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://valdelprete.com/i-vini/
  ('Cascina Val del Prete', 'Roero Vigna di Lino', 'Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://valdelprete.com/i-vini/
  ('Cascina Val del Prete', 'Roero Riserva', 'Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- https://valdelprete.com/i-vini/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GIANFRANCO BOVIO ----
-- Sources: https://www.cantinabovio.it/i-nostri-vini/ (old domain boviogianfranco.it redirects here)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Gianfranco Bovio', 'Barolo Gattera', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/barolo-docg-gattera/
  ('Gianfranco Bovio', 'Barolo Gattera Riserva', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/barolo-docg-riserva-gattera/
  ('Gianfranco Bovio', 'Barolo Arborina', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/barolo-docg-arborina/
  ('Gianfranco Bovio', 'Barolo Rocchettevino', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/barolo-docg-rocchettevino/
  ('Gianfranco Bovio', 'Barolo Parussi', 'Barolo, Castiglione Falletto, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/barolo-docg-parussi/
  ('Gianfranco Bovio', 'Barolo del Comune di La Morra', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/barolo-docg-del-comune-di-la-morra/
  ('Gianfranco Bovio', 'Barolo Riserva De-Rieumes', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/barolo-riserva-de-rieumes-docg/
  ('Gianfranco Bovio', 'Barbaresco', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/barbaresco-docg/
  ('Gianfranco Bovio', 'Langhe Nebbiolo Firagnetti', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/langhe-doc-nebbiolo-firagnetti/
  ('Gianfranco Bovio', 'Barbera d''Alba Superiore Regiaveja', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/barbera-dalba-doc-superiore-regiaveja/
  ('Gianfranco Bovio', 'Barbera d''Alba Il Ciotto', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/barbera-dalba-doc-il-ciotto/
  ('Gianfranco Bovio', 'Dolcetto d''Alba Dabbene', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.cantinabovio.it/i-nostri-vini/dolcetto-dalba-doc-dabbene/
  ('Gianfranco Bovio', 'Langhe Chardonnay Alessandro', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white')  -- https://www.cantinabovio.it/i-nostri-vini/langhe-doc-chardonnay-alessandro/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ANTONIOLO ----
-- Sources: none readable (no official site found: antoniolovini.it/.com/.eu and antoniolo.it do not resolve; web-search budget ran out before I could find the real domain) — two-source rule: Decanter https://www.decanter.com/wine-reviews/search/antoniolo/2/ + Falstaff https://www.falstaff.com/en/wineries/azienda-vitivinicola-antoniolo
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Antoniolo', 'Gattinara Osso San Grato', 'Gattinara, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- Decanter ('Osso San Grato Riserva') + Falstaff ('Osso San Grato Gattinara Riserva') (reuses existing row; label is Riserva)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Antoniolo: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Antoniolo', 'Gattinara San Francesco', 'Gattinara, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only Decanter https://www.decanter.com/wine-reviews/search/antoniolo/2/ (San Francesco 2015 and San Francesco Riserva 2019) — existing row, keep; upgrade once 2nd source read'),
  ('Antoniolo', 'Gattinara Riserva', 'Gattinara, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only Decanter https://www.decanter.com/wine-reviews/search/antoniolo/2/ (Riserva 2017)')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- COLOMBERA & GARELLA ----
-- Sources: https://www.colomberaegarella.it (+ https://www.colomberaegarella.it/index_eng.html); data-sheet PDFs not text-readable
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Colombera & Garella', 'Bramaterra Cascina Cottignano', 'Bramaterra, Piedmont, Italy', 'Nebbiolo, Vespolina, Croatina', 'Red', 'red'),  -- https://www.colomberaegarella.it/index_eng.html
  ('Colombera & Garella', 'Lessona Crose', 'Lessona, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- https://www.colomberaegarella.it/index_eng.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Colombera & Garella: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Colombera & Garella', 'Pian di Peu', 'Bramaterra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Real wine on https://www.colomberaegarella.it/index_eng.html; grape given only as "noblest grape of Northern Piedmont" (=Nebbiolo) and denomination not stated (vineyard in Bramaterra zone) — confirm label DOC'),
  ('Colombera & Garella', 'Melascone', 'Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Real wine on https://www.colomberaegarella.it/index_eng.html; grape given only as "noblest grape of Northern Piedmont"; denomination not stated'),
  ('Colombera & Garella', 'Cavazucchi', 'Bramaterra, Piedmont, Italy', 'Nebbiolo, Croatina, Vespolina', 'Red', 'red', 'needs_review', 'Real wine on https://www.colomberaegarella.it/index_eng.html; "traditional blend", grapes not named — blend assumed, confirm'),
  ('Colombera & Garella', 'Vispavola', 'Piedmont, Italy', 'Vespolina', 'Red', 'red', 'needs_review', 'Wine named on https://www.colomberaegarella.it/index_eng.html; grape (Vespolina) inferred from the description, not named — check')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- PROPRIETÀ SPERINO ----
-- Sources: none readable (proprietasperino.it shows a hosting 'suspended' page; web-search budget ran out) — sources read: Decanter https://www.decanter.com/wine-reviews/search/sperino/page/1/2/ and Falstaff https://www.falstaff.com/en/wineries/proprieta-sperino (no wine appears on both, so nothing reaches two-source)
-- Proprietà Sperino: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Proprietà Sperino', 'Lessona', 'Lessona, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only Decanter https://www.decanter.com/wine-reviews/search/sperino/page/1/2/ (2008–2017) — existing row'),
  ('Proprietà Sperino', 'Uvaggio', 'Coste della Sesia, Piedmont, Italy', 'Nebbiolo, Vespolina, Croatina', 'Red', 'red', 'needs_review', 'Only Decanter https://www.decanter.com/wine-reviews/search/sperino/page/1/2/ (Coste della Sesia) — existing row has region Lessona; it is a Coste della Sesia wine'),
  ('Proprietà Sperino', 'Rosa del Rosa', 'Piemonte, Piedmont, Italy', 'Nebbiolo', 'Rosé', 'rosé', 'needs_review', 'Only Falstaff https://www.falstaff.com/en/wineries/proprieta-sperino (Rosato Piemonte DOC, Nebbiolo) — existing row'),
  ('Proprietà Sperino', 'Lessona Riserva Vigna Cova', 'Lessona, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Only Decanter https://www.decanter.com/wine-reviews/search/sperino/page/1/2/ (2015)'),
  ('Proprietà Sperino', 'Bramaterra', 'Bramaterra, Piedmont, Italy', 'Nebbiolo, Croatina, Vespolina', 'Red', 'red', 'needs_review', 'Only Decanter https://www.decanter.com/wine-reviews/search/sperino/page/1/2/ (2018); blend assumed from DOC rules')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- STELLA DI CAMPALTO ----
-- Sources: https://www.stelladicampalto.it/portfolio/bottiglie-annata-storie/ (producer's vintage-by-vintage bottle list; shop club.stelladicampalto.it lists nothing)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Stella di Campalto', 'Brunello di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese Grosso', 'Red', 'red'),  -- https://www.stelladicampalto.it/portfolio/bottiglie-annata-storie/
  ('Stella di Campalto', 'Rosso di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.stelladicampalto.it/portfolio/bottiglie-annata-storie/
  ('Stella di Campalto', 'Brunello di Montalcino Riserva', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.stelladicampalto.it/portfolio/bottiglie-annata-storie/ (2009-2013)
  ('Stella di Campalto', 'Rosso di Montalcino Libero', 'Rosso di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- same page (2014)
  ('Stella di Campalto', 'Brunello di Montalcino Beatrice', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- same page (2011)
  ('Stella di Campalto', 'Brunello di Montalcino Benedetta', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- same page (2011)
  ('Stella di Campalto', 'Brunello di Montalcino Piccoli Contenitori', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- same page (2016)
  ('Stella di Campalto', 'Brunello di Montalcino VCLC', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- same page (2016, Vigna Curva Lato Cantina)
  ('Stella di Campalto', 'Brunello di Montalcino Rosa Amore', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- same page (2016)
  ('Stella di Campalto', 'Brunello di Montalcino Cielo', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- same page (2018)
  ('Stella di Campalto', 'Brunello di Montalcino Bosco', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- same page (2018)
  ('Stella di Campalto', 'Brunello di Montalcino Aria', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- same page (2018)
  ('Stella di Campalto', 'Brunello di Montalcino Corso', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- same page (2019)
  ('Stella di Campalto', 'Brunello di Montalcino Bacia', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red')  -- same page (2019)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CERBAIONA ----
-- Sources: https://www.cerbaiona.com (home page lists the range; /vini/ later blocked by fetch tool)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Cerbaiona', 'Brunello di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese Grosso', 'Red', 'red'),  -- https://cerbaiona.com/vino/brunello-di-montalcino/ (listed on https://www.cerbaiona.com)
  ('Cerbaiona', 'Rosso di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.cerbaiona.com
  ('Cerbaiona', 'Grammatica', 'Toscana IGT, Tuscany, Italy', 'Sangiovese', 'Red', 'red')  -- https://www.cerbaiona.com (IGT, Sangiovese)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CASTELL'IN VILLA ----
-- Sources: https://castellinvilla.com/vini/ and https://castellinvilla.com/en/wine/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Castell''in Villa', 'Chianti Classico', 'Chianti Classico, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://castellinvilla.com/vini/
  ('Castell''in Villa', 'Chianti Classico Riserva', 'Chianti Classico, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://castellinvilla.com/vini/
  ('Castell''in Villa', 'Chianti Classico Riserva Poggio delle Rose', 'Chianti Classico, Castelnuovo Berardenga, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://castellinvilla.com/vini/
  ('Castell''in Villa', 'Santacroce', 'Toscana IGT, Tuscany, Italy', 'Cabernet Sauvignon, Sangiovese', 'Red', 'red'),  -- https://castellinvilla.com/en/wine/ (Toscana Rosso IGT, 50/50)
  ('Castell''in Villa', 'Marcolfo', 'Toscana IGT, Tuscany, Italy', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://castellinvilla.com/vini/ ("Marcolfo Cabernet Sauvignon Toscana IGT")
  ('Castell''in Villa', 'Vin Santo del Chianti Classico', 'Vin Santo del Chianti Classico, Tuscany, Italy', 'Trebbiano, Malvasia', 'White', 'white')  -- https://castellinvilla.com/en/wine/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Castell'in Villa: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Castell''in Villa', 'La Gazzara Rosato', 'Toscana IGT, Tuscany, Italy', 'Sangiovese', 'Rosé', 'rosé', 'needs_review', 'listed on https://castellinvilla.com/vini/ but grape not stated — Sangiovese is a guess, confirm'),
  ('Castell''in Villa', 'Chianti Classico Riserva ''IN', 'Chianti Classico, Tuscany, Italy', 'Sangiovese', 'Red', 'red', 'needs_review', 'listed as "Riserva ''IN" on https://castellinvilla.com/en/wine/ — appellation implied, not stated; confirm label wording')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- GRATTAMACCO ----
-- Sources: https://www.grattamacco.it/it/vini (+ per-wine pages /it/vini/2023/grattamacco, /2023/l-alberello, /2025/bolgheri-rosso)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Grattamacco', 'Grattamacco Rosso', 'Bolgheri Superiore, Tuscany, Italy', 'Cabernet Sauvignon, Merlot, Sangiovese', 'Red', 'red'),  -- https://www.grattamacco.it/it/vini/2023/grattamacco (= Grattamacco Bolgheri Superiore DOC, 65 CS/20 Me/15 Sg)
  ('Grattamacco', 'Grattamacco Bianco', 'Bolgheri, Tuscany, Italy', 'Vermentino', 'White', 'white'),  -- https://www.grattamacco.it/it/vini (Bolgheri DOC Vermentino)
  ('Grattamacco', 'L''Alberello', 'Toscana IGT, Tuscany, Italy', 'Cabernet Sauvignon, Cabernet Franc', 'Red', 'red'),  -- https://www.grattamacco.it/it/vini/2023/l-alberello
  ('Grattamacco', 'Bolgheri Rosso', 'Bolgheri, Tuscany, Italy', 'Cabernet Sauvignon, Merlot, Cabernet Franc, Sangiovese, Petit Verdot', 'Red', 'red')  -- https://www.grattamacco.it/it/vini/2025/bolgheri-rosso
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MONTEVERTINE ----
-- Sources: https://www.montevertine.it (+ /prodotti/pian-del-ciampolo/, /prodotti/montevertine/, /prodotti/le-pergole-torte/)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Montevertine', 'Le Pergole Torte', 'Toscana IGT, Radda in Chianti, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.montevertine.it/prodotti/le-pergole-torte/ (100% Sangiovese)
  ('Montevertine', 'Montevertine', 'Toscana IGT, Radda in Chianti, Tuscany, Italy', 'Sangiovese, Canaiolo, Colorino', 'Red', 'red'),  -- https://www.montevertine.it/prodotti/montevertine/
  ('Montevertine', 'Pian del Ciampolo', 'Toscana IGT, Radda in Chianti, Tuscany, Italy', 'Sangiovese, Canaiolo, Colorino', 'Red', 'red')  -- https://www.montevertine.it/prodotti/pian-del-ciampolo/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- POGGIO DI SOTTO ----
-- Sources: none readable (poggiodisotto.com has a broken SSL cert; collemassari.it doesn't list it) — used two-source rule: https://fells.co.uk/our-producers/poggio-di-sotto/ (UK importer) + https://www.consorziobrunellodimontalcino.it/en/1538/poggio-di-sotto (Consorzio)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Poggio di Sotto', 'Brunello di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese Grosso', 'Red', 'red'),  -- https://fells.co.uk/our-producers/poggio-di-sotto/ ; https://www.consorziobrunellodimontalcino.it/en/1538/poggio-di-sotto
  ('Poggio di Sotto', 'Brunello di Montalcino Riserva', 'Montalcino, Tuscany, Italy', 'Sangiovese Grosso', 'Red', 'red'),  -- https://fells.co.uk/our-producers/poggio-di-sotto/ ; Consorzio page mentions "the Riserva wines"
  ('Poggio di Sotto', 'Rosso di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red')  -- https://fells.co.uk/our-producers/poggio-di-sotto/ ; https://www.consorziobrunellodimontalcino.it/en/1538/poggio-di-sotto
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CASE BASSE DI GIANFRANCO SOLDERA ----
-- Sources: https://www.soldera.it and https://www.soldera.it/it/vini-soldera-per-annata/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Soldera', 'Brunello di Montalcino Case Basse', 'Montalcino, Tuscany, Italy', 'Sangiovese Grosso', 'Red', 'red'),  -- https://www.soldera.it/it/vini-soldera-per-annata/ (Brunello 1977-2005 vintages; historic)
  ('Soldera', 'Brunello di Montalcino Case Basse Riserva', 'Montalcino, Tuscany, Italy', 'Sangiovese Grosso', 'Red', 'red'),  -- https://www.soldera.it/it/vini-soldera-per-annata/ (some vintages released as Riserva; historic)
  ('Soldera', 'Rosso di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.soldera.it/it/vini-soldera-per-annata/ (1985 label shown; historic)
  ('Case Basse di Gianfranco Soldera', 'Toscana Rosso', 'Toscana IGT, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.soldera.it/it/toscana-sangiovese-igp-soldera-case-basse/ (current wine: "Toscana IGP Soldera Case Basse", 100% Sangiovese, from 2006 vintage on)
  ('Soldera', 'Pegasos', 'Toscana IGT, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.soldera.it/it/vini-soldera-per-annata/ (2005 vintage IGT)
  ('Soldera', 'Intistieti', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red')  -- https://www.soldera.it/it/vini-soldera-per-annata/ (vino da tavola 1985-1992)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LE POTAZZINE ----
-- Sources: https://www.lepotazzine.com/prodotti/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Le Potazzine', 'Brunello di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese Grosso', 'Red', 'red'),  -- https://www.lepotazzine.com/prodotti/
  ('Le Potazzine', 'Rosso di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.lepotazzine.com/prodotti/
  ('Le Potazzine', 'Brunello di Montalcino Riserva', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red')  -- https://www.lepotazzine.com/prodotti/ ("only in exceptional vintages")
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MONTENIDOLI ----
-- Sources: https://www.montenidoli.com/wines/white-wines/ , https://www.montenidoli.com/italian-red-wines/ , https://www.montenidoli.com/canaiuolo-production-zone-san-gimignano/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Montenidoli', 'Vernaccia di San Gimignano Tradizionale', 'Vernaccia di San Gimignano, Tuscany, Italy', 'Vernaccia di San Gimignano', 'White', 'white'),  -- https://www.montenidoli.com/tradizionale-vernaccia-di-san-gimignano-docg-dry-white-wine/
  ('Montenidoli', 'Vernaccia di San Gimignano Carato', 'Vernaccia di San Gimignano, Tuscany, Italy', 'Vernaccia di San Gimignano', 'White', 'white'),  -- https://www.montenidoli.com/carato-vernaccia-di-san-gimignano-docg-dry-white-wine/
  ('Montenidoli', 'Vernaccia di San Gimignano Fiore', 'Vernaccia di San Gimignano, Tuscany, Italy', 'Vernaccia di San Gimignano', 'White', 'white'),  -- https://www.montenidoli.com/fiore-vernaccia-di-san-gimignano-docg-dry-white-wine/
  ('Montenidoli', 'Il Templare', 'Toscana IGT, San Gimignano, Tuscany, Italy', 'Vernaccia, Trebbiano, Malvasia', 'White', 'white'),  -- https://www.montenidoli.com/il-templare-bianco-di-toscana-igt-dry-white-wine/
  ('Montenidoli', 'Vinbrusco', 'Toscana IGT, San Gimignano, Tuscany, Italy', 'Trebbiano, Malvasia', 'White', 'white'),  -- https://www.montenidoli.com/vinbrusco-bianco-di-toscana-igt-dry-white-wine/
  ('Montenidoli', 'Canaiuolo', 'Toscana IGT, San Gimignano, Tuscany, Italy', 'Canaiolo', 'Rosé', 'rosé'),  -- https://www.montenidoli.com/canaiuolo-production-zone-san-gimignano/
  ('Montenidoli', 'Montenidoli', 'Toscana IGT, San Gimignano, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.montenidoli.com/montenidoli-rosso-di-toscana-igt-dry-red-wine/
  ('Montenidoli', 'Sono Montenidoli', 'Toscana IGT, San Gimignano, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.montenidoli.com/sono-montenidoli-rosso-di-toscana-igt-dry-red-wine/
  ('Montenidoli', 'Colorino', 'Toscana IGT, San Gimignano, Tuscany, Italy', 'Colorino', 'Red', 'red'),  -- https://www.montenidoli.com/colorino-rosso-di-toscana-igt-dry-red-wine/
  ('Montenidoli', 'Triassico', 'Toscana IGT, San Gimignano, Tuscany, Italy', 'Sangiovese', 'Red', 'red')  -- https://www.montenidoli.com/triassico-rosso-di-toscana-igt-dry-red-wine/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Montenidoli: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Montenidoli', 'Chianti Colli Senesi Il Garrulo', 'Chianti Colli Senesi, Tuscany, Italy', 'Sangiovese', 'Red', 'red', 'needs_review', 'on https://www.montenidoli.com/il-garrulo-chianti-colli-senesi-docg-dry-red-wine/ — wine is real; grapes given only as "white and red grapes", Sangiovese assumed')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- MICHELE SATTA ----
-- Sources: https://www.michelesatta.com (I Vini list + per-wine pages)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Michele Satta', 'Cavaliere', 'Toscana IGT, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://michelesatta.com/vini/cavaliere-toscana-igt/
  ('Michele Satta', 'Piastraia', 'Bolgheri Superiore, Tuscany, Italy', 'Cabernet Sauvignon, Cabernet Franc, Merlot', 'Red', 'red'),  -- https://michelesatta.com/vini/piastraia-bolgheri-superiore-doc/
  ('Michele Satta', 'Bolgheri Superiore Marianova', 'Bolgheri Superiore, Tuscany, Italy', 'Sangiovese, Syrah', 'Red', 'red'),  -- https://michelesatta.com/vini/marianova-bolgheri-superiore-doc/
  ('Michele Satta', 'Bolgheri Rosso', 'Bolgheri, Tuscany, Italy', 'Cabernet Sauvignon, Merlot, Sangiovese, Syrah', 'Red', 'red'),  -- https://michelesatta.com/vini/bolgheri-rosso-doc/
  ('Michele Satta', 'Syrah', 'Toscana IGT, Tuscany, Italy', 'Syrah', 'Red', 'red'),  -- https://michelesatta.com/vini/syrah-toscana-igt/
  ('Michele Satta', 'Bolgheri Vermentino', 'Bolgheri, Tuscany, Italy', 'Vermentino', 'White', 'white'),  -- https://michelesatta.com/vini/bolgheri-vermentino/
  ('Michele Satta', 'Bolgheri Bianco Costa di Giulia', 'Bolgheri, Tuscany, Italy', 'Sauvignon Blanc, Vermentino', 'White', 'white'),  -- https://michelesatta.com/vini/costa-di-giulia-bolgheri-bianco-doc/
  ('Michele Satta', 'GiovinRe', 'Bolgheri, Tuscany, Italy', 'Viognier', 'White', 'white')  -- https://michelesatta.com/vini/giovin-re-toscana-igt/ (page title says Bolgheri Bianco DOC, URL slug says Toscana IGT)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Michele Satta: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Michele Satta', 'Michè', 'Tuscany, Italy', 'Sangiovese', 'Sparkling', 'red', 'needs_review', 'https://michelesatta.com/vini/miche/ — Vino Frizzante Metodo Ancestrale, 100% Sangiovese; colour not stated (could be rosé)')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- PODERE IL CARNASCIALE ----
-- Sources: none readable — two-source rule: https://worldoffinewine.com/homepage-featured-articles/podere-il-carnasciale-il-caberlot + https://www.callmewine.com/en/podere-il-carnasciale-B722.htm
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Podere Il Carnasciale', 'Il Caberlot', 'Toscana IGT, Valdarno di Sopra, Tuscany, Italy', 'Caberlot', 'Red', 'red'),  -- both URLs above (also Falstaff "il caberlot toscana igt" in search results)
  ('Podere Il Carnasciale', 'Il Carnasciale', 'Toscana IGT, Valdarno di Sopra, Tuscany, Italy', 'Caberlot', 'Red', 'red')  -- both URLs above (second wine from barrels not selected for Il Caberlot; callmewine calls it Rosso 'Carnasciale')
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VAL DELLE CORTI ----
-- Sources: https://www.valdellecorti.it (product pages /it/rosato.html, /it/il-campino.html, /it/lo-straniero.html, /it/extra.html, /it/chianti-classico.html, /it/chianti-classico-riserva.html)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Val delle Corti', 'Chianti Classico', 'Chianti Classico, Radda in Chianti, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.valdellecorti.it/it/chianti-classico.html
  ('Val delle Corti', 'Chianti Classico Riserva', 'Chianti Classico, Radda in Chianti, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.valdellecorti.it/it/chianti-classico-riserva.html
  ('Val delle Corti', 'Il Campino', 'Toscana IGT, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.valdellecorti.it/it/il-campino.html (IGT, mainly Sangiovese)
  ('Val delle Corti', 'Lo Straniero', 'Toscana IGT, Tuscany, Italy', 'Sangiovese, Merlot', 'Red', 'red'),  -- https://www.valdellecorti.it/it/lo-straniero.html
  ('Val delle Corti', 'Rosato', 'Toscana IGT, Tuscany, Italy', 'Sangiovese', 'Rosé', 'rosé')  -- https://www.valdellecorti.it/it/rosato.html (dark rosé, IGT)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Val delle Corti: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Val delle Corti', 'Extra', 'Tuscany, Italy', 'Sangiovese', 'Red', 'red', 'needs_review', 'https://www.valdellecorti.it/it/extra.html — a wine, mainly Sangiovese, but no appellation or colour stated (bottled 2018; may be a one-off)')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- TENUTA DI VALGIANO ----
-- Sources: https://www.valgiano.it (+ /vini/tenuta-di-valgiano/, /vini/palistorti-rosso/, /vini/palistorti-bianco/, /vini/mazzapink/)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Tenuta di Valgiano', 'Tenuta di Valgiano', 'Colline Lucchesi, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.valgiano.it/vini/tenuta-di-valgiano/ (100% Sangiovese)
  ('Tenuta di Valgiano', 'Palistorti', 'Colline Lucchesi, Tuscany, Italy', 'Sangiovese, Syrah, Merlot', 'Red', 'red'),  -- https://www.valgiano.it/vini/palistorti-rosso/ (Palistorti Rosso)
  ('Tenuta di Valgiano', 'Palistorti Bianco', 'Tuscany, Italy', 'Vermentino, Trebbiano, Malvasia, Grechetto', 'White', 'white')  -- https://www.valgiano.it/vini/palistorti-bianco/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Tenuta di Valgiano: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Tenuta di Valgiano', 'Mazzapink', 'Toscana IGT, Tuscany, Italy', 'Malvasia, Merlot', 'Rosé', 'rosé', 'needs_review', 'https://www.valgiano.it/vini/mazzapink/ — IGP Toscana; page lists 90% Malvasia 10% Merlot and also "100% Sangiovese"; home page labels it red; colour unclear')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- MONTEPELOSO ----
-- Sources: http://www.montepeloso.it/en/wines.html (+ aquo.html, eneo.html, nardo.html, gabbro.html)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Montepeloso', 'A Quo', 'Costa Toscana IGT, Suvereto, Tuscany, Italy', 'Montepulciano, Sangiovese, Cabernet Sauvignon', 'Red', 'red'),  -- http://www.montepeloso.it/en/aquo.html
  ('Montepeloso', 'Eneo', 'Costa Toscana IGT, Suvereto, Tuscany, Italy', 'Montepulciano, Sangiovese, Malvasia Nera, Alicante', 'Red', 'red'),  -- http://www.montepeloso.it/en/eneo.html
  ('Montepeloso', 'Nardo', 'Costa Toscana IGT, Suvereto, Tuscany, Italy', 'Montepulciano, Sangiovese, Malvasia Nera', 'Red', 'red'),  -- http://www.montepeloso.it/en/nardo.html
  ('Montepeloso', 'Gabbro', 'Costa Toscana IGT, Suvereto, Tuscany, Italy', 'Cabernet Sauvignon', 'Red', 'red')  -- http://www.montepeloso.it/en/gabbro.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MONTERAPONI ----
-- Sources: none readable (monteraponi.it has a self-signed SSL cert) — two-source rule: https://www.grandcruselections.com/monteraponi-new (importer, full range) + others per row
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Monteraponi', 'Chianti Classico', 'Chianti Classico, Radda in Chianti, Tuscany, Italy', 'Sangiovese, Canaiolo', 'Red', 'red'),  -- https://www.grandcruselections.com/monteraponi-new ; https://leonandsonwine.com/blogs/news/monteraponis-gran-selezione-%F0%9F%92%AA%F0%9F%92%AA%F0%9F%92%AA
  ('Monteraponi', 'Chianti Classico Gran Selezione Bragantino', 'Chianti Classico, Radda in Chianti, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.grandcruselections.com/monteraponi-new ; https://leonandsonwine.com/blogs/news/monteraponis-gran-selezione-%F0%9F%92%AA%F0%9F%92%AA%F0%9F%92%AA (first vintage 2019)
  ('Monteraponi', 'Baron''Ugo', 'Toscana IGT, Radda in Chianti, Tuscany, Italy', 'Sangiovese, Canaiolo, Colorino', 'Red', 'red'),  -- https://www.grandcruselections.com/monteraponi-new (IGT Toscana Rosso) ; https://www.callmewine.com/en/monteraponi-B880.htm
  ('Monteraponi', 'Trebbiano', 'Colli della Toscana Centrale IGT, Radda in Chianti, Tuscany, Italy', 'Trebbiano', 'White', 'white')  -- https://www.grandcruselections.com/monteraponi-new ; https://www.grandcruwijnen.nl/en/2024-monteraponi-trebbiano-colli-della-toscana-centrale
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Monteraponi: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Monteraponi', 'Il Campitello Chianti Classico Riserva', 'Chianti Classico, Radda in Chianti, Tuscany, Italy', 'Sangiovese, Canaiolo, Colorino', 'Red', 'red', 'needs_review', 'existing row; read only on https://www.grandcruselections.com/monteraponi-new (second page not fetched) — almost certainly real')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- LISINI ----
-- Sources: https://www.lisini.com (+ /vini/ugolaia-docg/, /vini/brunello-poggio-severo-docg/, /vini/san-biagio-igt/)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Lisini', 'Brunello di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese Grosso', 'Red', 'red'),  -- https://lisini.com/vini/brunello-docg/
  ('Lisini', 'Brunello di Montalcino Ugolaia', 'Montalcino, Tuscany, Italy', 'Sangiovese Grosso', 'Red', 'red'),  -- https://lisini.com/vini/ugolaia-docg/
  ('Lisini', 'Rosso di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://lisini.com/vini/rosso-di-montalcino-doc/
  ('Lisini', 'Brunello di Montalcino Riserva', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://lisini.com/vini/brunello-riserva-docg/
  ('Lisini', 'Brunello di Montalcino Poggio Severo', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://lisini.com/vini/brunello-poggio-severo-docg/
  ('Lisini', 'San Biagio', 'Toscana IGT, Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red')  -- https://lisini.com/vini/san-biagio-igt/ (ruby red, Sangiovese)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SALVIONI / LA CERBAIOLA ----
-- Sources: https://www.aziendasalvioni.com/vini.html
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Salvioni', 'Brunello di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese Grosso', 'Red', 'red'),  -- https://www.aziendasalvioni.com/vini.html
  ('Salvioni', 'Rosso di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red')  -- https://www.aziendasalvioni.com/vini.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- IL MARRONETO ----
-- Sources: http://ilmarroneto.com/ (+ /vini/selezione-iacopo-rosso-di-montalcino/)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Il Marroneto', 'Brunello di Montalcino', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://ilmarroneto.com/vini/il-marroneto-brunello-di-montalcino/
  ('Il Marroneto', 'Brunello di Montalcino Madonna delle Grazie', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://ilmarroneto.com/vini/selezione-madonna-delle-grazie-brunello-di-montalcino/
  ('Il Marroneto', 'Madonna delle Grazie Brunello di Montalcino Riserva', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://ilmarroneto.com/vini/selezione-madonna-delle-grazie-riserva/
  ('Il Marroneto', 'Rosso di Montalcino Ignaccio', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://ilmarroneto.com/vini/ignaccio-rosso-di-montalcino/
  ('Il Marroneto', 'Rosso di Montalcino Selezione Iacopo', 'Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red')  -- https://ilmarroneto.com/vini/selezione-iacopo-rosso-di-montalcino/ (100% Sangiovese)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- TOMMASO BUSSOLA ----
-- Sources: https://www.bussolavini.com/it/vini-valpolicella-classica (+ per-wine pages)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Tommaso Bussola', 'Valpolicella Classico', 'Valpolicella Classico, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.bussolavini.com/it/valpolicella-classico
  ('Tommaso Bussola', 'Valpolicella Classico Superiore', 'Valpolicella Classico, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.bussolavini.com/it/valpolicella-classico-superiore
  ('Tommaso Bussola', 'Valpolicella Ripasso Classico Superiore Ca'' del Laito', 'Valpolicella Ripasso, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella, Molinara', 'Red', 'red'),  -- https://www.bussolavini.com/it/valpolicella-ripasso-classico-superiore
  ('Tommaso Bussola', 'Amarone della Valpolicella Classico', 'Amarone della Valpolicella, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella, Molinara', 'Red', 'red'),  -- https://www.bussolavini.com/it/amarone-della-valpolicella-classico
  ('Tommaso Bussola', 'Amarone della Valpolicella Classico Riserva TB', 'Amarone della Valpolicella, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.bussolavini.com/it/amarone-della-valpolicella-classico-riserva
  ('Tommaso Bussola', 'Amarone della Valpolicella Classico Vigneto Alto', 'Amarone della Valpolicella, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.bussolavini.com/it/amarone-della-valpolicella-classico-vigneto-alto
  ('Tommaso Bussola', 'Recioto della Valpolicella Classico', 'Recioto della Valpolicella, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella, Molinara', 'Red', 'red'),  -- https://www.bussolavini.com/it/recioto-della-valpolicella-classico-doc
  ('Tommaso Bussola', 'Recioto della Valpolicella Classico TB', 'Recioto della Valpolicella, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.bussolavini.com/it/recioto-della-valpolicella-classico
  ('Tommaso Bussola', 'L''Errante', 'Veneto, Italy', 'Merlot, Cabernet Franc, Cabernet Sauvignon', 'Red', 'red'),  -- https://www.bussolavini.com/it/vino-rosso-l-errante
  ('Tommaso Bussola', 'Peagnà Passito Bianco TB', 'Veneto, Italy', 'Garganega, Chardonnay, Trebbiano', 'White', 'white')  -- https://www.bussolavini.com/it/peagna-passito-bianco-veneto
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- LE DUE TERRE ----
-- Sources: none readable (ledueterre.com does not resolve) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Le Due Terre', 'Friuli Colli Orientali Sacrisassi Rosso', 'Friuli Colli Orientali, Prepotto, Friuli-Venezia Giulia, Italy', 'Schioppettino, Refosco dal Peduncolo Rosso', 'Red', 'red'),  -- https://us.callmewine.com/winery/le-due-terre-B241.htm ; https://bottleofitaly.com/en/cantine/le-due-terre
  ('Le Due Terre', 'Friuli Colli Orientali Sacrisassi Bianco', 'Friuli Colli Orientali, Prepotto, Friuli-Venezia Giulia, Italy', 'Friulano, Ribolla Gialla', 'White', 'white'),  -- https://us.callmewine.com/winery/le-due-terre-B241.htm ; https://www.vino.com/en/dettaglio/friuli-colli-orientali-doc-sacrisassi-bianco-le-due-terre-2015.html
  ('Le Due Terre', 'Friuli Colli Orientali Pinot Nero', 'Friuli Colli Orientali, Prepotto, Friuli-Venezia Giulia, Italy', 'Pinot Nero', 'Red', 'red')  -- https://www.vino.com/en/dettaglio/friuli-colli-orientali-doc-pinot-nero-le-due-terre-2015.html ; https://www.firstleaf.com/a/wine-directory/product/pinot-nero-2007-le-due-terre
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Le Due Terre: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Le Due Terre', 'Friuli Colli Orientali Merlot', 'Friuli Colli Orientali, Prepotto, Friuli-Venezia Giulia, Italy', 'Merlot', 'Red', 'red', 'needs_review', 'only one page read: https://delectable.com/wine/le-due-terre/colli-orientali-del-friuli-merlot (wine.com/falstaff pages for it returned 403)')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- MONTE DEI RAGNI ----
-- Sources: https://www.montedeiragni.com/ (La Cantina menu + wine pages ?page_id=50,66,70,258)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Monte dei Ragni', 'Amarone della Valpolicella Classico', 'Amarone della Valpolicella, Fumane, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.montedeiragni.com/?page_id=50 (also https://www.polanerselections.com/?p=25003)
  ('Monte dei Ragni', 'Valpolicella Ripasso Classico Superiore', 'Valpolicella Ripasso, Fumane, Veneto, Italy', 'Corvina, Rondinella, Molinara', 'Red', 'red'),  -- https://www.montedeiragni.com/?page_id=241 (also https://www.polanerselections.com/?p=25003)
  ('Monte dei Ragni', 'Valpolicella Classico Superiore', 'Valpolicella Classico, Fumane, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.montedeiragni.com/?page_id=61
  ('Monte dei Ragni', 'Recioto della Valpolicella Classico', 'Recioto della Valpolicella, Fumane, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.montedeiragni.com/?page_id=66
  ('Monte dei Ragni', 'Bianco Veronese Inamphora', 'Veronese IGT, Veneto, Italy', null, 'White', 'white'),  -- https://www.montedeiragni.com/?page_id=258
  ('Monte dei Ragni', 'Passito Bianco', 'Veneto, Italy', null, 'White', 'white')  -- https://www.montedeiragni.com/?page_id=70
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MARION ----
-- Sources: none readable (marionvini.it = "new site under construction", no wines) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Marion', 'Amarone della Valpolicella', 'Amarone della Valpolicella, Marcellise, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://us.callmewine.com/winery/marion-B2887.htm ; https://www.bbr.com/products-20191363160-2019-amarone-della-valpolicella-marion-marcellise-veneto-italy ; https://vinous.com/wines/marion-amarone-della-valpolicella/2016
  ('Marion', 'Valpolicella Superiore', 'Valpolicella, Marcellise, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://us.callmewine.com/winery/marion-B2887.htm ; https://vinous.com/wines/marion-valpolicella-superiore/2016
  ('Marion', 'Teroldego', 'Veneto IGT, Marcellise, Veneto, Italy', 'Teroldego', 'Red', 'red')  -- https://www.bbr.com/products-20141533451-2014-teroldego-marion-veneto-italy ; https://vinous.com/wines/marion-teroldego/2016
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Marion: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Marion', 'Cabernet Sauvignon', 'Veneto IGT, Marcellise, Veneto, Italy', 'Cabernet Sauvignon', 'Red', 'red', 'needs_review', 'only page read: https://vinous.com/wines/marion-cabernet-sauvignon/2016 (BBR page 404)'),
  ('Marion', 'Calto', 'Veneto IGT, Marcellise, Veneto, Italy', 'Oseleta, Croatina, Syrah, Merlot, Cabernet Sauvignon', 'Red', 'red', 'needs_review', 'only page read: https://vinous.com/wines/marion-calto/2016 (blend from search snippet)')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- PAOLO RODARO ----
-- Sources: https://www.rodaropaolo.it/it/collection/1 , /collection/2 , /collection/3 , /collection/4
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Paolo Rodaro', 'Brut Nature Metodo Classico', 'Friuli-Venezia Giulia, Italy', 'Chardonnay, Pinot Nero', 'Sparkling', 'white'),  -- https://www.rodaropaolo.it/it/collection/1
  ('Paolo Rodaro', 'Blanc de Noir Pas Dosé Metodo Classico', 'Friuli-Venezia Giulia, Italy', 'Pinot Nero', 'Sparkling', 'white'),  -- https://www.rodaropaolo.it/it/collection/1
  ('Paolo Rodaro', 'Centomesi Rosé Nature Pas Dosé', 'Friuli-Venezia Giulia, Italy', 'Pinot Nero', 'Sparkling', 'rosé'),  -- https://www.rodaropaolo.it/it/collection/1
  ('Paolo Rodaro', 'Friuli Colli Orientali Ribolla Gialla', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Ribolla Gialla', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/3
  ('Paolo Rodaro', 'Friuli Colli Orientali Pinot Grigio', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Pinot Grigio', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/3
  ('Paolo Rodaro', 'Friuli Colli Orientali Chardonnay', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/3
  ('Paolo Rodaro', 'Friuli Colli Orientali Friulano', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Friulano', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/3
  ('Paolo Rodaro', 'Friuli Colli Orientali Sauvignon', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/3
  ('Paolo Rodaro', 'Friuli Colli Orientali Malvasia', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Malvasia Istriana', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/3
  ('Paolo Rodaro', 'Friuli Colli Orientali Cabernet Franc', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Cabernet Franc', 'Red', 'red'),  -- https://www.rodaropaolo.it/it/collection/3
  ('Paolo Rodaro', 'Friuli Colli Orientali Merlot', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Merlot', 'Red', 'red'),  -- https://www.rodaropaolo.it/it/collection/3
  ('Paolo Rodaro', 'Friuli Colli Orientali Refosco dal Peduncolo Rosso', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Refosco dal Peduncolo Rosso', 'Red', 'red'),  -- https://www.rodaropaolo.it/it/collection/3
  ('Paolo Rodaro', 'Friuli Colli Orientali Pinot Nero Romain', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Pinot Nero', 'Red', 'red'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Friuli Colli Orientali Schioppettino Romain', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Schioppettino', 'Red', 'red'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Cabernet Romain', 'Venezia Giulia IGP, Friuli-Venezia Giulia, Italy', 'Cabernet', 'Red', 'red'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Friuli Colli Orientali Merlot Romain', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Merlot', 'Red', 'red'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Friuli Colli Orientali Cabernet Sauvignon Romain', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Friuli Colli Orientali Refosco dal Peduncolo Rosso Romain', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Refosco dal Peduncolo Rosso', 'Red', 'red'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Friuli Colli Orientali Pignolo Romain', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Pignolo', 'Red', 'red'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Friuli Colli Orientali Sauvignon L''Evoluto', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Friuli Colli Orientali Friulano Romain', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Friulano', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Colli Orientali del Friuli Picolit', 'Colli Orientali del Friuli Picolit, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Picolit', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Friuli Colli Orientali Verduzzo Friulano Pra Zenar', 'Friuli Colli Orientali, Cividale del Friuli, Friuli-Venezia Giulia, Italy', 'Verduzzo Friulano', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/2
  ('Paolo Rodaro', 'Primi Passi Bianco', 'Venezia Giulia IGP, Friuli-Venezia Giulia, Italy', 'Sauvignon Nepis, Soreli', 'White', 'white'),  -- https://www.rodaropaolo.it/it/collection/4
  ('Paolo Rodaro', 'Primi Passi Rosso', 'Venezia Giulia IGP, Friuli-Venezia Giulia, Italy', 'Cabernet Eidos', 'Red', 'red')  -- https://www.rodaropaolo.it/it/collection/4
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GUMP HOF ----
-- Sources: https://www.gumphof.it/ (wine list anchors #wines/...)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Gump Hof', 'Weissburgunder Mediaevum', 'Alto Adige, Völs am Schlern, Italy', 'Pinot Bianco', 'White', 'white'),  -- https://www.gumphof.it/index.php?L=0#wines/mediaevum1
  ('Gump Hof', 'Sauvignon Blanc Mediaevum', 'Alto Adige, Völs am Schlern, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.gumphof.it/index.php?L=0#wines/mediaevum2
  ('Gump Hof', 'Vernatsch Mediaevum', 'Alto Adige, Völs am Schlern, Italy', 'Schiava', 'Red', 'red'),  -- https://www.gumphof.it/index.php?L=0#wines/mediaevum3
  ('Gump Hof', 'Weissburgunder Praesulis', 'Alto Adige, Völs am Schlern, Italy', 'Pinot Bianco', 'White', 'white'),  -- https://www.gumphof.it/index.php?L=0#wines/praesulis1
  ('Gump Hof', 'Sauvignon Blanc Praesulis', 'Alto Adige, Völs am Schlern, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.gumphof.it/index.php?L=0#wines/praesulis2
  ('Gump Hof', 'Gewürztraminer Praesulis', 'Alto Adige, Völs am Schlern, Italy', 'Gewürztraminer', 'White', 'white'),  -- https://www.gumphof.it/index.php?L=0#wines/praesulis3
  ('Gump Hof', 'Pinot Noir Praesulis', 'Alto Adige, Völs am Schlern, Italy', 'Pinot Nero', 'Red', 'red'),  -- https://www.gumphof.it/index.php?L=0#wines/praesulis4
  ('Gump Hof', 'Weissburgunder Riserva Renaissance', 'Alto Adige, Völs am Schlern, Italy', 'Pinot Bianco', 'White', 'white'),  -- https://www.gumphof.it/index.php?L=0#wines/renaissance1
  ('Gump Hof', 'Sauvignon Blanc Riserva Renaissance', 'Alto Adige, Völs am Schlern, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.gumphof.it/index.php?L=0#wines/renaissance2
  ('Gump Hof', 'Pinot Noir Riserva Renaissance', 'Alto Adige, Völs am Schlern, Italy', 'Pinot Nero', 'Red', 'red'),  -- https://www.gumphof.it/index.php?L=0#wines/renaissance3
  ('Gump Hof', 'Tandaradei Passito', 'Alto Adige, Völs am Schlern, Italy', null, 'White', 'white')  -- https://www.gumphof.it/index.php?L=0#wines/tandaradei1
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FILIPPI ----
-- Sources: https://www.cantinafilippi.it/ (holding page, no wine list) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Filippi', 'Soave Colli Scaligeri Castelcerino', 'Soave, Castelcerino, Veneto, Italy', 'Garganega', 'White', 'white'),  -- https://wineanorak.com/?p=33938 ; https://www.vino.com/en/dettaglio/soave-doc-colli-scaligeri-castelcerino-filippi-2016.html
  ('Filippi', 'Soave Colli Scaligeri Vigne della Brà', 'Soave, Castelcerino, Veneto, Italy', 'Garganega', 'White', 'white'),  -- https://www.vino.com/en/dettaglio/soave-doc-colli-scaligeri-vigne-della-bra-filippi-2014.html ; https://www.idealwine.com/en/buy-a-wine/B2110155-3820-1-bottle-Soave-DOC-Cantina-Filippi-Vigne-della-Bra-Filippo-Filippi-2018-White
  ('Filippi', 'Monteseroni', 'Verona IGT, Castelcerino, Veneto, Italy', 'Garganega', 'White', 'white'),  -- https://wineanorak.com/?p=33938 ; https://www.vino.com/en/dettaglio/verona-igt-garganega-monteseroni-filippi-2016.html
  ('Filippi', 'Turbiana', 'Verona IGT, Castelcerino, Veneto, Italy', 'Trebbiano di Soave', 'White', 'white'),  -- https://creamwine.com/brand.php?id=316 ; https://www.vino.com/en/dettaglio/verona-igt-trebbiano-turbiana-filippi-2013.html ; https://wineanorak.com/?p=33938
  ('Filippi', 'Vin da Gòti', 'Verona IGT, Castelcerino, Veneto, Italy', 'Garganega', 'White', 'white')  -- https://wineanorak.com/?p=33938 (spelt "Vigdagòti") ; https://www.firstleaf.com/a/wine-directory/product/vin-da-goti
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Filippi: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Filippi', 'Susinaro', 'Verona IGT, Castelcerino, Veneto, Italy', 'Chardonnay', 'White', 'white', 'needs_review', 'one page only (2013 vintage): https://www.vino.com/en/dettaglio/verona-igt-susinaro-filippi-2013.html')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- RONCHI DI CIALLA ----
-- Sources: https://www.ronchidicialla.it/vini-rossi , /vini-bianchi , /vini-rosati , /vini-dolci , /schioppettino
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Ronchi di Cialla', 'Schioppettino', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Schioppettino', 'Red', 'red'),  -- https://www.ronchidicialla.it/schioppettino (labelled "Schioppettino di Cialla")
  ('Ronchi di Cialla', 'Ribolla gialla', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Ribolla Gialla', 'White', 'white'),  -- https://www.ronchidicialla.it/vini-bianchi
  ('Ronchi di Cialla', 'Refosco dal Peduncolo Rosso di Cialla', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Refosco dal Peduncolo Rosso', 'Red', 'red'),  -- https://www.ronchidicialla.it/vini-rossi
  ('Ronchi di Cialla', 'Refosco', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Refosco dal Peduncolo Rosso', 'Red', 'red'),  -- https://www.ronchidicialla.it/vini-rossi
  ('Ronchi di Cialla', 'Ribolla Nera', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Schioppettino', 'Red', 'red'),  -- https://www.ronchidicialla.it/vini-rossi
  ('Ronchi di Cialla', 'Pignolo', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Pignolo', 'Red', 'red'),  -- https://www.ronchidicialla.it/vini-rossi
  ('Ronchi di Cialla', 'Ciallabianco', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Ribolla Gialla, Picolit, Verduzzo Friulano', 'White', 'white'),  -- https://www.ronchidicialla.it/vini-bianchi
  ('Ronchi di Cialla', 'Friulano', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Friulano', 'White', 'white'),  -- https://www.ronchidicialla.it/vini-bianchi
  ('Ronchi di Cialla', 'Sol', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Picolit', 'White', 'white'),  -- https://www.ronchidicialla.it/vini-bianchi
  ('Ronchi di Cialla', 'RoseDiCialla', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Refosco dal Peduncolo Rosso', 'Rosé', 'rosé'),  -- https://www.ronchidicialla.it/vini-rosati
  ('Ronchi di Cialla', 'Verduzzo di Cialla', 'Friuli Colli Orientali, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Verduzzo Friulano', 'White', 'white'),  -- https://www.ronchidicialla.it/vini-dolci
  ('Ronchi di Cialla', 'Picolit di Cialla', 'Colli Orientali del Friuli Picolit, Cialla, Prepotto, Friuli-Venezia Giulia, Italy', 'Picolit', 'White', 'white')  -- https://www.ronchidicialla.it/vini-dolci
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CORTE SANT'ALDA ----
-- Sources: none readable (cortesantalda.com refused connection) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Corte Sant''Alda', 'Amarone della Valpolicella', 'Amarone della Valpolicella, Mezzane di Sotto, Veneto, Italy', 'Corvinone, Corvina, Rondinella', 'Red', 'red'),  -- = "Valmezzane": https://www.callmewine.com/en/winery/camerani-B635.htm ; https://www.mswalker.com/nationalwine/corte-santalda/
  ('Corte Sant''Alda', 'Valpolicella Ripasso Superiore Campi Magri', 'Valpolicella Ripasso, Mezzane di Sotto, Veneto, Italy', 'Corvinone, Corvina, Rondinella', 'Red', 'red'),  -- https://www.callmewine.com/en/winery/camerani-B635.htm ; https://www.mswalker.com/nationalwine/corte-santalda/
  ('Corte Sant''Alda', 'Valpolicella Ca'' Fiui', 'Valpolicella, Mezzane di Sotto, Veneto, Italy', 'Corvina, Corvinone, Rondinella, Molinara', 'Red', 'red'),  -- https://www.callmewine.com/en/winery/camerani-B635.htm ; https://www.mswalker.com/nationalwine/corte-santalda/
  ('Corte Sant''Alda', 'Recioto della Valpolicella', 'Recioto della Valpolicella, Mezzane di Sotto, Veneto, Italy', 'Corvinone, Rondinella', 'Red', 'red'),  -- https://www.callmewine.com/en/winery/camerani-B635.htm ; https://www.mswalker.com/nationalwine/corte-santalda/
  ('Corte Sant''Alda', 'Soave Fienile', 'Soave, Mezzane di Sotto, Veneto, Italy', 'Garganega, Trebbiano di Soave', 'White', 'white'),  -- https://www.callmewine.com/en/winery/camerani-B635.htm ('Fienile') ; https://www.mswalker.com/nationalwine/corte-santalda/ ('Corte Sant''Alda Soave' DOC)
  ('Corte Sant''Alda', 'Inti', 'Veneto, Italy', 'Garganega', 'White', 'white'),  -- https://www.callmewine.com/en/winery/camerani-B635.htm ; https://www.mswalker.com/nationalwine/corte-santalda/
  ('Corte Sant''Alda', 'Agathe Rosato in Anfora', 'Veneto, Italy', 'Molinara', 'Rosé', 'rosé')  -- https://www.callmewine.com/en/winery/camerani-B635.htm ; https://www.mswalker.com/nationalwine/corte-santalda/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Corte Sant'Alda: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Corte Sant''Alda', 'Valpolicella Superiore', 'Valpolicella, Mezzane di Sotto, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red', 'needs_review', 'existing row; only current match is "Valpolicella Sup. Mithas" (2018) on one page: https://www.callmewine.com/en/winery/camerani-B635.htm')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- DAMIJAN PODVERSIC ----
-- Sources: https://www.damijanpodversic.com/i-miei-vini/ (+ per-wine pages)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Damijan Podversic', 'Kaplja', 'Gorizia, Friuli-Venezia Giulia, Italy', 'Chardonnay, Malvasia, Friulano', 'White', 'white'),  -- https://www.damijanpodversic.com/i-miei-vini/kaplja/
  ('Damijan Podversic', 'Malvasia', 'Gorizia, Friuli-Venezia Giulia, Italy', 'Malvasia', 'White', 'white'),  -- https://www.damijanpodversic.com/i-miei-vini/malvasia/
  ('Damijan Podversic', 'Ribolla Gialla', 'Gorizia, Friuli-Venezia Giulia, Italy', 'Ribolla Gialla', 'White', 'white'),  -- https://www.damijanpodversic.com/i-miei-vini/ (listing; links /ribolla-gialla/)
  ('Damijan Podversic', 'Nekaj', 'Gorizia, Friuli-Venezia Giulia, Italy', 'Friulano', 'White', 'white'),  -- https://www.damijanpodversic.com/i-miei-vini/nekaj/
  ('Damijan Podversic', 'Pinot Grigio', 'Gorizia, Friuli-Venezia Giulia, Italy', 'Pinot Grigio', 'White', 'white'),  -- https://www.damijanpodversic.com/i-miei-vini/pinot-grigio/
  ('Damijan Podversic', 'Prelit', 'Gorizia, Friuli-Venezia Giulia, Italy', 'Merlot, Cabernet Sauvignon', 'Red', 'red')  -- https://www.damijanpodversic.com/i-miei-vini/prelit/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ZIDARICH ----
-- Sources: https://www.zidarich.it/ (#portfolio wine list) ; https://kamen.zidarich.it
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Zidarich', 'Vitovska', 'Carso, Friuli-Venezia Giulia, Italy', 'Vitovska', 'White', 'white'),  -- https://www.zidarich.it/
  ('Zidarich', 'Malvasia', 'Carso, Friuli-Venezia Giulia, Italy', 'Malvasia Istriana', 'White', 'white'),  -- https://www.zidarich.it/
  ('Zidarich', 'Prulke', 'Carso, Friuli-Venezia Giulia, Italy', 'Vitovska, Malvasia, Sauvignon Blanc', 'White', 'white'),  -- https://www.zidarich.it/
  ('Zidarich', 'Teran', 'Carso, Friuli-Venezia Giulia, Italy', 'Terrano', 'Red', 'red'),  -- https://www.zidarich.it/ (listed "TERAN-TERRANO")
  ('Zidarich', 'Ruje', 'Carso, Friuli-Venezia Giulia, Italy', 'Merlot, Terrano', 'Red', 'red'),  -- https://www.zidarich.it/
  ('Zidarich', 'Vitovska Collection', 'Carso, Friuli-Venezia Giulia, Italy', 'Vitovska', 'White', 'white'),  -- https://www.zidarich.it/
  ('Zidarich', 'Lehte', 'Carso, Friuli-Venezia Giulia, Italy', 'Malvasia Istriana', 'White', 'white'),  -- https://www.zidarich.it/
  ('Zidarich', 'Terrano R.', 'Carso, Friuli-Venezia Giulia, Italy', 'Terrano', 'Red', 'red'),  -- https://www.zidarich.it/
  ('Zidarich', 'Green V.', 'Carso, Friuli-Venezia Giulia, Italy', null, 'White', 'white'),  -- https://www.zidarich.it/
  ('Zidarich', 'Roz', 'Carso, Friuli-Venezia Giulia, Italy', null, 'Red', 'red'),  -- https://www.zidarich.it/
  ('Zidarich', 'Zi-Da Ter', 'Carso, Friuli-Venezia Giulia, Italy', null, 'Sparkling', 'red'),  -- https://www.zidarich.it/
  ('Zidarich', 'Vitovska Kamen', 'Carso, Friuli-Venezia Giulia, Italy', 'Vitovska', 'White', 'white')  -- https://kamen.zidarich.it
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Zidarich: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Zidarich', 'Martina', 'Carso, Friuli-Venezia Giulia, Italy', null, 'White', 'white', 'needs_review', 'on producer list https://www.zidarich.it/ as a sweet passito; grapes and colour not stated — style/colour unconfirmed')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- VODOPIVEC ----
-- Sources: none readable (vodopivec.it returned 403) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Vodopivec', 'Vitovska', 'Venezia Giulia IGT, Carso, Friuli-Venezia Giulia, Italy', 'Vitovska', 'White', 'white'),  -- https://www.callmewine.com/en/vitovska-vodopivec-2019-P48176.htm ; https://primalwine.com/blogs/natural-wine-producers-primal-wine/vodopivec
  ('Vodopivec', 'Vitovska Solo', 'Venezia Giulia IGT, Carso, Friuli-Venezia Giulia, Italy', 'Vitovska', 'White', 'white')  -- https://www.callmewine.com/en/vitovska-solo-mm19-vodopivec-2020-P58547.htm ; https://primalwine.com/blogs/natural-wine-producers-primal-wine/vodopivec
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Vodopivec: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Vodopivec', 'Origine', 'Venezia Giulia IGT, Carso, Friuli-Venezia Giulia, Italy', 'Vitovska', 'White', 'white', 'needs_review', 'existing row; only one page read naming it (made only in exceptional years): https://primalwine.com/blogs/natural-wine-producers-primal-wine/vodopivec'),
  ('Vodopivec', 'Vitovska T', 'Venezia Giulia IGT, Carso, Friuli-Venezia Giulia, Italy', 'Vitovska', 'White', 'white', 'needs_review', 'only one page read: https://primalwine.com/blogs/natural-wine-producers-primal-wine/vodopivec')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- ROCCOLO GRASSI ----
-- Sources: https://www.roccolograssi.it/ (wine list with links to /it/vini/... pages)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Roccolo Grassi', 'Amarone della Valpolicella', 'Amarone della Valpolicella, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.roccolograssi.it/it/vini/produzione-e-vendita-amarone-della-valpolicella-a-verona-roccolo-grassi-s-r-l-115
  ('Roccolo Grassi', 'Valpolicella Superiore', 'Valpolicella, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.roccolograssi.it/it/vini/produzione-e-vendita-valpolicella-superiore-a-verona-roccolo-grassi-s-r-l-107
  ('Roccolo Grassi', 'Valpolicella Superiore Valfresca', 'Valpolicella, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.roccolograssi.it/it/vini/produzione-e-vendita-valpolicella-superiore-valfresca-a-verona-roccolo-grassi-118
  ('Roccolo Grassi', 'Recioto della Valpolicella', 'Recioto della Valpolicella, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.roccolograssi.it/it/vini/produzione-e-vendita-recioto-della-valpolicella-a-verona-roccolo-grassi-s-r-l-117
  ('Roccolo Grassi', 'Soave Broia', 'Soave, Veneto, Italy', 'Garganega', 'White', 'white'),  -- https://www.roccolograssi.it/it/vini/produzione-e-vendita-del-soave-broia-a-verona-roccolo-grassi-106
  ('Roccolo Grassi', 'Recioto di Soave Broia', 'Recioto di Soave, Veneto, Italy', 'Garganega', 'White', 'white')  -- https://www.roccolograssi.it/it/vini/produzione-e-vendita-recioto-di-soave-broia-a-verona-roccolo-grassi-s-r-l-116
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MUSELLA ----
-- Sources: https://www.musella.it/ (+ per-wine pages)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Musella', 'Amarone della Valpolicella', 'Amarone della Valpolicella, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.musella.it/amarone-della-valpolicella-docg/
  ('Musella', 'Amarone della Valpolicella Riserva', 'Amarone della Valpolicella, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.musella.it/amarone-della-valpolicella-riserva/
  ('Musella', 'Amarone della Valpolicella Senza Titolo', 'Amarone della Valpolicella, Veneto, Italy', 'Corvina, Corvinone, Rondinella, Oseleta, Croatina', 'Red', 'red'),  -- https://www.musella.it/amarone-della-valpolicella-senza-titolo/
  ('Musella', 'Valpolicella Superiore', 'Valpolicella, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.musella.it/it/valpolicella-superiore-bio-2/ (listed "Valpolicella Superiore Bio")
  ('Musella', 'Valpolicella Superiore Ripasso', 'Valpolicella Ripasso, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red'),  -- https://www.musella.it/valpolicella-superiore-ripasso/
  ('Musella', 'Recioto della Valpolicella', 'Recioto della Valpolicella, Veneto, Italy', 'Corvina, Corvinone, Oseleta, Rondinella', 'Red', 'red'),  -- https://www.musella.it/recioto/
  ('Musella', 'Monte del Drago', 'Veneto IGT, Veneto, Italy', 'Corvina, Cabernet Sauvignon', 'Red', 'red'),  -- https://www.musella.it/monte-del-drago/
  ('Musella', 'Drago Bianco', 'Veneto IGT, Veneto, Italy', 'Garganega', 'White', 'white'),  -- https://www.musella.it/drago-bianco/
  ('Musella', 'Drago Rosa', 'Veneto IGT, Veneto, Italy', 'Corvinone', 'Rosé', 'rosé'),  -- https://www.musella.it/drago-rose/
  ('Musella', 'Fibio Pinot Bianco', 'Veneto IGT, Veneto, Italy', 'Pinot Bianco', 'White', 'white'),  -- https://www.musella.it/fibio-pino-bianco/
  ('Musella', 'Emily Chardonnay Frizzante Ancestrale', 'Veneto, Italy', 'Chardonnay', 'Sparkling', 'white')  -- https://www.musella.it/ (range list; its own page /it/emily-chardonnay-frizzante-ancestrale/ returned 404)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CESCONI ----
-- Sources: https://cesconi.it/it/products_categories/kreuzer/ , /cru/ , /blauwal/ (+ olivar, moratel, blauwal-cuvee pages)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Cesconi', 'Pinot Grigio', 'Vigneti delle Dolomiti IGT, Pressano, Trentino, Italy', 'Pinot Grigio', 'White', 'white'),  -- https://cesconi.it/it/products/pinot-grigio/ (Kreuzer line)
  ('Cesconi', 'Nosiola', 'Vigneti delle Dolomiti IGT, Pressano, Trentino, Italy', 'Nosiola', 'White', 'white'),  -- https://cesconi.it/it/products/nosiola/
  ('Cesconi', 'Chardonnay', 'Vigneti delle Dolomiti IGT, Pressano, Trentino, Italy', 'Chardonnay', 'White', 'white'),  -- https://cesconi.it/it/products/chardonnay-kreuzer/
  ('Cesconi', 'Sauvignon', 'Vigneti delle Dolomiti IGT, Pressano, Trentino, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://cesconi.it/it/products/sauvignon/
  ('Cesconi', 'Moratel', 'Vigneti delle Dolomiti IGT, Pressano, Trentino, Italy', 'Lagrein, Merlot, Teroldego, Cabernet Franc', 'Red', 'red'),  -- https://cesconi.it/it/products/moratel/
  ('Cesconi', 'Blanc', 'Vigneti delle Dolomiti IGT, Pressano, Trentino, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://cesconi.it/it/products/blanc/
  ('Cesconi', 'Olivar', 'Vigneti delle Dolomiti IGT, Pressano, Trentino, Italy', 'Chardonnay, Pinot Grigio, Pinot Bianco', 'White', 'white'),  -- https://cesconi.it/it/products/olivar/
  ('Cesconi', 'Trentino Pinot Grigio Riserva Primiere', 'Trentino, Pressano, Trentino, Italy', 'Pinot Grigio', 'White', 'white'),  -- https://cesconi.it/it/products/primiere/
  ('Cesconi', 'Trentino Chardonnay Riserva Garli', 'Trentino, Pressano, Trentino, Italy', 'Chardonnay', 'White', 'white'),  -- https://cesconi.it/it/products/garli/
  ('Cesconi', 'Trentino Superiore Traminer Aromatico Vendemmia Tardiva GT', 'Trentino, Pressano, Trentino, Italy', 'Gewürztraminer', 'White', 'white'),  -- https://cesconi.it/it/products/gt-vendemmia-tardiva-di-gewurztraminer/
  ('Cesconi', 'Trentino Lagrein Riserva Pletter', 'Trentino, Pressano, Trentino, Italy', 'Lagrein', 'Red', 'red'),  -- https://cesconi.it/it/products/pletter/
  ('Cesconi', 'Trentino Merlot Riserva Pivier', 'Trentino, Pressano, Trentino, Italy', 'Merlot', 'Red', 'red'),  -- https://cesconi.it/it/products/pivier/
  ('Cesconi', 'Trentino Cabernet Franc Riserva Franc', 'Trentino, Pressano, Trentino, Italy', 'Cabernet Franc', 'Red', 'red'),  -- https://cesconi.it/it/products/franc/
  ('Cesconi', 'Trento Blauwal Cuvée Extra Brut', 'Trento, Pressano, Trentino, Italy', 'Chardonnay, Pinot Bianco, Pinot Nero', 'Sparkling', 'white'),  -- https://cesconi.it/it/products/blauwal-cuvee/
  ('Cesconi', 'Trento Blauwal Nature', 'Trento, Pressano, Trentino, Italy', 'Chardonnay, Pinot Nero', 'Sparkling', 'white'),  -- https://cesconi.it/it/products/blauwal-nature/
  ('Cesconi', 'Trento Blauwal Rosé Extra Brut', 'Trento, Pressano, Trentino, Italy', null, 'Sparkling', 'rosé'),  -- https://cesconi.it/it/products/blauwal-rose/
  ('Cesconi', 'Trento Riserva Der Blauwal Extra Brut', 'Trento, Pressano, Trentino, Italy', 'Chardonnay, Pinot Nero', 'Sparkling', 'white'),  -- https://cesconi.it/it/products/der-blauwal-riserva/
  ('Cesconi', 'Trento Riserva Der Blauwal AP Extra Brut', 'Trento, Pressano, Trentino, Italy', 'Chardonnay, Pinot Nero', 'Sparkling', 'white')  -- https://cesconi.it/it/products/der-blauwal-ap/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- EDI KEBER ----
-- Sources: https://www.keberk.com/edi/ , https://www.keberk.com/vino/ (edikeber.it redirects to keberk.com)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Edi Keber', 'Collio', 'Collio, Cormons, Friuli-Venezia Giulia, Italy', 'Friulano, Ribolla Gialla, Malvasia Istriana', 'White', 'white')  -- https://www.keberk.com/edi/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CANTINA KALTERN / CANTINA CALDARO ----
-- Sources: https://www.kellereikaltern.com/unsere-weine/unser-sortiment/ (+ /quintessenz/, /selektion/, /klassik/, /kunst.stueck/)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Cantina Caldaro', 'Pinot Bianco Vial', 'Alto Adige, Caldaro, Italy', 'Pinot Bianco', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/ ("Vial Weißburgunder DOC")
  ('Cantina Caldaro', 'Gewürztraminer Campaner', 'Alto Adige, Caldaro, Italy', 'Gewürztraminer', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/ ("Campaner Gewürztraminer DOC")
  ('Cantina Caldaro', 'Chardonnay Saleit', 'Alto Adige, Caldaro, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/
  ('Cantina Caldaro', 'Pinot Grigio Soll', 'Alto Adige, Caldaro, Italy', 'Pinot Grigio', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/
  ('Cantina Caldaro', 'Kerner Carned', 'Alto Adige, Caldaro, Italy', 'Kerner', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/
  ('Cantina Caldaro', 'Sauvignon Stern', 'Alto Adige, Caldaro, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/
  ('Cantina Caldaro', 'Solos Weiss', 'Caldaro, Alto Adige, Italy', null, 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/ ("Solos Weiss IGT Bio")
  ('Cantina Caldaro', 'Lago di Caldaro Classico Superiore Leuchtenberg', 'Alto Adige Lago di Caldaro, Caldaro, Italy', 'Schiava', 'Red', 'red'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/
  ('Cantina Caldaro', 'Santa Maddalena Classico Gröbner', 'Alto Adige Santa Maddalena, Italy', 'Schiava, Lagrein', 'Red', 'red'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/
  ('Cantina Caldaro', 'Pinot Nero Riserva Saltner', 'Alto Adige, Caldaro, Italy', 'Pinot Nero', 'Red', 'red'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/
  ('Cantina Caldaro', 'Alto Adige Spumante Brut Nature', 'Alto Adige, Caldaro, Italy', null, 'Sparkling', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/selektion/ ("Brut Nature Südtiroler Sekt DOC")
  ('Cantina Caldaro', 'Quintessenz Pinot Bianco', 'Alto Adige, Caldaro, Italy', 'Pinot Bianco', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/quintessenz/
  ('Cantina Caldaro', 'Quintessenz Chardonnay', 'Alto Adige, Caldaro, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/quintessenz/
  ('Cantina Caldaro', 'Quintessenz Sauvignon', 'Alto Adige, Caldaro, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/quintessenz/
  ('Cantina Caldaro', 'Quintessenz Lago di Caldaro Classico Superiore', 'Alto Adige Lago di Caldaro, Caldaro, Italy', 'Schiava', 'Red', 'red'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/quintessenz/
  ('Cantina Caldaro', 'Quintessenz Cabernet Sauvignon Riserva', 'Alto Adige, Caldaro, Italy', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/quintessenz/
  ('Cantina Caldaro', 'Quintessenz Passito', 'Alto Adige, Caldaro, Italy', 'Moscato Giallo', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/quintessenz/
  ('Cantina Caldaro', 'Kunst.Stück Cabernet-Merlot Riserva', 'Alto Adige, Caldaro, Italy', 'Cabernet, Merlot', 'Red', 'red'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/kunst.stueck/
  ('Cantina Caldaro', 'Pinot Bianco', 'Alto Adige, Caldaro, Italy', 'Pinot Bianco', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/
  ('Cantina Caldaro', 'Chardonnay', 'Alto Adige, Caldaro, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/
  ('Cantina Caldaro', 'Pinot Grigio', 'Alto Adige, Caldaro, Italy', 'Pinot Grigio', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/
  ('Cantina Caldaro', 'Müller Thurgau', 'Alto Adige, Caldaro, Italy', 'Müller-Thurgau', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/
  ('Cantina Caldaro', 'Sauvignon', 'Alto Adige, Caldaro, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/
  ('Cantina Caldaro', 'Gewürztraminer', 'Alto Adige, Caldaro, Italy', 'Gewürztraminer', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/
  ('Cantina Caldaro', 'Moscato Giallo', 'Alto Adige, Caldaro, Italy', 'Moscato Giallo', 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/ ("Goldmuskateller lieblich")
  ('Cantina Caldaro', 'Lago di Caldaro Classico Superiore', 'Alto Adige Lago di Caldaro, Caldaro, Italy', 'Schiava', 'Red', 'red'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/
  ('Cantina Caldaro', 'Schiava', 'Alto Adige, Caldaro, Italy', 'Schiava', 'Red', 'red'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/ ("Edelvernatsch DOC")
  ('Cantina Caldaro', 'K White', 'Caldaro, Alto Adige, Italy', null, 'White', 'white'),  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/ ("K White IGT")
  ('Cantina Caldaro', 'K Rosé', 'Caldaro, Alto Adige, Italy', null, 'Rosé', 'rosé')  -- https://www.kellereikaltern.com/unsere-weine/unser-sortiment/klassik/ ("K Rosé IGT")
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ROMANO DAL FORNO ----
-- Sources: https://dalfornoromano.it/brochure/ (estate's own brochure page; homepage has no wine list)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Romano Dal Forno', 'Monte Lodoletta Valpolicella Superiore', 'Valpolicella, Illasi, Veneto, Italy', 'Corvina, Corvinone, Rondinella, Croatina, Oseleta', 'Red', 'red'),  -- https://dalfornoromano.it/brochure/
  ('Romano Dal Forno', 'Monte Lodoletta Amarone della Valpolicella', 'Amarone della Valpolicella, Illasi, Veneto, Italy', 'Corvina, Corvinone, Rondinella, Croatina, Oseleta', 'Red', 'red'),  -- https://dalfornoromano.it/brochure/
  ('Romano Dal Forno', 'Vigna Serè', 'Veneto IGT, Illasi, Veneto, Italy', 'Corvina, Corvinone, Rondinella, Croatina, Oseleta', 'Red', 'red')  -- https://dalfornoromano.it/brochure/ (labelled "Veneto Rosso Passito Dolce IGT Vigna Seré"); also https://www.vinissimus.com/en/winery/dal-forno-romano
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GIUSEPPE QUINTARELLI ----
-- Sources: none readable (giuseppequintarelli.it fails TLS certificate check; web-search budget exhausted so no second merchant page could be found) — only one reputable page read: https://www.rare.wine/producer/quintarelli/ (Rare Wine Co, US importer/merchant)
-- Giuseppe Quintarelli: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Giuseppe Quintarelli', 'Amarone della Valpolicella Classico', 'Amarone della Valpolicella, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red', 'needs_review', 'existing row; listed on https://www.rare.wine/producer/quintarelli/ — second source not reachable this session'),
  ('Giuseppe Quintarelli', 'Valpolicella Classico Superiore', 'Valpolicella Classico, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red', 'needs_review', 'existing row; listed on https://www.rare.wine/producer/quintarelli/ (as Valpolicella Superiore)'),
  ('Giuseppe Quintarelli', 'Recioto della Valpolicella Classico', 'Recioto della Valpolicella, Negrar, Veneto, Italy', 'Corvina, Corvinone, Rondinella', 'Red', 'red', 'needs_review', 'existing row; listed on https://www.rare.wine/producer/quintarelli/ (as Recioto)'),
  ('Giuseppe Quintarelli', 'Alzero', 'Veneto IGT, Negrar, Veneto, Italy', 'Cabernet Sauvignon, Cabernet Franc, Merlot', 'Red', 'red', 'needs_review', 'existing row; https://www.rare.wine/producer/quintarelli/ gives 40% Cabernet Sauvignon, 40% Cabernet Franc, 20% Merlot'),
  ('Giuseppe Quintarelli', 'Bianco Secco', 'Veneto IGT, Negrar, Veneto, Italy', 'Garganega, Trebbiano, Saorin, Chardonnay, Sauvignon Blanc', 'White', 'white', 'needs_review', 'existing row; https://www.rare.wine/producer/quintarelli/'),
  ('Giuseppe Quintarelli', 'Bandito', 'Veneto IGT, Negrar, Veneto, Italy', 'Garganega, Trebbiano, Saorin, Chardonnay, Sauvignon Blanc', 'White', 'white', 'needs_review', 'existing row is RED with Corvina grapes — WRONG: https://www.rare.wine/producer/quintarelli/ describes Amabile del Cerè "Bandito" as a sweet passito WHITE from the Bianco Secco grapes; fix style/colour/grape')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- MONTEVETRANO ----
-- Sources: https://www.montevetrano.it ; https://www.montevetrano.it/i-vini ; https://www.montevetrano.it/core
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Montevetrano', 'Montevetrano', 'Colli di Salerno IGT, Campania, Italy', 'Cabernet Sauvignon, Aglianico, Merlot', 'Red', 'red'),  -- https://www.montevetrano.it/i-vini
  ('Montevetrano', 'Core', 'Campania IGT, Campania, Italy', 'Aglianico', 'Red', 'red'),  -- https://www.montevetrano.it/core
  ('Montevetrano', 'Core Bianco', 'Campania IGT, Campania, Italy', 'Fiano, Greco', 'White', 'white'),  -- https://www.montevetrano.it/core
  ('Montevetrano', 'Core Rosa', 'Campania IGT, Campania, Italy', 'Aglianico', 'Rosé', 'rosé')  -- https://www.montevetrano.it/core
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- OASI DEGLI ANGELI ----
-- Sources: none readable (oasidegliangeli.it does not resolve; kurni.pages.dev does not resolve) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Oasi degli Angeli', 'Kurni', 'Marche IGT, Cupra Marittima, Marche, Italy', 'Montepulciano', 'Red', 'red'),  -- https://bottleofitaly.com/en/cantine/oasi-degli-angeli + https://vino.com/en/produttore/oasi-degli-angeli (+ https://vinissimus.com/en/winery/oasi-degli-angeli)
  ('Oasi degli Angeli', 'Kupra', 'Marche IGT, Cupra Marittima, Marche, Italy', 'Grenache', 'Red', 'red')  -- https://bottleofitaly.com/en/cantine/oasi-degli-angeli + https://vinissimus.com/en/winery/oasi-degli-angeli
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PRAESIDIUM ----
-- Sources: none (praesidium.it is an unrelated marketing agency) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Praesidium', 'Montepulciano d''Abruzzo Riserva', 'Montepulciano d''Abruzzo, Prezza, Abruzzo, Italy', 'Montepulciano', 'Red', 'red'),  -- https://www.bowlerwine.com/portfolio/producer/praesidium-2317 + https://ca.callmewine.com/winery/praesidium-B3202.htm
  ('Praesidium', 'Cerasuolo d''Abruzzo Superiore', 'Cerasuolo d''Abruzzo, Prezza, Abruzzo, Italy', 'Montepulciano', 'Rosé', 'rosé'),  -- https://www.bowlerwine.com/portfolio/producer/praesidium-2317 + https://ca.callmewine.com/winery/praesidium-B3202.htm
  ('Praesidium', 'Lucì', 'Terre Aquilane IGT, Prezza, Abruzzo, Italy', 'Trebbiano Abruzzese', 'White', 'white')  -- https://www.bowlerwine.com/portfolio/producer/praesidium-2317 + https://ca.callmewine.com/winery/praesidium-B3202.htm
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Praesidium: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Praesidium', 'Montepulciano d''Abruzzo Riserva A Marianna', 'Montepulciano d''Abruzzo, Prezza, Abruzzo, Italy', 'Montepulciano', 'Red', 'red', 'needs_review', 'only fetched on Bowler Wine portfolio https://www.bowlerwine.com/portfolio/producer/praesidium-2317 (Astor page 403); not made every year')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- ALICE BONACCORSI ----
-- Sources: https://www.valcerasa.it/i-vini/ (no wine list in HTML; tech-sheet PDF unreadable) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Alice Bonaccorsi', 'Etna Rosso Valcerasa', 'Etna, Randazzo, Sicily, Italy', 'Nerello Mascalese, Nerello Cappuccio', 'Red', 'red'),  -- https://www.shiverick.com/alice-bonaccorsi + https://www.falstaff.com/en/wineries/alice-bonaccorsi
  ('Alice Bonaccorsi', 'Etna Rosso Crucimonaci', 'Etna, Randazzo, Sicily, Italy', 'Nerello Mascalese, Nerello Cappuccio', 'Red', 'red')  -- https://www.shiverick.com/alice-bonaccorsi + https://www.decanter.com/wine-reviews/italy/sicily/alice-bonaccorsi-crucimonaci-etna-sicily-italy-2019-107222
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Alice Bonaccorsi: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Alice Bonaccorsi', 'Terre Siciliane Bianco Valcerasa', 'Terre Siciliane IGT, Randazzo, Sicily, Italy', 'Carricante', 'White', 'white', 'needs_review', 'only fetched on importer page https://www.shiverick.com/alice-bonaccorsi'),
  ('Alice Bonaccorsi', 'Noir Bianco', 'Terre Siciliane IGT, Randazzo, Sicily, Italy', 'Field blend', 'White', 'white', 'needs_review', 'only fetched on importer page https://www.shiverick.com/alice-bonaccorsi'),
  ('Alice Bonaccorsi', 'Rossorelativo', 'Terre Siciliane IGT, Randazzo, Sicily, Italy', 'Nerello Mascalese', 'Rosé', 'rosé', 'needs_review', 'Shiverick https://www.shiverick.com/alice-bonaccorsi lists it as Terre Siciliane Rosato; Firstleaf 2011 lists it as Etna DOC red — colour/appellation conflict')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- LA DISTESA ----
-- Sources: https://www.ladistesa.it/crus.html ; https://www.ladistesa.it/blends.html ; https://www.ladistesa.it/speciali.html
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('La Distesa', 'Gli Eremi', 'Marche IGT, Cupramontana, Marche, Italy', 'Verdicchio', 'White', 'white'),  -- https://www.ladistesa.it/crus.html
  ('La Distesa', 'Le Vagabonde', 'Marche IGT, Cupramontana, Marche, Italy', 'Verdicchio, Trebbiano', 'White', 'white'),  -- https://www.ladistesa.it/crus.html
  ('La Distesa', 'Le Derive', 'Marche IGT, Cupramontana, Marche, Italy', 'Montepulciano, Sangiovese, Vernaccia Nera', 'Red', 'red'),  -- https://www.ladistesa.it/crus.html
  ('La Distesa', 'Terre Silvate', 'Marche IGT, Cupramontana, Marche, Italy', 'Verdicchio, Trebbiano', 'White', 'white'),  -- https://www.ladistesa.it/blends.html
  ('La Distesa', 'Meticcio', 'Marche IGT, Cupramontana, Marche, Italy', 'Field blend', 'Rosé', 'rosé'),  -- https://www.ladistesa.it/blends.html
  ('La Distesa', 'Nocenzio', 'Marche IGT, Cupramontana, Marche, Italy', 'Sangiovese, Montepulciano', 'Red', 'red'),  -- https://www.ladistesa.it/blends.html
  ('La Distesa', 'Nur', 'Marche IGT, Cupramontana, Marche, Italy', 'Trebbiano, Malvasia, Verdicchio', 'White', 'white'),  -- https://www.ladistesa.it/speciali.html
  ('La Distesa', 'Novantanove', 'Marche IGT, Cupramontana, Marche, Italy', 'Field blend (white)', 'White', 'white'),  -- https://www.ladistesa.it/speciali.html
  ('La Distesa', 'Giulietta', 'Marche, Cupramontana, Marche, Italy', 'Verdicchio', 'Sparkling', 'white')  -- https://www.ladistesa.it/speciali.html
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CAMILLO DONATI ----
-- Sources: https://www.camillodonati.it/i-nostri-vini/ + per-wine pages https://www.camillodonati.it/vini/<slug>/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Camillo Donati', 'Malvatica', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Malvasia di Candia', 'Sparkling', 'white'),  -- https://www.camillodonati.it/vini/malvatica/
  ('Camillo Donati', 'Malvatica Rosa', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Malvasia Rosa, Malvasia di Candia', 'Sparkling', 'rosé'),  -- https://www.camillodonati.it/vini/malvatica-rosa/
  ('Camillo Donati', 'Kàmpai', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Malvasia Toscana, Trebbiano Toscano, Malvasia di Candia', 'White', 'white'),  -- https://www.camillodonati.it/vini/kampai/
  ('Camillo Donati', 'Zoe', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Malvasia di Candia', 'Sparkling', 'white'),  -- https://www.camillodonati.it/vini/zoe/
  ('Camillo Donati', 'Sauvignon', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Sauvignon Blanc', 'Sparkling', 'white'),  -- https://www.camillodonati.it/vini/sauvignon/
  ('Camillo Donati', 'Tarbiànico', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Trebbiano', 'Sparkling', 'white'),  -- https://www.camillodonati.it/vini/tarbianico/
  ('Camillo Donati', 'Barbera', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Barbera', 'Sparkling', 'red'),  -- https://www.camillodonati.it/vini/barbera/
  ('Camillo Donati', 'Lambaro', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Lambrusco Maestri', 'Sparkling', 'red'),  -- https://www.camillodonati.it/vini/lambaro/
  ('Camillo Donati', 'Ribelle', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Barbera', 'Sparkling', 'rosé'),  -- https://www.camillodonati.it/vini/ribelle/
  ('Camillo Donati', 'Rosso della Bandita', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Red blend', 'Sparkling', 'red'),  -- https://www.camillodonati.it/vini/rosso-della-bandita/
  ('Camillo Donati', 'Ovidio', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Croatina', 'Red', 'red'),  -- https://www.camillodonati.it/vini/ovidio/
  ('Camillo Donati', 'Ultima Messe', 'Emilia IGT, Felino, Emilia-Romagna, Italy', 'Malvasia di Candia, Moscato Giallo', 'White', 'white')  -- https://www.camillodonati.it/vini/ultima-messe/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VILLA DIAMANTE ----
-- Sources: none found (no producer site surfaced) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Villa Diamante', 'Fiano di Avellino Vigna della Congregazione', 'Fiano di Avellino DOCG, Campania, Italy', 'Fiano', 'White', 'white')  -- https://ca.callmewine.com/winery/villa-diamante-B516.htm + https://www.gamberorossointernational.com/?p=311506
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Villa Diamante: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Villa Diamante', 'Fiano di Avellino Clos d''Haut', 'Fiano di Avellino DOCG, Montefredane, Campania, Italy', 'Fiano', 'White', 'white', 'needs_review', 'Callmewine lists "Fiano C.H.-Congr." 2023 https://ca.callmewine.com/winery/villa-diamante-B516.htm; Gambero Rosso mentions Clos d''Haut only as a cru, not a label')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- GALARDI ----
-- Sources: https://www.galardi.net ; https://galardi.net/un-vino/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Galardi', 'Terra di Lavoro', 'Campania IGT', 'Aglianico/Piedirosso', 'Red', 'red')  -- https://www.galardi.net (Aglianico + Piedirosso, "un vino rosso"); appellation not stated on site, merchants show Roccamonfina IGT / Campania IGP
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ELENA FUCCI ----
-- Sources: none readable (elenafucci.it does not resolve) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Elena Fucci', 'Titolo Aglianico del Vulture', 'Aglianico del Vulture, Barile, Basilicata, Italy', 'Aglianico', 'Red', 'red'),  -- https://www.superiore.de/en/wine/basilicata/elena-fucci/ ("Titolo" Aglianico del Vulture Classico DOC) + https://vino.com/en/produttore/elena-fucci (Aglianico del Vulture DOC Titolo)
  ('Elena Fucci', 'Aglianico del Vulture Superiore Titolo', 'Aglianico del Vulture Superiore DOCG, Barile, Basilicata, Italy', 'Aglianico', 'Red', 'red'),  -- https://www.superiore.de/en/wine/basilicata/elena-fucci/ + https://www.vinissimus.com/en/winery/elena-fucci
  ('Elena Fucci', 'Aglianico del Vulture Sceg', 'Aglianico del Vulture, Barile, Basilicata, Italy', 'Aglianico', 'Red', 'red')  -- https://www.superiore.de/en/wine/basilicata/elena-fucci/ + https://bottleofitaly.com/en/cantine/elena-fucci
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Elena Fucci: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Elena Fucci', 'Aglianico del Vulture Superiore Riserva Titolo', 'Aglianico del Vulture Superiore DOCG, Barile, Basilicata, Italy', 'Aglianico', 'Red', 'red', 'needs_review', 'only on https://www.superiore.de/en/wine/basilicata/elena-fucci/ (2019); Decanter interview snippet also names a Riserva'),
  ('Elena Fucci', 'Aglianico del Vulture Titolo by Amfora', 'Aglianico del Vulture, Barile, Basilicata, Italy', 'Aglianico', 'Red', 'red', 'needs_review', 'only on https://www.superiore.de/en/wine/basilicata/elena-fucci/ (2022); Decanter interview snippet says "By Amphora" (page body not readable)'),
  ('Elena Fucci', 'Aglianico del Vulture Titolo 25 Anni', 'Aglianico del Vulture, Barile, Basilicata, Italy', 'Aglianico', 'Red', 'red', 'needs_review', 'only on https://www.superiore.de/en/wine/basilicata/elena-fucci/ (2021, anniversary bottling)'),
  ('Elena Fucci', 'Titolo Pink Edition', 'Basilicata IGT, Barile, Basilicata, Italy', 'Aglianico', 'Rosé', 'rosé', 'needs_review', 'only on https://www.superiore.de/en/wine/basilicata/elena-fucci/'),
  ('Elena Fucci', 'Verha Bianco', 'Basilicata IGT, Basilicata, Italy', 'Sauvignon Blanc', 'White', 'white', 'needs_review', 'only on https://www.superiore.de/en/wine/basilicata/elena-fucci/ — Verha may be a separate Fucci label/project'),
  ('Elena Fucci', 'Verha Rosato', 'Basilicata IGT, Basilicata, Italy', 'Aglianico, Primitivo', 'Rosé', 'rosé', 'needs_review', 'only on https://www.superiore.de/en/wine/basilicata/elena-fucci/'),
  ('Elena Fucci', 'Verha Rosso', 'Basilicata IGT, Basilicata, Italy', 'Aglianico', 'Red', 'red', 'needs_review', 'only on https://www.superiore.de/en/wine/basilicata/elena-fucci/')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- GUIDO MARSELLA ----
-- Sources: none readable (guidomarsella.com returned empty page) — used two-source rule
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Guido Marsella', 'Fiano di Avellino', 'Fiano di Avellino DOCG, Campania', 'Fiano', 'White', 'white')  -- https://ca.callmewine.com/winery/guido-marsella-B1021.htm + https://www.scattidigusto.it/schede-del-vino-fiano-di-avellino-docg-2008-guido-marsella-4-scatti
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Guido Marsella: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Guido Marsella', 'Greco di Tufo', 'Greco di Tufo DOCG, Campania, Italy', 'Greco', 'White', 'white', 'needs_review', 'only fetched on https://ca.callmewine.com/winery/guido-marsella-B1021.htm (2023); xtrawine page rate-limited')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- LA STOPPA ----
-- Sources: https://www.lastoppa.it/vini-new-engl + per-wine pages (/costabosco-engl, /ageno-en, /trebbiolo-en, /macchiona-en, /camporomano-en, /riostoppa-en, /vino-del-volta-en, /buca-delle-canne-en, /scolmo-1)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('La Stoppa', 'Ageno', 'Emilia IGT, Rivergaro, Emilia-Romagna, Italy', 'Malvasia di Candia Aromatica', 'White', 'white'),  -- https://www.lastoppa.it/ageno-en
  ('La Stoppa', 'Costabosco', 'Emilia IGT, Rivergaro, Emilia-Romagna, Italy', 'Malvasia di Candia Aromatica', 'White', 'white'),  -- https://www.lastoppa.it/costabosco-engl
  ('La Stoppa', 'Trebbiolo', 'Emilia IGT, Rivergaro, Emilia-Romagna, Italy', 'Barbera, Croatina', 'Red', 'red'),  -- https://www.lastoppa.it/trebbiolo-en
  ('La Stoppa', 'Macchiona', 'Emilia IGT, Rivergaro, Emilia-Romagna, Italy', 'Barbera, Croatina', 'Red', 'red'),  -- https://www.lastoppa.it/macchiona-en
  ('La Stoppa', 'Camporomano', 'Emilia IGT, Rivergaro, Emilia-Romagna, Italy', 'Barbera', 'Red', 'red'),  -- https://www.lastoppa.it/camporomano-en
  ('La Stoppa', 'Riostoppa', 'Emilia IGT, Rivergaro, Emilia-Romagna, Italy', 'Merlot', 'Red', 'red'),  -- https://www.lastoppa.it/riostoppa-en
  ('La Stoppa', 'Vino del Volta', 'Emilia-Romagna, Italy', 'Malvasia di Candia Aromatica', 'White', 'white'),  -- https://www.lastoppa.it/vino-del-volta-en
  ('La Stoppa', 'Buca delle Canne', 'Emilia-Romagna, Italy', 'Sémillon', 'White', 'white'),  -- https://www.lastoppa.it/buca-delle-canne-en
  ('La Stoppa', 'Scolmo', 'Emilia-Romagna, Italy', 'Barbera', 'Red', 'red')  -- https://www.lastoppa.it/scolmo-1
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VITTORIO GRAZIANO ----
-- Sources: none found — used two-source rule (importer Louis/Dressner https://www.louisdressner.com/producers/vittorio+graziano is the main page read)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Vittorio Graziano', 'Lambrusco Fontana dei Boschi', 'Emilia IGT, Castelvetro di Modena, Emilia-Romagna, Italy', 'Lambrusco Grasparossa', 'Sparkling', 'red')  -- https://www.louisdressner.com/producers/vittorio+graziano ("Emilia Lambrusco Fontana dei Boschi") + https://www.decanter.com/wine-reviews/search/vittorio-graziano/2/ (Fontana dei Boschi, Lambrusco Grasparossa di Castelvetro)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Vittorio Graziano: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Vittorio Graziano', 'Ripa di Sopravento', 'Emilia-Romagna, Italy', 'White blend', 'Sparkling', 'white', 'needs_review', 'only on importer page https://www.louisdressner.com/producers/vittorio+graziano (Vino Bianco Frizzante)'),
  ('Vittorio Graziano', 'Smilzo', 'Emilia-Romagna, Italy', 'Red blend', 'Sparkling', 'rosé', 'needs_review', 'only on importer page https://www.louisdressner.com/producers/vittorio+graziano (Vino Rosato Frizzante)'),
  ('Vittorio Graziano', 'Tarbianaaz', 'Emilia-Romagna, Italy', 'Trebbiano', 'White', 'white', 'needs_review', 'only on importer page https://www.louisdressner.com/producers/vittorio+graziano (Vino Bianco, still)'),
  ('Vittorio Graziano', 'Sassoscuro', 'Emilia IGT, Castelvetro di Modena, Emilia-Romagna, Italy', 'Red blend', 'Red', 'red', 'needs_review', 'only on importer page https://www.louisdressner.com/producers/vittorio+graziano (Emilia Rosso, still)')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- PAOLO BEA ----
-- Sources: https://www.paolobea.com (contact page only — no range); used importer Rosenthal https://www.rosenthalwinemerchant.com/growers/paolo-and-giampiero-bea-97 + https://www.creamwine.com/brand.php?id=1024 + https://www.vinography.com/2023/09/umbrian-grace-the-wines-of-paolo-bea
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Paolo Bea', 'Sagrantino Secco Pagliaro', 'Montefalco Sagrantino DOCG, Montefalco, Umbria, Italy', 'Sagrantino', 'Red', 'red'),  -- Rosenthal + Cream Wine (URLs above)
  ('Paolo Bea', 'Montefalco Sagrantino Secco Cerrete', 'Montefalco Sagrantino DOCG, Montefalco, Umbria, Italy', 'Sagrantino', 'Red', 'red'),  -- Rosenthal + Cream Wine
  ('Paolo Bea', 'Sagrantino di Montefalco Passito', 'Montefalco Sagrantino DOCG, Montefalco, Umbria, Italy', 'Sagrantino', 'Red', 'red'),  -- Rosenthal + Vinography
  ('Paolo Bea', 'Montefalco Rosso Riserva Pipparello', 'Montefalco Rosso DOC, Montefalco, Umbria, Italy', 'Sangiovese, Montepulciano, Sagrantino', 'Red', 'red'),  -- Rosenthal + Vinography
  ('Paolo Bea', 'Rosso de Veo', 'Umbria IGT, Montefalco, Umbria, Italy', 'Sangiovese/Montepulciano/Sagrantino', 'Red', 'red'),  -- Rosenthal + Cream Wine (both "Umbria Rosso")
  ('Paolo Bea', 'San Valentino', 'Umbria IGT, Montefalco, Umbria, Italy', 'Sangiovese, Montepulciano, Sagrantino', 'Red', 'red'),  -- Rosenthal + Cream Wine + Vinography
  ('Paolo Bea', 'Arboreus', 'Umbria IGT, Montefalco, Umbria, Italy', 'Trebbiano Spoletino', 'White', 'white'),  -- Rosenthal + Cream Wine
  ('Paolo Bea', 'Santa Chiara', 'Umbria IGT, Montefalco, Umbria, Italy', 'Grechetto, Malvasia, Chardonnay, Sauvignon Blanc, Garganega', 'White', 'white')  -- Rosenthal + Cream Wine + Vinography
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- EMIDIO PEPE ----
-- Sources: https://www.emidiopepe.com ; https://www.emidiopepe.com/cantina/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Emidio Pepe', 'Montepulciano d''Abruzzo', 'Montepulciano d''Abruzzo, Abruzzo', 'Montepulciano', 'Red', 'red'),  -- https://www.emidiopepe.com/cantina/
  ('Emidio Pepe', 'Trebbiano d''Abruzzo', 'Trebbiano d''Abruzzo, Abruzzo', 'Trebbiano Abruzzese', 'White', 'white'),  -- https://www.emidiopepe.com/cantina/
  ('Emidio Pepe', 'Cerasuolo d''Abruzzo', 'Abruzzo, Italy', 'Montepulciano', 'Rosé', 'rosé'),  -- https://www.emidiopepe.com/cantina/
  ('Emidio Pepe', 'Pecorino', 'Abruzzo, Italy', 'Pecorino', 'White', 'white')  -- https://www.emidiopepe.com/cantina/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Emidio Pepe: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Emidio Pepe', 'Montepulciano d''Abruzzo Casa Pepe', 'Montepulciano d''Abruzzo, Torano Nuovo, Abruzzo, Italy', 'Montepulciano', 'Red', 'red', 'needs_review', 'homepage https://www.emidiopepe.com says Casa Pepe and Branella plots vinified separately since 2020; exact label names not confirmed'),
  ('Emidio Pepe', 'Montepulciano d''Abruzzo Branella', 'Montepulciano d''Abruzzo, Torano Nuovo, Abruzzo, Italy', 'Montepulciano', 'Red', 'red', 'needs_review', 'homepage https://www.emidiopepe.com says Casa Pepe and Branella plots vinified separately since 2020; exact label names not confirmed'),
  ('Emidio Pepe', 'Montepulciano d''Abruzzo Pergole', 'Montepulciano d''Abruzzo, Torano Nuovo, Abruzzo, Italy', 'Montepulciano', 'Red', 'red', 'needs_review', 'cantina page https://www.emidiopepe.com/cantina/ mentions a "Montepulciano delle Pergole" (pergola-trained vines); label name unconfirmed')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- FRANK CORNELISSEN ----
-- Sources: https://www.frankcornelissen.it ; https://www.frankcornelissen.it/our-production + per-wine pages
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Cornelissen', 'Magma', 'Terre Siciliane IGT, Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/magma-rosso-contrada-barbabecchi
  ('Cornelissen', 'Munjebel Rosso', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/munJebel-rosso-classico
  ('Cornelissen', 'Munjebel Bianco', 'Terre Siciliane IGT, Etna, Sicily, Italy', 'Grecanico Dorato, Carricante', 'White', 'white'),  -- https://www.frankcornelissen.it/munJebel-bianco-classico
  ('Cornelissen', 'Susucaru', 'Terre Siciliane IGT, Etna, Sicily, Italy', 'Nerello Mascalese, Nerello Cappuccio, Minnella, Alicante Bouschet', 'Red', 'red'),  -- https://www.frankcornelissen.it/susucaru-rosso
  ('Cornelissen', 'Susucaru Rosato', 'Terre Siciliane IGT, Etna, Sicily, Italy', 'Nerello Mascalese, Malvasia, Moscadella, Catarratto', 'Rosé', 'rosé'),  -- https://www.frankcornelissen.it/susucaru-rosato
  ('Cornelissen', 'Susucaru Bianco', 'Terre Siciliane IGT, Etna, Sicily, Italy', 'Catarratto, Carricante, Grecanico Dorato', 'White', 'white'),  -- https://www.frankcornelissen.it/susucaru-bianco
  ('Cornelissen', 'Munjebel VA', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (MunJebel Rosso VA, cuvée Vigne Alte)
  ('Cornelissen', 'Munjebel Bianco VA', 'Terre Siciliane IGT, Etna, Sicily, Italy', 'Grecanico Dorato, Coda di Volpe, Carricante', 'White', 'white'),  -- https://www.frankcornelissen.it/munjebel-bianco-va-cuvee-vigne-alte/
  ('Cornelissen', 'Munjebel Rosso MC', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (contrada Monte Colla)
  ('Cornelissen', 'Munjebel Rosso CS', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (contrada Zottorinoto – Chiusa Spagnolo)
  ('Cornelissen', 'Munjebel Rosso SC', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (contrada Scimonetta)
  ('Cornelissen', 'Munjebel Rosso PA', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (contrada Feudo di Mezzo – Porcaria)
  ('Cornelissen', 'Munjebel Rosso FM', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (contrada Feudo di Mezzo – sottana)
  ('Cornelissen', 'Munjebel Rosso CR', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (contrada Campo Re)
  ('Cornelissen', 'Munjebel Rosso CA', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (contrada Crasà)
  ('Cornelissen', 'Munjebel Rosso CD', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (contrada Calderara sottana)
  ('Cornelissen', 'Munjebel Rosso PU', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (contrada Puntalazzo)
  ('Cornelissen', 'Munjebel Rosso BB', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.frankcornelissen.it/our-production (contrada Barbabecchi)
  ('Cornelissen', 'Munjebel Rosso P', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red')  -- https://www.frankcornelissen.it/our-production (cuvée Perpetuum)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BENANTI ----
-- Sources: https://www.benanti.it/en/wines/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Benanti', 'Pietramarina', 'Etna Bianco Superiore, Milo, Sicily, Italy', 'Carricante', 'White', 'white'),  -- https://www.benanti.it/en/wines/ ("Pietra Marina", Etna Bianco Superiore)
  ('Benanti', 'Rovittello', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.benanti.it/en/wines/ ("Rovittello Particella No. 341", Etna Rosso Riserva)
  ('Benanti', 'Serra della Contessa', 'Etna, Sicily', 'Nerello Mascalese/Nerello Cappuccio', 'Red', 'red'),  -- https://www.benanti.it/en/wines/ ("Serra della Contessa Particella No. 587", Etna Rosso Riserva)
  ('Benanti', 'Etna Rosso Contrada Calderara Sottana', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Etna Rosso Contrada Dafara Galluzzo', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Etna Bianco Superiore Contrada Rinazzo', 'Etna Bianco Superiore, Milo, Sicily, Italy', 'Carricante', 'White', 'white'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Etna Bianco Contrada Monte Serra', 'Etna, Sicily, Italy', 'Carricante', 'White', 'white'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Etna Rosso Contrada Monte Serra', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Etna Bianco Contrada Cavaliere', 'Etna, Sicily, Italy', 'Carricante', 'White', 'white'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Etna Rosso Contrada Cavaliere', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Nerello Cappuccio', 'Terre Siciliane IGT, Sicily, Italy', 'Nerello Cappuccio', 'Red', 'red'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Noblesse Metodo Classico Brut', 'Sicily, Italy', 'Carricante', 'Sparkling', 'white'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Noblesse 48 Mesi Metodo Classico Brut', 'Sicily, Italy', 'Carricante', 'Sparkling', 'white'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Lamorèmio Metodo Classico Brut Rosato', 'Sicily, Italy', 'Nerello Mascalese', 'Sparkling', 'rosé'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Etna Bianco', 'Etna, Sicily, Italy', 'Carricante', 'White', 'white'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Etna Rosato', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Rosé', 'rosé'),  -- https://www.benanti.it/en/wines/
  ('Benanti', 'Etna Rosso', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red')  -- https://www.benanti.it/en/wines/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- COS ----
-- Sources: https://www.cosvittoria.it (I Vini section, https://www.cosvittoria.it/i-vini/)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('COS', 'Cerasuolo di Vittoria Classico', 'Vittoria, Sicily', 'Nero d''Avola/Frappato', 'Red', 'red'),  -- https://www.cosvittoria.it/i-vini/
  ('COS', 'Cerasuolo di Vittoria Classico delle Fontane', 'Cerasuolo di Vittoria, Vittoria, Sicily, Italy', 'Nero d''Avola, Frappato', 'Red', 'red'),  -- https://www.cosvittoria.it/i-vini/
  ('COS', 'Cerasuolo di Vittoria Classico della Bastonaca', 'Cerasuolo di Vittoria, Vittoria, Sicily, Italy', 'Nero d''Avola, Frappato', 'Red', 'red'),  -- https://www.cosvittoria.it/i-vini/
  ('COS', 'Frappato', 'Vittoria, Sicily', 'Frappato', 'Red', 'red'),  -- https://www.cosvittoria.it/i-vini/
  ('COS', 'Pithos Bianco', 'Vittoria, Sicily', 'Grecanico', 'White', 'white'),  -- https://www.cosvittoria.it/i-vini/
  ('COS', 'Pithos Rosso', 'Vittoria, Sicily', 'Nero d''Avola', 'Red', 'red'),  -- https://www.cosvittoria.it/i-vini/
  ('COS', 'Rami', 'Vittoria, Sicily', 'Grillo, Insolia', 'White', 'white'),  -- https://www.cosvittoria.it/i-vini/ ("Ramì")
  ('COS', 'Nero di Lupo', 'Terre Siciliane IGT, Vittoria, Sicily, Italy', 'Nero d''Avola', 'Red', 'red'),  -- https://www.cosvittoria.it/i-vini/
  ('COS', 'Contrada', 'Terre Siciliane IGT, Vittoria, Sicily, Italy', 'Nero d''Avola', 'Red', 'red'),  -- https://www.cosvittoria.it/i-vini/
  ('COS', 'Maldafrica', 'Terre Siciliane IGT, Vittoria, Sicily, Italy', 'Merlot, Cabernet Sauvignon', 'Red', 'red'),  -- https://www.cosvittoria.it/i-vini/
  ('COS', 'Zibibbo in Pithos', 'Terre Siciliane IGT, Vittoria, Sicily, Italy', 'Zibibbo', 'White', 'white'),  -- https://www.cosvittoria.it/i-vini/
  ('COS', 'Aestas Siciliae', 'Sicily, Italy', 'Moscato Bianco', 'White', 'white')  -- https://www.cosvittoria.it/i-vini/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- COS: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('COS', 'Metodo Classico', 'Vittoria, Sicily, Italy', 'Frappato', 'Sparkling', 'rosé', 'needs_review', 'on https://www.cosvittoria.it/i-vini/ as 100% Frappato di Vittoria; colour (rosé vs blanc de noirs) not stated')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- GIROLAMO RUSSO ----
-- Sources: https://www.girolamorusso.it (+ /i_vini/<wine>/ pages)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Girolamo Russo', 'A Rina', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.girolamorusso.it/i_vini/a-rina/
  ('Girolamo Russo', 'Feudo', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.girolamorusso.it/i_vini/feudo/
  ('Girolamo Russo', 'San Lorenzo', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.girolamorusso.it/i_vini/san-lorenzo/
  ('Girolamo Russo', 'Etna Bianco Nerina', 'Etna, Sicily, Italy', 'Carricante, Catarratto, Inzolia, Grecanico, Minnella, Coda di Volpe', 'White', 'white'),  -- https://www.girolamorusso.it/i_vini/nerina/
  ('Girolamo Russo', 'Etna Rosato', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Rosé', 'rosé'),  -- https://www.girolamorusso.it/i_vini/etna-rosato/
  ('Girolamo Russo', 'Etna Rosso Feudo di Mezzo', 'Etna, Sicily, Italy', 'Nerello Mascalese, Nerello Cappuccio', 'Red', 'red'),  -- https://www.girolamorusso.it/i_vini/feudo-di-mezzo/
  ('Girolamo Russo', 'Etna Rosso Calderara Sottana', 'Etna, Sicily, Italy', 'Nerello Mascalese, Nerello Cappuccio', 'Red', 'red'),  -- https://www.girolamorusso.it/i_vini/calderara-sottana/
  ('Girolamo Russo', 'Etna Bianco San Lorenzo', 'Etna, Sicily, Italy', 'Carricante, Catarratto, Grecanico', 'White', 'white'),  -- https://www.girolamorusso.it/i_vini/san-lorenzo-bianco/
  ('Girolamo Russo', 'Etna Rosso San Lorenzo Piano delle Colombe', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red')  -- https://www.girolamorusso.it/i_vini/piano-delle-colombe/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PASSOPISCIARO ----
-- Sources: https://vinifranchetti.com/passopisciaro/ + per-wine pages https://www.vinifranchetti.com/passopisciaro/the-wines/<slug>/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Passopisciaro', 'Contrada C', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.vinifranchetti.com/passopisciaro/the-wines/contrada-c/ (Chiappemacine)
  ('Passopisciaro', 'Contrada G', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.vinifranchetti.com/passopisciaro/the-wines/contrada-g/ (Guardiola)
  ('Passopisciaro', 'Contrada P', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.vinifranchetti.com/passopisciaro/the-wines/contrada-p/ (Feudo di Mezzo – Porcaria)
  ('Passopisciaro', 'Contrada R', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.vinifranchetti.com/passopisciaro/the-wines/contrada-r/ (Rampante)
  ('Passopisciaro', 'Contrada S', 'Etna, Sicily', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.vinifranchetti.com/passopisciaro/the-wines/contrada-s/ (Sciaranuova)
  ('Passopisciaro', 'Etna Rosso Passorosso', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red'),  -- https://www.vinifranchetti.com/passopisciaro/the-wines/passo-rosso/
  ('Passopisciaro', 'Passobianco', 'Terre Siciliane IGT, Etna, Sicily, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.vinifranchetti.com/passopisciaro/the-wines/passo-bianco/
  ('Passopisciaro', 'Contrada PC', 'Terre Siciliane IGT, Etna, Sicily, Italy', 'Chardonnay', 'White', 'white'),  -- https://www.vinifranchetti.com/passopisciaro/the-wines/contrada-pc/
  ('Passopisciaro', 'Franchetti', 'Terre Siciliane IGT, Etna, Sicily, Italy', 'Petit Verdot, Cesanese d''Affile', 'Red', 'red'),  -- https://www.vinifranchetti.com/passopisciaro/the-wines/franchetti/
  ('Passopisciaro', '20 Anni', 'Etna, Sicily, Italy', 'Nerello Mascalese', 'Red', 'red')  -- https://vinifranchetti.com/passopisciaro/ (cuvée of Nerello Mascalese from all contradas)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- VALENTINI ----
-- Sources: none (estate has no website) — two-source rule NOT met: only one independent page fetched (Decanter); web-search budget ran out and merchant pages were rate-limited
-- Valentini: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Valentini', 'Trebbiano d''Abruzzo', 'Trebbiano d''Abruzzo, Abruzzo', 'Trebbiano Abruzzese', 'White', 'white', 'needs_review', 'one source fetched: Decanter reviews 1978–2019 https://www.decanter.com/wine-reviews/search/valentini/2/ — genuine flagship, needs a 2nd page'),
  ('Valentini', 'Montepulciano d''Abruzzo', 'Montepulciano d''Abruzzo, Abruzzo', 'Montepulciano', 'Red', 'red', 'needs_review', 'one source fetched: Decanter reviews 1985–2013 https://www.decanter.com/wine-reviews/search/valentini/2/'),
  ('Valentini', 'Cerasuolo d''Abruzzo', 'Abruzzo, Italy', 'Montepulciano', 'Rosé', 'rosé', 'needs_review', 'one source fetched: Decanter reviews 1979, 2018 https://www.decanter.com/wine-reviews/search/valentini/2/')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- BRUNO GIACOSA ----
-- Sources: none readable (brunogiacosa.it is a contact-only splash page) — used two-source rule: US importer Folio https://foliowine.com/producer/bruno-giacosa + merchant https://www.superiore.de/en/wine/piedmont/bruno-giacosa/ (+ others noted per row)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Bruno Giacosa', 'Barbaresco Asili', 'Barbaresco, Neive, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Barbaresco Asili Riserva', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.foliowine.com/wine/bruno-giacosa-barbaresco-asili-riserva ; https://www.vinissimus.com/en/winery/bruno-giacosa/ ("Riserva Asili")
  ('Bruno Giacosa', 'Barbaresco Rabajà', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Barbaresco Santo Stefano', 'Barbaresco, Neive, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.foliowine.com/wine/bruno-giacosa-barbaresco-santo-stefano ; https://www.decanter.com/reviews/italy/barbaresco-2011bruno-giacosa-albesani-santo-stefano/ (2011 = last vintage; discontinued)
  ('Bruno Giacosa', 'Barolo', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Barolo Falletto', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Barolo Le Rocche del Falletto', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- current label "Barolo Falletto Vigna Le Rocche": https://www.foliowine.com/wine/bruno-giacosa-barolo-falletto-vigna-le-rocche ; https://www.jamessuckling.com/tasting-notes/229321/bruno-giacosa-falletto-barolo-vigna-le-rocche-2019
  ('Bruno Giacosa', 'Barolo Le Rocche del Falletto Riserva', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.foliowine.com/wine/bruno-giacosa-barolo-falletto-vigna-le-rocche-riserva ; https://www.vinissimus.com/en/winery/bruno-giacosa/ ("Vigna Rocche Riserva")
  ('Bruno Giacosa', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Barbera d''Alba Falletto', 'Barbera d''Alba, Serralunga d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Dolcetto d''Alba Falletto', 'Dolcetto d''Alba, Serralunga d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Nebbiolo d''Alba', 'Nebbiolo d''Alba, Roero, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Nebbiolo d''Alba Vigna Valmaggiore', 'Nebbiolo d''Alba, Vezza d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Roero Arneis', 'Roero, Piedmont, Italy', 'Arneis', 'White', 'white'),  -- https://foliowine.com/producer/bruno-giacosa ; https://www.superiore.de/en/wine/piedmont/bruno-giacosa/
  ('Bruno Giacosa', 'Extra Brut', 'Oltrepò Pavese (grapes), Lombardy, Italy', 'Pinot Nero', 'Sparkling', 'white')  -- "Metodo Classico Spumante Extra Brut", Pinot Nero from Casteggio: https://www.superiore.de/en/wine/piedmont/bruno-giacosa/ ; https://mtouton.com/products/italy/83334-2018/bruno-giacosa-spumante-extra-brut
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GAJA (INCL. PIEVE SANTA RESTITUTA, CA' MARCANDA) ----
-- Sources: none readable (gaja.com is a splash page with no wine links) — used two-source rule: US importer Wilson Daniels https://wilsondaniels.com/winery/gaja , https://wilsondaniels.com/winery/pieve-santa-restituta/ , https://wilsondaniels.com/winery/ca-marcanda/ + https://bestofwines.com/wine/wine-producer/gaja/ + K&L https://onthetrail.klwines.com/on-the-trail-blog/gaja-pre-arrivals + https://www.frw.co.uk/producer/612ec2800600000000000519
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Gaja', 'Barbaresco', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://wilsondaniels.com/winery/gaja ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Gaja', 'Sorì San Lorenzo', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- WD "Sorì San Lorenzo Barbaresco DOP" https://wilsondaniels.com/winery/gaja ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Gaja', 'Sorì Tildìn', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://wilsondaniels.com/winery/gaja ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Gaja', 'Costa Russi', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://wilsondaniels.com/winery/gaja ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Gaja', 'Barolo Sperss', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://wilsondaniels.com/winery/gaja ; https://www.frw.co.uk/producer/612ec2800600000000000519
  ('Gaja', 'Barolo Conteisa', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://wilsondaniels.com/winery/gaja ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Gaja', 'Dagromis Barolo', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- WD "DaGromis Barolo DOP" https://wilsondaniels.com/winery/gaja ; K&L (La Morra + Serralunga blend) https://onthetrail.klwines.com/on-the-trail-blog/gaja-pre-arrivals
  ('Gaja', 'Darmagi', 'Langhe, Piedmont, Italy', 'Cabernet Sauvignon', 'Red', 'red'),  -- https://wilsondaniels.com/winery/gaja ; https://www.frw.co.uk/producer/612ec2800600000000000519
  ('Gaja', 'Sito Moresco', 'Langhe, Piedmont, Italy', 'Nebbiolo, Merlot, Barbera', 'Red', 'red'),  -- https://wilsondaniels.com/winery/gaja ; https://www.frw.co.uk/producer/612ec2800600000000000519 (NEW row)
  ('Gaja', 'Gaia & Rey', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white'),  -- https://wilsondaniels.com/winery/gaja ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Gaja', 'Alteni di Brassica', 'Langhe, Piedmont, Italy', 'Sauvignon Blanc', 'White', 'white'),  -- https://wilsondaniels.com/winery/gaja ; https://onthetrail.klwines.com/on-the-trail-blog/gaja-pre-arrivals
  ('Gaja', 'Rossj-Bass', 'Langhe, Piedmont, Italy', 'Chardonnay, Sauvignon Blanc', 'White', 'white'),  -- https://wilsondaniels.com/winery/gaja ; K&L "Langhe Bianco" https://onthetrail.klwines.com/on-the-trail-blog/gaja-pre-arrivals
  ('Pieve Santa Restituta', 'Brunello di Montalcino', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://wilsondaniels.com/winery/pieve-santa-restituta/ ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Pieve Santa Restituta', 'Brunello di Montalcino Rennina', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://wilsondaniels.com/winery/pieve-santa-restituta/ ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Pieve Santa Restituta', 'Brunello di Montalcino Sugarille', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://wilsondaniels.com/winery/pieve-santa-restituta/ ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Gaja', 'Ca'' Marcanda Camarcanda', 'Bolgheri, Tuscany, Italy', 'Merlot, Cabernet Sauvignon, Cabernet Franc', 'Red', 'red'),  -- https://wilsondaniels.com/winery/ca-marcanda/ ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Gaja', 'Ca'' Marcanda Magari', 'Bolgheri, Tuscany, Italy', 'Merlot, Cabernet Sauvignon, Cabernet Franc', 'Red', 'red'),  -- WD "Magari Bolgheri DOP" https://wilsondaniels.com/winery/ca-marcanda/ ; https://bestofwines.com/wine/wine-producer/gaja/
  ('Gaja', 'Ca'' Marcanda Promis', 'Toscana IGT, Tuscany, Italy', 'Merlot, Syrah, Sangiovese', 'Red', 'red'),  -- WD "Promis Toscana IGP" https://wilsondaniels.com/winery/ca-marcanda/ ; https://bestofwines.com/wine/wine-producer/gaja/  (region fix: Toscana IGT, not Bolgheri)
  ('Gaja', 'Ca'' Marcanda Vistamare', 'Toscana IGT, Tuscany, Italy', 'Vermentino, Viognier, Fiano', 'White', 'white')  -- WD "Vistamare Toscana IGP" https://wilsondaniels.com/winery/ca-marcanda/ ; https://www.decanter.com/wine-reviews/italy/tuscany/gaja-ca-marcanda-vistamare-toscana-tuscany-italy-2020-58141/  (region fix: Toscana IGT)
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GIACOMO CONTERNO ----
-- Sources: none found/readable (no official range page surfaced) — used two-source rule: https://www.bbr.com/producer-564-giacomo-conterno + https://www.callmewine.com/en/giacomo-conterno-B262.htm
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Giacomo Conterno', 'Barolo Monfortino Riserva', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.bbr.com/producer-564-giacomo-conterno ; https://www.callmewine.com/en/giacomo-conterno-B262.htm
  ('Giacomo Conterno', 'Barolo Francia', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.bbr.com/producer-564-giacomo-conterno ; https://www.callmewine.com/en/giacomo-conterno-B262.htm
  ('Giacomo Conterno', 'Barolo Cerretta', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.bbr.com/producer-564-giacomo-conterno ; callmewine text https://www.callmewine.com/en/giacomo-conterno-B262.htm
  ('Giacomo Conterno', 'Barolo Arione', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.bbr.com/producer-564-giacomo-conterno ; https://www.callmewine.com/en/giacomo-conterno-B262.htm
  ('Giacomo Conterno', 'Barbera d''Alba Cascina Francia', 'Barbera d''Alba, Serralunga d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- current label "Barbera d'Alba Francia": https://www.bbr.com/producer-564-giacomo-conterno ; https://www.callmewine.com/en/giacomo-conterno-B262.htm
  ('Giacomo Conterno', 'Barbera d''Alba Cerretta', 'Barbera d''Alba, Serralunga d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red')  -- NEW: https://www.bbr.com/producer-564-giacomo-conterno ; https://www.callmewine.com/en/giacomo-conterno-B262.htm
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Giacomo Conterno: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Giacomo Conterno', 'Nebbiolo d''Alba Arione', 'Nebbiolo d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'one source only (callmewine listing; same page says range is only Barolo + Barbera) https://www.callmewine.com/en/giacomo-conterno-B262.htm')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- PRODUTTORI DEL BARBARESCO ----
-- Sources: https://www.produttoridelbarbaresco.com/vini/ (complete list of 12 wines)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Produttori del Barbaresco', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.produttoridelbarbaresco.com/vini/nebbiolo-langhe-doc/
  ('Produttori del Barbaresco', 'Barbaresco', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.produttoridelbarbaresco.com/vini/barbaresco-docg/
  ('Produttori del Barbaresco', 'Barbaresco Riserva Asili', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.produttoridelbarbaresco.com/vini/barbaresco-docg-riserva-asili/
  ('Produttori del Barbaresco', 'Barbaresco Riserva Montefico', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.produttoridelbarbaresco.com/vini/barbaresco-docg-riserva-montefico/
  ('Produttori del Barbaresco', 'Barbaresco Riserva Montestefano', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.produttoridelbarbaresco.com/vini/barbaresco-docg-riserva-montestefano/
  ('Produttori del Barbaresco', 'Barbaresco Moccagatta Riserva', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- labelled "Riserva Muncagota" (dialect for Moccagatta): https://www.produttoridelbarbaresco.com/vini/barbaresco-docg-riserva-muncagota/
  ('Produttori del Barbaresco', 'Barbaresco Riserva Ovello', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.produttoridelbarbaresco.com/vini/barbaresco-docg-riserva-ovello/
  ('Produttori del Barbaresco', 'Barbaresco Pajè Riserva', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.produttoridelbarbaresco.com/vini/barbaresco-docg-riserva-paje/
  ('Produttori del Barbaresco', 'Barbaresco Riserva Pora', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.produttoridelbarbaresco.com/vini/barbaresco-docg-riserva-pora/
  ('Produttori del Barbaresco', 'Barbaresco Riserva Rabajà', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.produttoridelbarbaresco.com/vini/barbaresco-docg-riserva-rabaja/
  ('Produttori del Barbaresco', 'Barbaresco Rio Sordo Riserva', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.produttoridelbarbaresco.com/vini/barbaresco-docg-riserva-rio-sordo/
  ('Produttori del Barbaresco', 'Barbaresco Riserva Don Fiorino', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- NEW: https://www.produttoridelbarbaresco.com/vini/barbaresco-docg-riserva-don-fiorino/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- GIUSEPPE RINALDI ----
-- Sources: none (estate has no range website) — used two-source rule: https://www.falstaff.com/en/wineries/giuseppe-rinaldi , https://bottleofitaly.com/en-ch/cantine/g-rinaldi , https://wineanorak.com/2021/08/07/in-piedmonte-visiting-giuseppe-rinaldi-with-alessia-and-carlotta/ , Decanter
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Giuseppe Rinaldi', 'Barolo Tre Tine', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.falstaff.com/en/wineries/giuseppe-rinaldi ; https://bottleofitaly.com/en-ch/cantine/g-rinaldi
  ('Giuseppe Rinaldi', 'Barolo Brunate', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- NEW: https://www.falstaff.com/en/wineries/giuseppe-rinaldi ; https://bottleofitaly.com/en-ch/cantine/g-rinaldi
  ('Giuseppe Rinaldi', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- https://wineanorak.com/2021/08/07/in-piedmonte-visiting-giuseppe-rinaldi-with-alessia-and-carlotta/ ; https://www.decanter.com/wine-reviews/italy/piedmont/giuseppe-rinaldi-nebbiolo-langhe-piedmont-italy-2022-82254
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Giuseppe Rinaldi: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Giuseppe Rinaldi', 'Barolo Bussia', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'new cru (recent vintages, 2022 rated by Falstaff); one fetched page: https://www.falstaff.com/en/wineries/giuseppe-rinaldi'),
  ('Giuseppe Rinaldi', 'Langhe Freisa', 'Langhe, Piedmont, Italy', 'Freisa', 'Red', 'red', 'needs_review', 'one fetched page (tasted 2019 vintage): https://wineanorak.com/2021/08/07/in-piedmonte-visiting-giuseppe-rinaldi-with-alessia-and-carlotta/'),
  ('Giuseppe Rinaldi', 'Rosae', 'Piedmont, Italy', 'Ruchè', 'Red', 'red', 'needs_review', 'Vino Rosso, varietal Ruchè; one fetched page: https://wineanorak.com/2021/08/07/in-piedmonte-visiting-giuseppe-rinaldi-with-alessia-and-carlotta/')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- FRANCESCO RINALDI E FIGLI ----
-- Sources: https://www.rinaldifrancesco.it/vino/barolo-cannubi-riserva/ (range menu of 14 wines, each with its own page)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Francesco Rinaldi e Figli', 'Barolo Cannubi', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/barolo-cannubi/
  ('Francesco Rinaldi e Figli', 'Barolo Cannubi Riserva', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/barolo-cannubi-riserva/
  ('Francesco Rinaldi e Figli', 'Barolo Brunate', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/barolo-brunate/
  ('Francesco Rinaldi e Figli', 'Barolo Rocche dell''Annunziata', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/barolo-docg-rocche-dell-annunziata/
  ('Francesco Rinaldi e Figli', 'Barolo', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/barolo/
  ('Francesco Rinaldi e Figli', 'Barbaresco', 'Barbaresco, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/barbaresco/
  ('Francesco Rinaldi e Figli', 'Nebbiolo d''Alba', 'Nebbiolo d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/nebbiolo-d-alba/
  ('Francesco Rinaldi', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/langhe-nebbiolo/ (reused existing producer string)
  ('Francesco Rinaldi e Figli', 'Langhe Freisa', 'Langhe, Piedmont, Italy', 'Freisa', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/langhe-doc-freisa/
  ('Francesco Rinaldi e Figli', 'Barbera d''Alba', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/barbera-dalba/
  ('Francesco Rinaldi e Figli', 'Dolcetto d''Alba', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/dolcetto-d-alba/
  ('Francesco Rinaldi e Figli', 'Dolcetto d''Alba Roussot', 'Dolcetto d''Alba, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/dolcetto-d-alba-roussot/
  ('Francesco Rinaldi e Figli', 'Grignolino d''Asti', 'Grignolino d''Asti, Piedmont, Italy', 'Grignolino', 'Red', 'red'),  -- https://www.rinaldifrancesco.it/vino/grignolino-d-asti/
  ('Francesco Rinaldi e Figli', 'Gavi', 'Gavi, Piedmont, Italy', 'Cortese', 'White', 'white')  -- https://www.rinaldifrancesco.it/vino/gavi/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BIONDI-SANTI ----
-- Sources: https://www.biondisanti.it/en/wines/ (complete current range: 3 wines)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Biondi-Santi', 'Brunello di Montalcino Riserva', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.biondisanti.it/en/prodotti/vini/7/vini/79/brunello-di-montalcino
  ('Biondi-Santi', 'Brunello di Montalcino', 'Brunello di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red'),  -- https://www.biondisanti.it/en/prodotti/vini/7/vini/77/brunello-di-montalcino
  ('Biondi-Santi', 'Rosso di Montalcino', 'Rosso di Montalcino, Tuscany, Italy', 'Sangiovese', 'Red', 'red')  -- https://www.biondisanti.it/en/prodotti/vini/7/vini/76/rosso-di-montalcino
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Biondi-Santi: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Castello di Montepò', 'Sassoalloro', 'Toscana IGT, Tuscany, Italy', 'Sangiovese', 'Red', 'red', 'needs_review', 'Jacopo Biondi Santi''s Scansano estate wine, not Biondi-Santi (Greppo); estate pages not readable — search results only, e.g. https://www.vinissimus.com/en/wine/jacopo-biondi-santi-sassoalloro'),
  ('Castello di Montepò', 'Morellino di Scansano', 'Morellino di Scansano, Tuscany, Italy', 'Sangiovese', 'Red', 'red', 'needs_review', 'sold as "Jacopo Biondi Santi Morellino di Scansano", producer Castello di Montepò: https://www.systembolaget.se/produkt/vin/x-7187001/ (one page)')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- GRAVNER ----
-- Sources: none readable (gravner.it/en/wines renders no content) — used two-source rule: https://www.superiore.de/en/wine/friuli/gravner/ + https://primalwine.com/blogs/natural-wine-producers-primal-wine/gravner + https://www.vino.com/en/dettaglio/rosso-breg-gravner-2005.html
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Gravner', 'Ribolla Gialla', 'Venezia Giulia IGT, Oslavia, Friuli-Venezia Giulia, Italy', 'Ribolla Gialla', 'White', 'white'),  -- skin-contact amphora white; https://www.superiore.de/en/wine/friuli/gravner/ ; https://primalwine.com/blogs/natural-wine-producers-primal-wine/gravner  (region fix: Venezia Giulia IGT, not Collio)
  ('Gravner', 'Rosso Breg', 'Venezia Giulia IGT, Oslavia, Friuli-Venezia Giulia, Italy', 'Pignolo', 'Red', 'red'),  -- NEW: superiore lists '"Breg" Vino Rosso' (100% Pignolo) https://www.superiore.de/en/wine/friuli/gravner/ ; https://www.vino.com/en/dettaglio/rosso-breg-gravner-2005.html
  ('Gravner', 'Rujno', 'Venezia Giulia IGT, Oslavia, Friuli-Venezia Giulia, Italy', 'Merlot, Cabernet Sauvignon', 'Red', 'red')  -- NEW: https://www.superiore.de/en/wine/friuli/gravner/ (95% Merlot 5% Cab Sauv) ; https://primalwine.com/blogs/natural-wine-producers-primal-wine/gravner
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- RADIKON ----
-- Sources: https://www.radikon.it/en/vini/ (complete range, 12 wines in 4 lines; names + skin-contact/ageing only — the page gives NO grape varieties)
-- Radikon: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Radikon', 'Slatnik', 'Venezia Giulia IGT, Oslavia, Friuli-Venezia Giulia, Italy', 'Chardonnay, Friulano', 'White', 'white', 'needs_review', 'name on producer page (Linea S) but grape/colour not stated there: https://www.radikon.it/en/vini/'),
  ('Radikon', 'Sivi', 'Venezia Giulia IGT, Oslavia, Friuli-Venezia Giulia, Italy', 'Pinot Grigio', 'White', 'white', 'needs_review', 'name on producer page (Linea S) but grape not stated: https://www.radikon.it/en/vini/'),
  ('Radikon', 'RS', 'Venezia Giulia IGT, Oslavia, Friuli-Venezia Giulia, Italy', 'Merlot, Pignolo', 'Red', 'red', 'needs_review', 'name on producer page (Linea S) but grape/colour not stated: https://www.radikon.it/en/vini/'),
  ('Radikon', 'Modri', 'Venezia Giulia IGT, Oslavia, Friuli-Venezia Giulia, Italy', 'Pinot Nero', 'Red', 'red', 'needs_review', 'name on producer page (Le collezioni) but grape/colour NOT stated — grape is a guess, confirm: https://www.radikon.it/en/vini/')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- ALDO CONTERNO (PODERI ALDO CONTERNO) ----
-- Sources: https://www.poderialdoconterno.com/en/wines/ (complete range, 9 wines) + per-wine pages
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Aldo Conterno', 'Barolo Granbussia Riserva', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.poderialdoconterno.com/en/wines/granbussia
  ('Aldo Conterno', 'Barolo Bussia Romirasco', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- label: Barolo "Romirasco" https://www.poderialdoconterno.com/en/wines/romirasco
  ('Aldo Conterno', 'Barolo Cicala', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.poderialdoconterno.com/en/wines/cicala
  ('Aldo Conterno', 'Barolo Colonnello', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.poderialdoconterno.com/en/wines/colonnello
  ('Aldo Conterno', 'Barolo Bussia', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- NEW: label Barolo "Bussia" DOCG https://www.poderialdoconterno.com/en/wines/barolo
  ('Aldo Conterno', 'Langhe Nebbiolo Il Favot', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.poderialdoconterno.com/en/wines/il-favot
  ('Aldo Conterno', 'Barbera d''Alba Conca Tre Pile', 'Barbera d''Alba, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- NEW: https://www.poderialdoconterno.com/en/wines/conca-tre-pile
  ('Aldo Conterno', 'Langhe Rosso Quartetto', 'Langhe, Piedmont, Italy', 'Nebbiolo, Pinot Noir, Merlot, Syrah', 'Red', 'red'),  -- NEW: https://www.poderialdoconterno.com/en/wines/langhe
  ('Aldo Conterno', 'Bussiador Langhe Chardonnay', 'Langhe, Piedmont, Italy', 'Chardonnay', 'White', 'white')  -- https://www.poderialdoconterno.com/en/wines/bussiador
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- PAOLO SCAVINO ----
-- Sources: none readable (paoloscavino.com shows "under maintenance") — used two-source rule: https://www.falstaff.com/en/wineries/paolo-scavino + https://www.decanter.com/wine-reviews/search/paolo-scavino/page/1/2/
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Paolo Scavino', 'Barolo Bric dël Fiasc', 'Barolo, Castiglione Falletto, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- Fiasco MGA; https://www.falstaff.com/en/wineries/paolo-scavino ; https://www.decanter.com/wine-reviews/search/paolo-scavino/page/1/2/
  ('Paolo Scavino', 'Barolo Ravera', 'Barolo, Novello, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.falstaff.com/en/wineries/paolo-scavino ; https://www.decanter.com/wine-reviews/search/paolo-scavino/page/1/2/
  ('Paolo Scavino', 'Barolo Rocche dell''Annunziata', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- made only as Riserva ("Barolo Riserva Rocche dell'Annunziata"): https://www.falstaff.com/en/wineries/paolo-scavino ; https://www.decanter.com/wine-reviews/search/paolo-scavino/page/1/2/
  ('Paolo Scavino', 'Barolo Monvigliero', 'Barolo, Verduno, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- NEW: https://www.falstaff.com/en/wineries/paolo-scavino ; https://www.decanter.com/wine-reviews/search/paolo-scavino/page/1/2/
  ('Paolo Scavino', 'Barolo Prapò', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- NEW: https://www.falstaff.com/en/wineries/paolo-scavino ; https://www.decanter.com/wine-reviews/search/paolo-scavino/page/1/2/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Paolo Scavino: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Paolo Scavino', 'Barolo Bussia Riserva Vigna Fantini', 'Barolo, Monforte d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'Decanter lists "Vigna Fantini, Barolo Bussia, Monforte d''Alba" (Riserva not stated) — one source: https://www.decanter.com/wine-reviews/search/paolo-scavino/page/1/2/'),
  ('Paolo Scavino', 'Barolo', 'Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red', 'needs_review', 'generic/estate Barolo reviewed by Decanter — one source: https://www.decanter.com/wine-reviews/search/paolo-scavino/page/1/2/')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ---- ELIO ALTARE ----
-- Sources: https://www.elioaltare.com/it/i-vini (complete range, 13 wines) + per-wine pages
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed 2026-12-06 on the producer''s own site or, where the site was unreadable, two independent importer/merchant/critic pages (URLs in supabase/seeds/producer_ranges_r10_italy.sql)'
from (values
  ('Elio Altare', 'Barolo', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- NEW: https://www.elioaltare.com/it/i-vini/barolo-docg/14
  ('Elio Altare', 'Barolo Arborina', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.elioaltare.com/it/i-vini/barolo-docg-arborina/11
  ('Elio Altare', 'Barolo Cannubi', 'Barolo, Barolo, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- NEW: https://www.elioaltare.com/it/i-vini/barolo-docg-cannubi/25
  ('Elio Altare', 'Barolo Brunate', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- https://www.elioaltare.com/it/i-vini/barolo-docg-brunate/12
  ('Elio Altare', 'Barolo Unoperuno', 'Barolo, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- blend of all estate vineyards: https://www.elioaltare.com/it/i-vini/barolo-docg-unoperuno/24
  ('Elio Altare', 'Barolo Riserva Cerretta Vigna Bricco', 'Barolo, Serralunga d''Alba, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- NEW: https://www.elioaltare.com/it/i-vini/barolo-riserva-docg-cerretta-vigna-bricco/13
  ('Elio Altare', 'Langhe Rosso Larigi', 'Langhe, La Morra, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- NEW: https://www.elioaltare.com/it/i-vini/langhe-rosso-doc-larigi/15
  ('Elio Altare', 'Langhe Rosso Giàrborina', 'Langhe, La Morra, Piedmont, Italy', 'Nebbiolo', 'Red', 'red'),  -- NEW: https://www.elioaltare.com/it/i-vini/langhe-rosso-doc-girborina/17
  ('Elio Altare', 'Langhe Rosso La Villa', 'Langhe, La Morra, Piedmont, Italy', 'Barbera, Nebbiolo', 'Red', 'red'),  -- NEW: https://www.elioaltare.com/it/i-vini/langhe-rosso-doc-la-villa/16
  ('Elio Altare', 'Dolcetto d''Alba', 'Dolcetto d''Alba, La Morra, Piedmont, Italy', 'Dolcetto', 'Red', 'red'),  -- https://www.elioaltare.com/it/i-vini/dolcetto-dalba-doc/19
  ('Elio Altare', 'Barbera d''Alba', 'Barbera d''Alba, La Morra, Piedmont, Italy', 'Barbera', 'Red', 'red'),  -- NEW: https://www.elioaltare.com/it/i-vini/barbera-dalba-doc/20
  ('Elio Altare', 'Langhe Nebbiolo', 'Langhe, Piedmont, Italy', 'Nebbiolo', 'Red', 'red')  -- https://www.elioaltare.com/it/i-vini/langhe-nebbiolo-doc/21
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes,
  region = excluded.region, grape = coalesce(excluded.grape, public.wines_catalog.grape), style = excluded.style, colour = excluded.colour, colour_source = 'seed'
where public.wines_catalog.verification_status is distinct from 'verified';

-- Elio Altare: single-source wines (needs_review)
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', st, 'web-page', now(), n
from (values
  ('Elio Altare', 'L''Insieme', 'Piedmont, Italy', 'red blend (unspecified)', 'Red', 'red', 'needs_review', 'Vino Rosso on producer page but grapes not named ("uva a bacca rossa"): https://www.elioaltare.com/it/i-vini/vino-rosso-l-insieme/18')
) as v(p, w, r, g, s, c, st, n)
on conflict (search_key) do nothing;

-- ============================================================================
-- CORRECTIONS: existing rows shown wrong by a page read on 2026-12-06.
-- Marked implausible (not deleted) so they stop matching; evidence + URL in the note.
-- Not repeated here (already implausible in the catalogue, re-confirmed): Marchese di
-- Gresy 'Barolo', Giovanni Almondo 'Roero Bricco delle Ciliegie', Marengo Mario
-- 'Barbaresco Brunatè', Salvioni 'Brunello di Montalcino Riserva'.
-- ============================================================================
-- Cascina Fontana / Barolo Villero
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made as listed (checked 2026-12-06): Importer''s full range page lists no Villero bottling; Villero (0.6 ha) is only a component of the Barolo and the Barolo Castiglione Falletto (with Valletti); BBR''s 24-listing producer page also has no Villero — https://grandcruselections.com/cascina-fontana'
where producer = 'Cascina Fontana' and wine_name = 'Barolo Villero';

-- Vittorio Graziano / Lambrusco di Sorbara Fontana dei Boschi
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made as listed (checked 2026-12-06): Wrong grape/appellation: Fontana dei Boschi is Lambrusco Grasparossa (Castelvetro), not Sorbara — Decanter lists it as "Lambrusco, Grasparossa di Castelvetro" https://www.decanter.com/wine-reviews/search/vittorio-graziano/2/ and importer labels it "Emilia Lambrusco" https://www.louisdressner.com/producers/vittorio+graziano. Replace with the verified ''Lambrusco Fontana dei Boschi'' row (or correct this row in place).'
where producer = 'Vittorio Graziano' and wine_name = 'Lambrusco di Sorbara Fontana dei Boschi';

-- COS / Etna Rosso
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made as listed (checked 2026-12-06): COS is a Vittoria (south-east Sicily) estate; its complete current range at https://www.cosvittoria.it/i-vini/ (13 wines) has no Etna wine, and Etna Rosso contradicts the estate''s location/appellations (Cerasuolo di Vittoria, Terre Siciliane).'
where producer = 'COS' and wine_name = 'Etna Rosso';

-- Ca'Marcanda (Gaja) – Magari is a Bolgheri wine / Rosso di Montalcino Magari
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made as listed (checked 2026-12-06): Garbage producer string; Magari is Ca'' Marcanda''s Bolgheri DOC red ("Magari Bolgheri DOP", https://wilsondaniels.com/winery/ca-marcanda/) — there is no Rosso di Montalcino Magari. Real wine already exists as Gaja / ''Ca'' Marcanda Magari''.'
where producer = 'Ca''Marcanda (Gaja) – Magari is a Bolgheri wine' and wine_name = 'Rosso di Montalcino Magari';

-- Gaja / Dagromis
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made as listed (checked 2026-12-06): Region ''Barbaresco'' is wrong: Dagromis is only a Barolo ("DaGromis Barolo DOP", https://wilsondaniels.com/winery/gaja). Duplicate of ''Dagromis Barolo'''
where producer = 'Gaja' and wine_name = 'Dagromis';

-- Gaja / Conteisa
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made as listed (checked 2026-12-06): Region ''Barbaresco'' is wrong: Conteisa is a Barolo (La Morra/Cerequio) ("Conteisa Barolo DOP", https://wilsondaniels.com/winery/gaja). Duplicate of ''Barolo Conteisa'''
where producer = 'Gaja' and wine_name = 'Conteisa';

-- Giacomo Conterno / Barbera d'Asti Francia
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made as listed (checked 2026-12-06): Francia is in Serralunga d''Alba; the wine is Barbera d''Alba Francia (https://www.bbr.com/producer-564-giacomo-conterno ; callmewine says production is solely Barolo and Barbera d''Alba). Wrong appellation — duplicate of ''Barbera d''Alba Cascina Francia''.'
where producer = 'Giacomo Conterno' and wine_name = 'Barbera d''Asti Francia';

-- Biondi-Santi / Morellino di Scansano
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made as listed (checked 2026-12-06): Not a Biondi-Santi (Tenuta Greppo, Montalcino) wine: the complete range is Brunello, Brunello Riserva, Rosso di Montalcino (https://www.biondisanti.it/en/wines/); the Morellino is made by Castello di Montepò, Jacopo Biondi Santi''s separate Scansano estate (https://www.systembolaget.se/produkt/vin/x-7187001/). Re-file under ''Castello di Montepò''.'
where producer = 'Biondi-Santi' and wine_name = 'Morellino di Scansano';

-- Biondi-Santi / Sassoalloro
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made as listed (checked 2026-12-06): Not in Biondi-Santi''s complete 3-wine range (https://www.biondisanti.it/en/wines/); Sassoalloro is the flagship of Castello di Montepò (Jacopo Biondi Santi), a different estate in Maremma'
where producer = 'Biondi-Santi' and wine_name = 'Sassoalloro';

-- Elio Altare / Barbaresco
update public.wines_catalog
set verification_status = 'implausible', verified_source = 'web-page', verified_at = now(),
    verification_notes = 'Not made as listed (checked 2026-12-06): Not in Altare''s complete 13-wine range (https://www.elioaltare.com/it/i-vini), which is entirely Barolo/Langhe/Alba wines from La Morra (+ Serralunga Cerretta and Barolo Cannubi); no Barbaresco DOCG is made. Likely invented'
where producer = 'Elio Altare' and wine_name = 'Barbaresco';

