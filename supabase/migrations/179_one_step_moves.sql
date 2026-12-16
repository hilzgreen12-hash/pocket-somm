-- One-step bottle moves (owner request 2026-12-16: moves took ~12 round trips,
-- 8–10s on a phone). Each function does in ONE transaction exactly what the app
-- does today step by step (src/api/placements.ts moveBottlesToLocation,
-- src/services/moveBottles.ts releaseHomeBottles / loosenBottlesFor), in the
-- same order, so the existing triggers (rack mirror, mig-107 trim, cellar
-- activity) fire exactly as they do now.
--
-- PURELY ADDITIVE: no table, column, trigger, policy or existing function is
-- changed. Builds that don't call these keep working unchanged. SECURITY
-- INVOKER (like move_rack_slot, mig 138): every read and write still passes the
-- caller's row-level security, plus an explicit edit check up front.

-- Remove up to p_by bottles from one placement row; delete it when emptied.
create or replace function public._mv_decrement_placement(p_id uuid, p_by int)
returns int language plpgsql set search_path = public as $$
declare v_held int; v_removed int;
begin
  select quantity into v_held from cellar_placements where id = p_id for update;
  v_removed := least(coalesce(v_held, 0), greatest(0, p_by));
  if v_removed = 0 then return 0; end if;
  if v_held > v_removed then
    update cellar_placements set quantity = v_held - v_removed where id = p_id;
  else
    delete from cellar_placements where id = p_id;
  end if;
  if not found then raise exception 'move_refused'; end if;
  return v_removed;
end $$;

-- Free up to p_n of a wine's rack/fridge slots (one rack when p_rack is given),
-- the preferred slot first, then bottom-right first (= removeSlotsForWine).
create or replace function public._mv_remove_slots(p_wine uuid, p_n int, p_rack uuid default null, p_row int default null, p_col int default null)
returns int language plpgsql set search_path = public as $$
declare v_freed int := 0; r record;
begin
  if p_n <= 0 then return 0; end if;
  for r in select id from rack_slots
     where cellar_wine_id = p_wine and (p_rack is null or rack_id = p_rack)
     order by coalesce(p_rack is not null and row_index = p_row and col_index = p_col, false) desc,
              row_index desc, col_index desc
     limit p_n for update loop
    delete from rack_slots where id = r.id and cellar_wine_id = p_wine;
    if found then v_freed := v_freed + 1; end if;
  end loop;
  return v_freed;
end $$;

-- Free up to p_n bottles from ONE unit (= releaseFromUnit).
create or replace function public._mv_release_from_unit(p_wine uuid, p_kind text, p_id uuid, p_n int, p_row int default null, p_col int default null)
returns int language plpgsql set search_path = public as $$
declare v_freed int := 0; r record;
begin
  if p_n <= 0 or p_id is null or p_kind is null then return 0; end if;
  if p_kind = 'rack' then return _mv_remove_slots(p_wine, p_n, p_id, p_row, p_col); end if;
  for r in select p.id, p.quantity from cellar_placements p
     where p.cellar_wine_id = p_wine
       and ((p_kind = 'location' and p.kind = 'location' and p.storage_location_id = p_id)
         or (p_kind = 'bin' and p.kind = 'bin' and p.bin_cell_id in (select c.id from bin_cells c where c.bin_id = p_id)))
     order by p.id loop
    exit when v_freed >= p_n;
    v_freed := v_freed + _mv_decrement_placement(r.id, least(p_n - v_freed, r.quantity));
  end loop;
  return v_freed;
end $$;

-- Add bottles to an alt cellar, merging into the wine's placement there
-- (= addLocationPlacement; a top-up moves it to the top of the list).
create or replace function public._mv_add_location(p_wine uuid, p_loc uuid, p_case uuid, p_n int)
returns void language plpgsql set search_path = public as $$
declare v_id uuid;
begin
  select id into v_id from cellar_placements
   where cellar_wine_id = p_wine and kind = 'location' and storage_location_id = p_loc
     and case_id is not distinct from p_case
   limit 1 for update;
  if v_id is not null then
    update cellar_placements set quantity = quantity + p_n, created_at = now() where id = v_id;
  else
    insert into cellar_placements (cellar_wine_id, kind, quantity, storage_location_id, case_id)
    values (p_wine, 'location', p_n, p_loc, p_case);
  end if;
