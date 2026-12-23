# Vinster — Market Comparison: Wine, Food & Combined Wine+Food Apps

**Date:** 2026-12-23
**Prepared by:** Automated Market Research Agent
**Branch analysed:** `main` @ `7f5373b` (app.json version `2.0.3`)
**Prior report:** `reports/2026-12-16-market-comparison.md`

**A note on objectivity:** This is internal competitive intelligence, not marketing copy. Vinster's strengths are not inflated and competitors' advantages are not softened. Where a competitor is materially better than Vinster — in scale, data depth, funding, ratings, community, or polish — that is stated directly. Where Vinster is a late, small, or undifferentiated entrant, or has its own unresolved weaknesses, that is stated directly too. Every Vinster feature cited below as "built" is grounded in the actual code on `main` (file paths cited throughout); anything not found in the code is marked **PROPOSED**, not "built."

**The single most important finding this cycle, and it cuts against twelve consecutive prior reports' central claim:** independent web search this cycle found a live, publicly indexed Apple App Store listing for Vinster at `apps.apple.com/app/id6763607127` — the exact App Store ID already present in `eas.json`'s `submit.production.ios.ascAppId`. The listing is not a placeholder: it carries a full description ("Your AI Sommelier," wine-list scanning, cellar tracking, Label Library, chef/food-pairing, private-or-shared reviews), a "What's New" section describing recent features ("a shortlist of bottlings when a label is hard to read," "predictive wine search" — consistent with this cycle's and last cycle's actual commits), and shows **no star rating or review count** ("not enough ratings" is the implicit state — none could be found by search). A matching Google Play listing (`com.vinster.app`, developer "She's Vinster," contact email on the `vinsterapp.com` domain) was also found via a third-party aggregator (chrome-stats.com), though that source's "ingested 2026-07-29" date is a crawl date, not necessarily a launch date, and should not be over-read. **This finding should be treated as high-confidence but not 100%-certain**: this session's network policy blocks direct `WebFetch` of `apps.apple.com` and `vinsterapp.com` (DNS resolution refused — out of the allowed domain list), so the evidence here is search-engine-mediated summaries of those pages, not a direct first-party fetch. It is, however, consistent across two independent search queries, cites the correct App Store ID from Vinster's own build config, and describes real, matching features — it is very unlikely to be a different app. **If this is accurate, it means Vinster's iOS app went publicly live on the App Store sometime between the 2026-12-16 report and today, with zero ratings/reviews so far** — a materially different status than "not yet live," though still far short of having any real user base. The internal `Vinster Technical Handover Report.md` was last edited 2026-12-16 (before the `2.0.3` "store release" commit on 2026-12-17) and still says "The app is not yet live on the App Store or Play Store" — that line is now stale and should be corrected by the team, not relied on. `eas.json`'s Android submit config still targets Google Play's `"internal"` track, so **Android distribution most plausibly remains gated to invited testers even if iOS has gone public** — the two platforms should not be assumed to share the same status. **Recommendation to the team: verify current App Store Connect / Google Play Console release status directly** — this report's finding is strong external evidence of a status change, not a replacement for checking the actual dashboards.

**What changed in the code since 2026-12-16:** Forty-three commits and a version bump, `2.0.2` → `2.0.3`, explicitly tagged "for the store release (owner request: APK + iOS + Android production builds)" (`7f5373b`, 2026-12-17) — language notably more concrete than prior "store release" commits, and timed exactly where the App Store listing evidence above would place a real submission. Substantively, this cycle is almost entirely a continuation of the "Idea B" UX redesign and a cluster of owner-reported bug/polish fixes, not new feature categories:
- **"Idea B" icon-tile/icon-row redesign now reaches nearly the whole app** — Cellar tab pop-ups, the You tab, Gather, Pair flows (both "I've got a wine" and "I've got a recipe"), Review pages, Wine Intel, and a full Cellar Statistics restyle (headline value cards, icon-row actions, circular "Change Since Purchase"/"Like for Like" stats moved to the top). This is the same deliberate, visible, iterative UX investment pattern noted last cycle, now essentially complete across the app's main surfaces.
- **A real new feature: Lineup "Compare Wines."** `26ab137` adds a lighter multi-wine (up to 8) comparison table — critic score, value, drinking-window stage, Best to Drink Now/Lay Down/Best Value — to saved lineups, reusing already-known cellar data and only calling Wine-Searcher for unknown bottles. This is a genuine (if incremental) new capability, not just a UX reskin.
- **"Compare Producers" was substantively rewritten** (`7bdb976`): when no specific vintage is being compared, the feature no longer shows a score/price/value market table (which required vintage-specific pricing) and instead gives a narrative comparison of reputation, house style, terroir, and a rarity/market-trend note — a sensible scope correction rather than a new differentiator.
- **A second consecutive performance-sweep cycle, and a notable new vulnerability it responds to**: two "speed sweep" commits (`baf4128`, `bd97302`) plus `45612b2` show Vinster's wine-pricing pipeline depends on a third-party service, Wine-Searcher, that has been **intermittently refusing requests** ("return-code 7, access suspended") — the app now auto-pauses lookups for 5–15 minutes on a refusal and falls back to cached estimates. `7a7d043` goes further: when "Wine-Searcher access lapsed" entirely, Wine Intel now falls back to Vinster's own hand-curated/verified catalogue data rather than failing. **This is a real, newly-visible operational risk worth naming plainly**: Vinster's price/identification data pipeline leans on an external vendor relationship that has had reliability or access problems this cycle, serious enough to need dedicated fallback engineering — a dependency competitors with their own proprietary pricing data (CellarTracker, Vivino) do not carry in the same way.
- **Cellar sharing gains a filters option** (migration 184, `84bd541`): a shared cellar can now optionally expose the owner's saved filters to members, read-only.
- **Continued data-quality/bug-fix discipline**: a wine-name-display rule unification, a corrected mis-renamed Champagne entry affecting a real user's review/cellar data, and a sizeable owner-requested "bug check… before the APK" pass (`005ab56`) fixing roughly a dozen specific defects (search caching, move-picker double-fire, outage-estimate staleness, keyboard-overlap, etc.) — the kind of pre-release hardening pass that is itself circumstantial evidence a real submission was imminent.

