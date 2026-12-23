drop policy if exists voice_calls_caller_insert on public.voice_call_requests;
create policy voice_calls_caller_insert on public.voice_call_requests
for insert with check (
 auth.uid() = caller_id
 and exists (
  select 1 from public.direct_chat_requests r
  where r.id = voice_call_requests.chat_request_id
    and r.status = 'accepted'
    and ((r.sender_id = voice_call_requests.caller_id and r.recipient_id = voice_call_requests.recipient_id)
      or (r.recipient_id = voice_call_requests.caller_id and r.sender_id = voice_call_requests.recipient_id))
 )
);
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='direct_chat_requests') then
    alter publication supabase_realtime add table public.direct_chat_requests;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='direct_messages') then
    alter publication supabase_realtime add table public.direct_messages;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='voice_call_requests') then
    alter publication supabase_realtime add table public.voice_call_requests;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='call_signals') then
    alter publication supabase_realtime add table public.call_signals;
  end if;
end $$;