end $$;

-- Add bottles to a bin cell, merging (= addBinPlacement).
create or replace function public._mv_add_bin(p_wine uuid, p_cell uuid, p_n int)
returns void language plpgsql set search_path = public as $$
declare v_id uuid;
begin
  select id into v_id from cellar_placements
   where cellar_wine_id = p_wine and kind = 'bin' and bin_cell_id = p_cell limit 1 for update;
  if v_id is not null then
    update cellar_placements set quantity = quantity + p_n where id = v_id;
  else
    insert into cellar_placements (cellar_wine_id, kind, quantity, bin_cell_id) values (p_wine, 'bin', p_n, p_cell);
  end if;
end $$;

-- A line carries history that deleting it would lose (= wineRowHasHistory).
create or replace function public._mv_has_history(p_wine uuid)
returns boolean language plpgsql set search_path = public as $$
declare w cellar_wines;
begin
  select * into w from cellar_wines where id = p_wine;
  if w.id is null then return false; end if;
  return nullif(btrim(coalesce(w.user_notes, '')), '') is not null
      or nullif(btrim(coalesce(w.review_note, '')), '') is not null
      or w.review_score is not null
      or nullif(btrim(coalesce(w.review_location, '')), '') is not null
      or w.review_date is not null
      or nullif(btrim(coalesce(w.cellar_note, '')), '') is not null
      or coalesce(jsonb_array_length(case when jsonb_typeof(to_jsonb(w.review_entries)) = 'array' then to_jsonb(w.review_entries) end), 0) > 0
      or exists (select 1 from cellar_wine_removals where cellar_wine_id = p_wine)
      or exists (select 1 from custom_filter_wines where cellar_wine_id = p_wine)
      or exists (select 1 from community_posts where cellar_wine_id = p_wine);
end $$;

-- Fold line p_from INTO p_into (= absorbWineRow).
create or replace function public._mv_absorb(p_into uuid, p_from uuid)
returns void language plpgsql set search_path = public as $$
declare r record;
begin
  update cellar_wines set quantity = coalesce(quantity, 0) + coalesce((select quantity from cellar_wines where id = p_from), 0)
   where id = p_into;
  update rack_slots set cellar_wine_id = p_into where cellar_wine_id = p_from;
  for r in select * from cellar_placements where cellar_wine_id = p_from and kind in ('bin', 'location') order by id loop
    if r.kind = 'bin' and r.bin_cell_id is not null then perform _mv_add_bin(p_into, r.bin_cell_id, r.quantity);
    elsif r.kind = 'location' and r.storage_location_id is not null then perform _mv_add_location(p_into, r.storage_location_id, r.case_id, r.quantity);
    else continue;
    end if;
    delete from cellar_placements where id = r.id;
  end loop;
  delete from cellar_wines where id = p_from;
  if not found then raise exception 'move_refused'; end if;
end $$;

-- Common guard: the wine exists, is live, and the caller may edit its cellar.
create or replace function public._mv_wine(p_wine uuid)
returns cellar_wines language plpgsql set search_path = public as $$
declare w cellar_wines;
begin
  select * into w from cellar_wines where id = p_wine for update;
  if w.id is null then raise exception 'move_wine_missing'; end if;
  if not cellar_can_edit(w.user_id) then raise exception 'cellar_view_only'; end if;
  if w.archived_at is not null then raise exception 'move_wine_archived'; end if;
  return w;
end $$;

-- ---------------------------------------------------------------------------
-- Move p_count bottles into an alt cellar (= moveBottlesToLocation). Returns the
-- cellar line the bottles landed on.
create or replace function public.move_bottles_to_location(
  p_wine uuid, p_dest uuid, p_count int, p_from_kind text default null, p_from_id uuid default null
) returns uuid language plpgsql set search_path = public as $$
declare
  w cellar_wines; v_qty int; v_n int; v_loose int; v_to_free int; v_twin uuid; r record;
