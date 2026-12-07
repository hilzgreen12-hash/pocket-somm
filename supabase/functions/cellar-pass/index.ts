import { createClient } from 'npm:@supabase/supabase-js';
import { requireSignedIn } from '../_shared/auth.ts';

// Cellar Pass requests.
//   POST (signed in) { cellarName, wineCount, bottleCount, note }
//     → records the request and emails Vinster's owner, who approves or
//       declines from the links in that email. One open request per user.
//   GET ?approve=<token> | ?decline=<token>
//     → the links in that email: they only ASK, showing a confirm link
//   GET ?approve=<token>&confirm=yes | ?decline=<token>&confirm=yes
//     → acts. Plain-text replies (Supabase serves function HTML as text).
// Deployed with --no-verify-jwt so the email links open in a browser; the POST
// checks the caller's sign-in itself.
//
// Secrets: RESEND_API_KEY, CELLAR_PASS_NOTIFY_TO (the owner's inbox),
// optional CELLAR_PASS_FROM (a sender on a domain verified with Resend).

const supabase = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), { status, headers: { ...CORS, 'Content-Type': 'application/json' } });
}
function text(body: string, status = 200): Response {
  return new Response(body, { status, headers: { 'Content-Type': 'text/plain; charset=utf-8' } });
}
const esc = (s: string) => s.replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]!));
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const PASS_COLUMNS = 'id, user_id, cellar_name, wine_count, bottle_count, note, status, created_at, approved_at, terms_accepted_at, finished_at, wines_done, day_date, day_count';

// The email's links only ASK (2026-12-07 sweep): mail security scanners open
// every link in an email, which used to approve or decline the Pass on the
// spot. Opening a link now changes nothing and shows a second "confirm" link;
// only that one acts. (Supabase serves function pages as plain text, so a page
// with a button isn't possible — a scanner doesn't follow links in the plain
// text it fetched.)
async function askToConfirm(token: string, decision: 'approved' | 'declined'): Promise<Response> {
  if (!UUID.test(token)) return text('This link is not valid.', 400);
  const { data } = await supabase.from('cellar_pass_requests').select('cellar_name, wine_count, status').eq('review_token', token).maybeSingle();
  if (!data) return text('This link is not valid.');
  if (data.status !== 'requested') return text(`This Cellar Pass has already been ${data.status}.`);
  const what = `${data.cellar_name ?? 'Cellar'} (${data.wine_count} wines)`;
  const base = `${Deno.env.get('SUPABASE_URL')}/functions/v1/cellar-pass`;
  const link = `${base}?${decision === 'approved' ? 'approve' : 'decline'}=${token}&confirm=yes`;
  return text(`${decision === 'approved' ? 'Approve' : 'Decline'} the Cellar Pass for ${what}?\n\nNothing has changed yet. To ${decision === 'approved' ? 'approve' : 'decline'} it, open this link:\n\n${link}`);
}

async function review(token: string, decision: 'approved' | 'declined'): Promise<Response> {
  if (!UUID.test(token)) return text('This link is not valid.', 400);
  const { data, error } = await supabase
    .from('cellar_pass_requests')
    .update({ status: decision, ...(decision === 'approved' ? { approved_at: new Date().toISOString() } : {}) })
    .eq('review_token', token)
    .eq('status', 'requested')
    .select('cellar_name, wine_count')
    .maybeSingle();
  if (error) return text('Something went wrong. Please try the link again.', 500);
  if (!data) {
    const { data: existing } = await supabase.from('cellar_pass_requests').select('status').eq('review_token', token).maybeSingle();
    return text(existing ? `This Cellar Pass has already been ${existing.status === 'requested' ? 'requested' : existing.status}.` : 'This link is not valid.');
  }
  const what = `${data.cellar_name ?? 'Cellar'} (${data.wine_count} wines)`;
  return text(decision === 'approved'
    ? `Cellar Pass approved: ${what}.\n\nThe user will see "Run Cellar Pass" in Your Full Cellar List the next time they open it.`
    : `Cellar Pass declined: ${what}.`);
}

