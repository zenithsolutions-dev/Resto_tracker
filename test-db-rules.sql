-- Self-check for the database rules. Throwaway local Postgres only, never the
-- live database (it uses up the PIN tries):
--   psql -v ON_ERROR_STOP=1 -f test-db-rules.sql
-- Needs the roles anon and authenticated, the publication supabase_realtime,
-- and supabase-schema.sql already run.
insert into items (id, restaurant_id, category_id, name)
  select '00000000-0000-0000-0000-000000000001', restaurant_id, id, 'Test item'
  from categories where slug = 'fridge';

set role anon;
do $$
declare
  v_item uuid := '00000000-0000-0000-0000-000000000001';
  v_refused boolean := false;
  n int;
begin
  -- Counting stays open, deleting a stock row does not.
  insert into stock (item_id, have) values (v_item, 7)
    on conflict (item_id) do update set have = excluded.have;
  delete from stock where item_id = v_item;
  select have into n from stock where item_id = v_item;
  assert n = 7, 'the public key deleted a stock row';

  -- A wrong PIN counts even though the raise rolls the call back.
  assert verify_pin('1234'), 'the right PIN was refused';
  for i in 1..10 loop
    begin
      perform admin_delete_item('0000', v_item);
      assert false, 'a wrong PIN was accepted';
    exception when raise_exception then null;
    end;
  end loop;
  begin
    perform verify_pin('1234');
  exception when raise_exception then v_refused := true;
  end;
  assert v_refused, 'no limit on wrong PINs';
end $$;
reset role;

-- The next 15 minutes start clean, and the right PIN still deletes the item.
select setval('pin_window', 0);
set role anon;
do $$ begin
  perform admin_delete_item('1234', '00000000-0000-0000-0000-000000000001');
  assert not exists (select 1 from stock where item_id = '00000000-0000-0000-0000-000000000001'),
    'the item was not deleted';
end $$;
reset role;
select 'ok' as db_rules;
