// The optional note asked for before any share (as a recipe's Pairing Note and
// a cellar list's Cellar Note): askShareNote opens the pop-up (drawn by
// ShareNoteHost in the app root) and resolves with the note, null for "No
// Note", or undefined when the user backs out — then nothing is shared.

export type ShareNoteRequest = {
  // Pop-up title, e.g. "Review Note".
  title: string;
  // What's being shared, shown in gold under the title.
  name?: string | null;
  // A smaller line beneath, e.g. "12 Mar 2026 · London".
  detail?: string | null;
};
type Pending = ShareNoteRequest & { resolve: (note: string | null | undefined) => void };

let listener: ((p: Pending | null) => void) | null = null;
export function registerShareNoteHost(fn: ((p: Pending | null) => void) | null) { listener = fn; }

export function askShareNote(req: ShareNoteRequest): Promise<string | null | undefined> {
  // No host mounted: share without a note rather than not at all.
  if (!listener) return Promise.resolve(null);
  return new Promise((resolve) => listener?.({ ...req, resolve }));
}

// Give the off-screen share card a moment to redraw with the note before it's
// captured (and the pop-up to close).
export const afterNoteRedraw = () => new Promise<void>((r) => setTimeout(r, 350));
