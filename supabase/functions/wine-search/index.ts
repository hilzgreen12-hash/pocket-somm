// Predictive wine search (typeahead for manual entry).
//
// 1) Vinster's own wines_catalog — instant, clean producer / cuvée / region.
// 2) Only when the catalogue has nothing AND the client asks (`web: true`, sent
//    after the user pauses typing): one Wine-Searcher check on the typed name,
//    through wine-searcher-proxy (same caching and daily budget as a label scan).
//    A result is returned ONLY when Wine-Searcher recognises the wine, so the
//    typeahead still never presents an unverified wine as real.
//
// The typed text is split into producer + wine by a fast model, but the split may
// only use the user's own words (accents and capitals may be corrected) — it can
// never add a word, so it can't "correct" a typo onto a different wine. If the
// split strays, the typed text is used as the producer, as written.
// (The old Claude "guess the wine" fallback stays removed — owner 2026-12-09.)

import Anthropic from 'npm:@anthropic-ai/sdk';
import { createClient } from 'npm:@supabase/supabase-js';
import { requireSignedIn } from '../_shared/auth.ts';

const admin = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);
const client = new Anthropic({ apiKey: Deno.env.get('ANTHROPIC_API_KEY')! });

interface Result {
  producer: string;
  wineName: string | null;
  region: string | null;
  style: string | null;
  grape: string | null;
}

const fold = (t: string) => t.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
const words = (t: string) => fold(t).split(/[^a-z0-9]+/).filter(Boolean);

// Producer / wine split using only the typed words.
async function splitName(q: string): Promise<{ producer: string; wineName: string | null }> {
  const fallback = { producer: q, wineName: null };
  try {
    const resp = await client.messages.create({
      model: 'claude-haiku-5-5',
      max_tokens: 200,
      messages: [{ role: 'user', content: `A wine drinker typed this wine name: "${q}"

Split it into the producer (estate, château, domaine, house or winemaker) and the wine's own name (appellation, cuvée, vineyard, grape). Use ONLY the words typed — never add, drop or swap a word, never guess a different wine. You may fix capital letters and accents only (e.g. "chateau" → "Château"). If the whole text is the producer, give wineName null.

Return ONLY JSON: {"producer": "...", "wineName": "..." | null}` }],
    }, { timeout: 6_000 });
    const text = (resp.content.find((b) => b.type === 'text') as { text?: string } | undefined)?.text ?? '';
    const m = text.match(/\{[\s\S]*\}/);
    if (!m) return fallback;
    const p = JSON.parse(m[0]);
    const producer = typeof p?.producer === 'string' ? p.producer.trim() : '';
    const wineName = typeof p?.wineName === 'string' && p.wineName.trim() ? p.wineName.trim() : null;
    if (!producer) return fallback;
    // Same words as typed, nothing added or lost.
    const typed = words(q).sort().join(' ');
    const split = words(`${producer} ${wineName ?? ''}`).sort().join(' ');
    return typed === split ? { producer, wineName } : fallback;
  } catch {
    return fallback;
  }
}

// One Wine-Searcher check through the proxy, as the signed-in user (so the
// proxy's cache, per-user limit and daily budget all apply).
async function wineSearcherKnows(authHeader: string, name: string, vintage: string | null) {
  try {
    const res = await fetch(`${Deno.env.get('SUPABASE_URL')}/functions/v1/wine-searcher-proxy`, {
      method: 'POST',
      headers: { Authorization: authHeader, apikey: Deno.env.get('SUPABASE_ANON_KEY') ?? '', 'Content-Type': 'application/json' },
      body: JSON.stringify({ wineName: name, vintage }),
      signal: AbortSignal.timeout(15_000),
    });
    const d = await res.json().catch(() => null);
    return d?.matched ? { region: d.region ?? null, grape: d.grape ?? null } : null;
  } catch {
    return null;
  }
}

Deno.serve(async (req) => {
  try {
    const auth = await requireSignedIn(req);
    if (auth instanceof Response) return auth;

    const { query, web } = await req.json().catch(() => ({}));
    const raw = typeof query === 'string' ? query.trim() : '';
    const vintage = raw.match(/\b(?:19|20)\d{2}\b/)?.[0] ?? null;
    const q = (vintage ? raw.replace(vintage, ' ') : raw).replace(/\s{2,}/g, ' ').trim();
    if (q.length < 3) return json({ results: [] }, 200);

    const { data: cat } = await admin.rpc('search_wines_catalog', { q, lim: 8 });
    const results: Result[] = (Array.isArray(cat) ? cat : []).map((r: any) => ({
      producer: r.producer,
      wineName: r.wine_name ?? null,
      region: r.region ?? null,
      style: r.style ?? null,
      grape: r.grape ?? null,
    })).filter((r: Result) => r.producer);
    if (results.length || !web || q.length < 5) return json({ results, source: 'catalog' }, 200);

    // Catalogue miss → Wine-Searcher check and the name split, side by side.
    const [ws, split] = await Promise.all([
      wineSearcherKnows(req.headers.get('Authorization') ?? '', q, vintage),
      splitName(q),
    ]);
    if (!ws) return json({ results: [], source: 'web' }, 200);
    return json({
      results: [{ producer: split.producer, wineName: split.wineName, region: ws.region, style: null, grape: ws.grape }],
      source: 'wine-searcher',
    }, 200);
  } catch (err) {
    const message = err instanceof Error ? err.message : String(err);
    console.error('wine-search error:', message);
    return json({ results: [] }, 200);
  }
});

function json(payload: unknown, status: number): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}
