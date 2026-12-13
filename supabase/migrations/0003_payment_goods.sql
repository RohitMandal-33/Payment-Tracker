-- Goods on person payments: quantity, unit and rate per unit (for an advance,
-- what was promised and at what rate). Run after 0001 and 0002.
-- Safe to run more than once. Existing rows are untouched.

alter table public.payments
  add column if not exists goods_name          text,
  add column if not exists goods_quantity_milli bigint,
  add column if not exists goods_unit          text,
  add column if not exists goods_rate          bigint;

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'payments_goods_name_len') then
    alter table public.payments add constraint payments_goods_name_len
      check (goods_name is null or char_length(goods_name) between 1 and 80);
  end if;
  if not exists (select 1 from pg_constraint where conname = 'payments_goods_unit_len') then
    alter table public.payments add constraint payments_goods_unit_len
      check (goods_unit is null or char_length(goods_unit) between 1 and 40);
  end if;
  if not exists (select 1 from pg_constraint where conname = 'payments_goods_positive') then
    alter table public.payments add constraint payments_goods_positive
      check (
        (goods_quantity_milli is null or goods_quantity_milli > 0)
        and (goods_rate is null or goods_rate > 0)
      );
  end if;
end $$;