begin
  w := _mv_wine(p_wine);
  if not exists (select 1 from storage_locations where id = p_dest and user_id = w.user_id) then
    raise exception 'move_dest_missing';
  end if;
  v_qty := coalesce(w.quantity, 1);
  v_n := greatest(1, least(p_count, v_qty));
  v_loose := greatest(0, v_qty - coalesce((select sum(quantity) from cellar_placements where cellar_wine_id = p_wine), 0));

  -- 1. Free n bottles: the starting unit, loose ones, rack slots, bins, other
  --    home alt cellars, external cellars last. Never the destination.
  v_to_free := v_n;
  if p_from_kind is not null and not (p_from_kind = 'location' and p_from_id = p_dest) then
    v_to_free := v_to_free - _mv_release_from_unit(p_wine, p_from_kind, p_from_id, v_to_free);
  end if;
  v_to_free := v_to_free - least(v_to_free, v_loose);
  if v_to_free > 0 then v_to_free := v_to_free - _mv_remove_slots(p_wine, v_to_free); end if;
  if v_to_free > 0 then
    for r in select p.id, p.quantity,
                    case when p.kind = 'bin' then 0
                         when coalesce(l.is_external, false) then 2 else 1 end as grp
               from cellar_placements p left join storage_locations l on l.id = p.storage_location_id
              where p.cellar_wine_id = p_wine
                and (p.kind = 'bin' or (p.kind = 'location' and p.storage_location_id <> p_dest))
              order by grp, p.id loop
      exit when v_to_free <= 0;
      v_to_free := v_to_free - _mv_decrement_placement(r.id, least(v_to_free, r.quantity));
    end loop;
  end if;

  -- 2. Join this wine's existing line in the destination, if there is one.
  select cw.id into v_twin
    from cellar_placements p join cellar_wines cw on cw.id = p.cellar_wine_id
   where p.storage_location_id = p_dest and p.kind = 'location'
     and cw.id <> w.id and cw.archived_at is null
     and coalesce(cw.producer, '') = coalesce(w.producer, '')
     and coalesce(cw.wine_name, '') = coalesce(w.wine_name, '')
     and cw.vintage is not distinct from w.vintage
     and coalesce(cw.bottle_size_ml, 750) = coalesce(w.bottle_size_ml, 750)
   order by p.created_at desc, p.id
   limit 1;

  if v_twin is null then
    perform _mv_add_location(w.id, p_dest, null, v_n);
    return w.id;
  end if;

  if v_qty - v_n > 0 then
    perform _mv_add_location(v_twin, p_dest, null, v_n);
    update cellar_wines set quantity = coalesce(quantity, 0) + v_n where id = v_twin;
    update cellar_wines set quantity = v_qty - v_n where id = w.id;
    return v_twin;
  end if;

  if not _mv_has_history(w.id) then
    perform _mv_add_location(v_twin, p_dest, null, v_n);
    update cellar_wines set quantity = coalesce(quantity, 0) + v_n where id = v_twin;
    delete from cellar_wines where id = w.id;
    return v_twin;
  end if;
  perform _mv_add_location(w.id, p_dest, null, v_n);
  if not _mv_has_history(v_twin) then perform _mv_absorb(w.id, v_twin); end if;
  return w.id;
end $$;

