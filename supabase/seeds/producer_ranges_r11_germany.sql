-- German producer ranges (round 11), from the Justerini & Brooks German list
-- (https://www.justerinis.com/fine-wines/germany, 18 producers) read 2026-12-07.
-- Every row is a product on its J&B producer page (vintage URL on each row),
-- except Schloss Lieser rows marked as from the estate's own shop.
-- Rows that already exist as plausible/needs_review are upgraded to verified by
-- the on-conflict clause; existing spellings were reused to avoid duplicates. Idempotent.

-- ---- JOH. JOS. PRÜM (Wehlen, Mosel) ----
-- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/jj-prum
-- Most of J&B's Prüm list is already verified; these three upgrade existing plausible rows.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Joh. Jos. Prüm', 'Bernkasteler Badstube Riesling Beerenauslese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/jj-prum/bernkasteler-badstube-riesling-beerenauslese/2006
  ('Joh. Jos. Prüm', 'Graacher Himmelreich Riesling Trockenbeerenauslese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/jj-prum/graacher-himmelreich-riesling-tba-vdp-auction-release-2019/2013
  ('Joh. Jos. Prüm', 'Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/jj-prum/riesling-kabinett/2010
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- EGON MÜLLER (Scharzhof, Saar) ----
-- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/egon-muller
-- Auktion bottlings of the Spätlese are folded into the existing verified Spätlese row.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Egon Müller', 'Scharzhofberger Riesling Kabinett Alte Reben', 'Saar, Mosel, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/egon-muller/scharzhofberger-riesling-kabinett-alte-reben/2023
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- FRITZ HAAG (Brauneberg, Mosel) ----
-- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/fritz-haag
-- Fuder-numbered (#13, #14, Fuder 6/9/10/12) and VDP-auction bottlings fold into their base wines. J&B spells it "Monzeler Katzen"; its own note calls the site Kätzchen.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Fritz Haag', 'Brauneberger Juffer Sonnenuhr Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/fritz-haag/brauneberger-juffer-sonnenuhr-riesling-kabinett-nr-13/2024
  ('Fritz Haag', 'Kestener Paulinshofberg Riesling GG', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/fritz-haag/kestener-paulinshofberg-riesling-grosses-gewachs/2021
  ('Fritz Haag', 'Monzeler Kätzchen Riesling GG', 'Mosel, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/fritz-haag/monzeler-katzen-riesling-grosses-gewachs/2022
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SCHLOSS LIESER (Lieser, Mosel; Thomas Haag) ----
-- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser
-- Plus the estate shop https://www.weingut-schloss-lieser.de/shop/ (pages 1-2) for the Gutswein/Ortswein/feinherb/Sekt range. Left out: "Terroir Kiste" (a six-GG wooden case), Auslese *** and auction bottlings (fold into base wines). Existing rows are under "Weingut Schloss Lieser" (4, plausible) — see report.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Schloss Lieser', 'Bernkasteler Doctor Riesling GG', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/bernkasteler-doctor-riesling-grosses-gewachs/2016
  ('Schloss Lieser', 'Bernkasteler Doctor Riesling Spätlese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/bernkasteler-doctor-riesling-spatlese-2817vdp-auction-release-2017/2016
  ('Schloss Lieser', 'Brauneberger Juffer Sonnenuhr Riesling Auslese Lange Goldkapsel', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/brauneberger-juffer-sonnenuhr-riesling-auslese-lange-goldkap/2011
  ('Schloss Lieser', 'Brauneberger Juffer Sonnenuhr Riesling GG', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/brauneberger-juffer-sonnenuhr-riesling-grosses-gewachs/2021
  ('Schloss Lieser', 'Brauneberger Juffer Sonnenuhr Riesling Spätlese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/brauneberger-juffer-sonnenuhr-riesling-spatlese/2008
  ('Schloss Lieser', 'Brauneberger Juffer Sonnenuhr Riesling Trockenbeerenauslese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/brauneberger-juffer-sonnenuhr-riesling-tba/2007
  ('Schloss Lieser', 'Goldstück Riesling trocken', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/goldstuck-riesling-trocken/2018
  ('Schloss Lieser', 'Graacher Domprobst Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/graacher-domprobst-riesling-kabinett/2019
  ('Schloss Lieser', 'Graacher Himmelreich Riesling GG', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/graacher-himmelreich-riesling-grosses-gewachs/2016
  ('Schloss Lieser', 'Graacher Himmelreich Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/graacher-himmelreich-riesling-kabinett/2024
  ('Schloss Lieser', 'Lieser Niederberg Helden Riesling Auslese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/lieser-niederberg-helden-riesling-auslese/2020
  ('Schloss Lieser', 'Lieser Niederberg Helden Riesling Auslese Goldkapsel', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/lieser-niederberg-helden-riesling-auslese-goldkapsel/2022
  ('Schloss Lieser', 'Lieser Niederberg Helden Riesling Auslese Lange Goldkapsel', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/lieser-niederberg-helden-riesling-auslese-lange-goldkapsel/2023
  ('Schloss Lieser', 'Lieser Niederberg Helden Riesling GG', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/lieser-niederberg-helden-riesling-grosses-gewachs/2020
  ('Schloss Lieser', 'Lieser Niederberg Helden Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/lieser-niederberg-helden-riesling-kabinett/2021
  ('Schloss Lieser', 'Lieser Niederberg Helden Riesling Spätlese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/lieser-niederberg-helden-riesling-spatlese/2016
  ('Schloss Lieser', 'Lieser Niederberg Helden Riesling Beerenauslese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/niederberg-helden-riesling-ba/2005
  ('Schloss Lieser', 'Lieser Niederberg Helden Riesling Trockenbeerenauslese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/niederberg-helden-riesling-tba/2007
  ('Schloss Lieser', 'Piesporter Goldtröpfchen Riesling Auslese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/piesporter-goldtropfchen-riesling-auslese/2020
  ('Schloss Lieser', 'Piesporter Goldtröpfchen Riesling GG', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/piesporter-goldtropfchen-riesling-grosses-gewachs/2016
  ('Schloss Lieser', 'Piesporter Goldtröpfchen Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/piesporter-goldtropfchen-riesling-kabinett/2024
  ('Schloss Lieser', 'Piesporter Goldtröpfchen Riesling Spätlese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/piesporter-goldtropfchen-riesling-spatlese/2017
  ('Schloss Lieser', 'Riesling Spätlese trocken', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/schloss-lieser-spatlese-trocken/2016
  ('Schloss Lieser', 'Wehlener Sonnenuhr Riesling Auslese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/wehlener-sonnenuhr-riesling-auslese/2020
  ('Schloss Lieser', 'Wehlener Sonnenuhr Riesling Auslese Goldkapsel', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/wehlener-sonnenuhr-riesling-auslese-goldkapsel/2023
  ('Schloss Lieser', 'Wehlener Sonnenuhr Riesling Auslese Lange Goldkapsel', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/wehlener-sonnenuhr-riesling-auslese-lange-goldkapsel/2023
  ('Schloss Lieser', 'Wehlener Sonnenuhr Riesling GG', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/wehlener-sonnenuhr-riesling-grosses-gewachs/2015
  ('Schloss Lieser', 'Wehlener Sonnenuhr Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/wehlener-sonnenuhr-riesling-kabinett/2023
  ('Schloss Lieser', 'Wehlener Sonnenuhr Riesling Spätlese', 'Mosel, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/schloss-lieser/wehlener-sonnenuhr-riesling-spatlese/2016
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, confirmed on the producer''s own shop 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Schloss Lieser', 'SL Riesling trocken', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.weingut-schloss-lieser.de/product/sl-riesling-trocken/
  ('Schloss Lieser', 'SL Riesling feinherb', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.weingut-schloss-lieser.de/product/sl-riesling-feinherb-vdp-gutswein/
  ('Schloss Lieser', 'SL Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.weingut-schloss-lieser.de/product/sl-riesling-kabinett-vdp-gutswein/
  ('Schloss Lieser', 'SL Weissburgunder trocken', 'Mosel, Germany', 'Weißburgunder', 'White', 'white'),  -- https://www.weingut-schloss-lieser.de/product/weissburgunder/
  ('Schloss Lieser', 'Schiefer Riesling trocken', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.weingut-schloss-lieser.de/product/schiefer-riesling-trocken/
  ('Schloss Lieser', 'Heldenstück Riesling trocken', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.weingut-schloss-lieser.de/product/heldenstueck-riesling-trocken-vdp-ortswein/
  ('Schloss Lieser', 'Lieser Niederberg Helden Riesling feinherb', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.weingut-schloss-lieser.de/product/niederberg-helden-riesling-feinherb/
  ('Schloss Lieser', 'Brauneberger Juffer Riesling feinherb', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.weingut-schloss-lieser.de/product/juffer-riesling-feinherb-vdp-grosse-lage/
  ('Schloss Lieser', 'Brauneberger Juffer Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.weingut-schloss-lieser.de/product/juffer-riesling-kabinett/
  ('Schloss Lieser', 'Rosé Sekt Extra Brut', 'Mosel, Germany', null, 'Sparkling', 'rosé')  -- https://www.weingut-schloss-lieser.de/product/rose-sekt-extra-brut/
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- WILLI SCHAEFER (Graach, Mosel) ----
-- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/willi-schaefer
-- Fuder/AP-numbered and auction bottlings fold into base wines.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Willi Schaefer', 'Graacher Domprobst Riesling Auslese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/willi-schaefer/graacher-domprobst-riesling-auslese-11/2025
  ('Willi Schaefer', 'Graacher Domprobst Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/willi-schaefer/graacher-domprobst-riesling-kabinett/2020
  ('Willi Schaefer', 'Graacher Domprobst Riesling Spätlese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/willi-schaefer/graacher-domprobst-riesling-spatlese-nr-13/2022
  ('Willi Schaefer', 'Graacher Himmelreich Riesling Kabinett', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/willi-schaefer/graacher-himmelreich-riesling-kabinett/2019
  ('Willi Schaefer', 'Graacher Himmelreich Riesling Spätlese', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/willi-schaefer/graacher-himmelreich-riesling-spatlese/2017
  ('Willi Schaefer', 'Graacher Riesling feinherb', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/willi-schaefer/graacher-riesling-feinherb-screwcap/2025
  ('Willi Schaefer', 'Graacher Riesling trocken', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/willi-schaefer/graacher-riesling-trocken-screwcap/2021
  ('Willi Schaefer', 'Wehlener Sonnenuhr Riesling Spätlese', 'Mosel, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/willi-schaefer/wehlener-sonnenuhr-riesling-spatlese/2017
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- MAXIMIN GRÜNHAUS / VON SCHUBERT (Mertesdorf, Ruwer) ----
-- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert
-- Left out: "Kollektion Grosse Lagen" (mixed case). Auslese Nr. 64 / Nr. 88 and auction Kabinetts fold into base wines. "Superior" (sweet 2019, feinherb 2023) kept as one row per vineyard.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Maximin Grünhaus (von Schubert)', 'Abtsberg Riesling Auslese', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-abtsberg-auslese-nr-88/2018
  ('Maximin Grünhaus (von Schubert)', 'Abtsberg Riesling Kabinett', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-abtsberg-riesling-kabinett/2020
  ('Maximin Grünhaus (von Schubert)', 'Abtsberg Riesling Spätlese', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-abtsberg-riesling-spatlese/2015
  ('Maximin Grünhaus (von Schubert)', 'Abtsberg Riesling Superior', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-abtsberg-riesling-superior/2019
  ('Maximin Grünhaus (von Schubert)', 'Herrenberg Riesling Superior', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-herrenberg-superior-feinherb/2023
  ('Maximin Grünhaus (von Schubert)', 'Abtsberg Riesling Grosses Gewächs', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-abtsberg-grosses-gewachs/2019
  ('Maximin Grünhaus (von Schubert)', 'Bruderberg Riesling Grosses Gewächs', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-bruderberg-grosses-gewachs/2021
  ('Maximin Grünhaus (von Schubert)', 'Herrenberg Riesling Grosses Gewächs', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-herrenberg-grosses-gewachs/2021
  ('Maximin Grünhaus (von Schubert)', 'Bruderberg Riesling Kabinett', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-bruderberg-riesling-kabinett/2020
  ('Maximin Grünhaus (von Schubert)', 'Herrenberg Riesling Auslese', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-herrenberg-riesling-auslese/2005
  ('Maximin Grünhaus (von Schubert)', 'Herrenberg Riesling Eiswein', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-herrenberg-riesling-eiswein/2007
  ('Maximin Grünhaus (von Schubert)', 'Herrenberg Riesling Kabinett', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-herrenberg-riesling-kabinett/2020
  ('Maximin Grünhaus (von Schubert)', 'Herrenberg Riesling Spätlese', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-herrenberg-riesling-spatlese/2022
  ('Maximin Grünhaus (von Schubert)', 'Maximin Grünhäuser Riesling feinherb', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-riesling-feinherb/2021
  ('Maximin Grünhaus (von Schubert)', 'Maximin Grünhäuser Riesling Alte Reben', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-alte-reben-feinherb/2018
  ('Maximin Grünhaus (von Schubert)', 'Maximin Grünhäuser Riesling trocken', 'Ruwer, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-riesling-trocken-aus-ersten-lagen/2023
  ('Maximin Grünhaus (von Schubert)', 'Abtsberg Pinot Noir Grosses Gewächs', 'Ruwer, Mosel, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-pinot-noir-abtsberg-grosses-gewachs/2022
  ('Maximin Grünhaus (von Schubert)', 'Maximin Grünhäuser Pinot Noir', 'Ruwer, Mosel, Germany', 'Pinot Noir', 'Red', 'red')  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/von-schubert/maximin-grunhauser-pinot-noir-erste-lage/2023
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ZILLIKEN / FORSTMEISTER GELTZ-ZILLIKEN (Saarburg, Saar) ----
-- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/zilliken
-- Reuses the existing producer spelling (13 rows). J&B-bottling Spätlese and auction lots fold into base wines.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Forstmeister Geltz-Zilliken', 'Saarburger Rausch Riesling Auslese', 'Saar, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/zilliken/saarburger-rausch-riesling-auslese/2009
  ('Forstmeister Geltz-Zilliken', 'Saarburger Rausch Riesling Auslese Goldkapsel', 'Saar, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/zilliken/saarburger-rausch-riesling-auslese-goldkapsel/2005
  ('Forstmeister Geltz-Zilliken', 'Saarburger Rausch Riesling Auslese Lange Goldkapsel', 'Saar, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/zilliken/saarburger-rausch-riesling-auslese-lange-goldkapsel/2010
  ('Forstmeister Geltz-Zilliken', 'Saarburger Rausch Riesling Beerenauslese', 'Saar, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/zilliken/saarburger-rausch-riesling-ba/2005
  ('Forstmeister Geltz-Zilliken', 'Saarburger Rausch Riesling Grosses Gewächs', 'Saar, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/zilliken/saarburger-rausch-riesling-grosses-gewachs/2022
  ('Forstmeister Geltz-Zilliken', 'Saarburger Rausch Riesling Kabinett', 'Saar, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/zilliken/saarburger-rausch-riesling-kabinett/2018
  ('Forstmeister Geltz-Zilliken', 'Saarburger Rausch Riesling Spätlese', 'Saar, Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/zilliken/saarburger-rausch-riesling-spatlese/2011
  ('Forstmeister Geltz-Zilliken', 'Saarburger Rausch Riesling Trockenbeerenauslese', 'Saar, Mosel, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/zilliken/saarburger-rausch-riesling-tba/2018
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- CARL LOEWEN (Leiwen, Mosel) ----
-- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/carl-loewen
-- J&B "Riesling 1896" and "Maximin Herrenberg 1896 Riesling Alte Reben Trocken" describe the same ungrafted 1896 parcel — one row. Producer site carl-loewen.de did not respond.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Carl Loewen', 'Laurentiuslay Riesling Alte Reben trocken', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/carl-loewen/laurentiuslay-riesling-alte-reben-trocken/2022
  ('Carl Loewen', 'Maximin Herrenberg 1896 Riesling Alte Reben trocken', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/carl-loewen/maximin-herrenberg-1896-riesling-alte-reben-trocken/2022
  ('Carl Loewen', 'Maximin Herrenberg Riesling GG', 'Mosel, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/carl-loewen/maximin-herrenberg-grosses-gewachs-riesling/2024
  ('Carl Loewen', 'Ritsch Riesling GG', 'Mosel, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/mosel-saar-ruwer/carl-loewen/ritsch-grosses-gewachs-riesling/2024
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- EMRICH-SCHÖNLEBER (Monzingen, Nahe) ----
-- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber
-- Halgans and Frühtau are listed several times by J&B under different word orders — one row each. [SHC]/[BS]/auction GG lots fold into base GGs.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Emrich-Schönleber', 'Auf der Ley Riesling Großes Gewächs', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/auf-der-ley-riesling-grosses-gewachs/2020
  ('Emrich-Schönleber', 'Monzinger Frühlingsplätzchen Riesling Großes Gewächs', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/fruhlingsplatzchen-riesling-grosses-gewachs/2017
  ('Emrich-Schönleber', 'Monzinger Halenberg Riesling Großes Gewächs', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/halenberg-riesling-grosses-gewachs/2020
  ('Emrich-Schönleber', 'Monzinger Frühlingsplätzchen Riesling Eiswein', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/fruhlingsplatzchen-riesling-eiswein/2021
  ('Emrich-Schönleber', 'Monzinger Frühlingsplätzchen Riesling Spätlese', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-fruhlingsplatzchen-riesling-spatlese/2022
  ('Emrich-Schönleber', 'Monzinger Frühlingsplätzchen Riesling Auslese', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-fruhlingsplatzchen-riesling-auslese/2011
  ('Emrich-Schönleber', 'Monzinger Frühlingsplätzchen Riesling Auslese Goldkapsel', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-fruhlingsplatzchen-auslese-goldkap/2013
  ('Emrich-Schönleber', 'Monzinger Halenberg Riesling Spätlese', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-halenberg-riesling-spatlese/2016
  ('Emrich-Schönleber', 'Monzinger Halenberg Riesling Auslese', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-halenberg-riesling-auslese/2015
  ('Emrich-Schönleber', 'Monzinger Halenberg Riesling Beerenauslese', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-halenberg-riesling-beerenauslese/2017
  ('Emrich-Schönleber', 'Monzinger Halenberg Riesling Trockenbeerenauslese', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-halenberg-riesling-tba/2009
  ('Emrich-Schönleber', 'Monzinger Halenberg Riesling Eiswein', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-halenberg-riesling-eiswein/2008
  ('Emrich-Schönleber', 'Lenz Riesling', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/lenz-riesling/2021
  ('Emrich-Schönleber', 'Mineral Riesling', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/mineral-riesling-trocken/2018
  ('Emrich-Schönleber', 'Halgans Riesling trocken', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-halgans-riesling-trocken/2025
  ('Emrich-Schönleber', 'Frühtau Riesling trocken', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-riesling-trocken-fruhtau/2019
  ('Emrich-Schönleber', 'Monzinger Niederberg Riesling trocken', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-niederberg-riesling-trocken-erste-gewachs/2020
  ('Emrich-Schönleber', 'Monzinger Riesling Kabinett', 'Nahe, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/nahe/emrich-schonleber/monzinger-riesling-kabinett/2018
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- DÖNNHOFF (Oberhausen, Nahe) ----
-- https://www.justerinis.com/fine-wines/germany/nahe/donnhoff
-- Everything else on J&B is already verified. The Westhofener Riesling is a real one-off: J&B note says Rheinhessen fruit from Wittmann-farmed vineyards after Dönnhoff frost losses (2024).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Dönnhoff', 'Oberhäuser Brücke Riesling Beerenauslese', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/donnhoff/oberhauser-brucke-riesling-ba/2019
  ('Dönnhoff', 'Oberhäuser Brücke Riesling Eiswein', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/donnhoff/oberhauser-brucke-riesling-eiswein/2003
  ('Dönnhoff', 'Schlossböckelheimer Felsenberg Riesling Auslese Goldkapsel', 'Nahe, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/nahe/donnhoff/schlossbockelheimer-felsenberg-auslese-goldkap/2021
  ('Dönnhoff', 'Westhofener Riesling trocken', 'Rheinhessen, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/nahe/donnhoff/westhofener-riesling-trocken/2024
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- WEINGUT KELLER (Flörsheim-Dalsheim, Rheinhessen) ----
-- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller
-- Reuses the existing "Weingut Keller" spelling (64 rows). Abts E = the Brunnenhäuschen GG; auction Pettenthal GG kept as the Pettenthal GG.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Weingut Keller', 'Dalsheimer Hubacker Riesling Großes Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/dalsheim-hubacker-riesling-grosses-gewachs/2008
  ('Weingut Keller', 'Dalsheimer Hubacker Riesling Auslese', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/dalsheimer-hubacker-riesling-auslese/2017
  ('Weingut Keller', 'Dalsheimer Hubacker Riesling Trockenbeerenauslese', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/dalsheim-hubacker-riesling-tba/2017
  ('Weingut Keller', 'Niersteiner Riesling Kabinett', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/nierstein-riesling-kabinett/2024
  ('Weingut Keller', 'Niersteiner Pettenthal Riesling Großes Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/niersteiner-pettenthal-riesling-grosses-gewachs-vdp-auction-release-2019/2018
  ('Weingut Keller', 'Rieslaner Auslese', 'Rheinhessen, Germany', 'Rieslaner', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/rieslaner-auslese/2019
  ('Weingut Keller', 'Riesling RR', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/riesling-rr-reserve/2018
  ('Weingut Keller', 'Von der Fels Riesling', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/riesling-trocken-von-der-fels/2016
  ('Weingut Keller', 'Abts E Riesling Grosses Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/westhofener-brunnenhauschen-abst-e-riesling-grosses-gewachs/2013
  ('Weingut Keller', 'Westhofener Brunnenhäuschen Riesling Spätlese', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/westhofen-brunnenhauschen-abts-e-riesling-spatlese/2017
  ('Weingut Keller', 'Westhofener Brunnenhäuschen Riesling Trockenbeerenauslese', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/westhofen-brunnenhauschen-abts-e-riesling-tba/2017
  ('Weingut Keller', 'Westhofener Riesling Auslese', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/westhofen-riesling-auslese/2017
  ('Weingut Keller', 'Westhofener Kirchspiel Riesling Kabinett', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/westhofener-kirchspiel-riesling-kabinett/2021
  ('Weingut Keller', 'Westhofener Kirchspiel Riesling Spätlese Goldkapsel', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/westhofener-kirchspiel-riesling-spatlese-goldkap/2008
  ('Weingut Keller', 'Westhofener Morstein Riesling Auslese', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/westhofener-morstein-riesling-auslese/2015
  ('Weingut Keller', 'Westhofener Morstein Riesling Großes Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/weingut-keller/westhofener-morstein-riesling-grosses-gewachs-shc/2009
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BATTENFELD-SPANIER (Hohen-Sülzen, Rheinhessen) ----
-- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier
-- J&B lists "Mölsheim Riesling 1G" and "Mölsheim Riesling Trocken" (one wine) and Kreuzberg as both GG and an older "Trocken" — one row each.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Battenfeld-Spanier', 'C.O. Liquid Earth Riesling', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/co-liquid-earth/2020
  ('Battenfeld-Spanier', 'Frauenberg Riesling Grosses Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/frauenberg-riesling-grosses-gewachs/2018
  ('Battenfeld-Spanier', 'Hohen-Sülzen Spätburgunder Alte Reben', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/hohen--sulzen-spatburgunder-alte-reben-erste-gewachs/2022
  ('Battenfeld-Spanier', 'Hohen-Sülzen Kirchenstück Riesling Grosses Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/kirchenstuck-riesling-grosses-gewachs/2020
  ('Battenfeld-Spanier', 'Hohen-Sülzen Kirchenstück Spätburgunder Grosses Gewächs', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/kirchenstuck-spatburgunder-grosses-gewachs/2021
  ('Battenfeld-Spanier', 'Mölsheim Chardonnay', 'Rheinhessen, Germany', 'Chardonnay', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/molsheim-chardonnay/2023
  ('Battenfeld-Spanier', 'Mölsheim Riesling trocken', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/molsheim-riesling-aus-dem-erste-lagen/2023
  ('Battenfeld-Spanier', 'Spätburgunder Réserve', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/spatburgunder-reserve/2024
  ('Battenfeld-Spanier', 'Zellertal Kreuzberg Riesling Grosses Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/zell-kreuzberg-riesling-grosses-gewachs/2023
  ('Battenfeld-Spanier', 'Zellertal Riesling trocken', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/zellertal-riesling-trocken/2020
  ('Battenfeld-Spanier', 'Zellerweg am Schwarzen Herrgott Spätburgunder Grosses Gewächs', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/zellerweg-am-schwarzen-herrgott-spatburgunder-grosses-gewachs/2024
  ('Battenfeld-Spanier', 'Mölsheim Zellerweg am schwarzen Herrgott Riesling Grosses Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/battenfeld-spanier/zellerweg-am-schwarzen-herrgott-grosses-gewachs/2017
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- KÜHLING-GILLOT (Bodenheim, Rheinhessen) ----
-- https://www.justerinis.com/fine-wines/germany/rheinhessen/kuhling-gillot
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Kühling-Gillot', 'Hipping Riesling Grosses Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/kuhling-gillot/hipping-riesling-grosses-gewachs/2020
  ('Kühling-Gillot', 'Pettenthal Riesling Grosses Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/kuhling-gillot/pettenthal-riesling-grosses-gewachs/2020
  ('Kühling-Gillot', 'Oppenheimer Kreuz Spätburgunder Grosses Gewächs', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/kuhling-gillot/kreuz-spatburgunder-grosses-gewachs/2021
  ('Kühling-Gillot', 'Niersteiner Riesling', 'Rheinhessen, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/kuhling-gillot/nierstein-riesling-trocken/2016
  ('Kühling-Gillot', 'Rothenberg Wurzelecht Riesling Grosses Gewächs', 'Rheinhessen, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/kuhling-gillot/rothenberg-riesling-wurzelecht-grosses-gewachs/2023
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ÖKONOMIERAT REBHOLZ (Siebeldingen, Pfalz) ----
-- https://www.justerinis.com/fine-wines/germany/pfalz/okonomierat-rebholz
-- "Birkweiler … vom Rotliegenden" and "Riesling vom Rotliegenden" are one wine, as are the two "vom Muschelkalk" Rieslings.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Ökonomierat Rebholz', 'Riesling trocken vom Rotliegenden', 'Pfalz, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/pfalz/okonomierat-rebholz/birkweiler-riesling-vom-rotliegenden-trocken/2022
  ('Ökonomierat Rebholz', 'Ganz Horn Riesling Großes Gewächs', 'Pfalz, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/pfalz/okonomierat-rebholz/ganzhorn-riesling-grosses-gewachs/2017
  ('Ökonomierat Rebholz', 'Siebeldinger im Sonnenschein Riesling Großes Gewächs', 'Pfalz, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/pfalz/okonomierat-rebholz/im-sonnenschein-riesling-grosses-gewachs/2023
  ('Ökonomierat Rebholz', 'Siebeldinger im Sonnenschein Weißburgunder Großes Gewächs', 'Pfalz, Germany', 'Weißburgunder', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/pfalz/okonomierat-rebholz/im-sonnenschein-weisserburgunder-grosses-gewachs/2017
  ('Ökonomierat Rebholz', 'Kastanienbusch Riesling Großes Gewächs', 'Pfalz, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/pfalz/okonomierat-rebholz/kastanienbusch-riesling-grosses-gewachs/2022
  ('Ökonomierat Rebholz', 'Riesling trocken vom Muschelkalk', 'Pfalz, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/pfalz/okonomierat-rebholz/siebeldinger-riesling-vom-muschelkalk-trocken/2022
  ('Ökonomierat Rebholz', 'Weißburgunder trocken vom Muschelkalk', 'Pfalz, Germany', 'Weißburgunder', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/pfalz/okonomierat-rebholz/siebeldinger-weisserburgunder-vom-muschelkalk-trocken/2017
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- BERNHARD HUBER (Malterdingen, Baden) ----
-- https://www.justerinis.com/fine-wines/germany/baden/bernhard-huber
-- Grape for Malterdinger Weiss as J&B gives it (Chardonnay). Producer site did not respond.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Bernhard Huber', 'Breisgau Weiss', 'Baden, Germany', 'Weißburgunder/Grauburgunder', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/baden/bernhard-huber/breisgau-weiss/2023
  ('Bernhard Huber', 'Malterdinger Chardonnay', 'Baden, Germany', 'Chardonnay', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/baden/bernhard-huber/malterdinger-chardonnay/2021
  ('Bernhard Huber', 'Malterdinger Chardonnay Alte Reben', 'Baden, Germany', 'Chardonnay', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/baden/bernhard-huber/malterdinger-chardonnay-alte-reben/2023
  ('Bernhard Huber', 'Malterdinger Spätburgunder', 'Baden, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/baden/bernhard-huber/malterdinger-spatburgunder/2018
  ('Bernhard Huber', 'Malterdinger Spätburgunder Alte Reben', 'Baden, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/baden/bernhard-huber/malterdinger-spatburgunder-alte-reben/2022
  ('Bernhard Huber', 'Malterdinger Weiss', 'Baden, Germany', 'Chardonnay', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/baden/bernhard-huber/malterdinger-weiss/2018
  ('Bernhard Huber', 'Sommerhalde Spätburgunder GG', 'Baden, Germany', 'Pinot Noir', 'Red', 'red')  -- https://www.justerinis.com/fine-wines/germany/baden/bernhard-huber/sommerhalde-spatburgunder-grosses-gewachs/2016
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- RUDOLF FÜRST (Bürgstadt, Franken) ----
-- https://www.justerinis.com/fine-wines/germany/franken/rudolf-furst
-- Left out: GG "Collection Case" (mixed case).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Rudolf Fürst', 'Bürgstadter Berg Spätburgunder', 'Franken, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/franken/rudolf-furst/pinot-noir-burgstadter-berg-erste-lage/2022
  ('Rudolf Fürst', 'Centgrafenberg Spätburgunder GG', 'Franken, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/franken/rudolf-furst/pinot-noir-centgrafenberg-grosses-gewachs/2022
  ('Rudolf Fürst', 'Hundsrück Spätburgunder GG', 'Franken, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/franken/rudolf-furst/pinot-noir-hundsruck-grosses-gewachs/2023
  ('Rudolf Fürst', 'Klingenberger Schlossberg Spätburgunder GG', 'Franken, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/franken/rudolf-furst/pinot-noir-schlossberg-grosses-gewachs/2020
  ('Rudolf Fürst', 'Großheubacher Spätburgunder', 'Franken, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/franken/rudolf-furst/pinot-noir-grossheubacher/2022
  ('Rudolf Fürst', 'Klingenberger Spätburgunder', 'Franken, Germany', 'Pinot Noir', 'Red', 'red')  -- https://www.justerinis.com/fine-wines/germany/franken/rudolf-furst/pinot-noir-klingenberg/2021
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- SPREITZER (Oestrich, Rheingau) ----
-- https://www.justerinis.com/fine-wines/germany/rheingau/spreitzer
-- "Spätlese 303" is a cask-numbered Lenchen Spätlese — folded into the existing row.
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Spreitzer', 'Hattenheimer Wisselbrunnen Riesling Großes Gewächs', 'Rheingau, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheingau/spreitzer/hattenheimer-wisselbrunnen-riesling-grosses-gewachs/2018
  ('Spreitzer', 'Oestricher Doosberg Riesling Alte Reben trocken', 'Rheingau, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheingau/spreitzer/oestricher-doosberg-alte-reben-trocken/2016
  ('Spreitzer', 'Oestricher Klosterberg Riesling Alte Reben trocken', 'Rheingau, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheingau/spreitzer/oestricher-klosterberg-riesling-alte-reben-trocken/2022
  ('Spreitzer', 'Oestricher Lenchen Riesling Spätlese', 'Rheingau, Germany', 'Riesling', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheingau/spreitzer/oestricher-lenchen-spatlese-303/2012
  ('Spreitzer', 'Oestricher Lenchen Rosengarten Riesling Großes Gewächs', 'Rheingau, Germany', 'Riesling', 'White', 'white')  -- https://www.justerinis.com/fine-wines/germany/rheingau/spreitzer/oestricher-lenchen-rosengarten-grosses-gewachs/2016
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- ADAMS WEIN (Ingelheim, Rheinhessen; Simone Adams) ----
-- https://www.justerinis.com/fine-wines/germany/rheinhessen/adams-wein
-- New producer. 1882 is a blend of Pares, Horn and Auf dem Haun (J&B note).
insert into public.wines_catalog (producer, wine_name, region, grape, style, colour, colour_source, display, source, verification_status, verified_source, verified_at, verification_notes)
select p, w, r, g, s, c, 'seed', trim(p || ' ' || coalesce(w, '')), 'seed', 'verified', 'web-page', now(), 'Producer range, listed for sale on Justerini & Brooks (justerinis.com) 2026-12-07 (URL in supabase/seeds/producer_ranges_r11_germany.sql)'
from (values
  ('Adams Wein', '1882 Spätburgunder', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/adams-wein/1882-spatburgunder/2021
  ('Adams Wein', 'Auf dem Haun Spätburgunder', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/adams-wein/auf-dem-haun-spatburgunder/2021
  ('Adams Wein', 'Heerweg Spätburgunder', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/adams-wein/heerweg-spatburgunder/2020
  ('Adams Wein', 'Horn Spätburgunder', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/adams-wein/horn-spatburgunder/2020
  ('Adams Wein', 'Ingelheim Spätburgunder', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/adams-wein/ingelheim-spatburgunder/2020
  ('Adams Wein', 'Lohpfad Chardonnay', 'Rheinhessen, Germany', 'Chardonnay', 'White', 'white'),  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/adams-wein/lohpfad-chardonnay/2021
  ('Adams Wein', 'Pares Spätburgunder', 'Rheinhessen, Germany', 'Pinot Noir', 'Red', 'red')  -- https://www.justerinis.com/fine-wines/germany/rheinhessen/adams-wein/pares-spatburgunder/2020
) as v(p, w, r, g, s, c)
on conflict (search_key) do update set verification_status = 'verified', verified_source = excluded.verified_source, verified_at = now(), verification_notes = excluded.verification_notes
where public.wines_catalog.verification_status is distinct from 'verified';

-- ---- NEEDS_REVIEW ----
-- None: every row above is on a merchant (J&B) page or the producer's own shop.

-- ---- SUSPECT ROWS ----
-- No existing row was marked implausible: the J&B list is a stock list, so a wine's
-- absence from it is not evidence the wine doesn't exist. Duplicate spellings
-- ("Weingut …" producer variants, GG vs Grosses Gewächs) are listed in the
-- round-11 report for a separate merge pass; they are real wines, not implausible.
