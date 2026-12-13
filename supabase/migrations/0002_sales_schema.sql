-- Business Payment Register: cloud backup of sales, customers, incoming
-- payments and cheques.
--
-- Run this once in the Supabase SQL editor, AFTER 0001_backup_schema.sql.
-- It is safe to run again. Until it has been run, cloud backup still saves
-- people, payments and expenses, but reports that the new tables are missing.
--
-- Same rules as 0001: one row per record per account, row level security so
-- an account only sees its own rows, an older copy never replaces a newer
-- one, and nothing is ever hard-deleted.

-- ---------- customers ----------
create table if not exists public.customers (
  user_id        uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id             uuid not null,
  name           text not null check (char_length(name) between 1 and 120),
  contact_person text,
  phone          text,
  address        text,
  notes          text,
  is_archived    boolean not null default false,
  created_at     timestamptz not null,
  updated_at     timestamptz not null,
  deleted_at     timestamptz,
  server_seq     bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- products ----------
create table if not exists public.products (
  user_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id           uuid not null,
  name         text not null check (char_length(name) between 1 and 80),
  default_unit text not null default 'KG' check (char_length(default_unit) between 1 and 40),
  system_key   text,
  is_archived  boolean not null default false,
  created_at   timestamptz not null,
  updated_at   timestamptz not null,
  server_seq   bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- sales ----------
create table if not exists public.sales (
  user_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id           uuid not null,
  customer_id  uuid not null,
  sale_date    timestamptz not null,
  total_amount bigint not null check (total_amount > 0),   -- paisa
  remarks      text,
  created_at   timestamptz not null,
  updated_at   timestamptz not null,
  deleted_at   timestamptz,
  server_seq   bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- sale items (name, unit and rate are snapshots) ----------
create table if not exists public.sale_items (
  user_id               uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id                    uuid not null,
  sale_id               uuid not null,
  product_id            uuid not null,
  product_name_snapshot text not null check (char_length(product_name_snapshot) between 1 and 120),
  quantity_milli        bigint not null check (quantity_milli > 0),  -- thousandths of the unit
  unit                  text not null check (char_length(unit) between 1 and 40),
  rate_per_unit         bigint not null check (rate_per_unit > 0),   -- paisa per unit
  line_total            bigint not null check (line_total > 0),      -- paisa
  created_at            timestamptz not null,
  updated_at            timestamptz not null,
  deleted_at            timestamptz,
  server_seq            bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- incoming payments ----------
create table if not exists public.incoming_payments (
  user_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id           uuid not null,
  customer_id  uuid not null,
  method       text not null check (method in ('cheque', 'cash', 'bankTransfer', 'other')),
  amount       bigint not null check (amount > 0),             -- paisa
  payment_date timestamptz not null,
  remarks      text,
  created_at   timestamptz not null,
  updated_at   timestamptz not null,
  deleted_at   timestamptz,
  server_seq   bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- cheques ----------
create table if not exists public.cheques (
  user_id             uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id                  uuid not null,
  incoming_payment_id uuid not null,
  cheque_number       text not null check (char_length(cheque_number) between 1 and 40),
  bank_name           text not null check (char_length(bank_name) between 1 and 80),
  cheque_amount       bigint not null check (cheque_amount > 0),
  received_date       timestamptz not null,
  cheque_date         timestamptz not null,
  deposit_date        timestamptz,
  clearance_date      timestamptz,
  status              text not null check (status in ('received', 'deposited', 'cleared', 'bounced', 'cancelled')),
  confirmed_amount    bigint check (confirmed_amount is null or confirmed_amount > 0),
  remarks             text,
  created_at          timestamptz not null,
  updated_at          timestamptz not null,
  deleted_at          timestamptz,
  server_seq          bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- payment allocations ----------
create table if not exists public.payment_allocations (
  user_id             uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id                  uuid not null,
  incoming_payment_id uuid not null,
  sale_id             uuid not null,
  allocated_amount    bigint not null check (allocated_amount > 0),
  created_at          timestamptz not null,
  updated_at          timestamptz not null,
  deleted_at          timestamptz,
  server_seq          bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- audit logs (append-only) ----------
create table if not exists public.audit_logs (
  user_id        uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id             uuid not null,
  record_id      text not null,
  record_type    text not null,
  action         text not null,
  previous_value text,
  new_value      text,
  created_at     timestamptz not null,
  updated_at     timestamptz not null,
  server_seq     bigint not null default 0,
  primary key (user_id, id)
);

-- ---------- triggers, indexes and row level security ----------
do $$
declare
  t text;
begin
  foreach t in array array[
    'customers', 'products', 'sales', 'sale_items',
    'incoming_payments', 'cheques', 'payment_allocations', 'audit_logs'
  ]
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
    execute format('revoke all on public.%I from anon', t);
    execute format('grant select, insert, update on public.%I to authenticated', t);
  end loop;
end $$;
