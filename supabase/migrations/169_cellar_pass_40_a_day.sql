-- Cellar Pass: each Pass fills at most 40 wines a day (owner, 2026-12-07),
-- inside the existing shared cap of 100 a day across every Pass. Matches the
-- per-account lookup limit, so a Pass never runs into it on its own. The app
-- shows each Pass's approved number, how many are used and how many are left,
-- and today's 40.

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
      -- Each Pass: at most 40 wines a day (owner, 2026-12-07).
      40 - case when r.day_date = today then coalesce(r.day_count, 0) else 0 end,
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