async function emailOwner(pass: { cellar_name: string | null; wine_count: number; bottle_count: number; note: string | null; review_token: string }, who: { name: string; email: string }): Promise<boolean> {
  const key = Deno.env.get('RESEND_API_KEY') ?? Deno.env.get('Resend_API_Key');
  const to = Deno.env.get('CELLAR_PASS_NOTIFY_TO');
  if (!key || !to) {
    console.error('[cellar-pass] RESEND_API_KEY or CELLAR_PASS_NOTIFY_TO not set — request saved, not emailed');
    return false;
  }
  const base = `${Deno.env.get('SUPABASE_URL')}/functions/v1/cellar-pass`;
  const approve = `${base}?approve=${pass.review_token}`;
  const decline = `${base}?decline=${pass.review_token}`;
  const rows: [string, string][] = [
    ['From', `${who.name} (${who.email})`],
    ['Cellar', pass.cellar_name ?? '—'],
    ['Wines', String(pass.wine_count)],
    ['Bottles', String(pass.bottle_count)],
    ['Note', pass.note ?? '—'],
  ];
  const html = `<p>A Vinster user has asked for a Cellar Pass.</p>
<table cellpadding="4">${rows.map(([k, v]) => `<tr><td><b>${esc(k)}</b></td><td>${esc(v)}</td></tr>`).join('')}</table>
<p>At up to 100 wines a day this Pass takes about ${Math.max(1, Math.ceil(pass.wine_count / 100))} day(s).</p>
<p><a href="${approve}">Approve this Cellar Pass</a> &nbsp;·&nbsp; <a href="${decline}">Decline</a></p>
<p>Each link opens a page asking you to confirm — nothing changes until you open its confirm link.</p>`;
  try {
    const res = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        from: Deno.env.get('CELLAR_PASS_FROM') ?? 'Vinster <onboarding@resend.dev>',
        to: [to],
        reply_to: who.email || undefined,
        subject: `Cellar Pass request — ${who.name}, ${pass.wine_count} wines`,
        html,
      }),
    });
    if (!res.ok) console.error('[cellar-pass] Resend refused:', res.status, await res.text());
    return res.ok;
  } catch (e) {
    console.error('[cellar-pass] email failed:', e);
    return false;
  }
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: CORS });
  try {
    if (req.method === 'GET') {
      const url = new URL(req.url);
      const approve = url.searchParams.get('approve');
      const decline = url.searchParams.get('decline');
      const confirmed = url.searchParams.get('confirm') === 'yes';
      if (approve) return await (confirmed ? review(approve, 'approved') : askToConfirm(approve, 'approved'));
      if (decline) return await (confirmed ? review(decline, 'declined') : askToConfirm(decline, 'declined'));
      return text('Nothing to do.', 400);
    }
    if (req.method !== 'POST') return text('Method not allowed', 405);

    const auth = await requireSignedIn(req, CORS);
    if (auth instanceof Response) return auth;
    const userId = auth.userId;

    const body = await req.json().catch(() => ({}));
    const wineCount = Math.round(Number(body.wineCount));
    const bottleCount = Math.round(Number(body.bottleCount));
    if (!Number.isFinite(wineCount) || wineCount < 1 || wineCount > 100000) return json({ error: 'bad_request', message: 'Please enter how many wines are in the cellar.' }, 400);
    if (!Number.isFinite(bottleCount) || bottleCount < 1 || bottleCount > 1000000) return json({ error: 'bad_request', message: 'Please enter how many bottles are in the cellar.' }, 400);
    const cellarName = typeof body.cellarName === 'string' ? body.cellarName.trim().slice(0, 200) || null : null;
    const note = typeof body.note === 'string' ? body.note.trim().slice(0, 1000) || null : null;

    // One open Pass at a time: a second request returns the open one.
    const { data: open } = await supabase
      .from('cellar_pass_requests')
      .select(PASS_COLUMNS)
      .eq('user_id', userId)
      .in('status', ['requested', 'approved'])
      .order('created_at', { ascending: false })
      .limit(1)
      .maybeSingle();
    if (open) return json({ pass: open, existing: true });

    const { data: row, error } = await supabase
      .from('cellar_pass_requests')
      .insert({ user_id: userId, cellar_name: cellarName, wine_count: wineCount, bottle_count: bottleCount, note })
      .select(`${PASS_COLUMNS}, review_token`)
      .single();
    if (error || !row) return json({ error: 'save_failed', message: 'Your request could not be sent. Please try again.' }, 500);

    const { data: u } = await supabase.auth.admin.getUserById(userId);
    const email = u?.user?.email ?? '';
    const name = (u?.user?.user_metadata?.display_name as string | undefined)?.trim() || email || 'A Vinster user';
    const emailed = await emailOwner(row, { name, email });

    const { review_token: _t, ...pass } = row;
    return json({ pass, emailed });
  } catch (e) {
    console.error('[cellar-pass] failed:', e);
    return json({ error: 'server_error', message: 'Your request could not be sent. Please try again.' }, 500);
  }
});
