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
revoke all on function public.notify_question_target_met() from public,anon,authenticated;