-- Feature expansion foundation: day schedule, attendance, invitations, settings and a free virtual store.
-- This migration is intentionally branch-only until reviewed and tested against an isolated database.

create table if not exists public.schedule_blocks (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 title text not null check(length(title) between 1 and 160),
 block_type text not null default 'study' check(block_type in ('study','break','sleep','class','personal','exam')),
 subject_id uuid references public.subjects(id) on delete set null,
 starts_at timestamptz not null,
 ends_at timestamptz not null,
 timezone text not null default 'Asia/Kolkata',
 repeat_rule jsonb not null default '{}'::jsonb,
 color text,
 notes text,
 completed_at timestamptz,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 check(ends_at > starts_at)
);
create index if not exists schedule_blocks_user_start_idx on public.schedule_blocks(user_id,starts_at);
alter table public.schedule_blocks enable row level security;
drop policy if exists schedule_blocks_owner_all on public.schedule_blocks;
create policy schedule_blocks_owner_all on public.schedule_blocks for all to authenticated
 using(user_id=auth.uid()) with check(user_id=auth.uid());

create table if not exists public.attendance_settings (
 user_id uuid primary key references auth.users(id) on delete cascade,
 weekly_goal_days integer not null default 5 check(weekly_goal_days between 1 and 7),
 daily_goal_minutes integer not null default 60 check(daily_goal_minutes between 1 and 1440),
 count_manual_checkin boolean not null default true,
 updated_at timestamptz not null default now()
);
alter table public.attendance_settings enable row level security;
drop policy if exists attendance_settings_owner_all on public.attendance_settings;
create policy attendance_settings_owner_all on public.attendance_settings for all to authenticated
 using(user_id=auth.uid()) with check(user_id=auth.uid());

create table if not exists public.attendance_records (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 attendance_date date not null,
 status text not null default 'present' check(status in ('present','partial','absent','excused')),
 study_minutes integer not null default 0 check(study_minutes>=0),
 source text not null default 'manual' check(source in ('manual','timer','group')),
 note text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 unique(user_id,attendance_date)
);
create index if not exists attendance_user_date_idx on public.attendance_records(user_id,attendance_date desc);
alter table public.attendance_records enable row level security;
drop policy if exists attendance_records_owner_all on public.attendance_records;
create policy attendance_records_owner_all on public.attendance_records for all to authenticated
 using(user_id=auth.uid()) with check(user_id=auth.uid());

create table if not exists public.study_invitations (
 id uuid primary key default gen_random_uuid(),
 sender_id uuid not null references auth.users(id) on delete cascade,
 recipient_id uuid not null references auth.users(id) on delete cascade,
 invitation_type text not null check(invitation_type in ('friend','group','study_room')),
 group_id uuid references public.study_groups(id) on delete cascade,
 call_id uuid references public.group_voice_calls(id) on delete cascade,
 status text not null default 'pending' check(status in ('pending','accepted','declined','cancelled','expired')),
 message text check(message is null or length(message)<=500),
 expires_at timestamptz not null default now()+interval '7 days',
 responded_at timestamptz,
 created_at timestamptz not null default now(),
 check(sender_id<>recipient_id),
 check((invitation_type='group' and group_id is not null) or invitation_type<>'group'),
 check((invitation_type='study_room' and call_id is not null) or invitation_type<>'study_room')
);
create index if not exists study_invites_recipient_status_idx on public.study_invitations(recipient_id,status,created_at desc);
create index if not exists study_invites_sender_idx on public.study_invitations(sender_id,created_at desc);
alter table public.study_invitations enable row level security;
drop policy if exists study_invitations_participant_read on public.study_invitations;
create policy study_invitations_participant_read on public.study_invitations for select to authenticated
 using(sender_id=auth.uid() or recipient_id=auth.uid());
drop policy if exists study_invitations_sender_insert on public.study_invitations;
create policy study_invitations_sender_insert on public.study_invitations for insert to authenticated
 with check(sender_id=auth.uid());
drop policy if exists study_invitations_recipient_update on public.study_invitations;
create policy study_invitations_recipient_update on public.study_invitations for update to authenticated
 using(recipient_id=auth.uid() and status='pending')
 with check(recipient_id=auth.uid() and status in ('accepted','declined'));

create table if not exists public.user_preferences (
 user_id uuid primary key references auth.users(id) on delete cascade,
 appearance jsonb not null default '{"theme":"pastel","density":"comfortable"}'::jsonb,
 timer jsonb not null default '{"mode":"stopwatch","pomodoro_minutes":25,"break_minutes":5}'::jsonb,
 notifications jsonb not null default '{"in_app":true,"browser":false,"daily_reminder":false}'::jsonb,
 privacy jsonb not null default '{}'::jsonb,
 accessibility jsonb not null default '{"reduce_motion":false}'::jsonb,
 updated_at timestamptz not null default now()
);
alter table public.user_preferences enable row level security;
drop policy if exists user_preferences_owner_all on public.user_preferences;
create policy user_preferences_owner_all on public.user_preferences for all to authenticated
 using(user_id=auth.uid()) with check(user_id=auth.uid());

create table if not exists public.store_catalog (
 id uuid primary key default gen_random_uuid(),
 sku text not null unique,
 name text not null,
 description text not null default '',
 category text not null check(category in ('avatar','background','sticker','badge','profile_frame')),
 asset_key text not null,
 points_cost integer not null default 0 check(points_cost>=0),
 is_active boolean not null default true,
 sort_order integer not null default 0,
 created_at timestamptz not null default now()
);
alter table public.store_catalog enable row level security;
drop policy if exists store_catalog_authenticated_read on public.store_catalog;
create policy store_catalog_authenticated_read on public.store_catalog for select to authenticated using(is_active=true);

create table if not exists public.user_inventory (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 catalog_item_id uuid not null references public.store_catalog(id) on delete cascade,
 acquired_at timestamptz not null default now(),
 equipped_at timestamptz,
 unique(user_id,catalog_item_id)
);
create index if not exists user_inventory_owner_idx on public.user_inventory(user_id,acquired_at desc);
alter table public.user_inventory enable row level security;
drop policy if exists user_inventory_owner_read on public.user_inventory;
create policy user_inventory_owner_read on public.user_inventory for select to authenticated using(user_id=auth.uid());

-- Expand notification categories while keeping existing notification rows intact.
alter table public.study_notifications drop constraint if exists study_notifications_notification_type_check;
alter table public.study_notifications add constraint study_notifications_notification_type_check
 check(notification_type in (
  'question_target_met','question_target_missed','revision_due','revision_missed',
  'chat_request','call_request','schedule_reminder','schedule_changed',
  'attendance_reminder','attendance_streak','friend_invite','group_invite',
  'study_room_invite','store_reward','system'
 ));
