# M03 — Database schema and RLS hardening review

Date: 2027-01-01  
Target project: `expiokofgduaqbduedhv`  
Status: **candidate migration prepared; not executed**

## Authorization boundary

The owner confirmed the Supabase project as SHAKH's production target. The owner declined creation of a Supabase development branch. Therefore:

- No Supabase branch was created.
- No DDL or migration was executed in production.
- No user, order, wallet, or ledger data was modified.
- The SQL and pgTAP tests in this folder are review candidates only.
- A GitHub feature branch, `m03/schema-rls-hardening`, contains the candidate files; `main` was not changed by M03.

A Supabase development branch was quoted at USD 0.01344 per hour. No branch-cost confirmation was obtained.

## Read-only audit findings

Verified through Supabase project tools:

- Project status: `ACTIVE_HEALTHY`.
- PostgreSQL 17.
- Two migration history entries: `20261231212450`, `20270101114242`.
- Twelve public tables were observed, and all twelve had RLS enabled.
- Six app-role enum values exist: `super_admin`, `admin`, `customer`, `shop_owner`, `captain_shakh`, `shop_captain`.
- One role assignment was present during the audit and it was `customer`.
- Wallet ledger has an immutable update/delete trigger.
- Five foreign keys were reported without covering indexes.
- PostgreSQL default privileges for future public tables/functions/sequences created by `postgres` included client grants.
- The connected SQL role is `postgres`, is not a member of `supabase_admin`, and cannot safely modify default privileges for that owner.
- Supabase advisors reported three authenticated-callable public SECURITY DEFINER RPCs. Their function definitions were reviewed: each performs authentication/authorization checks or is a transactional order RPC. Their current function grants are intentionally not changed by this candidate migration.
- The `shop_captains_admin_insert` policy contained the tautology `r.user_id = r.user_id`; this is the primary confirmed policy defect.

## Candidate migration

`supabase/migrations/20270101121500_m03_harden_rls_and_default_privileges.sql`

1. Rebuilds `shop_captains_admin_insert` so the `user_roles.user_id` must equal the `shop_captains.user_id` being assigned and the target user's role must be `shop_captain`.
2. Adds indexes to:
   - `delivery_zones(shop_id)`
   - `order_items(product_id)`
   - `orders(address_id)`
   - `shop_captains(user_id)`
   - `user_roles(created_by)`
3. Restricts future public-schema table, function, and sequence defaults created by the `postgres` role. Existing object grants are not changed.
4. Does not alter wallet balances, ledger entries, orders, roles, or other user data.

## Migration-history source gap

The repository did not contain SQL source files for the two migrations already recorded in the production history (`20261231212450` and `20270101114242`). Only their version/name metadata was visible in the read-only audit.

Before using `supabase db reset` or `supabase db push`, recover and review the full schema/migration baseline or create a verified baseline snapshot. Do not create empty placeholder migrations for those versions. A local reset/test from an incomplete migration history would not reproduce the production schema and cannot provide valid RLS evidence.

The included `supabase/config.toml` has a local-only project identity and no production remote configured.

## Verification plan

Run the two SQL test files with `supabase test db` against an isolated branch or disposable local stack that has first been populated from the verified baseline:

- `supabase/tests/shop_captains_rls_test.sql`
- `supabase/tests/m03_database_security_test.sql`

After successful tests, re-run Supabase security/performance advisors and inspect:

- policy expression and policy count for `shop_captains`;
- all five new indexes;
- default ACLs for objects created by postgres;
- public table RLS coverage;
- direct client grants on orders and wallet objects.

## Known limitation / open blocker

Default privileges owned by `supabase_admin` were observed to remain broad. The currently connected `postgres` role is not a member of `supabase_admin`, so this migration intentionally does not attempt to alter those defaults. A platform-admin-owned change or a controlled migration owner policy is required if future public objects may be created by `supabase_admin`.

## Acceptance status

M03 is **not complete** until the migration-history baseline has been recovered, the migration has been applied to an isolated test environment, all pgTAP tests pass, advisors are rechecked, a migration rollback/recovery plan is reviewed, and the approved production migration is executed and verified.
