-- Database security baseline checks for M03.
-- Run with: supabase test db
begin;

create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions, pg_catalog;

select plan(6);

-- Every table in the exposed public schema must have RLS enabled.
select ok(
  not exists (
    select 1
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relkind in ('r', 'p')
      and not c.relrowsecurity
  ),
  'All public tables have row level security enabled'
);

-- Private order and wallet data must not be readable or writable by anon.
select ok(
  not has_table_privilege('anon', 'public.orders', 'select'),
  'anon has no direct SELECT grant on orders'
);
select ok(
  not has_table_privilege('anon', 'public.wallets', 'select'),
  'anon has no direct SELECT grant on wallets'
);

-- Client roles must not directly alter wallet balances or the immutable ledger.
select ok(
  not has_table_privilege('authenticated', 'public.wallets', 'update'),
  'authenticated cannot directly update wallet balances'
);
select ok(
  not has_table_privilege('authenticated', 'public.wallet_transactions', 'insert,update,delete'),
  'authenticated cannot write or mutate wallet ledger rows directly'
);

-- Verify the default privileges for future objects created by postgres in
-- public do not grant object access to PUBLIC, anon, or authenticated.
select ok(
  not exists (
    select 1
    from pg_default_acl d
    cross join lateral aclexplode(d.defaclacl) a
    where d.defaclrole = (select oid from pg_roles where rolname = 'postgres')
      and d.defaclnamespace = 'public'::regnamespace
      and (
        (d.defaclobjtype = 'r' and a.grantee in (
          0,
          (select oid from pg_roles where rolname = 'anon'),
          (select oid from pg_roles where rolname = 'authenticated')
        ))
        or
        (d.defaclobjtype = 'f' and a.grantee in (
          0,
          (select oid from pg_roles where rolname = 'anon'),
          (select oid from pg_roles where rolname = 'authenticated')
        ) and a.privilege_type = 'EXECUTE')
        or
        (d.defaclobjtype = 'S' and a.grantee in (
          0,
          (select oid from pg_roles where rolname = 'anon'),
          (select oid from pg_roles where rolname = 'authenticated')
        ))
      )
  ),
  'Future public objects created by postgres do not inherit client grants'
);

select * from finish();
rollback;
