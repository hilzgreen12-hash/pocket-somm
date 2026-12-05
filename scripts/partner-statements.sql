-- Vinster Partner monthly statements (migration 162). Run in the Supabase SQL
-- editor at the start of each month.
--
-- Step 1: make (or refresh) last month's draft statement for every partner,
-- with Vinster's own count of taps through to them. Send each merchant their
-- count and ask for the orders and sales made with Vinster's codes.

insert into merchant_statements (merchant_id, month, referrals, tracked_orders, tracked_sales, receipt_orders, receipt_sales, commission_pct)
select m.id,
       date_trunc('month', now() - interval '1 month')::date,
       (select count(*) from merchant_referrals r
         where r.merchant_id = m.id
           and r.created_at >= date_trunc('month', now() - interval '1 month')
           and r.created_at <  date_trunc('month', now())),
       (select count(*) from merchant_conversions c
         where c.merchant_id = m.id and c.source = 'tracked'
           and c.ordered_at >= date_trunc('month', now() - interval '1 month')
           and c.ordered_at <  date_trunc('month', now())),
       (select sum(c.order_value) from merchant_conversions c
         where c.merchant_id = m.id and c.source = 'tracked'
           and c.ordered_at >= date_trunc('month', now() - interval '1 month')
           and c.ordered_at <  date_trunc('month', now())),
       (select count(*) from merchant_conversions c
         where c.merchant_id = m.id and c.source = 'receipt'
           and c.ordered_at >= date_trunc('month', now() - interval '1 month')
           and c.ordered_at <  date_trunc('month', now())),
       (select sum(c.order_value) from merchant_conversions c
         where c.merchant_id = m.id and c.source = 'receipt'
           and c.ordered_at >= date_trunc('month', now() - interval '1 month')
           and c.ordered_at <  date_trunc('month', now())),
       m.commission_pct
  from merchant_partners m
 where m.status in ('active', 'paused')
on conflict (merchant_id, month) do update
  set referrals      = excluded.referrals,
      tracked_orders = excluded.tracked_orders,
      tracked_sales  = excluded.tracked_sales,
      receipt_orders = excluded.receipt_orders,
      receipt_sales  = excluded.receipt_sales,
      commission_pct = coalesce(merchant_statements.commission_pct, excluded.commission_pct);

-- Three independent figures per partner: Vinster's taps, sales their website
-- reported automatically (tracked), and sales members' receipts confirmed.
-- A report below the tracked figure, or receipts for orders the merchant
-- didn't report, is the thing to raise with them.

-- See them:
-- select m.name, s.month, s.referrals, s.tracked_orders, s.tracked_sales, s.receipt_orders, s.receipt_sales,
--        s.reported_orders, s.reported_sales, s.commission_pct, s.commission_due, s.status
--   from merchant_statements s join merchant_partners m on m.id = s.merchant_id
--  order by s.month desc, m.name;

-- Step 2: when a merchant reports, record it and work out the commission
-- (replace the name, month and figures). Commission is due on the higher of
-- what they report and what was tracked:
--
-- update merchant_statements s
--    set reported_orders = 4,
--        reported_sales  = 1250.00,
--        commission_due  = round(greatest(1250.00, coalesce(s.tracked_sales, 0)) * s.commission_pct / 100, 2),
--        status          = 'reported'
--   from merchant_partners m
--  where m.id = s.merchant_id and m.name = 'Example Wines' and s.month = '2027-01-01';

-- The referral codes for one partner and month, to check against their report:
-- select r.ref_code, r.created_at, r.producer, r.wine_name, r.vintage, r.bottle_size_ml, r.price
--   from merchant_referrals r join merchant_partners m on m.id = r.merchant_id
--  where m.name = 'Example Wines'
--    and r.created_at >= '2027-01-01' and r.created_at < '2027-02-01'
--  order by r.created_at;

-- Every recorded sale for one partner and month (tracked and receipts):
-- select c.source, c.ordered_at, c.order_ref, c.order_value, c.ref_code, c.wine, c.receipt_merchant
--   from merchant_conversions c join merchant_partners m on m.id = c.merchant_id
--  where m.name = 'Example Wines'
--    and c.ordered_at >= '2027-01-01' and c.ordered_at < '2027-02-01'
--  order by c.ordered_at;

-- A partner's tracking key, to give them with partner-kit/README.md:
-- select name, tracking_key from merchant_partners where name = 'Example Wines';
