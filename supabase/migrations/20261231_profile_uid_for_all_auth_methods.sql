create or replace function public.generate_voxa_uid()
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  candidate text;
begin
  loop
    candidate := lpad(floor(random() * 100000000)::text, 8, '0');
    exit when not exists (
      select 1
      from public.profiles
      where uid = candidate
    );
  end loop;

  return candidate;
end;
$$;

alter table public.profiles
  alter column uid set default public.generate_voxa_uid();

create or replace function public.ensure_profile_uid()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.uid is null or btrim(new.uid) = '' then
    new.uid := public.generate_voxa_uid();
  end if;
  return new;
end;
$$;

grant execute on function public.generate_voxa_uid() to authenticated;

drop trigger if exists ensure_profile_uid_before_insert on public.profiles;

create trigger ensure_profile_uid_before_insert
before insert on public.profiles
for each row
execute function public.ensure_profile_uid();

create unique index if not exists profiles_uid_unique
  on public.profiles(uid);
