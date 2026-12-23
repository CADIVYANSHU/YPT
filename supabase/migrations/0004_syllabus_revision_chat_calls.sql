-- Study Together: syllabus, revision, question targets and private conversations.
create table if not exists public.syllabus_nodes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  subject_id uuid not null references public.subjects(id) on delete cascade,
  parent_id uuid null references public.syllabus_nodes(id) on delete cascade,
  node_type text not null default 'topic' check (node_type in ('course','subject','chapter','topic','subtopic','question')),
  title text not null check (char_length(trim(title)) between 1 and 180),
  notes text null,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists syllabus_nodes_owner_subject_idx on public.syllabus_nodes(user_id, subject_id, parent_id, sort_order);
alter table public.study_sessions add column if not exists syllabus_node_id uuid null references public.syllabus_nodes(id) on delete set null;
alter table public.study_sessions add column if not exists questions_completed integer not null default 0 check (questions_completed >= 0);
create table if not exists public.revision_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  syllabus_node_id uuid not null references public.syllabus_nodes(id) on delete cascade,
  target_date date not null,
  target_repetitions integer not null default 1 check (target_repetitions between 1 and 100),
  completed_repetitions integer not null default 0 check (completed_repetitions >= 0),
  status text not null default 'planned' check (status in ('planned','in_progress','completed','missed')),
  notes text null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists revision_plans_owner_date_idx on public.revision_plans(user_id, target_date);
create table if not exists public.question_targets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  syllabus_node_id uuid not null references public.syllabus_nodes(id) on delete cascade,
  target_count integer not null check (target_count > 0),
  completed_count integer not null default 0 check (completed_count >= 0),
  due_at timestamptz not null,
  status text not null default 'active' check (status in ('active','met','missed','cancelled')),
  audited_at timestamptz null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists question_targets_owner_due_idx on public.question_targets(user_id, due_at);
create table if not exists public.direct_chat_requests (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references auth.users(id) on delete cascade,
  recipient_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted','declined','blocked')),
  created_at timestamptz not null default now(),
  responded_at timestamptz null,
  check (sender_id <> recipient_id)
);
create index if not exists direct_chat_requests_recipient_idx on public.direct_chat_requests(recipient_id, status);
create table if not exists public.direct_messages (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.direct_chat_requests(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 4000),
  created_at timestamptz not null default now()
);
create index if not exists direct_messages_request_created_idx on public.direct_messages(request_id, created_at);
create table if not exists public.voice_call_requests (
  id uuid primary key default gen_random_uuid(),
  chat_request_id uuid not null references public.direct_chat_requests(id) on delete cascade,
  caller_id uuid not null references auth.users(id) on delete cascade,
  recipient_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'ringing' check (status in ('ringing','accepted','declined','ended','missed')),
  call_type text not null default 'audio' check (call_type in ('audio','video')),
  started_at timestamptz null,
  ended_at timestamptz null,
  created_at timestamptz not null default now()
);
create index if not exists voice_call_requests_recipient_idx on public.voice_call_requests(recipient_id, status);
create table if not exists public.call_signals (
  id uuid primary key default gen_random_uuid(),
  call_id uuid not null references public.voice_call_requests(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  signal jsonb not null,
  created_at timestamptz not null default now()
);
create index if not exists call_signals_call_created_idx on public.call_signals(call_id, created_at);
alter table public.syllabus_nodes enable row level security;
alter table public.revision_plans enable row level security;
alter table public.question_targets enable row level security;
alter table public.direct_chat_requests enable row level security;
alter table public.direct_messages enable row level security;
alter table public.voice_call_requests enable row level security;
alter table public.call_signals enable row level security;
drop policy if exists syllabus_nodes_owner_all on public.syllabus_nodes;
create policy syllabus_nodes_owner_all on public.syllabus_nodes for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists revision_plans_owner_all on public.revision_plans;
create policy revision_plans_owner_all on public.revision_plans for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists question_targets_owner_all on public.question_targets;
create policy question_targets_owner_all on public.question_targets for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists direct_chat_requests_participant_select on public.direct_chat_requests;
create policy direct_chat_requests_participant_select on public.direct_chat_requests for select using (auth.uid() in (sender_id, recipient_id));
drop policy if exists direct_chat_requests_sender_insert on public.direct_chat_requests;
create policy direct_chat_requests_sender_insert on public.direct_chat_requests for insert with check (auth.uid() = sender_id);
drop policy if exists direct_chat_requests_recipient_update on public.direct_chat_requests;
create policy direct_chat_requests_recipient_update on public.direct_chat_requests for update using (auth.uid() = recipient_id) with check (auth.uid() = recipient_id);
drop policy if exists direct_messages_participant_select on public.direct_messages;
create policy direct_messages_participant_select on public.direct_messages for select using (exists(select 1 from public.direct_chat_requests r where r.id = request_id and r.status = 'accepted' and auth.uid() in (r.sender_id,r.recipient_id)));
drop policy if exists direct_messages_sender_insert on public.direct_messages;
create policy direct_messages_sender_insert on public.direct_messages for insert with check (auth.uid() = sender_id and exists(select 1 from public.direct_chat_requests r where r.id = request_id and r.status = 'accepted' and auth.uid() in (r.sender_id,r.recipient_id)));
drop policy if exists voice_calls_participant_select on public.voice_call_requests;
create policy voice_calls_participant_select on public.voice_call_requests for select using (auth.uid() in (caller_id,recipient_id));
drop policy if exists voice_calls_caller_insert on public.voice_call_requests;
create policy voice_calls_caller_insert on public.voice_call_requests for insert with check (auth.uid() = caller_id and exists(select 1 from public.direct_chat_requests r where r.id = chat_request_id and r.status = 'accepted' and r.sender_id = caller_id and r.recipient_id = recipient_id));
drop policy if exists voice_calls_participant_update on public.voice_call_requests;
create policy voice_calls_participant_update on public.voice_call_requests for update using (auth.uid() in (caller_id,recipient_id)) with check (auth.uid() in (caller_id,recipient_id));
drop policy if exists call_signals_participant_select on public.call_signals;
create policy call_signals_participant_select on public.call_signals for select using (exists(select 1 from public.voice_call_requests c where c.id = call_id and auth.uid() in (c.caller_id,c.recipient_id)));
drop policy if exists call_signals_participant_insert on public.call_signals;
create policy call_signals_participant_insert on public.call_signals for insert with check (auth.uid() = sender_id and exists(select 1 from public.voice_call_requests c where c.id = call_id and c.status = 'accepted' and auth.uid() in (c.caller_id,c.recipient_id)));
