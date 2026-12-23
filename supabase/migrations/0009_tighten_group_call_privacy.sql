drop policy if exists group_voice_members_insert on public.group_voice_call_members;
create policy group_voice_members_insert on public.group_voice_call_members
for insert to authenticated with check(
 exists(select 1 from public.group_voice_calls c where c.id=call_id and c.started_by=auth.uid() and public.is_group_member(c.group_id)
   and public.is_group_member_for_user(c.group_id,user_id)
   and (user_id=auth.uid() or exists(select 1 from public.profiles p where p.id=user_id and p.allow_voice_calls=true)))
);
drop policy if exists group_voice_signals_insert on public.group_voice_signals;
create policy group_voice_signals_insert on public.group_voice_signals
for insert to authenticated with check(
 sender_id=auth.uid()
 and exists(select 1 from public.group_voice_calls c where c.id=group_voice_signals.call_id and c.status='active')
 and exists(select 1 from public.group_voice_call_members a join public.group_voice_call_members b on b.call_id=a.call_id
  where a.call_id=group_voice_signals.call_id and a.user_id=sender_id and b.user_id=recipient_id and a.status='accepted' and b.status='accepted')
);