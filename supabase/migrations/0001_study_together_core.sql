create extension if not exists pgcrypto;

create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text, username text unique, avatar_url text,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.subjects (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 name text not null, color text not null default '#278b63',
 created_at timestamptz not null default now(), unique(user_id,name)
);
create table if not exists public.study_sessions (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 subject_id uuid references public.subjects(id) on delete set null,
 started_at timestamptz not null default now(), ended_at timestamptz,
 duration_seconds integer not null default 0 check(duration_seconds>=0),
 session_type text not null default 'study' check(session_type in ('study','break')),
 created_at timestamptz not null default now()
);
create index if not exists sessions_user_started on public.study_sessions(user_id,started_at desc);
create table if not exists public.study_goals (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 subject_id uuid references public.subjects(id) on delete set null,
 title text not null, due_date date not null default current_date,
 priority text not null default 'normal', completed_at timestamptz,
 created_at timestamptz not null default now()
);
create index if not exists goals_user_due on public.study_goals(user_id,due_date);
create table if not exists public.study_groups (
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade,
 name text not null, description text, visibility text not null default 'private' check(visibility in ('private','public')),
 created_at timestamptz not null default now()
);
create table if not exists public.group_members (
 group_id uuid not null references public.study_groups(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 role text not null default 'member', joined_at timestamptz not null default now(), primary key(group_id,user_id)
);
create table if not exists public.friendships (
 id uuid primary key default gen_random_uuid(), requester_id uuid not null references auth.users(id) on delete cascade,
 addressee_id uuid not null references auth.users(id) on delete cascade,
 status text not null default 'pending' check(status in ('pending','accepted','declined','blocked')),
 created_at timestamptz not null default now(), unique(requester_id,addressee_id), check(requester_id<>addressee_id)
);
create table if not exists public.group_messages (
 id uuid primary key default gen_random_uuid(), group_id uuid not null references public.study_groups(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 body text not null check(length(body) between 1 and 2000), created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.subjects enable row level security;
alter table public.study_sessions enable row level security;
alter table public.study_goals enable row level security;
alter table public.study_groups enable row level security;
alter table public.group_members enable row level security;
alter table public.friendships enable row level security;
alter table public.group_messages enable row level security;

drop policy if exists profile_read_authenticated on public.profiles;
create policy profile_read_authenticated on public.profiles for select to authenticated using(true);
drop policy if exists profile_update_self on public.profiles;
create policy profile_update_self on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
drop policy if exists subjects_owner_all on public.subjects;
create policy subjects_owner_all on public.subjects for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists sessions_owner_all on public.study_sessions;
create policy sessions_owner_all on public.study_sessions for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists goals_owner_all on public.study_goals;
create policy goals_owner_all on public.study_goals for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());

-- Membership access is implemented with SECURITY DEFINER predicates to avoid recursive RLS policies.
create or replace function public.is_group_member(gid uuid) returns boolean
language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.group_members where group_id=gid and user_id=auth.uid()); $$;
revoke all on function public.is_group_member(uuid) from public;
grant execute on function public.is_group_member(uuid) to authenticated;

drop policy if exists groups_read_access on public.study_groups;
create policy groups_read_access on public.study_groups for select to authenticated using(visibility='public' or owner_id=auth.uid() or public.is_group_member(id));
drop policy if exists groups_insert_owner on public.study_groups;
create policy groups_insert_owner on public.study_groups for insert to authenticated with check(owner_id=auth.uid());
drop policy if exists groups_update_owner on public.study_groups;
create policy groups_update_owner on public.study_groups for update to authenticated using(owner_id=auth.uid()) with check(owner_id=auth.uid());
drop policy if exists groups_delete_owner on public.study_groups;
create policy groups_delete_owner on public.study_groups for delete to authenticated using(owner_id=auth.uid());

drop policy if exists members_read_self_or_group on public.group_members;
create policy members_read_self_or_group on public.group_members for select to authenticated using(user_id=auth.uid() or public.is_group_member(group_id));
drop policy if exists members_insert_self_public on public.group_members;
create policy members_insert_self_public on public.group_members for insert to authenticated with check(user_id=auth.uid() and exists(select 1 from public.study_groups g where g.id=group_id and g.visibility='public'));
drop policy if exists members_delete_self_or_owner on public.group_members;
create policy members_delete_self_or_owner on public.group_members for delete to authenticated using(user_id=auth.uid() or exists(select 1 from public.study_groups g where g.id=group_id and g.owner_id=auth.uid()));

drop policy if exists friendships_read_participants on public.friendships;
create policy friendships_read_participants on public.friendships for select to authenticated using(requester_id=auth.uid() or addressee_id=auth.uid());
drop policy if exists friendships_insert_requester on public.friendships;
create policy friendships_insert_requester on public.friendships for insert to authenticated with check(requester_id=auth.uid());
drop policy if exists friendships_update_participants on public.friendships;
create policy friendships_update_participants on public.friendships for update to authenticated using(requester_id=auth.uid() or addressee_id=auth.uid()) with check(requester_id=auth.uid() or addressee_id=auth.uid());
drop policy if exists friendships_delete_participants on public.friendships;
create policy friendships_delete_participants on public.friendships for delete to authenticated using(requester_id=auth.uid() or addressee_id=auth.uid());

drop policy if exists messages_read_group_members on public.group_messages;
create policy messages_read_group_members on public.group_messages for select to authenticated using(public.is_group_member(group_id));
drop policy if exists messages_insert_group_members on public.group_messages;
create policy messages_insert_group_members on public.group_messages for insert to authenticated with check(user_id=auth.uid() and public.is_group_member(group_id));

create or replace function public.create_profile_for_new_user() returns trigger
language plpgsql security definer set search_path=public
as $$ begin insert into public.profiles(id,display_name) values(new.id,coalesce(new.raw_user_meta_data->>'display_name','')) on conflict(id) do nothing; return new; end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.create_profile_for_new_user();
