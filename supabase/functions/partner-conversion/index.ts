import { createClient } from 'npm:@supabase/supabase-js';

// Vinster Partner sale tracking (migration 163). A partner's website reports a
// completed order that arrived through a Vinster referral:
//   POST JSON (or text/plain JSON, as navigator.sendBeacon sends it), or GET:
//     key       the partner's tracking key (merchant_partners.tracking_key)
//     ref       the Vinster referral code from the link (vinster_ref=VIN-…)
//     order     the merchant's order number
//     value     the order value (goods, inc VAT, ex delivery)
//     currency  optional, default GBP
// The referral must be the partner's own and no more than 30 days old. The
// same order is recorded once. Deployed with --no-verify-jwt: merchants' sites
// call it with their key, not a Vinster sign-in.

const supabase = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'content-type',
};
const json = (payload: unknown, status = 200) =>
  new Response(JSON.stringify(payload), { status, headers: { ...CORS, 'Content-Type': 'application/json' } });

const WINDOW_DAYS = 30;

async function readInput(req: Request): Promise<Record<string, string>> {
  if (req.method === 'GET') return Object.fromEntries(new URL(req.url).searchParams);
  const text = await req.text();
  try {
    const body = JSON.parse(text);
    return Object.fromEntries(Object.entries(body ?? {}).map(([k, v]) => [k, v == null ? '' : String(v)]));
  } catch {
    return Object.fromEntries(new URLSearchParams(text));
  }
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: CORS });
  if (req.method !== 'GET' && req.method !== 'POST') return json({ ok: false, error: 'method' }, 405);
  try {
    const p = await readInput(req);
    const key = (p.key ?? '').trim();
    const ref = (p.ref ?? '').trim().toUpperCase();
    const order = (p.order ?? '').trim().slice(0, 120);
    const value = Number(String(p.value ?? '').replace(/[^0-9.]/g, ''));
    const currency = ((p.currency ?? 'GBP').trim().toUpperCase().match(/^[A-Z]{3}$/)?.[0]) ?? 'GBP';
    if (!/^[0-9a-f]{64}$/.test(key) || !/^VIN-[0-9A-F]{10}$/.test(ref) || !order) {
      return json({ ok: false, error: 'missing or invalid key, ref or order' }, 400);
    }

    const { data: partner } = await supabase.from('merchant_partners').select('id').eq('tracking_key', key).maybeSingle();
    if (!partner) return json({ ok: false, error: 'unknown key' }, 403);

    const { data: referral } = await supabase
      .from('merchant_referrals')
      .select('id, merchant_id, created_at')
      .eq('ref_code', ref)
      .maybeSingle();
    if (!referral || referral.merchant_id !== partner.id) return json({ ok: false, error: 'unknown referral' }, 404);
    if (Date.now() - new Date(referral.created_at).getTime() > WINDOW_DAYS * 864e5) {
      return json({ ok: false, error: 'referral older than 30 days' }, 410);
    }

    const { error } = await supabase.from('merchant_conversions').upsert({
      merchant_id: partner.id,
      referral_id: referral.id,
      ref_code: ref,
      source: 'tracked',
      order_ref: order,
      order_value: Number.isFinite(value) && value > 0 && value < 1e7 ? Math.round(value * 100) / 100 : null,
      currency,
    }, { onConflict: 'merchant_id,source,order_ref', ignoreDuplicates: true });
    if (error) {
      console.error('[partner-conversion] save failed:', error.message);
      return json({ ok: false, error: 'save failed' }, 500);
    }
    return json({ ok: true });
  } catch (e) {
    console.error('[partner-conversion] failed:', e);
    return json({ ok: false, error: 'server error' }, 500);
  }
});
