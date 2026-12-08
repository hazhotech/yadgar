-- ============================================================
-- کۆمپانیای یادگار — Supabase setup
-- Run once in: Supabase → SQL Editor → New query → Run
-- ============================================================

-- 1) Roles: which login is admin and which is view-only
create table if not exists public.yadgar_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role    text not null check (role in ('admin','view'))
);

-- 2) Company data (one row, gzip-compressed JSON)
create table if not exists public.yadgar_state (
  id          int primary key default 1 check (id = 1),
  data        text not null,
  rev         bigint not null default 1,
  updated_at  timestamptz not null default now(),
  updated_by  uuid
);

-- 3) Automatic history: one snapshot per hour, kept 60 days (server-side safety net)
create table if not exists public.yadgar_history (
  id        bigserial primary key,
  rev       bigint,
  data      text,
  saved_at  timestamptz not null default now(),
  saved_by  uuid
);

alter table public.yadgar_roles   enable row level security;
alter table public.yadgar_state   enable row level security;
alter table public.yadgar_history enable row level security;  -- no policies = not reachable from the app

-- Current user's role (null if not registered)
create or replace function public.yadgar_role()
returns text language sql stable security definer set search_path = public as $$
  select role from public.yadgar_roles where user_id = auth.uid()
$$;

-- Read access
drop policy if exists "yadgar own role"   on public.yadgar_roles;
create policy "yadgar own role"   on public.yadgar_roles for select to authenticated using (user_id = auth.uid());

drop policy if exists "yadgar read state" on public.yadgar_state;
create policy "yadgar read state" on public.yadgar_state for select to authenticated using (public.yadgar_role() is not null);

-- No insert/update/delete policies: writing is ONLY possible through yadgar_save(), admin only.
create or replace function public.yadgar_save(p_data text, p_rev bigint)
returns bigint language plpgsql security definer set search_path = public as $$
declare v bigint;
begin
  if public.yadgar_role() is distinct from 'admin' then
    raise exception 'not allowed' using errcode = '42501';
  end if;

  -- hourly snapshot of the previous version
  if not exists (select 1 from yadgar_history where saved_at > now() - interval '1 hour') then
    insert into yadgar_history(rev, data, saved_by)
      select rev, data, updated_by from yadgar_state where id = 1;
    delete from yadgar_history where saved_at < now() - interval '60 days';
  end if;

  if p_rev = 0 then
    insert into yadgar_state(id, data, rev, updated_by) values (1, p_data, 1, auth.uid())
      on conflict (id) do nothing returning rev into v;
  else
    update yadgar_state set data = p_data, rev = rev + 1, updated_at = now(), updated_by = auth.uid()
      where id = 1 and rev = p_rev returning rev into v;
  end if;

  return coalesce(v, -1);   -- -1 = someone saved first; the app merges and retries
end $$;

revoke all on function public.yadgar_save(text, bigint) from public, anon;
grant execute on function public.yadgar_save(text, bigint) to authenticated;
revoke all on function public.yadgar_role() from public, anon;
grant execute on function public.yadgar_role() to authenticated;
grant select on public.yadgar_state, public.yadgar_roles to authenticated;

-- ============================================================
-- 4) AFTER creating the two users in Authentication → Users
--    (admin@yadgar.app and viewer@yadgar.app, "Auto Confirm User" on),
--    run these two lines:
-- ============================================================
insert into public.yadgar_roles(user_id, role)
  select id, 'admin' from auth.users where email = 'admin@yadgar.app'
  on conflict (user_id) do update set role = excluded.role;

insert into public.yadgar_roles(user_id, role)
  select id, 'view' from auth.users where email = 'viewer@yadgar.app'
  on conflict (user_id) do update set role = excluded.role;
