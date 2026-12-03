-- Delta Capital CRM: real filter options for the prospect list.
--
-- The country dropdown was built from the rows on screen, so page 1 only ever
-- offered the countries of its own 50 leads. The source dropdown was four
-- hardcoded values that no imported sheet has ever used. Campaign had no
-- filter at all, even though every imported base carries one.
--
-- This view lists the distinct values across the whole base. security_invoker
-- makes it read as the calling user, so an agent still only sees options from
-- leads they are allowed to read -- a manager's campaign never leaks into an
-- agent's dropdown.

begin;

create or replace view public.lead_filter_options
with (security_invoker = true) as
  select 'campaign'::text as kind, campaign_name as value
  from public.leads
  where coalesce(campaign_name, '') <> '' and is_burned = false
  group by campaign_name
  union all
  select 'source'::text, source
  from public.leads
  where coalesce(source, '') <> '' and is_burned = false
  group by source
  union all
  select 'country'::text, country
  from public.leads
  where coalesce(country, '') <> '' and is_burned = false
  group by country;

grant select on public.lead_filter_options to authenticated;

commit;
