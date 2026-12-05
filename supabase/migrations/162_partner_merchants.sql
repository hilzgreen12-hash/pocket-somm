-- 162: Vinster Partner merchants (UK).
--
-- Merchants sign Vinster's own partner agreement and send their stock list.
-- A wine card shows "Buy from a Vinster Partner" when a partner stocks that
-- wine. Each tap through is a referral with its own code, added to the
-- merchant's product link; the merchant reports the sales made with Vinster's
-- code each month and pays Vinster its commission. The merchant is the seller:
-- price, stock, delivery and customer service are theirs.
--
-- Owner-only (no app access): commission rates, contact details, referral
-- logs of other people, monthly statements.

-- ---- Partners ------------------------------------------------------------

create table if not exists merchant_partners (
  id uuid primary key default gen_random_uuid(),
  name text not null,                       -- as shown in the app
  website text,
  country_code text not null default 'GB',
  status text not null default 'draft' check (status in ('draft', 'active', 'paused', 'ended')),
  -- Shown in the app beside the offer, e.g. "Free UK delivery over £150".
  delivery_note text,
  -- Optional code the user enters at checkout, so the merchant can see the
  -- sale came from Vinster (the most reliable record for commission).
  checkout_code text,
  -- Owner-only from here down.
  contact_name text,
  contact_email text,
  commission_pct numeric(5,2),              -- of the sale value, ex delivery
  agreement_signed_at timestamptz,
  notes text,
  created_at timestamptz not null default now()
);

alter table merchant_partners enable row level security;
revoke all on merchant_partners from anon, authenticated;
grant select (id, name, website, country_code, status, delivery_note, checkout_code) on merchant_partners to authenticated;
drop policy if exists "Signed-in users see active partners" on merchant_partners;
create policy "Signed-in users see active partners" on merchant_partners
  for select to authenticated using (status = 'active');

-- ---- Stock ---------------------------------------------------------------
-- One row per wine, vintage and bottle size a partner sells. `tokens` are the
-- name's significant words (see src/utils/docWineMatch.ts), written by the
-- stock import, so the app can find likely rows and then check them.

create table if not exists merchant_stock (
  id uuid primary key default gen_random_uuid(),
  merchant_id uuid not null references merchant_partners (id) on delete cascade,
  producer text,
  wine_name text not null,
  vintage text,                             -- '2016', or 'NV'
  bottle_size_ml int not null default 750,
  price numeric(10,2),                      -- per bottle, inc VAT
  currency text not null default 'GBP',
  product_url text not null,
  tokens text[] not null default '{}',
  in_stock boolean not null default true,
  updated_at timestamptz not null default now()
);

create index if not exists merchant_stock_lookup_idx on merchant_stock (vintage, bottle_size_ml);
create index if not exists merchant_stock_tokens_idx on merchant_stock using gin (tokens);
create index if not exists merchant_stock_merchant_idx on merchant_stock (merchant_id);

alter table merchant_stock enable row level security;
revoke all on merchant_stock from anon, authenticated;
grant select on merchant_stock to authenticated;
drop policy if exists "Signed-in users see active partners' stock" on merchant_stock;
create policy "Signed-in users see active partners' stock" on merchant_stock
  for select to authenticated
  using (in_stock and exists (select 1 from merchant_partners m where m.id = merchant_id and m.status = 'active'));

-- ---- Referrals -----------------------------------------------------------
-- Every tap through to a partner. The code travels on the link
-- (vinster_ref=…) and in the merchant's statement.

create table if not exists merchant_referrals (
  id uuid primary key default gen_random_uuid(),
  ref_code text not null unique,
  merchant_id uuid not null references merchant_partners (id) on delete cascade,
  stock_id uuid references merchant_stock (id) on delete set null,
  user_id uuid references auth.users (id) on delete set null,
  source text not null,                     -- 'wine-card' | 'intel-card'
  producer text,
  wine_name text,
  vintage text,
  bottle_size_ml int,
  price numeric(10,2),
  created_at timestamptz not null default now()
);

create index if not exists merchant_referrals_merchant_month_idx on merchant_referrals (merchant_id, created_at);

alter table merchant_referrals enable row level security;
revoke all on merchant_referrals from anon, authenticated;

-- A tap: record the referral and return the link to open, with Vinster's
-- tracking added. Null when the stock row isn't live any more.
create or replace function public.partner_referral(p_stock uuid, p_source text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  st   public.merchant_stock%rowtype;
  code text;
  url  text;
begin
  if auth.uid() is null then
    return null;
  end if;
  select s.* into st from public.merchant_stock s
    join public.merchant_partners m on m.id = s.merchant_id
   where s.id = p_stock and s.in_stock and m.status = 'active';
  if not found then
    return null;
  end if;
  code := 'VIN-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10));
  insert into public.merchant_referrals (ref_code, merchant_id, stock_id, user_id, source, producer, wine_name, vintage, bottle_size_ml, price)
  values (code, st.merchant_id, st.id, auth.uid(), coalesce(nullif(p_source, ''), 'wine-card'), st.producer, st.wine_name, st.vintage, st.bottle_size_ml, st.price);
  url := st.product_url
      || case when position('?' in st.product_url) > 0 then '&' else '?' end
      || 'utm_source=vinster&utm_medium=referral&utm_campaign=vinster-partner&vinster_ref=' || code;
  return url;
end;
$$;

revoke all on function public.partner_referral(uuid, text) from public, anon;
grant execute on function public.partner_referral(uuid, text) to authenticated;

-- ---- Monthly statements (owner) ------------------------------------------
-- One per partner per month: Vinster's tap count, then the sales the merchant
-- reports against Vinster's codes, and the commission due.

create table if not exists merchant_statements (
  id uuid primary key default gen_random_uuid(),
  merchant_id uuid not null references merchant_partners (id) on delete cascade,
  month date not null,                      -- first day of the month
  referrals int not null default 0,
  reported_orders int,
  reported_sales numeric(12,2),             -- ex delivery, inc VAT
  currency text not null default 'GBP',
  commission_pct numeric(5,2),
  commission_due numeric(12,2),
  status text not null default 'draft' check (status in ('draft', 'sent', 'reported', 'invoiced', 'paid')),
  notes text,
  created_at timestamptz not null default now(),
  unique (merchant_id, month)
);

alter table merchant_statements enable row level security;
revoke all on merchant_statements from anon, authenticated;
