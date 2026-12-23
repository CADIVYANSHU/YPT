-- Award a small, idempotent number of virtual focus points when a real study session ends.
-- No points are issued for simulated or manually inserted activity by this trigger unless a session is completed.
create or replace function public.reward_completed_study_session()
returns trigger language plpgsql security definer set search_path=public,pg_temp as $$
begin
 if old.ended_at is null and new.ended_at is not null and coalesce(new.duration_seconds,0)>=60 then
  perform public.award_study_points(10,'Completed study session',new.id::text);
 end if;
 return new;
end $$;
revoke all on function public.reward_completed_study_session() from public,anon,authenticated;
drop trigger if exists trg_reward_completed_study_session on public.study_sessions;
create trigger trg_reward_completed_study_session after update of ended_at on public.study_sessions
for each row execute function public.reward_completed_study_session();
