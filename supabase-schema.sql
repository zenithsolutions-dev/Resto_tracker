-- =====================================================================
-- Resto Tracker — multi-tenant restaurant inventory schema
-- Paste into the Supabase SQL Editor and run.
--
-- Tables: restaurants → categories → items → stock
-- Auth: none. Open RLS policies; anyone with the anon key can read/write.
-- Do not link this deployment publicly — share the URL only with staff.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) Tables
-- ---------------------------------------------------------------------
create table if not exists restaurants (
  id          text primary key,            -- 'milano-pizzeria'
  name        text not null,               -- 'Milano Pizzeria'
  created_at  timestamptz not null default now()
);

create table if not exists categories (
  id            uuid primary key default gen_random_uuid(),
  restaurant_id text not null references restaurants(id) on delete cascade,
  slug          text not null,             -- 'fridge', 'freezer', etc.
  name          text not null,             -- 'Fridge'
  sort_order    int  not null default 0,
  unique (restaurant_id, slug)
);
create index if not exists categories_restaurant_idx on categories(restaurant_id, sort_order);

create table if not exists items (
  id            uuid primary key default gen_random_uuid(),
  restaurant_id text not null references restaurants(id) on delete cascade,
  category_id   uuid not null references categories(id)  on delete cascade,
  name          text not null,
  unit          text,                      -- optional: 'kg', 'box', 'L'
  sort_order    int  not null default 0,
  created_at    timestamptz not null default now()
);
create index if not exists items_category_idx on items(category_id, sort_order);

create table if not exists stock (
  item_id     uuid primary key references items(id) on delete cascade,
  have        numeric,                     -- counted on hand
  must_have   numeric,                     -- par level / target
  to_order    numeric,                     -- manual override; null = auto (must_have - have)
  updated_at  timestamptz not null default now()
);

-- Admin PIN (gates add/delete of items; counts stay open).
-- Change with:  update app_settings set value = '5678' where key = 'admin_pin';
create table if not exists app_settings (
  key        text primary key,
  value      text not null,
  updated_at timestamptz not null default now()
);
insert into app_settings (key, value) values ('admin_pin', '1234')
  on conflict (key) do nothing;

-- ---------------------------------------------------------------------
-- 2) Auto-create a stock row whenever an item is created
-- ---------------------------------------------------------------------
create or replace function _stock_init() returns trigger
language plpgsql as $$
begin
  insert into stock (item_id) values (new.id) on conflict do nothing;
  return new;
end;
$$;

drop trigger if exists items_stock_init on items;
create trigger items_stock_init
  after insert on items
  for each row execute function _stock_init();

-- Touch updated_at on stock writes
create or replace function _stock_touch() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists stock_touch on stock;
create trigger stock_touch
  before update on stock
  for each row execute function _stock_touch();

-- ---------------------------------------------------------------------
-- 3) RLS — open everything (no auth model)
-- ---------------------------------------------------------------------
alter table restaurants  enable row level security;
alter table categories   enable row level security;
alter table items        enable row level security;
alter table stock        enable row level security;
alter table app_settings enable row level security;

drop policy if exists "open_restaurants"  on restaurants;
drop policy if exists "open_categories"   on categories;
drop policy if exists "open_items"        on items;
drop policy if exists "items_read"        on items;

-- Reads: anyone with the anon key can browse the catalog.
create policy "read_restaurants" on restaurants
  for select to anon, authenticated using (true);
create policy "read_categories"  on categories
  for select to anon, authenticated using (true);
create policy "read_items"       on items
  for select to anon, authenticated using (true);

-- Counts (stock) stay open so staff can update from any tablet, but only the
-- PIN-gated delete of an item can remove a row.
drop policy if exists "open_stock"  on stock;
drop policy if exists "read_stock"  on stock;
drop policy if exists "add_stock"   on stock;
drop policy if exists "count_stock" on stock;
create policy "read_stock"  on stock
  for select to anon, authenticated using (true);
