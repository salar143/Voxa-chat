alter table public.messages
  add column if not exists read boolean;

update public.messages
set read = false
where read is null;

alter table public.messages
  alter column read set default false,
  alter column read set not null;

create or replace function public.voxa_mark_messages_read(p_sender_id text)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  updated_count integer;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  update public.messages
  set read = true
  where receiver_id::text = auth.uid()::text
    and sender_id::text = p_sender_id
    and read is distinct from true;

  get diagnostics updated_count = row_count;
  return updated_count;
end;
$$;

revoke all on function public.voxa_mark_messages_read(text) from public, anon;
grant execute on function public.voxa_mark_messages_read(text) to authenticated;
