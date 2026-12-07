-- Cellar Pass: a Pass can only give back wines from its own latest claim
-- (2026-12-07 sweep). cellar_pass_release used to subtract whatever number it
-- was sent, so someone calling the database directly (not through the app)
-- could keep "giving back" wines they had used and reset the 40-a-day, shared
-- 100-a-day and approved-number limits. Now each claim records how many it
-- granted, and a release can return at most that many, within an hour.

alter table public.cellar_pass_requests
  add column if not exists last_claim_at   timestamptz,
  add column if not exists last_claim_left integer not null default 0;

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
           wines_done = wines_done + granted,
           -- What this claim may later give back (see cellar_pass_release).
           last_claim_at = now(),
           last_claim_left = granted
     where id = p_pass;
    return granted;
  end;
  $function$;

create or replace function public.cellar_pass_release(p_pass uuid, p_unused integer)
 returns void
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
  declare
    today date := (now() at time zone 'utc')::date;
    r     public.cellar_pass_requests%rowtype;
    n     int;
  begin
    perform pg_advisory_xact_lock(hashtext('cellar_pass_claim'));
    select * into r from public.cellar_pass_requests
     where id = p_pass and user_id = auth.uid()
     for update;
    if not found then return; end if;
    -- Only wines from the latest claim, only within the hour after it.
    if r.last_claim_at is null or r.last_claim_at < now() - interval '1 hour' then return; end if;
    n := least(greatest(0, coalesce(p_unused, 0)), coalesce(r.last_claim_left, 0));
    if n = 0 then return; end if;
    update public.cellar_pass_requests
       set wines_done = greatest(0, wines_done - n),
           day_count  = case when day_date = today then greatest(0, day_count - n) else day_count end,
           last_claim_left = last_claim_left - n
     where id = p_pass;
  end;
  $function$;

revoke all on function public.cellar_pass_claim(uuid, integer) from public, anon;
grant execute on function public.cellar_pass_claim(uuid, integer) to authenticated;
revoke all on function public.cellar_pass_release(uuid, integer) from public, anon;
grant execute on function public.cellar_pass_release(uuid, integer) to authenticated;
