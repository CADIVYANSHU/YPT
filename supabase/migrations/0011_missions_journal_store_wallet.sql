-- Complete the free-first social, journal, mission and virtual-store foundations.
-- Apply only after reviewing against an isolated database. Never seed user accounts.

create table if not exists public.user_wallets (
 user_id uuid primary key references auth.users(id) on delete cascade,
 points bigint not null default 0 check(points>=0),
 updated_at timestamptz not null default now()
);
alter table public.user_wallets enable row level security;
drop policy if exists user_wallets_owner_read on public.user_wallets;
create policy user_wallets_owner_read on public.user_wallets for select to authenticated using(user_id=auth.uid());

create table if not exists public.wallet_transactions (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 delta integer not null check(delta<>0),
 reason text not null check(length(reason) between 1 and 120),
 reference_key text,
 created_at timestamptz not null default now()
);
create unique index if not exists wallet_transaction_idempotency_idx
 on public.wallet_transactions(user_id,reference_key) where reference_key is not null;
create index if not exists wallet_transactions_user_created_idx on public.wallet_transactions(user_id,created_at desc);
alter table public.wallet_transactions enable row level security;
drop policy if exists wallet_transactions_owner_read on public.wallet_transactions;
create policy wallet_transactions_owner_read on public.wallet_transactions for select to authenticated using(user_id=auth.uid());

create or replace function public.award_study_points(p_points integer,p_reason text,p_reference_key text default null)
returns bigint language plpgsql security definer set search_path=public,pg_temp as $$
declare v_balance bigint;
begin
 if auth.uid() is null or p_points not between 1 and 500 or length(coalesce(p_reason,'')) not between 1 and 120 then
  raise exception 'Invalid points award';
 end if;
 insert into public.user_wallets(user_id,points) values(auth.uid(),0) on conflict(user_id) do nothing;
 if p_reference_key is not null and exists(select 1 from public.wallet_transactions where user_id=auth.uid() and reference_key=p_reference_key) then
  select points into v_balance from public.user_wallets where user_id=auth.uid(); return v_balance;
 end if;
 insert into public.wallet_transactions(user_id,delta,reason,reference_key) values(auth.uid(),p_points,p_reason,p_reference_key);
 update public.user_wallets set points=points+p_points,updated_at=now() where user_id=auth.uid() returning points into v_balance;
 return v_balance;
end $$;
revoke all on function public.award_study_points(integer,text,text) from public;
grant execute on function public.award_study_points(integer,text,text) to authenticated;

create or replace function public.purchase_store_item(p_item_id uuid)
returns bigint language plpgsql security definer set search_path=public,pg_temp as $$
declare v_cost integer; v_balance bigint;
begin
 if auth.uid() is null then raise exception 'Sign in required'; end if;
 select points_cost into v_cost from public.store_catalog where id=p_item_id and is_active=true for share;
 if v_cost is null then raise exception 'Item unavailable'; end if;
 insert into public.user_wallets(user_id,points) values(auth.uid(),0) on conflict(user_id) do nothing;
 if exists(select 1 from public.user_inventory where user_id=auth.uid() and catalog_item_id=p_item_id) then
  select points into v_balance from public.user_wallets where user_id=auth.uid(); return v_balance;
 end if;
 update public.user_wallets set points=points-v_cost,updated_at=now() where user_id=auth.uid() and points>=v_cost returning points into v_balance;
 if v_balance is null then raise exception 'Not enough points'; end if;
 insert into public.user_inventory(user_id,catalog_item_id) values(auth.uid(),p_item_id);
 if v_cost>0 then insert into public.wallet_transactions(user_id,delta,reason,reference_key) values(auth.uid(),-v_cost,'Store purchase', 'store:'||p_item_id::text); end if;
 return v_balance;
end $$;
revoke all on function public.purchase_store_item(uuid) from public;
grant execute on function public.purchase_store_item(uuid) to authenticated;