-- Free n HOME bottles (never external) — to the Full Cellar List
-- (= releaseHomeBottles, plus clearing the awaiting flag when all moved).
create or replace function public.release_home_bottles(
  p_wine uuid, p_count int, p_from_kind text default null, p_from_id uuid default null
) returns int language plpgsql set search_path = public as $$
declare w cellar_wines; v_freed int := 0; r record;
begin
  w := _mv_wine(p_wine);
  if p_count <= 0 then return 0; end if;
  if p_from_kind is not null and not (p_from_kind = 'location'
       and exists (select 1 from storage_locations where id = p_from_id and is_external)) then
    v_freed := _mv_release_from_unit(p_wine, p_from_kind, p_from_id, p_count);
  end if;
  if v_freed < p_count then v_freed := v_freed + _mv_remove_slots(p_wine, p_count - v_freed); end if;
  if v_freed < p_count then
    for r in select p.id, p.quantity from cellar_placements p left join storage_locations l on l.id = p.storage_location_id
              where p.cellar_wine_id = p_wine
                and (p.kind = 'bin' or (p.kind = 'location' and not coalesce(l.is_external, false)))
              order by p.id loop
      exit when v_freed >= p_count;
      v_freed := v_freed + _mv_decrement_placement(r.id, least(p_count - v_freed, r.quantity));
    end loop;
  end if;
  if p_count >= coalesce(w.quantity, 0) then
    update cellar_wines set awaiting_placement = false, awaiting_placement_unit_id = null where id = p_wine;
  end if;
  return v_freed;
end $$;

-- Get n bottles loose for a rack, fridge or bin (= loosenBottlesFor), then flag
-- them awaiting placement there. Returns how many are ready.
create or replace function public.loosen_bottles_for(
  p_wine uuid, p_count int, p_dest_kind text, p_dest_id uuid
) returns int language plpgsql set search_path = public as $$
declare w cellar_wines; v_loose int; v_need int; v_rack uuid; r record;
begin
  w := _mv_wine(p_wine);
  if p_dest_kind not in ('rack', 'bin') or p_dest_id is null then raise exception 'move_dest_missing'; end if;
  if not exists (select 1 from wine_racks where id = p_dest_id and user_id = w.user_id) then
    raise exception 'move_dest_missing';
  end if;
  v_loose := greatest(0, coalesce(w.quantity, 0) - coalesce((select sum(quantity) from cellar_placements where cellar_wine_id = p_wine), 0));
  v_need := p_count - v_loose;
  if v_need > 0 then
    for v_rack in select p.rack_id from cellar_placements p
                   where p.cellar_wine_id = p_wine and p.kind = 'rack' and p.rack_id is not null
                     and not (p_dest_kind = 'rack' and p.rack_id = p_dest_id)
                   group by p.rack_id order by min(p.id::text) loop
      exit when v_need <= 0;
      v_need := v_need - _mv_remove_slots(p_wine, v_need, v_rack);
    end loop;
  end if;
  if v_need > 0 then
    for r in select p.id, p.quantity from cellar_placements p left join storage_locations l on l.id = p.storage_location_id
              where p.cellar_wine_id = p_wine
                and ((p.kind = 'bin' and not (p_dest_kind = 'bin'
                        and p.bin_cell_id in (select c.id from bin_cells c where c.bin_id = p_dest_id)))
                  or (p.kind = 'location' and not coalesce(l.is_external, false)))
              order by p.id loop
      exit when v_need <= 0;
      v_need := v_need - _mv_decrement_placement(r.id, least(v_need, r.quantity));
    end loop;
  end if;
  update cellar_wines set awaiting_placement = true, awaiting_placement_unit_id = p_dest_id where id = p_wine;
  return p_count - greatest(0, v_need);
end $$;

-- Signed-in members only. The helper steps run as the caller (security
-- invoker), so they need the same grant — row-level security still limits them
-- to cellars the caller may edit.
do $$
declare f text;
begin
  foreach f in array array[
    'public._mv_decrement_placement(uuid, int)', 'public._mv_remove_slots(uuid, int, uuid, int, int)',
    'public._mv_release_from_unit(uuid, text, uuid, int, int, int)', 'public._mv_add_location(uuid, uuid, uuid, int)',
    'public._mv_add_bin(uuid, uuid, int)', 'public._mv_has_history(uuid)', 'public._mv_absorb(uuid, uuid)',
    'public._mv_wine(uuid)', 'public.move_bottles_to_location(uuid, uuid, int, text, uuid)',
    'public.release_home_bottles(uuid, int, text, uuid)', 'public.loosen_bottles_for(uuid, int, text, uuid)'
  ] loop
    execute format('revoke all on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated', f);
  end loop;
end $$;
