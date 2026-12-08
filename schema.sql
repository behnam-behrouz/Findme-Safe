-- FindMe Safe: initial Supabase schema (review before production)
create extension if not exists pgcrypto;

create table public.person_profiles (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  public_token_hash text not null unique,
  display_name text not null,
  preferred_language text not null default 'de'
    check (preferred_language in ('de','en','fa','uk','ru')),
  help_message text,
  caregiver_phone text,
  show_caregiver_phone boolean not null default false,
  status text not null default 'active' check (status in ('active','disabled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.scan_events (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.person_profiles(id) on delete cascade,
  scanned_at timestamptz not null default now(),
  location_shared boolean not null default false,
  latitude double precision,
  longitude double precision,
  -- Do not retain IP addresses or precise location by default.
  created_at timestamptz not null default now(),
  constraint location_requires_consent check (
    (location_shared = false and latitude is null and longitude is null)
    or (location_shared = true)
  )
);

alter table public.person_profiles enable row level security;
alter table public.scan_events enable row level security;

-- Owner can manage only their own profiles.
create policy "owners manage own profiles"
on public.person_profiles for all
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

-- Owners can read scan events for their own profiles.
create policy "owners read own scan events"
on public.scan_events for select
using (exists (
  select 1 from public.person_profiles p
  where p.id = profile_id and p.owner_id = auth.uid()
));

-- IMPORTANT:
-- Do not expose public_token_hash, private contact details, or raw profile rows
-- through an anonymous SELECT policy. Implement a server-side lookup endpoint
-- that hashes and validates the presented random token, returns a strict
-- allow-list of public fields, and records a scan event.
-- Notification delivery must happen server-side after rate limiting.
-- Never put the Supabase service-role key in browser code.
