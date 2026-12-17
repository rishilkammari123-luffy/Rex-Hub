-- One-time owner bootstrap claim. The one-time code is stored only as a hash.
create table if not exists app_private.bootstrap_tokens (
  token_hash text primary key,
  expires_at timestamptz not null,
  used_at timestamptz
);
alter table app_private.bootstrap_tokens enable row level security;
revoke all on app_private.bootstrap_tokens from public, anon, authenticated;

insert into app_private.bootstrap_tokens(token_hash, expires_at)
values (
  '1fa2bdc4209b82cf99257d291a37a28de853dce7048293577dd2b6c9bc42e6ab',
  now() + interval '7 days'
)
on conflict (token_hash) do nothing;

create or replace function app_private.claim_initial_admin(p_code text)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_claimed text;
begin
  if v_uid is null or p_code is null or length(p_code) < 20 then
    return false;
  end if;

  if exists (select 1 from public.profiles where role = 'admin') then
    return false;
  end if;

  update app_private.bootstrap_tokens
  set used_at = now()
  where token_hash = encode(extensions.digest(p_code, 'sha256'), 'hex')
    and used_at is null
    and expires_at > now()
  returning token_hash into v_claimed;

  if v_claimed is null then
    return false;
  end if;

  update public.profiles
  set role = 'admin'
  where id = v_uid and role = 'student';

  return found;
end;
$$;
revoke all on function app_private.claim_initial_admin(text) from public, anon;
grant execute on function app_private.claim_initial_admin(text) to authenticated;
