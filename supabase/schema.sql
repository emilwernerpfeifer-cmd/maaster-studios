-- Maaster Studios public-site backend
-- Run this whole file in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('member','admin')),
  created_at timestamptz not null default now()
);

create or replace function public.maaster_is_admin()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

create or replace function public.maaster_handle_new_user()
returns trigger
language plpgsql security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, role) values (new.id, 'member')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists maaster_on_auth_user_created on auth.users;
create trigger maaster_on_auth_user_created
after insert on auth.users
for each row execute procedure public.maaster_handle_new_user();

create table if not exists public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  sender_name text,
  sender_email text not null,
  subject text not null,
  message text not null,
  user_id uuid references auth.users(id) on delete set null,
  is_read boolean not null default false
);

create table if not exists public.dev_updates (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  project_slug text not null check (project_slug in ('counter-cube-2','dead-horizon','save-the-world')),
  title text not null,
  summary text not null,
  body text not null,
  published boolean not null default false,
  author_id uuid references auth.users(id) on delete set null
);

alter table public.profiles enable row level security;
alter table public.contact_messages enable row level security;
alter table public.dev_updates enable row level security;

drop policy if exists "profiles read self or admin" on public.profiles;
create policy "profiles read self or admin" on public.profiles
for select to authenticated
using (id = auth.uid() or public.maaster_is_admin());

drop policy if exists "public can send contact messages" on public.contact_messages;
create policy "public can send contact messages" on public.contact_messages
for insert to anon, authenticated
with check (
  char_length(btrim(sender_email)) between 5 and 254
  and char_length(btrim(subject)) between 2 and 120
  and char_length(btrim(message)) between 10 and 5000
  and (sender_name is null or char_length(sender_name) <= 80)
  and (user_id is null or user_id = auth.uid())
);

drop policy if exists "admins read contact messages" on public.contact_messages;
create policy "admins read contact messages" on public.contact_messages
for select to authenticated
using (public.maaster_is_admin());

drop policy if exists "admins update contact messages" on public.contact_messages;
create policy "admins update contact messages" on public.contact_messages
for update to authenticated
using (public.maaster_is_admin())
with check (public.maaster_is_admin());

drop policy if exists "public read published updates" on public.dev_updates;
create policy "public read published updates" on public.dev_updates
for select to anon, authenticated
using (published or public.maaster_is_admin());

drop policy if exists "admins create updates" on public.dev_updates;
create policy "admins create updates" on public.dev_updates
for insert to authenticated
with check (public.maaster_is_admin() and author_id = auth.uid());

drop policy if exists "admins update updates" on public.dev_updates;
create policy "admins update updates" on public.dev_updates
for update to authenticated
using (public.maaster_is_admin())
with check (public.maaster_is_admin());

drop policy if exists "admins delete updates" on public.dev_updates;
create policy "admins delete updates" on public.dev_updates
for delete to authenticated
using (public.maaster_is_admin());

grant select on public.profiles to authenticated;
grant insert on public.contact_messages to anon, authenticated;
grant select, update on public.contact_messages to authenticated;
grant select on public.dev_updates to anon, authenticated;
grant insert, update, delete on public.dev_updates to authenticated;
grant execute on function public.maaster_is_admin() to authenticated;

-- After creating your own account, promote ONLY that account to admin:
-- update public.profiles
-- set role = 'admin'
-- where id = (select id from auth.users where email = 'YOUR-EMAIL');
