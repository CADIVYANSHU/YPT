create table if not exists public.study_todos (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 title text not null check(length(title) between 1 and 240),
 due_date date not null default current_date,
 priority text not null default 'normal' check(priority in ('low','normal','high')),
 completed_at timestamptz,
 created_at timestamptz not null default now()
);
create index if not exists study_todos_user_due_idx on public.study_todos(user_id,due_date);
alter table public.study_todos enable row level security;
drop policy if exists study_todos_owner_all on public.study_todos;
create policy study_todos_owner_all on public.study_todos for all to authenticated
using(user_id=auth.uid()) with check(user_id=auth.uid());
