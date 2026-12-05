-- 163: Vinster Partner sales recorded without relying on the merchant's report.
--
-- Two independent records of a sale made through a Vinster referral:
--   'tracked'  the merchant's own website tells Vinster at checkout (a small
--              script or a Shopify custom pixel sends the order number, value
--              and Vinster's referral code to the partner-conversion function)
--   'receipt'  a member scans the merchant's receipt into their cellar and it
--              matches a Buy tap they made shortly before
-- Monthly statements compare both with what the merchant reports.

-- Each partner's key for sending tracked sales (owner-only: not granted to
-- the app). Given to the merchant with the tracking code.
alter table merchant_partners
  add column if not exists tracking_key text unique
  default replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
update merchant_partners
   set tracking_key = replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '')
 where tracking_key is null;

create table if not exists merchant_conversions (
  id uuid primary key default gen_random_uuid(),
  merchant_id uuid not null references merchant_partners (id) on delete cascade,
  referral_id uuid references merchant_referrals (id) on delete set null,
  ref_code text,
  source text not null check (source in ('tracked', 'receipt')),
  order_ref text not null,                 -- merchant's order number, or a receipt key
  order_value numeric(12,2),
  currency text not null default 'GBP',
  bottles int,
  wine text,                               -- receipt: the wine matched
  receipt_merchant text,                   -- receipt: the shop name as printed
  user_id uuid references auth.users (id) on delete set null,
  ordered_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (merchant_id, source, order_ref)
);

create index if not exists merchant_conversions_month_idx on merchant_conversions (merchant_id, ordered_at);

alter table merchant_conversions enable row level security;
revoke all on merchant_conversions from anon, authenticated;

-- Statements: the two independent figures beside the merchant's report.
alter table merchant_statements
  add column if not exists tracked_orders int,
  add column if not exists tracked_sales numeric(12,2),
  add column if not exists receipt_orders int,
  add column if not exists receipt_sales numeric(12,2);

-- ---- Receipt matching (called by the app after a receipt is added) --------

-- The member's own Buy taps in the last 60 days, to match a receipt against.
create or replace function public.my_partner_referrals()
returns table (referral_id uuid, merchant_name text, producer text, wine_name text, vintage text, bottle_size_ml int, tapped_at timestamptz)
language sql
stable
security definer
set search_path = public
as $$
  select r.id, m.name, r.producer, r.wine_name, r.vintage, r.bottle_size_ml, r.created_at
    from public.merchant_referrals r
    join public.merchant_partners m on m.id = r.merchant_id
   where r.user_id = auth.uid()
     and r.created_at > now() - interval '60 days'
   order by r.created_at desc
   limit 200;
$$;

revoke all on function public.my_partner_referrals() from public, anon;
grant execute on function public.my_partner_referrals() to authenticated;

-- Record a receipt line the app matched to one of the member's Buy taps. The
-- receipt must be dated on or after the tap (a day's grace) and within 60 days.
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
     case when p_value > 0 and p_value < 1000000 then round(p_value, 2) end,
     upper(coalesce(nullif(p_currency, ''), 'GBP')),
     case when p_bottles between 1 and 10000 then p_bottles end,
     left(p_wine, 300), left(p_receipt_merchant, 200), auth.uid(), on_day::timestamptz)
  on conflict (merchant_id, source, order_ref) do nothing;
  return true;
end;
$$;

revoke all on function public.partner_record_receipt(uuid, numeric, text, int, text, text, date) from public, anon;
grant execute on function public.partner_record_receipt(uuid, numeric, text, int, text, text, date) to authenticated;
