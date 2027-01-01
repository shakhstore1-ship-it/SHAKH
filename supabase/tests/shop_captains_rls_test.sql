-- Store Captain authorization regression tests for M03.
-- Run with: supabase test db
-- All inserted fixtures are rolled back at the end of this test.
begin;

create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions, pg_catalog;

select plan(5);

-- Unique fixtures avoid collisions with real or parallel test data.
select set_config('shakh_test.admin_id', gen_random_uuid()::text, true);
select set_config('shakh_test.owner_a_id', gen_random_uuid()::text, true);
select set_config('shakh_test.owner_b_id', gen_random_uuid()::text, true);
select set_config('shakh_test.captain_a_id', gen_random_uuid()::text, true);
select set_config('shakh_test.captain_b_id', gen_random_uuid()::text, true);
select set_config('shakh_test.customer_id', gen_random_uuid()::text, true);
select set_config('shakh_test.shop_a_id', gen_random_uuid()::text, true);
select set_config('shakh_test.shop_b_id', gen_random_uuid()::text, true);

-- auth.users insert trigger provisions each fixture's profile, default
-- customer role, and wallet. Additional roles are added explicitly below.
insert into auth.users (id, email, raw_user_meta_data)
values
  (current_setting('shakh_test.admin_id')::uuid, 'm03-admin-' || current_setting('shakh_test.admin_id') || '@example.invalid', '{}'::jsonb),
  (current_setting('shakh_test.owner_a_id')::uuid, 'm03-owner-a-' || current_setting('shakh_test.owner_a_id') || '@example.invalid', '{}'::jsonb),
  (current_setting('shakh_test.owner_b_id')::uuid, 'm03-owner-b-' || current_setting('shakh_test.owner_b_id') || '@example.invalid', '{}'::jsonb),
  (current_setting('shakh_test.captain_a_id')::uuid, 'm03-captain-a-' || current_setting('shakh_test.captain_a_id') || '@example.invalid', '{}'::jsonb),
  (current_setting('shakh_test.captain_b_id')::uuid, 'm03-captain-b-' || current_setting('shakh_test.captain_b_id') || '@example.invalid', '{}'::jsonb),
  (current_setting('shakh_test.customer_id')::uuid, 'm03-customer-' || current_setting('shakh_test.customer_id') || '@example.invalid', '{}'::jsonb);

insert into public.user_roles (user_id, role)
values
  (current_setting('shakh_test.admin_id')::uuid, 'super_admin'),
  (current_setting('shakh_test.owner_a_id')::uuid, 'shop_owner'),
  (current_setting('shakh_test.owner_b_id')::uuid, 'shop_owner'),
  (current_setting('shakh_test.captain_a_id')::uuid, 'shop_captain'),
  (current_setting('shakh_test.captain_b_id')::uuid, 'shop_captain');

insert into public.shops (id, owner_id, name, slug)
values
  (current_setting('shakh_test.shop_a_id')::uuid, current_setting('shakh_test.owner_a_id')::uuid, 'M03 Test Shop A', 'm03-test-shop-a-' || substr(current_setting('shakh_test.shop_a_id'), 1, 8)),
  (current_setting('shakh_test.shop_b_id')::uuid, current_setting('shakh_test.owner_b_id')::uuid, 'M03 Test Shop B', 'm03-test-shop-b-' || substr(current_setting('shakh_test.shop_b_id'), 1, 8));

-- Super Admin can assign an actual user with the shop_captain role.
set local role authenticated;
select set_config('request.jwt.claim.sub', current_setting('shakh_test.admin_id'), true);
select lives_ok(
  format(
    'insert into public.shop_captains (shop_id, user_id) values (%L::uuid, %L::uuid)',
    current_setting('shakh_test.shop_a_id'),
    current_setting('shakh_test.captain_a_id')
  ),
  'Super Admin can assign an eligible store captain'
);

-- Super Admin cannot assign an ordinary customer as a store captain.
select throws_ok(
  format(
    'insert into public.shop_captains (shop_id, user_id) values (%L::uuid, %L::uuid)',
    current_setting('shakh_test.shop_a_id'),
    current_setting('shakh_test.customer_id')
  ),
  '42501',
  null,
  'Super Admin cannot assign a user without the shop_captain role'
);

-- A shop owner can assign a captain to their own shop.
select set_config('request.jwt.claim.sub', current_setting('shakh_test.owner_a_id'), true);
select lives_ok(
  format(
    'insert into public.shop_captains (shop_id, user_id) values (%L::uuid, %L::uuid)',
    current_setting('shakh_test.shop_a_id'),
    current_setting('shakh_test.captain_b_id')
  ),
  'Shop owner can assign an eligible captain to their own shop'
);

-- A shop owner cannot assign a captain to a different owner's shop.
select throws_ok(
  format(
    'insert into public.shop_captains (shop_id, user_id) values (%L::uuid, %L::uuid)',
    current_setting('shakh_test.shop_b_id'),
    current_setting('shakh_test.captain_a_id')
  ),
  '42501',
  null,
  'Shop owner cannot assign a captain to another shop'
);

-- A shop owner cannot assign an ordinary customer to their own shop.
select throws_ok(
  format(
    'insert into public.shop_captains (shop_id, user_id) values (%L::uuid, %L::uuid)',
    current_setting('shakh_test.shop_a_id'),
    current_setting('shakh_test.customer_id')
  ),
  '42501',
  null,
  'Shop owner cannot assign a user without the shop_captain role'
);

select * from finish();
rollback;
