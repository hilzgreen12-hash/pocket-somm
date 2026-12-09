-- Round 13 clean-up, 2026-12-09 (owner request): rows the research agents found wrong or duplicated.
create temp table _before as select count(*) n from public.wines_catalog;
delete from public.wines_catalog where (producer, coalesce(wine_name,'')) in (('Benoît Lahaye', 'Blanc de Noirs Grand Cru'),
  ('Champagne Marguet', 'Sapience Grand Cru'),
  ('Marguet', 'Sapience Grand Cru'),
  ('Dard et Ribo', 'Crozes Hermitage Karriere'),
  ('Domaine Garon', 'Côte-Rôtie Les Triotes'),
  ('Domaine Montirius', 'Vacqueyras Garigue'),
  ('Jean-Louis Vergnon', 'Confident Blanc de Blancs Grand Cru Brut Nature'),
  ('Jean-Louis Vergnon', 'Murmure Blanc de Blancs Grand Cru Extra Brut'),
  ('Vergnon', 'Murmure Grand Cru Blanc de Blancs'),
  ('Vergnon', 'Confidence Grand Cru Blanc de Blancs'),
  ('Vergnon', 'Eloquence Grand Cru Blanc de Blancs'),
  ('Paitin', 'Barbaresco Elisa'),
  ('Paitin', 'Barbaresco Serra Boella'),
  ('Pierre Gimonnet & Fils', 'Oenophile 1er Cru Extra Brut'),
  ('Rivetto', 'Barolo Leone'),
  ('Rivella Serafino (Montestefano cru); Giacosa''s wine is Barbaresco Santo Stefano', 'Barbaresco Montestefano'),
  ('Thierry Allemand', 'Cornas Chaillots'),
  ('Laherte Frères', 'Les Sept'),
  ('Laherte Frères', 'Les Beaudiers'),
  ('Laherte Frères', 'Ultradition'),
  ('Drappier', 'Rosé Saignée'),
  ('Drappier', 'Carte d''Or Brut'),
  ('Jérôme Prévost', 'La Closerie Fac Simile Rosé'),
  ('Ulysse Collin', 'Les Maillons'),
  ('Ulysse Collin', 'Les Pierrières'),
  ('Ulysse Collin', 'Les Roises'),
  ('Chartogne-Taillet', 'Les Couardes'),
  ('Chartogne-Taillet', 'Cuvée Sainte Anne Brut'),
  ('Chartogne-Taillet', 'Sainte Anne Brut'),
  ('Chartogne-Taillet', 'Le Chemin de Reims'),
  ('Chartogne-Taillet', 'Fiacre'),
  ('Chartogne-Taillet', 'Lieux Dits Couarres Chartogne'),
  ('Roagna', 'Barolo La Pira'),
  ('Giacomo Conterno', 'Barolo Cascina Francia'),
  ('Domaine Jean-Louis Chave', 'Hermitage Farconnet'),
  ('Domaine Jean-Louis Chave', 'Mon Coeur'),
  ('Domaine Jean-Louis Chave', 'Offerus'),
  ('Domaine Jean-Louis Chave', 'Saint-Joseph Offerus Blanc'),
  ('Domaine Jean-Louis Chave', 'Saint-Joseph Offerus Rouge'),
  ('Jean-Louis Chave', 'Mon Cœur'));
