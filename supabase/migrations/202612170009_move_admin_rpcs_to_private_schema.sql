create or replace function app_private.admin_grant_contributor(p_email text, p_note text default null)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid;
begin
  if (select auth.uid()) is null or not (select app_private.is_admin()) then
    raise exception 'Administrator access required';
  end if;
  if p_email is null or length(trim(p_email)) < 5 or length(p_email) > 254 then
    raise exception 'Enter a valid account email';
  end if;

  select u.id into v_user_id
  from auth.users u
  where lower(u.email) = lower(trim(p_email))
  limit 1;

  if v_user_id is null then
    return false;
  end if;

  insert into public.content_permissions(user_id, granted_by, can_contribute, note)
  values (v_user_id, (select auth.uid()), true, nullif(left(coalesce(p_note,''),300),''))
  on conflict (user_id) do update
    set can_contribute = true,
        granted_by = excluded.granted_by,
        granted_at = now(),
        note = excluded.note;
  return true;
end;
$$;
revoke all on function app_private.admin_grant_contributor(text,text) from public, anon;
grant execute on function app_private.admin_grant_contributor(text,text) to authenticated;

create or replace function app_private.admin_revoke_contributor(p_email text)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare v_user_id uuid;
begin
  if (select auth.uid()) is null or not (select app_private.is_admin()) then
    raise exception 'Administrator access required';
  end if;
  if p_email is null or length(trim(p_email)) < 5 or length(p_email) > 254 then
    raise exception 'Enter a valid account email';
  end if;
  select u.id into v_user_id
  from auth.users u
  where lower(u.email) = lower(trim(p_email))
  limit 1;
  if v_user_id is null then return false; end if;
  delete from public.content_permissions where user_id = v_user_id;
  return found;
end;
$$;
revoke all on function app_private.admin_revoke_contributor(text) from public, anon;
grant execute on function app_private.admin_revoke_contributor(text) to authenticated;

create or replace function public.admin_grant_contributor(p_email text, p_note text default null)
returns boolean
language sql
security invoker
set search_path = ''
as $$ select app_private.admin_grant_contributor(p_email, p_note); $$;
revoke all on function public.admin_grant_contributor(text,text) from public, anon;
grant execute on function public.admin_grant_contributor(text,text) to authenticated;

create or replace function public.admin_revoke_contributor(p_email text)
returns boolean
language sql
security invoker
set search_path = ''
as $$ select app_private.admin_revoke_contributor(p_email); $$;
revoke all on function public.admin_revoke_contributor(text) from public, anon;
grant execute on function public.admin_revoke_contributor(text) to authenticated;

drop policy if exists "Admins create resources" on public.study_resources;