-- =====================================================================
-- For a database made before this file existed. Paste into the Supabase SQL
-- Editor and run. Safe to run twice; no count, item or PIN is changed.
--   1) The public key can no longer delete stock rows.
--   2) After 10 wrong admin PINs, all PINs are refused for up to 15 minutes.
-- New installs get both from supabase-schema.sql.
-- =====================================================================
begin;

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

commit;

-- verify_pin now writes, so the API has to read its definition again.
notify pgrst, 'reload schema';
