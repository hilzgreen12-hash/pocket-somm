-- 166: "Known" means a catalogue entry Vinster has checked.
--
-- After the restaurant-list catalogue sweep (1,669 wines, 'needs_review'),
-- most producers on a list counted as known, so the shortlist and the picking
-- step could no longer tell an established name from an unchecked one. Rows
-- still awaiting review stay searchable but don't count as known until the
-- web check confirms them.

create or replace function public.list_wine_knowledge(p_wines jsonb)
returns table (idx int, known_producer boolean, critic_score int)
language sql
stable
security definer
set search_path = public
as $$
  with list as (
    select (e.ordinality - 1)::int as i,
           public.norm_producer(e.value->>'producer') as producer,
           lower(public.unaccent('public.unaccent'::regdictionary, coalesce(e.value->>'name', e.value->>'wineName', ''))) as wine,
           substring(coalesce(e.value->>'vintage', '') from '(19|20)[0-9]{2}') as vintage
      from jsonb_array_elements(p_wines) with ordinality e
  )
  select l.i,
         l.producer is not null and (
           -- Same name, after folding and dropping a leading house word.
           exists (select 1 from public.wines_catalog c
                    where c.producer_norm = l.producer
                      and coalesce(c.verification_status, '') not in ('implausible', 'needs_review'))
           -- The list gives fewer words ("Thevenet", "Vieux Telegraphe"): a
           -- catalogue producer with the same last word that contains them all.
           or (length(l.producer) >= 6 and exists (
                select 1 from public.wines_catalog c
                 where c.producer_tail = regexp_replace(l.producer, '^.* ', '')
                   and (' ' || c.producer_norm || ' ') like ('% ' || l.producer || ' %')
                   and coalesce(c.verification_status, '') not in ('implausible', 'needs_review')))
         ),
         (select max(f.critic_score)::int
            from public.wine_vintage_facts f
           where f.producer_norm = l.producer
             and f.vintage = l.vintage
             and f.critic_score between 50 and 100
             and (f.wine_name is null
                  or l.wine like ('%' || lower(public.unaccent('public.unaccent'::regdictionary, f.wine_name)) || '%')
                  or lower(public.unaccent('public.unaccent'::regdictionary, f.wine_name)) like ('%' || l.wine || '%')))
    from list l
   order by l.i;
$$;

revoke all on function public.list_wine_knowledge(jsonb) from public, anon, authenticated;
grant execute on function public.list_wine_knowledge(jsonb) to service_role;
