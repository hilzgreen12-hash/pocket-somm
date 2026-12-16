import type { ChosenWine } from '../types/wine';
import { wineNameKey, looseWineMatch } from './wineIdentity';
import { chosenHasReview, chosenGroupId } from './reviewModel';

// Helpers for the "you've reviewed this wine before" prompt: when a user
// reviews a wine they already have a review of, the review modals offer to add
// a new dated entry to it or start a separate review.

function norm(s: string | null | undefined): string {
  return (s ?? '').trim().toLowerCase();
}

// A vintage for matching: "NV" / "non vintage" and blank are the same thing — a
// saved scan carries "NV" while a review of the same bottle stores no vintage,
// so a Jean Moutardier Sélection Brut review went unfound (owner, 2026-12-16).
function vintageKey(v: string | number | null | undefined): string {
  const t = norm(v != null ? String(v) : '');
  return /^(nv|n\.v\.?|non[\s-]?vintage)$/.test(t) ? '' : t;
}

interface WineIdentity {
  producer: string | null | undefined;
  wineName: string | null | undefined;
  vintage: string | number | null | undefined;
  // Wine-Searcher id, when known — the authoritative match anchor.
  wsWineId?: string | null;
}

// The most recent chosen_wines row for the same wine and vintage, or null.
// Matches by Wine-Searcher id when both sides carry one, else by an order- and
// placement-independent name key, else by the looser subset match (the same
// wine filed with extra winery/appellation words on one side).
// preferReviewed: prefer a row whose review group holds a real review (so a
// bare pick, or one dismissed from Awaiting Review, isn't opened as an empty
// input when the wine already has a review card); picks are the fallback.
export function findExistingReview(reviews: ChosenWine[], identity: WineIdentity, opts?: { preferReviewed?: boolean }): ChosenWine | null {
  const wantId = identity.wsWineId ?? null;
  const wantKey = wineNameKey(identity.producer, identity.wineName);
  const v = vintageKey(identity.vintage);
  const matches = reviews.filter((r) =>
    vintageKey(r.vintage) === v &&
    ((wantId != null && r.ws_wine_id != null && r.ws_wine_id === wantId) ||
      (!!wantKey && wineNameKey(r.producer, r.wine_name) === wantKey) ||
      looseWineMatch(
        { producer: identity.producer, wineName: identity.wineName, vintage: identity.vintage },
        { producer: r.producer, wineName: r.wine_name, grape: r.grape, vintage: r.vintage },
      )),
  );
  if (matches.length === 0) return null;
  if (opts?.preferReviewed) {
    const reviewedGroups = new Set(reviews.filter(chosenHasReview).map(chosenGroupId));
    const inCards = matches.filter((r) => reviewedGroups.has(chosenGroupId(r)));
    if (inCards.length > 0) return newest(inCards);
  }
  return newest(matches);
}

function newest(matches: ChosenWine[]): ChosenWine {
  return matches.reduce((a, b) =>
    new Date(b.chosen_at).getTime() > new Date(a.chosen_at).getTime() ? b : a,
  );
}

// Pure "what's empty" check for the pre-save prompt. Pass the review's fields
// (the caller omits the optional personal note); returns the labels of the
// empty ones, [] when nothing is missing.
export function missingReviewFields(fields: { label: string; filled: boolean }[]): string[] {
  return fields.filter((f) => !f.filled).map((f) => f.label);
}
