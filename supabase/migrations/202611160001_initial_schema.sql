-- LittleSteps initial schema. Run in Supabase SQL Editor using the postgres role.
-- Browser clients use only the publishable key; RLS below restricts every family record.
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.families (
  id uuid primary key default gen_random_uuid(), name text not null default 'Our family',
  currency text not null default 'INR' check (currency ~ '^[A-Z]{3}$'), timezone text not null default 'Asia/Kolkata',
  weight_unit text not null default 'kg', height_unit text not null default 'cm', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.family_members (
  id uuid primary key default gen_random_uuid(), family_id uuid not null references public.families(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade, role text not null default 'parent' check(role in ('parent','admin')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique(family_id,user_id), unique(user_id)
);
create table if not exists public.babies (
  id uuid primary key default gen_random_uuid(), family_id uuid not null references public.families(id) on delete cascade,
  name text not null check(length(trim(name)) between 1 and 100), photo_path text, date_of_birth date not null, time_of_birth time,
  sex text check(sex in ('female','male','intersex','unknown') or sex is null), birth_weight_kg numeric(6,3) check(birth_weight_kg between 0 and 20 or birth_weight_kg is null),
  birth_height_cm numeric(5,2) check(birth_height_cm between 0 and 150 or birth_height_cm is null), birth_head_circumference_cm numeric(5,2), blood_group text,
  birth_hospital text, pediatrician_name text, pediatrician_phone text, pediatrician_clinic text, allergies text, special_notes text,
  created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);

create table if not exists public.growth_records (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade,
 measured_at timestamptz not null, weight_kg numeric(7,3) check(weight_kg>0), height_cm numeric(6,2) check(height_cm>0), head_circumference_cm numeric(6,2) check(head_circumference_cm>0), notes text,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now(), check(weight_kg is not null or height_cm is not null or head_circumference_cm is not null)
);
create table if not exists public.feeding_records (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade,
 feed_type text not null check(feed_type in ('breastfeeding','formula','expressed_milk','other')), occurred_at timestamptz not null,
 breast_side text check(breast_side in ('left','right','both') or breast_side is null), left_duration_minutes integer check(left_duration_minutes>=0), right_duration_minutes integer check(right_duration_minutes>=0),
 quantity_ml numeric(8,1) check(quantity_ml>=0), formula_brand text, method text, custom_type text, notes text,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.diaper_records (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, occurred_at timestamptz not null,
 kind text not null check(kind in ('wet','dirty','both')), stool_colour text, stool_consistency text, photo_path text, notes text,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.sleep_records (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, started_at timestamptz not null, ended_at timestamptz,
 sleep_type text not null default 'nap' check(sleep_type in ('nap','night')), notes text,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now(), check(ended_at is null or ended_at>started_at)
);
create unique index if not exists sleep_one_open_session_per_baby on public.sleep_records(baby_id) where ended_at is null;
create table if not exists public.health_records (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, record_type text not null,
 title text not null, occurred_at timestamptz not null, temperature_c numeric(4,1), details text, provider text, attachment_path text,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.vaccinations (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, vaccine_name text not null, dose text,
 scheduled_date date, administered_at timestamptz, provider text, clinic text, next_dose_date date, status text not null default 'scheduled' check(status in ('scheduled','completed','overdue','skipped')),
 notes text, created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.appointments (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, title text not null, provider text, clinic text,
 scheduled_at timestamptz not null, completed_at timestamptz, notes text, created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.medicine_records (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, medicine_name text not null, instructions text,
 start_at timestamptz, end_at timestamptz, schedule_text text, professional text, notes text, created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.purchases (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, product_name text not null, brand text,
 category text not null default 'other', description text, quantity numeric(10,2) not null default 1 check(quantity>0), unit_price numeric(12,2) not null default 0 check(unit_price>=0), total_price numeric(12,2) not null default 0 check(total_price>=0),
 currency text not null default 'INR', purchase_date date not null default current_date, store text, payment_method text, receipt_path text, expires_on date, notes text,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(), family_id uuid not null references public.families(id) on delete cascade, name text not null, brand text, category text not null default 'other', description text,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.inventory (
 id uuid primary key default gen_random_uuid(), family_id uuid not null references public.families(id) on delete cascade, product_id uuid references public.products(id) on delete set null,
 product_name text not null, quantity_available numeric(10,2) not null default 0 check(quantity_available>=0), minimum_quantity numeric(10,2) not null default 0 check(minimum_quantity>=0), quantity_consumed numeric(10,2) not null default 0 check(quantity_consumed>=0), expires_on date,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.shopping_lists (
 id uuid primary key default gen_random_uuid(), family_id uuid not null references public.families(id) on delete cascade, product_name text not null, estimated_price numeric(12,2) check(estimated_price>=0), priority text not null default 'normal' check(priority in ('low','normal','high')),
 is_purchased boolean not null default false, purchased_at timestamptz, purchase_id uuid references public.purchases(id) on delete set null, reminder_at timestamptz, notes text,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.milestones (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, title text not null, milestone_date date not null, description text, photo_path text, notes text,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.diary_entries (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, entry_date date not null, title text, body text, caption text,
 created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.diary_photos (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, diary_entry_id uuid references public.diary_entries(id) on delete cascade,
 storage_path text not null, caption text, taken_at timestamptz, created_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.reminders (
 id uuid primary key default gen_random_uuid(), baby_id uuid not null references public.babies(id) on delete cascade, reminder_type text not null, title text not null, due_at timestamptz not null,
 completed_at timestamptz, details text, notification_enabled boolean not null default false, created_by uuid references auth.users(id) on delete set null, updated_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.family_invitations (
 id uuid primary key default gen_random_uuid(), family_id uuid not null references public.families(id) on delete cascade, token_hash text not null unique,
 created_by uuid not null references auth.users(id) on delete cascade, expires_at timestamptz not null, accepted_at timestamptz, accepted_by uuid references auth.users(id) on delete set null, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);

create index if not exists babies_family_idx on public.babies(family_id);
create index if not exists family_members_user_idx on public.family_members(user_id);
create index if not exists growth_baby_date_idx on public.growth_records(baby_id,measured_at desc);
create index if not exists feeding_baby_date_idx on public.feeding_records(baby_id,occurred_at desc);
create index if not exists diaper_baby_date_idx on public.diaper_records(baby_id,occurred_at desc);
create index if not exists sleep_baby_date_idx on public.sleep_records(baby_id,started_at desc);
create index if not exists health_baby_date_idx on public.health_records(baby_id,occurred_at desc);
create index if not exists vaccinations_baby_schedule_idx on public.vaccinations(baby_id,scheduled_date);
create index if not exists appointments_baby_date_idx on public.appointments(baby_id,scheduled_at);
create index if not exists purchases_baby_date_idx on public.purchases(baby_id,purchase_date desc);
create index if not exists milestones_baby_date_idx on public.milestones(baby_id,milestone_date desc);
create index if not exists diary_baby_date_idx on public.diary_entries(baby_id,entry_date desc);
create index if not exists reminders_baby_due_idx on public.reminders(baby_id,due_at) where completed_at is null;

create or replace function public.is_family_member(target_family uuid) returns boolean language sql stable security definer set search_path=public as $$
 select exists(select 1 from public.family_members m where m.family_id=target_family and m.user_id=(select auth.uid())) $$;
create or replace function public.is_baby_family_member(target_baby uuid) returns boolean language sql stable security definer set search_path=public as $$
 select exists(select 1 from public.babies b join public.family_members m on m.family_id=b.family_id where b.id=target_baby and m.user_id=(select auth.uid())) $$;
create or replace function public.touch_updated_at() returns trigger language plpgsql set search_path=public as $$ begin new.updated_at=now(); if tg_op='INSERT' then if to_jsonb(new) ? 'created_by' then new.created_by=coalesce(new.created_by,auth.uid()); end if; end if; if to_jsonb(new) ? 'updated_by' then new.updated_by=auth.uid(); end if; return new; end $$;
do $$ declare t text; begin foreach t in array array['families','family_members','babies','growth_records','feeding_records','diaper_records','sleep_records','health_records','vaccinations','appointments','medicine_records','purchases','products','inventory','shopping_lists','milestones','diary_entries','diary_photos','reminders','family_invitations'] loop
 execute format('drop trigger if exists set_updated_at on public.%I',t); execute format('create trigger set_updated_at before insert or update on public.%I for each row execute function public.touch_updated_at()',t); end loop; end $$;

create or replace function public.create_family_for_current_user(family_name text default 'Our family') returns uuid language plpgsql security definer set search_path=public as $$
 declare uid uuid := auth.uid(); fid uuid;
 begin if uid is null then raise exception 'Sign in is required'; end if;
 if exists(select 1 from public.family_members where user_id=uid) then raise exception 'You already belong to a family'; end if;
 insert into public.families(name) values(coalesce(nullif(trim(family_name),''),'Our family')) returning id into fid;
 insert into public.family_members(family_id,user_id,role) values(fid,uid,'admin'); return fid; end $$;
create or replace function public.create_family_invitation() returns text language plpgsql security definer set search_path=public,extensions as $$
 declare uid uuid := auth.uid(); fid uuid; raw text := encode(extensions.gen_random_bytes(32),'hex');
 begin select family_id into fid from public.family_members where user_id=uid; if fid is null then raise exception 'You must belong to a family'; end if;
 insert into public.family_invitations(family_id,token_hash,created_by,expires_at) values(fid,encode(extensions.digest(raw,'sha256'),'hex'),uid,now()+interval '7 days'); return raw; end $$;
create or replace function public.accept_family_invitation(invitation_token text) returns uuid language plpgsql security definer set search_path=public,extensions as $$
 declare uid uuid := auth.uid(); inv public.family_invitations%rowtype;
 begin if uid is null then raise exception 'Sign in before accepting an invitation'; end if;
 select * into inv from public.family_invitations where token_hash=encode(extensions.digest(invitation_token,'sha256'),'hex') for update;
 if inv.id is null or inv.accepted_at is not null or inv.expires_at<now() then raise exception 'This invitation is invalid, expired, or already used'; end if;
 if exists(select 1 from public.family_members where user_id=uid) then raise exception 'This account already belongs to a family'; end if;
 insert into public.family_members(family_id,user_id,role) values(inv.family_id,uid,'parent'); update public.family_invitations set accepted_at=now(),accepted_by=uid where id=inv.id; return inv.family_id; end $$;

alter table public.families enable row level security; alter table public.family_members enable row level security; alter table public.babies enable row level security;
create policy family_read on public.families for select to authenticated using(public.is_family_member(id));
create policy family_update on public.families for update to authenticated using(public.is_family_member(id)) with check(public.is_family_member(id));
create policy member_read on public.family_members for select to authenticated using(public.is_family_member(family_id));
create policy babies_family_access on public.babies for all to authenticated using(public.is_family_member(family_id)) with check(public.is_family_member(family_id));
do $$ declare t text; begin foreach t in array array['growth_records','feeding_records','diaper_records','sleep_records','health_records','vaccinations','appointments','medicine_records','purchases','milestones','diary_entries','diary_photos','reminders'] loop
 execute format('alter table public.%I enable row level security',t);
 execute format('create policy family_baby_access on public.%I for all to authenticated using(public.is_baby_family_member(baby_id)) with check(public.is_baby_family_member(baby_id))',t);
end loop; end $$;
do $$ declare t text; begin foreach t in array array['products','inventory','shopping_lists'] loop
 execute format('alter table public.%I enable row level security',t);
 execute format('create policy family_scope_access on public.%I for all to authenticated using(public.is_family_member(family_id)) with check(public.is_family_member(family_id))',t);
end loop; end $$;
alter table public.family_invitations enable row level security;
create policy invitations_read on public.family_invitations for select to authenticated using(public.is_family_member(family_id));

revoke all on function public.create_family_for_current_user(text) from public, anon;
revoke all on function public.create_family_invitation() from public, anon;
revoke all on function public.accept_family_invitation(text) from public, anon;
grant execute on function public.create_family_for_current_user(text) to authenticated;
grant execute on function public.create_family_invitation() to authenticated;
grant execute on function public.accept_family_invitation(text) to authenticated;

-- Private object bucket. Store uploads under <baby UUID>/<opaque filename>.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('baby-private','baby-private',false,10485760,array['image/jpeg','image/png','image/webp','image/heic']) on conflict(id) do nothing;
create policy baby_private_read on storage.objects for select to authenticated using(bucket_id='baby-private' and public.is_baby_family_member(split_part(name,'/',1)::uuid));
create policy baby_private_insert on storage.objects for insert to authenticated with check(bucket_id='baby-private' and public.is_baby_family_member(split_part(name,'/',1)::uuid));
create policy baby_private_update on storage.objects for update to authenticated using(bucket_id='baby-private' and public.is_baby_family_member(split_part(name,'/',1)::uuid)) with check(bucket_id='baby-private' and public.is_baby_family_member(split_part(name,'/',1)::uuid));
create policy baby_private_delete on storage.objects for delete to authenticated using(bucket_id='baby-private' and public.is_baby_family_member(split_part(name,'/',1)::uuid));
