-- 184 — "Share the cellar with your bespoke filters?" (owner, 2026-12-17)
--
-- Each cellar invite says whether the owner's own Full Cellar List filters
-- (library_filters scope 'cellar') go with the cellar. Members of a shared
-- cellar then see the owner's filters only when this is on — read-only — and
-- never their own filters (those belong to their own cellar).
alter table public.cellar_members
  add column if not exists share_filters boolean not null default false;

-- Members may READ the owner's cellar filters when the owner shares them.
-- (Writes stay owner-only through the existing *_own policies.)
drop policy if exists library_filters_shared_read on public.library_filters;
create policy library_filters_shared_read on public.library_filters
  for select
  using (
    scope = 'cellar'
    and exists (
      select 1 from public.cellar_members m
      where m.owner_id = library_filters.user_id
        and m.member_id = auth.uid()
        and m.status = 'accepted'
        and m.share_filters
    )
  );

drop policy if exists library_filter_items_shared_read on public.library_filter_items;
create policy library_filter_items_shared_read on public.library_filter_items
  for select
  using (
    exists (
      select 1
      from public.library_filters f
      join public.cellar_members m on m.owner_id = f.user_id
      where f.id = library_filter_items.filter_id
        and f.scope = 'cellar'
        and m.member_id = auth.uid()
        and m.status = 'accepted'
        and m.share_filters
    )
  );