insert into public.store_catalog(sku,name,description,category,asset_key,points_cost,sort_order)
values
 ('pastel-avatar-sun','Sunny','A cheerful profile avatar.','avatar','avatar-sun',40,10),
 ('pastel-bg-lilac','Lilac clouds','A soft lilac profile background.','background','bg-lilac',60,20),
 ('pastel-sticker-star','Little star','A small celebration sticker.','sticker','sticker-star',20,30),
 ('pastel-frame-peach','Peach frame','A warm profile frame.','profile_frame','frame-peach',80,40),
 ('pastel-badge-focus','Focus badge','A badge for consistent study.','badge','badge-focus',100,50)
on conflict(sku) do nothing;

create table if not exists public.study_missions (
 id uuid primary key default gen_random_uuid(),
 group_id uuid not null references public.study_groups(id) on delete cascade,
 created_by uuid not null references auth.users(id) on delete cascade,
 title text not null check(length(title) between 1 and 140),
 description text not null default '',
 mission_type text not null default 'study_minutes' check(mission_type in ('study_minutes','sessions','wake_up','photo_checkin')),
 target_value integer not null default 60 check(target_value between 1 and 100000),
 starts_at timestamptz not null default now(),
 ends_at timestamptz not null,
 status text not null default 'active' check(status in ('active','completed','cancelled')),
 created_at timestamptz not null default now(),
 check(ends_at>starts_at)
);
create index if not exists study_missions_group_dates_idx on public.study_missions(group_id,starts_at,ends_at);
alter table public.study_missions enable row level security;
drop policy if exists study_missions_member_read on public.study_missions;
create policy study_missions_member_read on public.study_missions for select to authenticated
 using(exists(select 1 from public.group_members gm where gm.group_id=study_missions.group_id and gm.user_id=auth.uid()));
drop policy if exists study_missions_leader_insert on public.study_missions;
create policy study_missions_leader_insert on public.study_missions for insert to authenticated
 with check(created_by=auth.uid() and exists(select 1 from public.group_members gm where gm.group_id=study_missions.group_id and gm.user_id=auth.uid() and gm.role in ('owner','admin')));

create table if not exists public.mission_submissions (
 id uuid primary key default gen_random_uuid(),
 mission_id uuid not null references public.study_missions(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 submitted_value integer not null default 0 check(submitted_value>=0),
 proof_note text check(proof_note is null or length(proof_note)<=500),
 submitted_at timestamptz not null default now(),
 unique(mission_id,user_id)
);
alter table public.mission_submissions enable row level security;
drop policy if exists mission_submissions_member_read on public.mission_submissions;
create policy mission_submissions_member_read on public.mission_submissions for select to authenticated
 using(exists(select 1 from public.study_missions m join public.group_members gm on gm.group_id=m.group_id where m.id=mission_submissions.mission_id and gm.user_id=auth.uid()));
drop policy if exists mission_submissions_owner_write on public.mission_submissions;
create policy mission_submissions_owner_write on public.mission_submissions for all to authenticated
 using(user_id=auth.uid() and exists(select 1 from public.study_missions m join public.group_members gm on gm.group_id=m.group_id where m.id=mission_submissions.mission_id and gm.user_id=auth.uid()))
 with check(user_id=auth.uid() and exists(select 1 from public.study_missions m join public.group_members gm on gm.group_id=m.group_id where m.id=mission_submissions.mission_id and gm.user_id=auth.uid()));

create table if not exists public.study_journal_entries (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 entry_date date not null,
 title text not null check(length(title) between 1 and 140),
 body text not null default '' check(length(body)<=10000),
 mood text not null default 'steady' check(mood in ('great','good','steady','low','stressed')),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 unique(user_id,entry_date)
);
create index if not exists study_journal_user_date_idx on public.study_journal_entries(user_id,entry_date desc);
alter table public.study_journal_entries enable row level security;
drop policy if exists study_journal_owner_all on public.study_journal_entries;
create policy study_journal_owner_all on public.study_journal_entries for all to authenticated
 using(user_id=auth.uid()) with check(user_id=auth.uid());

-- Make sure wallet rows exist lazily; balances and purchases remain server-transactional.
