-- M03 candidate migration.
-- Prepared from a read-only audit of production on 2027-01-01.
-- NOT EXECUTED. Apply only to an isolated Supabase test branch first.
--
-- Scope:
--   1. Correct the admin Store Captain insert policy's self-comparison bug.
--   2. Add indexes for five verified unindexed foreign keys.
--   3. Restrict future public-schema objects created by postgres from inheriting
--      broad client grants. Existing object grants are intentionally unchanged.
--
-- This migration intentionally does NOT alter user data, wallet balances,
-- current function EXECUTE grants, production auth settings, or supabase_admin
-- default privileges (the connected postgres role is not a member of that role).

begin;

-- Correct the admin policy: the selected user_roles row must belong to the
-- user being assigned as a store captain.
drop policy if exists shop_captains_admin_insert on public.shop_captains;

create policy shop_captains_admin_insert
on public.shop_captains
for insert
to authenticated
with check (
  private.has_any_role(
    array['admin'::public.app_role, 'super_admin'::public.app_role]
  )
  and exists (
    select 1
    from public.user_roles r
    where r.user_id = shop_captains.user_id
      and r.role = 'shop_captain'::public.app_role
  )
);

-- Indexes identified by the Supabase performance advisor.
create index if not exists delivery_zones_shop_id_idx
  on public.delivery_zones (shop_id);

create index if not exists order_items_product_id_idx
  on public.order_items (product_id);

create index if not exists orders_address_id_idx
  on public.orders (address_id);

create index if not exists shop_captains_user_id_idx
  on public.shop_captains (user_id);

create index if not exists user_roles_created_by_idx
  on public.user_roles (created_by);

-- Restrict defaults only for objects subsequently created by postgres in
-- public. This does not revoke the currently required catalog read grants,
-- nor does it change explicit grants on existing RPC functions or tables.
alter default privileges for role postgres in schema public
  revoke all on tables from anon, authenticated;

alter default privileges for role postgres in schema public
  revoke execute on functions from public, anon, authenticated;

alter default privileges for role postgres in schema public
  revoke all on sequences from anon, authenticated;

commit;
