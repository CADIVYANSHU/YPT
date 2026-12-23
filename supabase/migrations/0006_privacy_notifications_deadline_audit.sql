-- Neo-brutalist release foundation: privacy controls, notification inbox and deadline audit.
alter table public.profiles add column if not exists discoverable boolean not null default true;
alter table public.profiles add column if not exists allow_chat_requests boolean not null default true;
alter table public.profiles add column if not exists allow_voice_calls boolean not null default true;

create table if not exists public.study_notifications (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 notification_type text not null check(notification_type in ('question_target_met','question_target_missed','revision_due','revision_missed','chat_request','call_request')),
 title text not null,
 body text not null,
 reference_id uuid null,
 read_at timestamptz null,
 created_at timestamptz not null default now()
);
create index if not exists study_notifications_user_created_idx on public.study_notifications(user_id,created_at desc);
alter table public.study_notifications enable row level security;
drop policy if exists study_notifications_owner_select on public.study_notifications;
create policy study_notifications_owner_select on public.study_notifications for select to authenticated using(user_id=auth.uid());
drop policy if exists study_notifications_owner_update on public.study_notifications;
create policy study_notifications_owner_update on public.study_notifications for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());

create or replace function public.audit_study_deadlines()
returns void language plpgsql security definer set search_path=public
as $$
begin
 update public.question_targets
 set status='missed', audited_at=now(), updated_at=now()
 where status='active' and due_at < now() and completed_count < target_count;
 insert into public.study_notifications(user_id,notification_type,title,body,reference_id)
 select q.user_id,'question_target_missed','Question target missed',
        'You completed '||q.completed_count||' of '||q.target_count||' questions before the deadline.',
        q.id
 from public.question_targets q
 where q.status='missed' and q.audited_at >= now()-interval '2 minutes'
 and not exists(select 1 from public.study_notifications n where n.reference_id=q.id and n.notification_type='question_target_missed');
 update public.revision_plans
 set status='missed',updated_at=now()
 where status in ('planned','in_progress') and target_date < current_date and completed_repetitions < target_repetitions;
 insert into public.study_notifications(user_id,notification_type,title,body,reference_id)
 select r.user_id,'revision_missed','Revision deadline passed',
        'You completed '||r.completed_repetitions||' of '||r.target_repetitions||' planned revisions.',
        r.id
 from public.revision_plans r
 where r.status='missed'
 and not exists(select 1 from public.study_notifications n where n.reference_id=r.id and n.notification_type='revision_missed');
end;
$$;
revoke all on function public.audit_study_deadlines() from public,anon,authenticated;

create or replace function public.notify_question_target_met()
returns trigger language plpgsql security definer set search_path=public
as $$
begin
 if new.completed_count >= new.target_count and old.completed_count < old.target_count then
  new.status:='met'; new.audited_at:=now();
  insert into public.study_notifications(user_id,notification_type,title,body,reference_id)
  values(new.user_id,'question_target_met','Question target achieved',
         'You completed your target of '||new.target_count||' questions.',new.id);
 end if;
 return new;
end;
$$;
drop trigger if exists trg_question_target_met on public.question_targets;
create trigger trg_question_target_met before update of completed_count on public.question_targets
for each row execute function public.notify_question_target_met();

-- Enable deadline auditing every 15 minutes where pg_cron is available.
do $$
begin
 create extension if not exists pg_cron with schema pg_catalog;
 if exists(select 1 from pg_extension where extname='pg_cron') then
  if not exists(select 1 from cron.job where jobname='study-together-deadline-audit') then
   perform cron.schedule('study-together-deadline-audit','*/15 * * * *','select public.audit_study_deadlines()');
  end if;
 end if;
exception when others then
 raise notice 'pg_cron unavailable; deadline audit remains callable by app: %',sqlerrm;
end $$;

-- Requests are only accepted when the recipient has enabled the corresponding privacy setting.
drop policy if exists direct_chat_requests_sender_insert on public.direct_chat_requests;
create policy direct_chat_requests_sender_insert on public.direct_chat_requests
for insert to authenticated with check (
 auth.uid()=sender_id and exists(select 1 from public.profiles p where p.id=recipient_id and p.allow_chat_requests=true)
);
drop policy if exists voice_calls_caller_insert on public.voice_call_requests;
create policy voice_calls_caller_insert on public.voice_call_requests
for insert to authenticated with check (
 auth.uid()=caller_id
 and exists(select 1 from public.profiles p where p.id=recipient_id and p.allow_voice_calls=true)
 and exists(select 1 from public.direct_chat_requests r where r.id=chat_request_id and r.status='accepted'
  and ((r.sender_id=caller_id and r.recipient_id=voice_call_requests.recipient_id)
    or (r.recipient_id=caller_id and r.sender_id=voice_call_requests.recipient_id)))
);

do $$
begin
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='study_notifications') then
  alter publication supabase_realtime add table public.study_notifications;
 end if;
end $$;
