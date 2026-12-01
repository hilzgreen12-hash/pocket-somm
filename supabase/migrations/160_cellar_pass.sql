-- Cellar Pass: a user with a large imported cellar asks for every imported wine
-- to be filled with intel and a label image in one go. Requests come in through
-- the cellar-pass edge function (which emails the owner of Vinster); the owner
-- approves from that email; the user's phone then runs the Pass. Wine-Searcher
-- allows 500 calls a day for the WHOLE app (a wine can take 2+), so all Passes
-- together get at most 100 wines a day, and none at all once the app has used
-- 300 calls in the last 24 hours — scans and wine cards always keep the rest.
-- Enforced here by cellar_pass_claim.

create table if not exists public.cellar_pass_requests (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users(id) on delete cascade,
  cellar_name   text check (char_length(cellar_name) <= 200),
  wine_count    int  not null check (wine_count between 1 and 100000),
  bottle_count  int  not null check (bottle_count between 1 and 1000000),
  note          text check (char_length(note) <= 1000),
  status        text not null default 'requested' check (status in ('requested', 'approved', 'declined', 'done')),
  -- Secret in the approve / decline links of the owner's email. Never readable by the app.
  review_token  uuid not null default gen_random_uuid(),
  created_at    timestamptz not null default now(),
  approved_at   timestamptz,
  -- When the user accepted the Cellar Pass Terms (shown before the first run).
  terms_accepted_at timestamptz,
  finished_at   timestamptz,
  wines_done    int not null default 0,
  -- Wines this Pass claimed on day_date (UTC day).
  day_date      date,
  day_count     int not null default 0
);

create index if not exists cellar_pass_requests_user_idx on public.cellar_pass_requests (user_id, created_at desc);

alter table public.cellar_pass_requests enable row level security;

drop policy if exists cellar_pass_select_own on public.cellar_pass_requests;
create policy cellar_pass_select_own on public.cellar_pass_requests
  for select to authenticated using (auth.uid() = user_id);
-- No insert / update / delete policies: requests are written by the edge
-- function (service role) and progress only through the functions below.

-- Every column except the review token is readable by its owner.
revoke all on public.cellar_pass_requests from anon, authenticated;
grant select (id, user_id, cellar_name, wine_count, bottle_count, note, status, created_at,
              approved_at, terms_accepted_at, finished_at, wines_done, day_date, day_count)
  on public.cellar_pass_requests to authenticated;

-- Claim up to p_wanted wines (max 25 per call) for the caller's approved Pass.
-- Returns how many the phone may now update: 0 when today's shared Pass
-- allowance (100 wines across every Pass) is used, or when Wine-Searcher calls
-- in the last 24 hours have reached 300 of the app's 500.
create or replace function public.cellar_pass_claim(p_pass uuid, p_wanted int)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  r          public.cellar_pass_requests%rowtype;
  today      date := (now() at time zone 'utc')::date;
  all_today  int;
  ws_calls   int;
  granted    int;
begin
  -- One claim at a time across all Passes, so two phones can't both take the last wines.
  perform pg_advisory_xact_lock(hashtext('cellar_pass_claim'));
  select * into r from public.cellar_pass_requests
   where id = p_pass and user_id = auth.uid() and status = 'approved'
     and terms_accepted_at is not null
   for update;
  if not found then
    return 0;
  end if;
  select count(*) into ws_calls from public.function_call_log
   where function_name = 'wine-searcher-api' and called_at > now() - interval '24 hours';
  if ws_calls >= 300 then
    return 0;
  end if;
  select coalesce(sum(day_count), 0) into all_today from public.cellar_pass_requests
   where day_date = today;
  granted := greatest(0, least(coalesce(p_wanted, 0), 25, 100 - all_today));
  update public.cellar_pass_requests
     set day_count = case when day_date = today then day_count else 0 end + granted,
         day_date = today,
         wines_done = wines_done + granted
   where id = p_pass;
  return granted;
end;
$$;

-- The user accepted the Cellar Pass Terms for their approved Pass.
create or replace function public.cellar_pass_accept_terms(p_pass uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.cellar_pass_requests
     set terms_accepted_at = coalesce(terms_accepted_at, now())
   where id = p_pass and user_id = auth.uid() and status = 'approved';
end;
$$;

-- The phone found no imported wine left to fill: the Pass is complete.
create or replace function public.cellar_pass_finish(p_pass uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.cellar_pass_requests
     set status = 'done', finished_at = now()
   where id = p_pass and user_id = auth.uid() and status = 'approved';
end;
$$;

revoke all on function public.cellar_pass_claim(uuid, int) from public, anon;
revoke all on function public.cellar_pass_finish(uuid) from public, anon;
revoke all on function public.cellar_pass_accept_terms(uuid) from public, anon;
grant execute on function public.cellar_pass_accept_terms(uuid) to authenticated;
grant execute on function public.cellar_pass_claim(uuid, int) to authenticated;
grant execute on function public.cellar_pass_finish(uuid) to authenticated;
