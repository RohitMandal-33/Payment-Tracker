-- Business Payment Register: cloud backup schema.
--
-- Run this once in the Supabase SQL editor of YOUR project. It has NOT been
-- applied to any project by the app or by the developer tooling.
--
-- Design:
--  * One row per record per account, keyed by (user_id, id).
--  * Row Level Security: an account can only read and write its own rows.
--  * server_seq is a change counter. The app pulls rows with a larger
--    server_seq than the last one it saw.
--  * A trigger refuses to replace a row with an OLDER updated_at, so an
--    out-of-date phone can never overwrite newer data.
--  * Nothing is ever hard-deleted: deletions are rows with deleted_at set.

create sequence if not exists public.backup_server_seq;

create or replace function public.backup_guard()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'UPDATE' then
    -- Silently skip the update when the incoming copy is older.
    if new.updated_at < old.updated_at then
      return null;
    end if;
  end if;
  new.server_seq := nextval('public.backup_server_seq');
  return new;
end;
$$;

-- ---------- people ----------
create table if not exists public.people (
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id          uuid not null,
  name        text not null check (char_length(name) between 1 and 120),
  category    text not null check (category in ('driver', 'labour', 'client', 'employee')),
  phone       text,
  address     text,
  notes       text,
  is_archived boolean not null default false,
  created_at  timestamptz not null,
  updated_at  timestamptz not null,
  deleted_at  timestamptz,
  server_seq  bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- expense categories ----------
create table if not exists public.expense_categories (
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id          uuid not null,
  name        text not null check (char_length(name) between 1 and 60),
  system_key  text,
  icon_key    text not null default 'other',
  sort_order  integer not null default 100,
  is_archived boolean not null default false,
  created_at  timestamptz not null,
  updated_at  timestamptz not null,
  deleted_at  timestamptz,
  server_seq  bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- payments ----------
create table if not exists public.payments (
  user_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id           uuid not null,
  person_id    uuid not null,
  amount       bigint not null check (amount > 0),   -- paisa (NPR x 100)
  payment_type text not null check (payment_type in ('advance', 'normal')),
  purpose      text not null check (char_length(purpose) between 1 and 200),
  remarks      text,
  payment_date timestamptz not null,
  created_at   timestamptz not null,
  updated_at   timestamptz not null,
  deleted_at   timestamptz,
  server_seq   bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- business expenses ----------
create table if not exists public.business_expenses (
  user_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id           uuid not null,
  category_id  uuid not null,
  amount       bigint not null check (amount > 0),   -- paisa (NPR x 100)
  description  text not null check (char_length(description) between 1 and 200),
  remarks      text,
  vendor_name  text,
  expense_date timestamptz not null,
  created_at   timestamptz not null,
  updated_at   timestamptz not null,
  deleted_at   timestamptz,
  server_seq   bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- triggers, indexes and row level security ----------
do $$
declare
  t text;
begin
  foreach t in array array['people', 'expense_categories', 'payments', 'business_expenses']
  loop
    execute format('drop trigger if exists %I on public.%I', t || '_guard', t);
    execute format(
      'create trigger %I before insert or update on public.%I
         for each row execute function public.backup_guard()',
      t || '_guard', t);

    execute format(
      'create index if not exists %I on public.%I (user_id, server_seq)',
      t || '_seq_idx', t);

    execute format('alter table public.%I enable row level security', t);

    execute format('drop policy if exists %I on public.%I', t || '_select_own', t);
    execute format(
      'create policy %I on public.%I for select to authenticated
         using (user_id = (select auth.uid()))',
      t || '_select_own', t);

    execute format('drop policy if exists %I on public.%I', t || '_insert_own', t);
    execute format(
      'create policy %I on public.%I for insert to authenticated
         with check (user_id = (select auth.uid()))',
      t || '_insert_own', t);

    execute format('drop policy if exists %I on public.%I', t || '_update_own', t);
    execute format(
      'create policy %I on public.%I for update to authenticated
         using (user_id = (select auth.uid()))
         with check (user_id = (select auth.uid()))',
      t || '_update_own', t);

    -- No delete policy on purpose: records are never hard-deleted.
  end loop;
end $$;

revoke all on public.people, public.expense_categories, public.payments, public.business_expenses from anon;
grant select, insert, update on public.people, public.expense_categories, public.payments, public.business_expenses to authenticated;