create policy "add_stock"   on stock
  for insert to anon, authenticated with check (true);
create policy "count_stock" on stock
  for update to anon, authenticated using (true) with check (true);

-- app_settings has NO policy → the PIN is never exposed via PostgREST.
-- The verify_pin RPC (SECURITY DEFINER) is the only way to check it.
-- Inserts / deletes on items go through PIN-gated admin RPCs below.

-- ---------------------------------------------------------------------
-- 4) PIN-gated admin RPCs (insert / delete items)
-- ---------------------------------------------------------------------
-- Wrong tries are counted in sequences because a sequence is not rolled back
-- when the admin functions raise 'Invalid PIN'.
-- shortcut: one limit for everyone, so anyone with the link can block adding and
-- deleting items for up to 15 minutes; count per person if staff get accounts.
create sequence if not exists pin_window minvalue 0 start 0;
create sequence if not exists pin_fails  minvalue 0 start 0;
revoke all on sequence pin_window, pin_fails from public, anon, authenticated;

create or replace function verify_pin(p_pin text) returns boolean
language plpgsql volatile security definer set search_path = public
as $$
declare
  v_window bigint := extract(epoch from now())::bigint / 900;  -- 15 minutes
  v_pin    text;
begin
  -- The row lock makes tries wait for each other, so none slips past the limit.
  select value into v_pin from app_settings where key = 'admin_pin' for update;
  if (select last_value from pin_window) <> v_window then
    perform setval('pin_window', v_window);
    perform setval('pin_fails', 0);
  end if;
  if (select last_value from pin_fails) >= 10 then
    raise exception 'Too many wrong PINs. Try again in 15 minutes.';
  end if;
  if v_pin = p_pin then
    return true;
  end if;
  perform nextval('pin_fails');
  return false;
end;
$$;

create or replace function admin_add_item(
  p_pin           text,
  p_restaurant_id text,
  p_category_id   uuid,
  p_name          text,
  p_unit          text default null,
  p_sort_order    int  default 999
) returns uuid
language plpgsql security definer set search_path = public
as $$
declare v_id uuid;
begin
  if not verify_pin(p_pin) then
    raise exception 'Invalid PIN';
  end if;
  insert into items (restaurant_id, category_id, name, unit, sort_order)
    values (p_restaurant_id, p_category_id, p_name, p_unit, p_sort_order)
    returning id into v_id;
  return v_id;
end;
$$;

create or replace function admin_delete_item(p_pin text, p_item_id uuid)
returns void
language plpgsql security definer set search_path = public
as $$
begin
  if not verify_pin(p_pin) then
    raise exception 'Invalid PIN';
  end if;
  delete from items where id = p_item_id;
end;
$$;

grant execute on function verify_pin        to anon, authenticated;
grant execute on function admin_add_item    to anon, authenticated;
grant execute on function admin_delete_item to anon, authenticated;

-- ---------------------------------------------------------------------
-- 5) Realtime — broadcast item + stock changes to subscribed clients
-- ---------------------------------------------------------------------
alter publication supabase_realtime add table stock;
alter publication supabase_realtime add table items;

-- ---------------------------------------------------------------------
-- 6) Seed: Milano Pizzeria + the 6 default categories
-- (Add items per category via the UI or a follow-up insert script.)
-- ---------------------------------------------------------------------
insert into restaurants (id, name)
  values ('milano-pizzeria', 'Milano Pizzeria')
  on conflict (id) do nothing;

insert into categories (restaurant_id, slug, name, sort_order) values
  ('milano-pizzeria', 'fridge',   'Fridge',   1),
  ('milano-pizzeria', 'freezer',  'Freezer',  2),
  ('milano-pizzeria', 'dry',      'Dry',      3),
  ('milano-pizzeria', 'drinks',   'Drinks',   4),
  ('milano-pizzeria', 'baking',   'Baking',   5),
  ('milano-pizzeria', 'cleaning', 'Cleaning', 6)
  on conflict (restaurant_id, slug) do nothing;
