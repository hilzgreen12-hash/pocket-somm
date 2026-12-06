// Share one in-flight request between callers asking for the same thing at the
// same time. A second caller for a key that's already running gets the SAME
// promise instead of starting a duplicate (e.g. two screens building the same
// Wine Intel card a few seconds apart — double the cost, and the two compete
// for the same rate limits). Nothing is cached once it settles: a later ask, or
// a retry after a failure, always starts fresh.
const running = new Map<string, Promise<unknown>>();

export function shareInFlight<T>(key: string, start: () => Promise<T>): Promise<T> {
  const existing = running.get(key);
  if (existing) return existing as Promise<T>;
  const p = start().finally(() => { running.delete(key); });
  running.set(key, p);
  return p;
}