**What did not change — the standing gaps hold, now into a thirteenth cycle, re-verified directly against the code this cycle:**
- `generate-pairings` (recipe generation) remains **not cellar-aware** — re-checked: `grep -il "cellar" supabase/functions/generate-pairings/*.ts` → no matches. (`food-wine-pairing`, the separate dish-to-cellar-wine pairing function, remains cellar-aware and unchanged — this distinction still holds.)
- **No payment/IAP code of any kind** — re-checked: no RevenueCat, Stripe, or `react-native-iap` anywhere in the repo. Only monetization scaffolding remains `src/api/partners.ts` / `merchantLinks.ts` (affiliate referral links, not a paywall). If the App Store listing finding above is correct, Vinster may now be live with **zero monetization mechanism whatsoever** — not even a working ability to charge, should it attract users.
- **Community remains switched off** — `COMMUNITY_ENABLED` still reads `process.env.EXPO_PUBLIC_COMMUNITY === '1'`, and `production` in `eas.json` still carries no such key, so it defaults false; `GATHER_LOCKED = true` unchanged. Notably, the App Store listing text itself says reviews "can be private or shared with the Vinster community" — if the app is genuinely public now, its own store description may be advertising a feature (community) that is switched off in the production build any real downloader would receive. This is worth the team's attention regardless of this report's other findings.
- **No automated test suite** — re-checked, zero `*.test.*`/`*.spec.*`/`__tests__` files.
- **No barcode scanning** — re-checked, camera-photo-plus-AI-vision only.

**A fuller code-grounding pass reconfirms what genuinely is built**: wine-list and label scanning, AI-driven personalised recommendations (quiz, persistent taste-profile/"Observations," cellar/purchase history), deep cellar/rack/bin/alt-cellar management with a one-transaction move engine and now a lighter lineup-comparison feature, restaurant reviews, a per-wine knowledge library, cellar-aware food pairing (distinct from non-cellar-aware recipe generation), chef-styled recipe generation from photographed ingredients/receipts, a pervasive voice-dictation layer, and full Supabase/Apple/Google auth, across 41 Supabase edge functions and 184 migrations (up from 180 last cycle). None of this is vaporware. The gaps are specifically: no monetization, no automated tests, no barcode scanning, no cellar-aware recipes, no live community — and, newly uncertain rather than settled, an unclear/possibly-just-changed public release status that the team's own internal documentation has not caught up with.

