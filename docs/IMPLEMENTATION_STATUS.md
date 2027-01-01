# SHAKH Implementation Status

Last updated: 2027-01-01

This status records verified actions only.

| Phase | Current status | Evidence / next requirement |
|---|---|---|
| M01 Architecture | Foundation drafted | Blueprint in docs/ARCHITECTURE.md; requires full approved design review |
| M02 UI/UX | Initial shell committed | Responsive production UI, role dashboards, design tokens and accessibility remain |
| M03 Database | Existing production DB audited read-only | Two existing migrations; RLS enabled on 12 public tables; security and performance findings remain; no new migration executed |
| M04 Authentication/RBAC | Client/server Supabase adapters scaffolded | OAuth, session tests, role resolution, route guards and six-role policy tests remain |
| M05 Marketplace | Not implemented | Catalog, store and category workflows remain |
| M06 Cart/Checkout | Not implemented | Atomic checkout, payment workflows and order tests remain |
| M07 Delivery | Not implemented | Captain assignment, tracking and Waze device tests remain |
| M08 Finance | Existing wallet/ledger baseline observed | Rewards, settlement, top-up approvals and reconciliation remain; production logic must be audited |
| M09 Notifications | Not implemented | Resend provider, templates, retries and delivery tests remain |
| M10 PWA/i18n | Manifest scaffold only | Service worker, icons, offline shell, Kurdish/Arabic/English and RTL/LTR remain |
| M11 Auto Pilot | Not implemented | Monitoring and approval-gated maintenance remain |
| M12 QA/Security | Initial Supabase advisor audit completed | Full tests, penetration checks, regression and performance tests remain |
| M13 Production | Not deployed | Vercel project connection and verified release required |

## Verified production database observations

- Supabase project: `expiokofgduaqbduedhv`.
- Project status: `ACTIVE_HEALTHY`.
- Migration history includes `20261231212450` and `20270101114242`.
- Six app-role enum values exist: `super_admin`, `admin`, `customer`, `shop_owner`, `captain_shakh`, `shop_captain`.
- One user role assignment was observed, assigned to `customer`.
- The Supabase advisor reported three authenticated-callable public SECURITY DEFINER functions, disabled leaked-password protection, five unindexed foreign keys, and multiple permissive RLS policy warnings.
- A read-only policy inspection found a suspicious tautology in `shop_captains_admin_insert`: `r.user_id = r.user_id`. This must be corrected only after reviewing intended authorization semantics and preparing a tested migration.
- No schema changes were made during this audit.

## Current integration blockers

- Vercel account currently connected in this workspace did not expose a linked SHAKH project.
- Resend API key and sender-domain verification are not configured in this repository.
- The repository initially had no commits or files.
