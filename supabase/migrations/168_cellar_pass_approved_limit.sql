-- Cellar Pass: never fill more wines than the Pass was approved for, and give
-- back wines that were claimed but never started (Stop, leaving the screen, the
-- app going to the background) so they don't count against the Pass or the
-- shared daily allowance.
--
-- wine_count = the wines the Pass was approved for (the imported wines missing
-- intel when it was requested). wines_done = wines claimed so far, net of any
-- given back.

create or replace function public.cellar_pass_claim(p_pass uuid, p_wanted integer)
 returns integer
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
  declare
    r          public.cellar_pass_requests%rowtype;
    today      date := (now() at time zone 'utc')::date;
    all_today  int;
    ws_calls   int;
    granted    int;
  begin
    -- One claim at a time across all Passes, so two phones can't both take the last wines.
    perform pg_advisory_xact_lock(hashtext('cellar_pass_claim'));
    select * into r from public.cellar_pass_requests
     where id = p_pass and user_id = auth.uid() and status = 'approved'
       and terms_accepted_at is not null
     for update;
    if not found then
      return 0;
    end if;
    select count(*) into ws_calls from public.function_call_log
     where function_name = 'wine-searcher-api' and called_at > now() - interval '24 hours';
    if ws_calls >= 300 then
      return 0;
    end if;
    select coalesce(sum(day_count), 0) into all_today from public.cellar_pass_requests
     where day_date = today;
    granted := greatest(0, least(
      coalesce(p_wanted, 0),
      25,
      100 - all_today,
      coalesce(r.wine_count, 0) - coalesce(r.wines_done, 0)   -- the approved number
    ));
    update public.cellar_pass_requests
       set day_count = case when day_date = today then day_count else 0 end + granted,
           day_date = today,
           wines_done = wines_done + granted
     where id = p_pass;
    return granted;
  end;
  $function$;

-- Give back claimed wines that were never started.
create or replace function public.cellar_pass_release(p_pass uuid, p_unused integer)
 returns void
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
  declare
    today date := (now() at time zone 'utc')::date;
    n     int := greatest(0, coalesce(p_unused, 0));
  begin
    if n = 0 then return; end if;
    perform pg_advisory_xact_lock(hashtext('cellar_pass_claim'));
    update public.cellar_pass_requests
       set wines_done = greatest(0, wines_done - n),
           day_count  = case when day_date = today then greatest(0, day_count - n) else day_count end
     where id = p_pass and user_id = auth.uid();
  end;
  $function$;

revoke all on function public.cellar_pass_release(uuid, integer) from public, anon;
grant execute on function public.cellar_pass_release(uuid, integer) to authenticated;
