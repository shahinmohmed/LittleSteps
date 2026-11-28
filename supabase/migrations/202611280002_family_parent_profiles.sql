-- Private parent contact cards shared only with members of the same family.
create table if not exists public.family_parent_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  family_id uuid not null references public.families(id) on delete cascade,
  email text not null,
  display_name text not null default '',
  parent_role text not null default 'parent' check (parent_role in ('mother','father','parent')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint family_parent_profile_member foreign key (family_id,user_id)
    references public.family_members(family_id,user_id) on delete cascade
);

create index if not exists family_parent_profiles_family_idx
  on public.family_parent_profiles(family_id);

alter table public.family_parent_profiles enable row level security;

drop policy if exists family_parent_profiles_read on public.family_parent_profiles;
create policy family_parent_profiles_read on public.family_parent_profiles
  for select to authenticated
  using (public.is_family_member(family_id));

drop policy if exists family_parent_profiles_insert_own on public.family_parent_profiles;
create policy family_parent_profiles_insert_own on public.family_parent_profiles
  for insert to authenticated
  with check (user_id = (select auth.uid()) and public.is_family_member(family_id));

drop policy if exists family_parent_profiles_update_own on public.family_parent_profiles;
create policy family_parent_profiles_update_own on public.family_parent_profiles
  for update to authenticated
  using (user_id = (select auth.uid()) and public.is_family_member(family_id))
  with check (user_id = (select auth.uid()) and public.is_family_member(family_id));

drop trigger if exists family_parent_profiles_touch_updated_at on public.family_parent_profiles;
create trigger family_parent_profiles_touch_updated_at
  before update on public.family_parent_profiles
  for each row execute function public.touch_updated_at();

grant select, insert, update on public.family_parent_profiles to authenticated;
