-- Run once in Supabase: SQL Editor -> New query -> paste -> Run.
-- First create your admin user: Authentication -> Users -> Add user (tick "Auto Confirm User").
-- Then replace YOUR_EMAIL at the bottom.

create table if not exists public.admins (
  user_id uuid primary key references auth.users on delete cascade
);
alter table public.admins enable row level security;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as
$$ select exists (select 1 from public.admins where user_id = auth.uid()) $$;

-- website content
create table if not exists public.content (
  name text primary key check (name in ('menu','site','builder')),
  data jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by text
);
alter table public.content enable row level security;
create policy "everyone reads content" on public.content for select using (true);
create policy "admins add content" on public.content for insert to authenticated with check (public.is_admin());
create policy "admins change content" on public.content for update to authenticated using (public.is_admin()) with check (public.is_admin());

create or replace function public.stamp_content() returns trigger
language plpgsql set search_path = '' as
$$ begin new.updated_at := now(); new.updated_by := auth.jwt() ->> 'email'; return new; end $$;
create or replace trigger stamp_content before insert or update on public.content
for each row execute function public.stamp_content();

-- anonymous visit and click counter: no IP address, no personal data
create table if not exists public.events (
  id bigint generated always as identity primary key,
  kind text not null check (kind in ('visit','lieferando','wolt','ubereats','phone')),
  at timestamptz not null default now()
);
create index if not exists events_at on public.events (at);
alter table public.events enable row level security;
create policy "everyone counts" on public.events for insert with check (at between now() - interval '1 minute' and now() + interval '1 minute');
create policy "admins read counts" on public.events for select to authenticated using (public.is_admin());

create or replace function public.stats()
returns table (kind text, today bigint, week bigint, month bigint)
language sql stable security invoker set search_path = '' as
$$
  with t as (select date_trunc('day', now() at time zone 'Europe/Berlin') as d)
  select e.kind,
    count(*) filter (where e.at at time zone 'Europe/Berlin' >= t.d),
    count(*) filter (where e.at at time zone 'Europe/Berlin' >= t.d - interval '6 days'),
    count(*)
  from public.events e, t
  where e.at at time zone 'Europe/Berlin' >= t.d - interval '29 days'
  group by e.kind
$$;

-- product photos
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', true, 2097152, array['image/webp','image/jpeg','image/png'])
on conflict (id) do nothing;
create policy "admins upload photos" on storage.objects for insert to authenticated
with check (bucket_id = 'photos' and public.is_admin());

-- table permissions (the policies above still decide which rows each user may touch)
grant usage on schema public to anon, authenticated;
grant select on public.content to anon, authenticated;
grant insert, update on public.content to authenticated;
grant insert on public.events to anon, authenticated;
grant select on public.events to authenticated;
grant execute on function public.is_admin(), public.stats() to authenticated;

-- make yourself admin (replace the address)
insert into public.admins (user_id)
select id from auth.users where email = 'YOUR_EMAIL'
on conflict do nothing;
