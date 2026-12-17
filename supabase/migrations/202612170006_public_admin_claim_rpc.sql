-- Expose a narrowly scoped authenticated RPC for the one-time owner claim.
-- The authorization logic and one-time token storage stay in app_private.
create or replace function public.claim_initial_admin(p_code text)
returns boolean
language sql
security invoker
set search_path = ''
as $$
  select app_private.claim_initial_admin(p_code);
$$;

revoke all on function public.claim_initial_admin(text) from public, anon;
grant execute on function public.claim_initial_admin(text) to authenticated;
