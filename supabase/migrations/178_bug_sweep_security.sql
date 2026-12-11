-- Owner bug sweep 2026-12-11 — security tidy-ups. No destructive statements.

-- (a) shared-files is a PUBLIC bucket (mig 157) with no type or size limit, so
-- any signed-in member could host anything under their folder. The app only
-- ever uploads PDFs there (src/api/sharedFiles.ts: recipe pairings and cellar
-- lists). 20 MB leaves room for a very large cellar-list PDF.
update storage.buckets
   set allowed_mime_types = array['application/pdf'],
       file_size_limit = 20971520
 where id = 'shared-files';

-- (b) Race-safe usage limit. Two parallel calls could both count N-1 and both
-- insert, overshooting the limit. An advisory lock per (user, function) for the
-- length of the transaction serialises the count + insert. Body otherwise
-- unchanged from mig 031; signature and grants (mig 159) kept identical.
create or replace function public.check_and_log_function_call(
  p_user_id uuid,
  p_function_name text,
  p_hourly_limit int default 30,
  p_daily_limit int default 100
) returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  hourly_count int;
  daily_count int;
begin
  perform pg_advisory_xact_lock(hashtext(p_user_id::text || p_function_name));

  select count(*) into hourly_count
    from function_call_log
    where user_id = p_user_id
      and function_name = p_function_name
      and called_at > now() - interval '1 hour';
  if hourly_count >= p_hourly_limit then
    return false;
  end if;

  select count(*) into daily_count
    from function_call_log
    where user_id = p_user_id
      and function_name = p_function_name
      and called_at > now() - interval '1 day';
  if daily_count >= p_daily_limit then
    return false;
  end if;

  insert into function_call_log (user_id, function_name)
  values (p_user_id, p_function_name);

  return true;
end;
$$;

revoke execute on function public.check_and_log_function_call(uuid, text, int, int) from public, anon, authenticated;
grant execute on function public.check_and_log_function_call(uuid, text, int, int) to service_role;

-- (c) partner_record_receipt: the value comes from the member's device, so a
-- doctored receipt could claim up to 999,999 per order in the investor report.
-- Clamp it to 5,000 per receipt line. The date rule (on/after the tap, a day's
-- grace, within 60 days, not in the future) is unchanged from mig 163, as are
-- the signature and grants.
create or replace function public.partner_record_receipt(
  p_referral uuid, p_value numeric, p_currency text, p_bottles int,
  p_wine text, p_receipt_merchant text, p_ordered_on date
)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  r public.merchant_referrals%rowtype;
  on_day date := coalesce(p_ordered_on, current_date);
begin
  if auth.uid() is null then
    return false;
  end if;
  select * into r from public.merchant_referrals where id = p_referral and user_id = auth.uid();
  if not found then
    return false;
  end if;
  if on_day < r.created_at::date - 1 or on_day > r.created_at::date + 60 or on_day > current_date + 1 then
    return false;
  end if;
  insert into public.merchant_conversions
    (merchant_id, referral_id, ref_code, source, order_ref, order_value, currency, bottles, wine, receipt_merchant, user_id, ordered_at)
  values
    (r.merchant_id, r.id, r.ref_code, 'receipt', 'receipt:' || r.id::text || ':' || on_day::text,
     case when p_value > 0 then least(round(p_value, 2), 5000) end,
     upper(coalesce(nullif(p_currency, ''), 'GBP')),
     case when p_bottles between 1 and 10000 then p_bottles end,
     left(p_wine, 300), left(p_receipt_merchant, 200), auth.uid(), on_day::timestamptz)
  on conflict (merchant_id, source, order_ref) do nothing;
  return true;
end;
$$;

revoke all on function public.partner_record_receipt(uuid, numeric, text, int, text, text, date) from public, anon;
grant execute on function public.partner_record_receipt(uuid, numeric, text, int, text, text, date) to authenticated;