delete from public.wines_catalog a where a.producer = 'Paitin' and a.wine_name = 'Serraboella' and exists (select 1 from public.wines_catalog b where b.producer = 'Paitin' and b.id <> a.id and b.wine_name ilike '%' || 'Serraboella' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Paitin' and a.wine_name = 'Sorì Paitin' and exists (select 1 from public.wines_catalog b where b.producer = 'Paitin' and b.id <> a.id and b.wine_name ilike '%' || 'Sorì Paitin' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Roagna' and a.wine_name = 'Asili' and exists (select 1 from public.wines_catalog b where b.producer = 'Roagna' and b.id <> a.id and b.wine_name ilike '%' || 'Asili' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Roagna' and a.wine_name = 'Gallina' and exists (select 1 from public.wines_catalog b where b.producer = 'Roagna' and b.id <> a.id and b.wine_name ilike '%' || 'Gallina' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Roagna' and a.wine_name = 'Pajè' and exists (select 1 from public.wines_catalog b where b.producer = 'Roagna' and b.id <> a.id and b.wine_name ilike '%' || 'Pajè' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Roagna' and a.wine_name = 'Crichet Pajè' and exists (select 1 from public.wines_catalog b where b.producer = 'Roagna' and b.id <> a.id and b.wine_name ilike '%' || 'Crichet Pajè' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Roagna' and a.wine_name = 'Faset' and exists (select 1 from public.wines_catalog b where b.producer = 'Roagna' and b.id <> a.id and b.wine_name ilike '%' || 'Faset' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Ca'' del Baio' and a.wine_name = 'Asili' and exists (select 1 from public.wines_catalog b where b.producer = 'Ca'' del Baio' and b.id <> a.id and b.wine_name ilike '%' || 'Asili' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Ca'' del Baio' and a.wine_name = 'Autinbej' and exists (select 1 from public.wines_catalog b where b.producer = 'Ca'' del Baio' and b.id <> a.id and b.wine_name ilike '%' || 'Autinbej' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Ca'' del Baio' and a.wine_name = 'Vallegrande' and exists (select 1 from public.wines_catalog b where b.producer = 'Ca'' del Baio' and b.id <> a.id and b.wine_name ilike '%' || 'Vallegrande' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Cigliuti' and a.wine_name = 'Serraboella' and exists (select 1 from public.wines_catalog b where b.producer = 'Cigliuti' and b.id <> a.id and b.wine_name ilike '%' || 'Serraboella' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Cigliuti' and a.wine_name = 'Vie Erte' and exists (select 1 from public.wines_catalog b where b.producer = 'Cigliuti' and b.id <> a.id and b.wine_name ilike '%' || 'Vie Erte' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Moccagatta' and a.wine_name = 'Basarin' and exists (select 1 from public.wines_catalog b where b.producer = 'Moccagatta' and b.id <> a.id and b.wine_name ilike '%' || 'Basarin' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Moccagatta' and a.wine_name = 'Bric Balin' and exists (select 1 from public.wines_catalog b where b.producer = 'Moccagatta' and b.id <> a.id and b.wine_name ilike '%' || 'Bric Balin' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Moccagatta' and a.wine_name = 'Cole' and exists (select 1 from public.wines_catalog b where b.producer = 'Moccagatta' and b.id <> a.id and b.wine_name ilike '%' || 'Cole' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Sottimano' and a.wine_name = 'Cottà' and exists (select 1 from public.wines_catalog b where b.producer = 'Sottimano' and b.id <> a.id and b.wine_name ilike '%' || 'Cottà' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Sottimano' and a.wine_name = 'Currà' and exists (select 1 from public.wines_catalog b where b.producer = 'Sottimano' and b.id <> a.id and b.wine_name ilike '%' || 'Currà' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Sottimano' and a.wine_name = 'Fausoni' and exists (select 1 from public.wines_catalog b where b.producer = 'Sottimano' and b.id <> a.id and b.wine_name ilike '%' || 'Fausoni' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Sottimano' and a.wine_name = 'Pajorè' and exists (select 1 from public.wines_catalog b where b.producer = 'Sottimano' and b.id <> a.id and b.wine_name ilike '%' || 'Pajorè' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Sottimano' and a.wine_name = 'Payore' and exists (select 1 from public.wines_catalog b where b.producer = 'Sottimano' and b.id <> a.id and b.wine_name ilike '%' || 'Payore' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Cascina delle Rose' and a.wine_name = 'Rio Sordo' and exists (select 1 from public.wines_catalog b where b.producer = 'Cascina delle Rose' and b.id <> a.id and b.wine_name ilike '%' || 'Rio Sordo' and length(b.wine_name) > length(a.wine_name));
delete from public.wines_catalog a where a.producer = 'Cascina delle Rose' and a.wine_name = 'Tre Stelle' and exists (select 1 from public.wines_catalog b where b.producer = 'Cascina delle Rose' and b.id <> a.id and b.wine_name ilike '%' || 'Tre Stelle' and length(b.wine_name) > length(a.wine_name));
update public.wines_catalog set verification_status = 'implausible', verification_notes = 'Not in the producer''s range per round-13 research 2026-12-09' where (producer, coalesce(wine_name,'')) in (('Domaine Montirius', 'Gigondas Garigue'), ('Domaine Garon', 'Côte-Rôtie Filine'), ('Bernard Faurie', 'Hermitage Le Méal'), ('Domaine Gangloff', 'Moutonnes'), ('Domaine de la Vieille Julienne', 'Les Hautes Brusquières')) and verification_status <> 'verified';
create temp table _m(src text, dst text);
insert into _m values ('Agrapart et Fils', 'Agrapart & Fils'),
  ('Pascal Agrapart', 'Agrapart & Fils'),
  ('Champagne Barnaut', 'Barnaut'),
  ('Benoit Lahaye', 'Benoît Lahaye'),
  ('Champagne Benoît Lahaye', 'Benoît Lahaye'),
  ('Champagne Chartogne-Taillet', 'Chartogne-Taillet'),
  ('Champagne Drappier', 'Drappier'),
  ('Fleury', 'Fleury Père et Fils'),
  ('Fleury Père & Fils', 'Fleury Père et Fils'),
  ('Champagne Fleury', 'Fleury Père et Fils'),
  ('Champagne Georges Laval', 'Georges Laval'),
  ('Champagne Laherte Frères', 'Laherte Frères'),
  ('Champagne Marguet', 'Marguet'),
  ('Champagne Vilmart & Cie', 'Vilmart & Cie'),
  ('Vilmart et Cie', 'Vilmart & Cie'),
  ('Pierre Peters', 'Pierre Péters'),
  ('Vergnon', 'Jean-Louis Vergnon'),
  ('Jérôme Prévost / La Closerie', 'Jérôme Prévost'),
  ('Château Grillet', 'Château-Grillet'),
  ('André Perret', 'Domaine André Perret'),
  ('Bernard Levet', 'Domaine Levet'),
  ('Yves Gangloff', 'Domaine Gangloff'),
  ('Jean-Louis Chave', 'Domaine Jean-Louis Chave'),
  ('Burlotto', 'Comm. G.B. Burlotto'),
  ('G.B. Burlotto', 'Comm. G.B. Burlotto'),
  ('Rocche dei Manzoni', 'Podere Rocche dei Manzoni'),
  ('Rocche del Manzoni', 'Podere Rocche dei Manzoni'),
  ('Antichi Vigneti di Cantalupo', 'Cantalupo'),
  ('Giovanni Cantalupo', 'Cantalupo'),
  ('Marchese di Gresy', 'Marchesi di Grésy'),
  ('Tenute Cisa Asinari dei Marchesi di Grésy', 'Tenuta Cisa Asinari dei Marchesi di Grésy'),
  ('Rivella Serafino', 'Serafino Rivella');
do $$
declare m record; r record; k text; other record;
begin
  for m in select * from _m loop
    for r in select * from public.wines_catalog where producer = m.src loop
      k := public._catalog_merge_key(m.dst, r.wine_name);
      select id, verification_status into other from public.wines_catalog where search_key = k and id <> r.id;
      if found then
        if r.verification_status = 'verified' and other.verification_status is distinct from 'verified' then
          delete from public.wines_catalog where id = other.id;
          update public.wines_catalog set producer = m.dst, display = trim(m.dst || ' ' || coalesce(wine_name, '')) where id = r.id;
        else
          delete from public.wines_catalog where id = r.id;
        end if;
      else
        update public.wines_catalog set producer = m.dst, display = trim(m.dst || ' ' || coalesce(wine_name, '')) where id = r.id;
      end if;
    end loop;
  end loop;
end $$;
select (select n from _before) - (select count(*) from public.wines_catalog) as removed, (select count(*) from public.wines_catalog where producer in (select src from _m)) as left_unmerged;