**What changed in the market this cycle:** A genuinely thinner week than most by dated news, but several findings matter. **CellarTracker — still the most important single competitor — surfaced an undated but potentially significant founder message ("New Chapter of CellarTracker") describing a shift away from its long-standing voluntary-payment model toward a traditional subscription model, alongside a new app "in beta testing for several months."** No publish date could be confirmed (the message's own "approaching our 20th anniversary" framing points to the company's history generally, not necessarily a 2026 date), so this is flagged for a date check next cycle rather than treated as confirmed-this-week — but if current, it would mean the category leader is simultaneously tightening its own monetization at the same time Vinster has none at all. Two new small AI-sommelier entrants were found: **VNYRD** (AI wine discovery/digital-passport app, founder Joe Patz, launched Nov 23, 2026, profiled by AlleyWatch in December 2026) and **Sommplicity** (from certified sommelier/ex-Google Gina Biernacki, covered by Axios Chicago Dec 17, 2026) — both join the already-large low-traction indie tail with no independent ratings yet. On the food side, **Ollie/Ollie for Meals' shutdown is now confirmed as hard fact** (TechCrunch, Oct 30, 2026 — CEO announced shutdown weeks after a $7.5M Khosla-backed seed round, citing competitive pressure from named rivals Muse and Instinct), upgrading it from last cycle's "plausible but unverified" status, and reinforcing the pattern of AI-native food-app churn even among freshly-funded entrants. A notably larger cluster of small, low-traction **combined wine+food pairing apps** than previously documented was found this cycle — Decanto, Eno, Pour Decisions, Wine Pairing Cellar, The Sous Chef Lite, Grape Base, MyWineGuide — none with a meaningful rating, further confirming (rather than opening up) that Vinster's specific "scan/pair wine+food" niche is crowded at the small-app tier. One concrete, if anecdotal, new data point on AI-vs-human sommelier quality: a Cleveland-area restaurant's informal test found AI wine recommendations "about 80% accurate" in picking the right wine and staying within budget, with guests still preferring human sommelier interaction (Restaurant Business Online) — the first quantified, if informal, benchmark this series has found for AI pairing accuracy against human judgment.

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [Wine Apps](#wine-apps)
3. [Food / Recipe / Pairing Apps](#food--recipe--pairing-apps)
4. [Combined Wine + Food / Dining Space](#combined-wine--food--dining-space)
5. [Feature Comparison Matrix](#feature-comparison-matrix)
6. [Market Gaps & Opportunities](#market-gaps--opportunities)
7. [Risks & Where Competitors Are Stronger](#risks--where-competitors-are-stronger)
8. [Emerging Trends](#emerging-trends)
9. [Recommended Differentiators for Vinster](#recommended-differentiators-for-vinster)
10. [Sources](#sources)

---

## Executive Summary

This cycle's headline is a status change, not a feature. Independent web search found a live, fully-described Apple App Store listing for Vinster — matching the exact App Store ID already configured in the app's own build files — with no ratings or reviews yet, timed suspiciously close to a `2.0.3` commit explicitly described as "for the store release... APK + iOS + Android production builds." If accurate, this overturns the single most repeated finding of the last twelve weekly reports in this series ("Vinster is not live") — though Android most likely remains restricted to Google Play's internal testing track per `eas.json`, and the team's own internal documentation has not been updated to reflect any of this, so it should be verified directly against App Store Connect / Play Console rather than taken purely on this report's word. Code-side, the cycle was otherwise a continuation of the near-complete "Idea B" UX redesign, a genuine new lineup-comparison feature, a sensible scope correction to producer comparisons, and — notably — new engineering built specifically to cope with an unreliable third-party pricing vendor (Wine-Searcher), a real operational dependency risk worth flagging on its own. The standing gaps remain exactly where they were: no cellar-aware recipe generation, no monetization of any kind, no live community, no tests, no barcode scanning. The market itself keeps moving in directions that should temper any optimism from the possible launch: CellarTracker may be tightening its own monetization while still outscaling Vinster's data by orders of magnitude; the small-app "AI scans a wine list or pairs food with wine" niche keeps getting more crowded, not less (two new indie wine entrants and seven previously-undocumented combined wine+food apps surfaced this cycle alone); a freshly-funded AI food app (Ollie) shutting down within weeks confirms that funding and feature quality are not protection against failure in this adjacent category; and a first concrete, if informal, data point put AI wine-pairing accuracy at roughly 80% against human judgment — useful context for calibrating expectations, not evidence either way about Vinster's own recommendation quality, which remains unvalidated against real users of any kind. In short: if Vinster has in fact gone live, it has done so into a more crowded niche than when this series began, with no business model, no community, and (per its own store listing description) at least one gap between what it advertises and what the production build actually ships.

---

## Wine Apps

### Vivino
**What it does:** The category's largest crowdsourced wine database, camera label/list scanning, a personalized "Match for You" score, an integrated marketplace, cellar tracking, an AI chat ("Vivino Sommelier"), and Apple Visual Intelligence integration.
**What's new this cycle:** No dated-this-week event, but updated figures surfaced: Vivino's own About page now states **77.7M+ users, 3.5B+ scanned labels, 20.5M+ wines** — larger than the 16M+ wines/65-70M users figure cited in prior cycles (treat as a more current snapshot, not new growth this week). A German trade piece (Meininger) references Vivino passing a billionth-bottle-scan milestone, but its own date framing is internally inconsistent and should be treated as unverified timing.
**Ratings:** Trustpilot TrustScore ~3.9–4.0/5 from ~21,000 reviews, unchanged — still dominated by marketplace fulfillment complaints, not app functionality.
**Pricing:** Free with IAP; Premium plus marketplace/delivery commerce.
**Assessment:** Still the stable, dominant category leader by data scale and users by nearly any measure in this report — the revised 77.7M user / 20.5M wine figures only widen the gap to every other app profiled here, Vinster included.

### Delectable / Banquet (Vinous)
**What it does:** Camera-first label recognition with a social feed of sommeliers/winemakers/critics; owned by Vinous since 2016.
**What's new this cycle:** Nothing new found this week.
**Ratings:** Unchanged — Banquet 4.1★/17 ratings (too small to be meaningful); Delectable's higher-looking figures remain likely stale.
**Assessment:** Unchanged: a legacy community asset showing real, dated signs of under-investment.

### CellarTracker — the most important competitor this cycle, again
**What it does:** The dominant independent cellar-inventory/tasting-note platform (200M+ bottles tracked, 100M+ opened, 14M+ reviews across 5M+ wines). CellarChat (AI chat) does cellar-aware pairing and scans/compares restaurant wine lists — the company's own stated positioning for Vinster's core use case.
**What's new this cycle:** An undated founder message ("New Chapter of CellarTracker," Eric LeVine) describes a move away from the long-standing voluntary-payment model toward a traditional subscription model, and references a new app "in beta testing for several months." **No publish date could be confirmed** — this may be older than 2026 (the message's own framing references the platform's ~20th anniversary generally) — flagged explicitly as unconfirmed-to-this-window rather than asserted as new. No other dated update found this cycle beyond the already-known UOVO partnership and Insights Partner Program (both October 2026).
**Ratings:** Still explicitly unreliable across sources (4.1★–4.9★ depending on which listing/claim); no single confident figure should be reported.
**Assessment:** If the subscription-model-shift message is in fact recent, it would mean the category leader is tightening its own business model for existing users at the same time Vinster — if newly live — has no monetization whatsoever. Either way, CellarTracker remains the highest-overlap, best-resourced direct competitor in this entire report.

### Hello Vino
**What it does:** An early "AI wine assistant" — recommendations, food-pairing suggestions, deal alerts, personal wine log.
**What's new this cycle:** Nothing new found.
**Ratings:** ~4.6★/6,658–6,704 ratings, unchanged.
**Assessment:** Unchanged: dormant, legacy, no competitive response to newer entrants.

### Wine Ring (Preferabli)
**What it does:** A B2B2C white-label quiz-based recommendation engine embedded into retailers' own channels (Virgin Wines, The Wine Society, Albertsons' "Vine & Cellar Reserve"), expanded beyond wine into beer, spirits, sake, cocktails, and food/cheese pairing.
**What's new this cycle:** No new retail partnership found beyond the already-known wins.
**Assessment:** Unchanged — still arguably the most mature "combined wine+food AI recommendation" infrastructure player found in this research effort, still invisible to a direct consumer-storefront comparison because it operates as embedded technology.

### Wine Spectator (WineRatings+)
**What it does:** Primarily an editorial/critic-score content brand; the companion app layers a subscription ($2.99/month or $29.99/year) on the magazine's reviews.
**What's new this cycle:** Nothing new found; not re-researched in depth given no plausible update signal.
**Assessment:** Unchanged — content-behind-a-paywall, not a functional AI-sommelier competitor.

### Narrow / newer AI-sommelier entrants
This sub-category keeps growing. Previously profiled: TableLore, WineScore, Wine Matcher, OENARI, Vinomat, and a long low-traction tail (Sommo, Somm AI, Somly, Corkdork, and many more). **Two new entrants surfaced this cycle**: **VNYRD** (AI wine discovery/digital-passport app — label scanning, tasting notes, "virtual sommelier," producer stories; founder Joe Patz; launched Nov 23, 2026; freemium with a 14-day trial; profiled by AlleyWatch in December 2026) and **Sommplicity** (from certified sommelier and ex-Google engineer Gina Biernacki; finds wines independent of ratings/popularity, plus nearby wine-bar/restaurant discovery; covered by Axios Chicago Dec 17, 2026). Neither has independent ratings yet. Additional generic-sounding, undated App Store listings also surfaced incidentally this cycle (Vinea AI Wine Sommelier, Wine AI - Scan & Track, Vino - Wine Scanner, My Cellar: AI Wine Scanner, Wine Identifier: AI Scanner, Sommelier's Window) — none with press coverage or meaningful ratings, reinforcing rather than changing last cycle's "flooding with low-differentiation micro-apps" finding. One informal but concrete new data point on AI pairing quality: a Cleveland-area restaurant (Cru Uncorked) reported AI recommendations were "about 80% accurate" in picking the right wine and staying within budget during an informal owner-run test, though guests still preferred human sommelier interaction.
**Assessment:** This niche continues flooding with low-effort, low-differentiation micro-apps on the same label/menu-scan-plus-LLM pattern Vinster itself uses, now including two entrants from credentialed founders (an ex-wine-industry founder and a certified sommelier) rather than only anonymous indie developers — a modest but real signal that the niche is attracting more serious builders over time, not fewer.

---

## Food / Recipe / Pairing Apps

### Samsung Food (formerly Whisk)
**What it does:** AI-powered meal planning and recipe discovery, recipe import from any URL, photo-to-recipe creation, grocery-list sync, deep Samsung/partner smart-appliance integration.
**What's new this cycle:** Nothing dated to this window; most recent confirmed update (making calorie/macro tracking free for all users) is dated Dec 17, **2025** — a full year prior, not this week, correcting any ambiguity.
**Ratings:** Unchanged, inconsistent across sources (~4.4–4.6★ Google Play; higher on some App Store snapshots).
**Pricing:** Free core app; "Samsung Food+" subscription (~$6.99/month or $59.99/year).
**Assessment:** Unchanged — a mature, well-resourced incumbent with no wine/beverage-pairing feature found anywhere; its overlap with Vinster's "chef" feature remains limited to ingredient-photo recipe generation.

### Yummly (Whirlpool)
**What it does / status:** Confirmed, again, permanently shut down (Whirlpool, December 2024).
**What's new this cycle:** No revival signal.
**Assessment:** Unchanged.

### SideChef
**What it does:** Step-by-step, voice-guided cooking instructions with hands-free mode; broad smart-appliance integration (Bosch/Siemens/Neff, Thermador, GE, LG, Sharp, V-ZUG) across 40 countries.
**What's new this cycle:** Nothing dated this window. A November 2026 company profile reaffirms the existing appliance-partner roster and describes SideChef as a small (~37-employee), increasingly B2B-focused company.
**Pricing:** Free with Premium (~$4.99/month or $49.99/year).
**Assessment:** Unchanged — no wine, receipt, or pantry-scanning features found; differentiation remains appliance control, not combined food+wine AI.

### Kitchen Stories
**What it does:** European (Berlin-origin) recipe/cooking app with high-production video content.
**What's new this cycle:** Nothing new beyond the already-known FUNKE acquisition (Oct 30, 2025) and Beetroute ingredient-purchasing integration (Feb 2026).
**Assessment:** Unchanged — a content-quality-led player pivoting toward commerce under new ownership, no overlap with Vinster's positioning.

### Mealime (Albertsons)
**What it does / status:** Confirmed shut down as a standalone app (Oct 21, 2026), folded into Albertsons' "Meals Hub."
**What's new this cycle:** Not independently re-checked this cycle; no contradicting signal surfaced.
**Assessment:** Unchanged from prior cycles.

### Other notable food/recipe developments this cycle
- **Ollie / Ollie for Meals' shutdown is now confirmed as hard fact, upgraded from last cycle's "plausible but unverified."** TechCrunch (Oct 30, 2026) and multiple outlets confirm CEO Bill Lennon announced the shutdown with a last day of Nov 6, 2026 — weeks after the company raised a $7.5M Khosla Ventures-backed seed round, with competitive pressure from named rivals Muse and Instinct cited as the reason. Subscriptions were wound down with refunds. TechCrunch's running "AI Graveyard" list also tracks it. This is a notable data point: fresh, credible VC funding did not protect an AI-native food app from a fast shutdown in the same category Vinster's "chef" feature competes adjacent to.
- **MasterCook→Cook'n is confirmed as a managed subscriber transfer, not a bare shutdown**: a $10 fee moves MasterCook.com subscribers to Cook'n Standard and MasterCook AI subscribers to Cook'n Premium; Cook'n claims (self-reported, unverified) "tens of thousands" of migrated users and "7M+ users worldwide" overall.
- **A possible date correction flagged, not resolved**: last cycle's report cited Clove's (Australia) $4.15M Blackbird Ventures seed as "March 2026"; this cycle's research found a source dating the same round to **December 2023**. This discrepancy could not be resolved with confidence this cycle (it may be a close-date vs. reporting-date issue) and is flagged for correction rather than silently carried forward as fact.
- **No new AI-native recipe funding round dated to this specific window** was found.
- **Vinomat** ("Pair Wine & Recipes," the single most direct wine+recipe combined-space competitor in this series) remains unchanged: still no meaningful App Store rating ("not enough ratings or reviews to display an overview"); an unreliable third-party 4.4★ aggregator figure was checked and shown to rest on zero underlying ratings, confirming it is not a real number.
- **A notably larger cluster of small combined wine+food pairing apps than previously documented** surfaced this cycle, detailed in the Combined Space section below (Decanto, Eno, Pour Decisions, Wine Pairing Cellar, The Sous Chef Lite, Grape Base, MyWineGuide) — this belongs as much to the food side as the wine side, and is flagged here because it was found via food-app-focused research.

---

## Combined Wine + Food / Dining Space

**OpenTable "Concierge":** Confirmed still general-purpose, not wine-specific, with no change this cycle. Its MAU figure is restated as "450,000+" in one source (vs. "~500,000+" cited previously) — treat as the same underlying data point from the same mid-2026 disclosure, not new growth.

**Resy:** Confirmed, again, purely editorial/curatorial on wine (the "Wine Hit List" series) with no in-app wine AI feature. A business-side wineries page (Commerce7/Wine Direct integrations for tasting-room bookings) was additionally noted this cycle — still not a consumer-facing wine-recommendation feature.

**Dedicated food-and-wine pairing / menu-scan apps — materially larger tail documented this cycle.** In addition to the already-known cluster (TableLore, WineScore, Wine Matcher, OENARI, Vinomat, Sommo, Somm AI, Somly, Corkdork, and more), this cycle's research surfaced **seven previously-undocumented small combined wine+food pairing apps**: **Decanto – Wine & Food Pairing** (iPhone, free+IAP, pairs from recipes or owned wines against 10,000+ wine styles; essentially no meaningful rating; has a separate $9.99 paid iPad learning app, "Decanto – Learn Wine Pairing"), **Eno – wine and food pairing**, **Pour Decisions – Wine Pairing**, **Wine Pairing Cellar**, **The Sous Chef Lite** (recipe creation plus a built-in "digital sommelier"), **Grape Base: Wine Pairings**, and **MyWineGuide: Recommend My Wine**. None has a confirmed meaningful rating. This is a real, additive finding, not just restating prior weeks: the specific "scan/pair wine+food" niche is demonstrably larger and more crowded at the small-app tier than this series had previously catalogued, even though no single entrant in the expanded list has achieved real scale.

**The combined "AI wine recommendation + recipe generation" niche specifically:** Still the narrowest, least-crowded slice found, and still not empty. Vinomat remains the closest direct shipped analogue (lacks cellar management). Preferabli remains the most capable underlying infrastructure player, still B2B/white-label and invisible at the consumer storefront. No evidence was found this cycle, again, of any big-tech company (Apple, Google, Amazon) shipping a native wine-recommendation or wine+food-pairing feature.

**The "diners ask a general chatbot at the table" trend:** No fresh press coverage dated to this specific window, but one new, concrete (if informal and single-source) supporting data point: a Cleveland-area restaurant's own test found AI wine recommendations roughly 80% accurate on taste/budget fit, while guests still preferred human sommelier interaction — a small but genuinely new empirical anchor for a trend this series has so far only documented through anecdote and press commentary, not any measured accuracy figure.

**B2B "sommelier-as-a-service" / restaurant-facing tools:** No partnership or adoption news dated to this window for the previously-named vendors (SABA, Sommify, Grapify, WineCab, DiMaS). One previously-unsurfaced item found incidentally: sommelier.bot's most substantive recent move is an agentic "AI Wine Agent" launch dated January 22, 2026 — not new this week, but not previously catalogued in this series either, and consistent with the broader pattern of this B2B wave maturing its tooling over the course of 2026.

---

## Feature Comparison Matrix

| App | Scan wine list/label | AI chat/pairing | Cellar mgmt | Recipe generation | Community/social | Rating (source) | Price |
|---|---|---|---|---|---|---|---|
| **Vivino** | Yes (label + list) | Yes ("Sommelier") | Yes | No | Yes (largest) | Trustpilot ~3.9–4.0★/21K | Free + IAP, marketplace |
| **Delectable / Banquet** | Yes (label) | No | No | No | Yes (critic/somm feed) | Banquet 4.1★/17 (Delectable stale) | Free + IAP |
| **CellarTracker (CellarChat)** | Yes (restaurant lists) | Yes (cellar-aware pairing) | Yes (dominant, 5M+ wines/14M+ reviews) | No | Forum-based | Unreliable, 4.1★–4.9★ depending on source | $40–$500/yr tiered; possible shift toward subscription (unconfirmed date) |
| **Hello Vino** | No | Yes (basic) | No | No | No | ~4.6★/6.7K | Free + IAP |
| **Wine Ring / Preferabli** | No (quiz-based) | Yes (recommendation engine) | No | Food/cheese pairing only | No | N/A (white-label, no consumer rating) | B2B licensing, not consumer-priced |
| **Wine Spectator (WineRatings+)** | No | No | No | No | No | ~4.5★/4 reviews (meaningless) | $2.99/mo or $29.99/yr |
| **VNYRD / Sommplicity** (new entrants) | Yes (label/discovery) | Yes (varying) | VNYRD: digital passport/journal | No | VNYRD: producer stories | Too new to rate | Freemium (VNYRD: 14-day trial) |
| **TableLore / WineScore / Wine Matcher / OENARI** (indie cluster) | Yes (menu/list/label, varying reliability) | Yes (varying) | OENARI only | No (TableLore: dish suggestions from owned wine only) | No | TableLore 4.3★ (n/a); others too new to rate | Free–$4.99/mo, varies by app |
| **Vinomat** | Yes (menu/list, reported) | Yes (0–10 pairing score) | No | Yes (wine-built recipes) | No | Not enough ratings | $1.99–$19.99 tiers |
| **Decanto / Eno / Pour Decisions / Grape Base / MyWineGuide** (combined indie cluster) | Varies | Yes (pairing-focused) | No | Decanto: recipe-based pairing | No | None meaningful | Free–IAP, varies |
| **Samsung Food** | No | No | No | Yes (photo/URL) | Yes | Google Play ~4.4–4.6★/~20K (disputed sentiment) | Free + $6.99/mo "Food+" |
| **SideChef** | No | No | No | Yes (guided) | No | ~4.3–4.4★ (inconsistent) | Free + $4.99/mo |
| **Kitchen Stories** | No | No | No | Yes (video-led) | Yes | 4.1★–4.8★ (inconsistent) | Free (commerce-led) |
| **OpenTable Concierge** | No | Yes (general dining, not wine) | No | No | No | N/A (feature inside OpenTable) | Free (restaurant-side paid) |
| **Vinster** | **BUILT** (`app/scan`, `app/label`) | **BUILT** (recommend, cellar-aware pairing; recipe generation not cellar-aware) | **BUILT** (racks/bins/alt-cellars, one-transaction move engine, lineup compare) | **BUILT** (`app/chef`, not cellar-aware) | **BUILT BUT OFF** (`COMMUNITY_ENABLED` false in production) | **None found** (new App Store listing identified this cycle shows no ratings yet) | **None — no IAP/subscription code exists; app generates no revenue** |

*Vinster's row is judged on the same basis as every other row: a feature only counts as present if it is confirmed in the shipped product. This cycle's possible-launch finding (see opening note) does not yet change the rating/price columns, since no evidence of ratings, reviews, or monetization was found even if the listing itself is now public.*

---

## Market Gaps & Opportunities

- **The specific combination of AI wine recommendation + cellar management + chef-style recipe generation in one consumer product remains not fully occupied**, but the surrounding niche — AI-driven wine+food pairing generally — is now documented to be meaningfully larger than this series' earlier cycles captured (two new wine-side entrants and seven newly-found combined-space apps this cycle alone). The opportunity is real but narrower than early internal framing suggested, and it is shrinking in relative terms with each cycle's research, not growing.
- **If Vinster has genuinely gone live on the App Store this cycle, the opportunity shifts from "build the right product" to "get discovered and reviewed before the niche fills in further."** Zero ratings on a live listing is a closing, not an open, window — every week without reviews or downloads is a week a newer, better-marketed entrant (VNYRD, Sommplicity, or the next one) can establish itself first.
- **CellarTracker's possible move toward a stricter subscription model (if the undated founder message is current) is a genuine opportunity window**: a shift away from "best free product available" positioning, if real, could create exactly the kind of user dissatisfaction (cost, not just UX) that a cheaper or free alternative could capture — though Vinster currently has no monetization model of its own to contrast against it, so cannot yet make "cheaper than CellarTracker" a real pitch.
- **The B2B/restaurant-facing "sommelier-as-a-service" wave continues maturing** (sommelier.bot's agentic "AI Wine Agent," Preferabli's retail wins) — still an alternate business-model path Vinster has not pursued in any form.

---

## Risks & Where Competitors Are Stronger

- **If Vinster is now live, it has launched with zero ratings, zero reviews, no monetization, and no live community — into a niche with more documented competitors than at any prior point in this report series.** Going live is not the same as being ready to compete; the standing gaps (cellar-aware recipes, monetization, community) are now potentially facing real users rather than only internal review, which raises the stakes on each one.
- **A newly-identified operational dependency risk: Vinster's pricing/identification pipeline relies on Wine-Searcher, a third-party vendor that has had access/reliability problems this cycle** serious enough to require dedicated pause-and-fallback engineering (`baf4128`, `7a7d043`). CellarTracker and Vivino, by contrast, own or control far more of their own pricing/identification data at scale. This is a real, concrete vendor-dependency risk that did not previously appear this explicitly in this series.
- **CellarTracker remains simply stronger on data, scale, and (if the subscription-shift message is current) is actively evolving its own business model** faster than Vinster has one at all.
- **The competitive niche Vinster occupies keeps getting more crowded with each cycle's research, not less** — two new credentialed-founder wine entrants (VNYRD, Sommplicity) and seven newly-documented small combined wine+food apps surfaced in a single week of research. "AI scans a wine list/label and pairs it with food" is thoroughly commoditized at the small-app tier.
- **A concrete, if informal, benchmark now exists for AI wine-pairing accuracy (~80%, per one restaurant's own test) against human sommelier judgment** — useful context, but also a reminder that Vinster's own recommendation quality has never been measured against real users at any comparable scale, because (prior to this cycle's finding) it had none.
- **Fresh VC funding is not protection against failure in the adjacent AI food-app space** — Ollie raised $7.5M from Khosla Ventures and shut down within weeks, citing competitive pressure. Vinster, with no funding event documented anywhere in this research series, carries that same category risk without that same cushion.
- **No automated test coverage and no barcode scanning** remain real execution risks, now with added urgency if real users are in fact starting to encounter the app for the first time.
- **The internal documentation gap is itself a risk worth naming**: if the app has gone live, the team's own `Vinster Technical Handover Report.md` has not been updated to reflect it (last edited the day before the relevant version bump) — a sign that external status and internal documentation may be drifting apart at exactly the moment that gap matters most.

---

## Emerging Trends

- **A possible launch-status change for the subject of this report itself** — the first time in this series that the question "is Vinster live" has a different, if not fully confirmed, answer than every prior cycle.
- **Continued, broadening crowding of the "AI scans wine/menu, pairs with food" niche at the small-app tier**, now with credentialed founders (ex-wine-industry, certified sommelier) joining purely-indie developers.
- **A first concrete, if informal, data point quantifying AI wine-pairing accuracy (~80%) against human sommelier judgment** — worth tracking for a second, independent measurement in a future cycle.
- **Possible tightening of monetization at the category leader** (CellarTracker's undated subscription-shift message) — needs a date confirmation next cycle, but the direction, if current, matters.
- **Fresh funding is proving no protection against shutdown in AI-native food apps** (Ollie: $7.5M seed to shutdown in weeks) — a pattern now documented on both the funding-and-fold (Ollie) and legacy-consolidation (Yummly, Mealime, MasterCook/Cook'n) sides of the food-app shutdown wave.
- **Third-party data-vendor dependency is emerging as a visible operational risk** for at least one app in this space (Vinster's own Wine-Searcher reliance) — worth watching whether any competitor discloses a similar dependency or outage.
- **Big-tech has still not entered wine-specific recommendation natively** (Apple, Google, Amazon) — unchanged, but worth continued monitoring given adjacent platform-AI build-out (Yelp, Instacart Clementine, Google Maps dining assistants).

---

## Recommended Differentiators for Vinster

Each item below is marked **BUILT** (confirmed in the code on `main`), **BUILT BUT NOT LIVE** (code exists but is gated off), or **PROPOSED** (not found in the code at all), with an honest note on how defensible it really is given this cycle's research.

1. **Cellar-aware food pairing — BUILT** (`app/chef/find-pairing.tsx`, `supabase/functions/food-wine-pairing`). **Defensibility: moderate, still declining** as more of this cycle's newly-found indie apps (Decanto, Eno, Grape Base, MyWineGuide) also do some version of recipe/wine pairing, even if none does it cellar-aware at Vinster's breadth.
2. **One-transaction cellar-move engine, lineup "Compare Wines," and the broader rack/bin/alt-cellar management system — BUILT.** **Defensibility: real but narrow**, same assessment as last cycle — genuine day-to-day UX polish, not a visible market differentiator to someone outside an existing deep cellar.
3. **A hand-curated, rename-guarded wine-catalogue data-quality layer, now with an explicit fallback when the Wine-Searcher vendor relationship fails — BUILT.** **Defensibility: real as resilience, still structurally tiny as a moat** next to Vivino's 20M+ or CellarTracker's 5M+ wine databases — but the new fallback-on-vendor-failure engineering is itself a small, genuine point of operational maturity most of the small indie competitors in this report almost certainly lack.
4. **Cellar-aware recipe generation — PROPOSED, not built.** Re-confirmed this cycle, thirteenth consecutive check, zero cellar awareness in `generate-pairings`. Still the single clearest "build this next" item in this entire report series, and — if Vinster is now live — now a gap real users could notice rather than only a hypothetical one.
5. **A combined wine + cellar + recipe-generation product in one app — BUILT (breadth), and now possibly live rather than purely PROPOSED as a market position.** This is the most important change in framing this cycle: if the App Store listing finding holds up, Vinster's breadth can start, for the first time in this series, to be tested against real users rather than asserted only from the code. **It has not yet been validated**: zero ratings, zero reviews, no confirmed download count. The honest statement is "potentially live, unproven" — a meaningfully different, and more promising, status than "not live," but still a long way from "differentiated in the market."
6. **A monetization model — PROPOSED, not built, not even sketched in code.** Unchanged, and now more urgent than in any prior cycle if real users may be starting to encounter the app.
7. **A live community feature — BUILT BUT NOT LIVE.** Unchanged — and now a concrete discrepancy if the live App Store listing's own description ("reviews can be... shared with the Vinster community") oversells a switched-off feature to any real downloader.
8. **Restaurant/retailer-facing B2B licensing of the same AI engine — PROPOSED.** Unchanged; sommelier.bot's and Preferabli's continued build-out keep proving this model viable for others, not yet attempted by Vinster.

---

## Sources

**Wine apps:**
- Vivino About page (updated user/scan/wine figures): https://www.vivino.com/en/about
- Vivino billionth-scan milestone (date unverified): https://www.meininger.de/de/weinwirtschaft/news/vivino-feiert-jubilaeum
- CellarTracker "New Chapter" founder message (undated): https://cellartracker.com/m/content/87
- CellarTracker business-model background: https://uschamber.com/co/good-company/the-leap/cellartracker-ai-user-growth
- VNYRD launch profile: https://alleywatch.com/2026/12/vnyrd-wine-discovery-app-ai-wine-assistant-label-scanner-joe-patz-vineyard/
- Sommplicity profile: https://www.axios.com/local/chicago/2026/12/17/sommplicity-wine-app-gina-biernacki-chicago-wine-tasting
- sommelier.bot "AI Wine Agent" launch: https://www.openpr.com/news/4349775/sommelier-bot-unveils-the-industry-s-most-advanced-ai-wine ; https://sommelier.bot/?p=6139
- Cru Uncorked AI-vs-sommelier accuracy test: https://www.restaurantbusinessonline.com/food/ai-vs-sommeliers-guests-cru-uncorked-compare-rate-wine-pairings
- OpenTable Concierge MAU restatement: https://www.restaurantonline.co.uk/Article/2026/07/22/opentable-expands-its-ai-dining-assistant-concierge/
- Resy wineries/business page: https://www.resy.com/join/wineries
- IWSR H1 2026 data (unchanged, re-confirmed no newer release): https://www.vinetur.com/en/20261207112738/alcohol-sales-volumes-fell-1-across-major-markets-in-the-first-half-of-2026.html

**Food / recipe apps:**
- Ollie shutdown confirmation: https://techcrunch.com/2026/10/30/ollie-a-privacy-focused-ai-assistant-is-shutting-down/
- MasterCook → Cook'n subscriber transfer: https://www.dvo.com/mastercook-sub-transfer-success.php
- SideChef company profile (Nov 2026): https://wellfound.com/company/sidechef
- Samsung Food free-tier update (Dec 2025, not this cycle): https://www.sammobile.com/news/samsung-food-update-massive-gift-free-users/
- Decanto wine & food pairing app: App Store listing (searched, not independently URL-captured this cycle)
- Vinomat App Store listing: https://apps.apple.com/app/id6480037842

**Vinster's own public listings (the cycle's central finding — see opening note for confidence caveats):**
- Apple App Store listing: https://apps.apple.com/app/id6763607127
- Google Play listing (via third-party aggregator chrome-stats.com): https://chrome-stats.com/d/com.vinster.app
- Vinster marketing site (not independently fetched this cycle due to session network policy): https://www.vinsterapp.com/

**Codebase (internal, for grounding Vinster's own feature claims):**
- `Vinster Technical Handover Report.md` (last edited 2026-12-16; "not yet live" line now stale pending team verification)
- `eas.json` (iOS `ascAppId` matching the App Store listing found above; Android submit track still `"internal"`)
- `app.json` (version `2.0.3`)
- `src/constants/features.ts` (`COMMUNITY_ENABLED`, `GATHER_LOCKED`)
- `supabase/functions/generate-pairings/`, `supabase/functions/food-wine-pairing/` (cellar-awareness distinction, re-confirmed)
- `src/api/partners.ts`, `src/api/merchantLinks.ts` (monetization-adjacent, non-paywall code)
- `supabase/migrations/181–184` (Wine-Searcher outage handling, short-search indexing, shared-cellar filters)
- Git log, `main` branch, commits dated 2026-12-16 through 2026-12-23 (43 commits)
