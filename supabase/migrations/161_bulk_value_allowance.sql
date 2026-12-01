-- 161: Bulk value updates (Recalculate, Auto Update All, Refresh in currency,
-- the Cellar List's "View and update") share Vinster's Wine-Searcher allowance
-- of 500 calls a day with scans, wine cards and Cellar Passes. Like a Cellar
-- Pass (migration 160), a bulk update starts no new wines once 300 calls have
-- been used in the last 24 hours, so scans and wine cards always come first.
--
-- Returns how many more wines a bulk update may start now (0 = none today).

create or replace function public.bulk_value_allowance()
returns int
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  ws_calls int;
begin
  if auth.uid() is null then
    return 0;
  end if;
  select count(*) into ws_calls from public.function_call_log
   where function_name = 'wine-searcher-api' and called_at > now() - interval '24 hours';
  return greatest(0, 300 - ws_calls);
end;
$$;

revoke all on function public.bulk_value_allowance() from public, anon;
grant execute on function public.bulk_value_allowance() to authenticated;
