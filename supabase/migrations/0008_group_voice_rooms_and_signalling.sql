create or replace function public.is_group_member_for_user(p_group_id uuid,p_user_id uuid)
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.group_members gm where gm.group_id=p_group_id and gm.user_id=p_user_id); $$;
revoke all on function public.is_group_member_for_user(uuid,uuid) from public;
grant execute on function public.is_group_member_for_user(uuid,uuid) to authenticated;
create table if not exists public.group_voice_calls(id uuid primary key default gen_random_uuid(),group_id uuid not null references public.study_groups(id) on delete cascade,started_by uuid not null references auth.users(id) on delete cascade,status text not null default 'ringing' check(status in ('ringing','active','ended')),created_at timestamptz not null default now(),ended_at timestamptz null);
create table if not exists public.group_voice_call_members(id uuid primary key default gen_random_uuid(),call_id uuid not null references public.group_voice_calls(id) on delete cascade,user_id uuid not null references auth.users(id) on delete cascade,status text not null default 'invited' check(status in ('invited','accepted','declined','left')),invited_at timestamptz not null default now(),joined_at timestamptz null,left_at timestamptz null,unique(call_id,user_id));
create table if not exists public.group_voice_signals(id uuid primary key default gen_random_uuid(),call_id uuid not null references public.group_voice_calls(id) on delete cascade,sender_id uuid not null references auth.users(id) on delete cascade,recipient_id uuid not null references auth.users(id) on delete cascade,signal jsonb not null,created_at timestamptz not null default now(),check(sender_id<>recipient_id));
create index if not exists group_voice_call_members_call_idx on public.group_voice_call_members(call_id,status);
create index if not exists group_voice_signals_recipient_idx on public.group_voice_signals(call_id,recipient_id,created_at);
alter table public.group_voice_calls enable row level security;alter table public.group_voice_call_members enable row level security;alter table public.group_voice_signals enable row level security;
drop policy if exists group_voice_calls_select on public.group_voice_calls;
create policy group_voice_calls_select on public.group_voice_calls for select to authenticated using(public.is_group_member(group_id));
drop policy if exists group_voice_calls_insert on public.group_voice_calls;
create policy group_voice_calls_insert on public.group_voice_calls for insert to authenticated with check(started_by=auth.uid() and public.is_group_member(group_id));
drop policy if exists group_voice_calls_update on public.group_voice_calls;
create policy group_voice_calls_update on public.group_voice_calls for update to authenticated using(started_by=auth.uid()) with check(started_by=auth.uid());
drop policy if exists group_voice_members_select on public.group_voice_call_members;
create policy group_voice_members_select on public.group_voice_call_members for select to authenticated using(exists(select 1 from public.group_voice_calls c where c.id=call_id and public.is_group_member(c.group_id)));
drop policy if exists group_voice_members_insert on public.group_voice_call_members;
create policy group_voice_members_insert on public.group_voice_call_members for insert to authenticated with check(exists(select 1 from public.group_voice_calls c where c.id=call_id and c.started_by=auth.uid() and public.is_group_member(c.group_id) and public.is_group_member_for_user(c.group_id,user_id)));
drop policy if exists group_voice_members_update on public.group_voice_call_members;
create policy group_voice_members_update on public.group_voice_call_members for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists group_voice_signals_select on public.group_voice_signals;
create policy group_voice_signals_select on public.group_voice_signals for select to authenticated using(auth.uid() in(sender_id,recipient_id));
drop policy if exists group_voice_signals_insert on public.group_voice_signals;
create policy group_voice_signals_insert on public.group_voice_signals for insert to authenticated with check(sender_id=auth.uid() and exists(select 1 from public.group_voice_call_members a join public.group_voice_call_members b on b.call_id=a.call_id where a.call_id=group_voice_signals.call_id and a.user_id=sender_id and b.user_id=recipient_id and a.status='accepted' and b.status='accepted'));
do $$ begin
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='group_voice_calls') then alter publication supabase_realtime add table public.group_voice_calls; end if;
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='group_voice_call_members') then alter publication supabase_realtime add table public.group_voice_call_members; end if;
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='group_voice_signals') then alter publication supabase_realtime add table public.group_voice_signals; end if;
end $$;