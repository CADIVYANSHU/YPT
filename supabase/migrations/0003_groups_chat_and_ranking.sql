create or replace function public.is_group_member(p_group_id uuid)
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.group_members gm where gm.group_id=p_group_id and gm.user_id=auth.uid()); $$;
revoke all on function public.is_group_member(uuid) from public;
grant execute on function public.is_group_member(uuid) to authenticated;

drop policy if exists "Members read own membership" on public.group_members;
drop policy if exists group_members_read_group on public.group_members;
create policy group_members_read_group on public.group_members for select to authenticated using(user_id=auth.uid() or public.is_group_member(group_id));
drop policy if exists groups_read_owner_or_member on public.study_groups;
create policy groups_read_owner_or_member on public.study_groups for select to authenticated using(owner_id=auth.uid() or public.is_group_member(id));

create or replace function public.join_study_group(p_invite_code text)
returns uuid language plpgsql security definer set search_path=public
as $$
declare v_group_id uuid; v_max integer; v_count integer;
begin
 if auth.uid() is null then raise exception 'Sign in required'; end if;
 select id,max_members into v_group_id,v_max from public.study_groups where invite_code=p_invite_code;
 if v_group_id is null then raise exception 'Invalid invite code'; end if;
 select count(*) into v_count from public.group_members where group_id=v_group_id;
 if v_count>=v_max then raise exception 'This group is full'; end if;
 insert into public.group_members(group_id,user_id,role) values(v_group_id,auth.uid(),'member') on conflict(group_id,user_id) do nothing;
 return v_group_id;
end; $$;
revoke all on function public.join_study_group(text) from public;
grant execute on function public.join_study_group(text) to authenticated;

create table if not exists public.group_messages (
 id uuid primary key default gen_random_uuid(), group_id uuid not null references public.study_groups(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade, body text not null check(length(body) between 1 and 2000),
 created_at timestamptz not null default now()
);
create index if not exists group_messages_group_created_idx on public.group_messages(group_id,created_at desc);
alter table public.group_messages enable row level security;
drop policy if exists group_messages_read_members on public.group_messages;
create policy group_messages_read_members on public.group_messages for select to authenticated using(public.is_group_member(group_id));
drop policy if exists group_messages_write_members on public.group_messages;
create policy group_messages_write_members on public.group_messages for insert to authenticated with check(user_id=auth.uid() and public.is_group_member(group_id));

create or replace function public.get_group_leaderboard(p_group_id uuid,p_from timestamptz default '-infinity')
returns table(user_id uuid,username text,display_name text,total_seconds bigint,is_studying boolean)
language plpgsql stable security definer set search_path=public
as $$
begin
 if not public.is_group_member(p_group_id) then raise exception 'Group membership required'; end if;
 return query select gm.user_id,p.username,p.display_name,
 coalesce(sum(case when ss.ended_at is null then greatest(0,extract(epoch from(now()-ss.started_at))::bigint) else coalesce(ss.duration_seconds,0)::bigint end),0)::bigint,
 bool_or(ss.ended_at is null)
 from public.group_members gm join public.profiles p on p.id=gm.user_id
 left join public.study_sessions ss on ss.user_id=gm.user_id and ss.started_at>=p_from and ss.visibility in ('public','friends')
 where gm.group_id=p_group_id group by gm.user_id,p.username,p.display_name order by 4 desc;
end; $$;
revoke all on function public.get_group_leaderboard(uuid,timestamptz) from public;
grant execute on function public.get_group_leaderboard(uuid,timestamptz) to authenticated;

do $$ begin
 if exists(select 1 from pg_publication where pubname='supabase_realtime')
 and not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='group_messages') then
  alter publication supabase_realtime add table public.group_messages;
 end if;
end $$;
