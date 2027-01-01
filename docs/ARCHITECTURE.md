# SHAKH Architecture Blueprint

## Target architecture

- Web: Next.js App Router on Vercel.
- Data/Auth: Supabase PostgreSQL, Auth, Storage, Realtime, and RLS.
- Email: Resend through server-only API routes or Edge Functions.
- Source control: GitHub with protected pull-request workflow.
- PWA: web manifest, installability, offline-safe shell to be added after UI and API readiness.

## Six-role access model

| Role | Scope |
|---|---|
| super_admin | Platform-wide administration and settlement |
| admin | Delegated platform administration, excluding super-admin-only controls |
| customer | Own profile, addresses, cart, orders, referral activity |
| shop_owner | Owned shops, catalog, promotions, shop orders and authorized wallet requests |
| captain_shakh | Assigned platform delivery tasks across authorized shops |
| shop_captain | Orders only for the assigned shop(s) |

Authorization must be enforced server-side and in database RLS. Hiding UI elements is not authorization. User-editable metadata must never drive privilege decisions.

## Core domain boundaries

1. Identity and roles
2. Shops, products, categories, media
3. Cart, order, order item snapshots, payments
4. Delivery assignments, zones, coordinates, route handoff
5. Wallet accounts, immutable ledger, commissions
6. Reward campaigns, share attribution, reward reversals
7. Top-up requests, receipt storage, approval
8. Notifications and email delivery
9. Print reports and exports
10. Monitoring, audit, and maintenance

## Financial integrity requirements

- Store all money as integer IQD minor units/whole IQD as explicitly modeled; never floating point.
- Keep ledger entries append-only. Correct mistakes with compensating entries, not updates/deletes.
- Use atomic database transactions for debit + credit, with idempotency keys.
- A campaign owner debit and sharer credit must be separate linked ledger entries and reconcile.
- Reject campaign rewards when available funds are insufficient.
- Refunds and cancellations must use explicit reversal entries and prevent duplicate reversals.
- Top-up requests remain pending until receipt verification and authorized approval; receipt upload never credits funds.
- Monthly settlement distinguishes earned rewards, campaign expenses, withdrawals, and actual settlement.

## Data access requirements

- Enable RLS on every exposed table.
- Use restrictive ownership and scope predicates for orders, addresses, receipts, and financial information.
- Captains see only assigned delivery work; shop captains see only work for their assigned shops.
- Public catalog access is read-only and limited to active entities.
- Avoid broad SECURITY DEFINER functions. When unavoidable, use a non-exposed schema, fixed search_path, explicit authorization, and minimal grants.
- Store private receipts in a private Storage bucket with scoped policies.
- Service-role credentials are server-only.

## Delivery workflow

- Store pickup and customer destination coordinates separately.
- Generate Waze links from validated coordinates; do not claim in-app navigation.
- Enforce captain role and assignment before exposing order details.
- Record status transitions with actor, timestamp, and audit metadata.

## Production change control

- No destructive DDL or user-data modification without explicit production authorization.
- Test migrations in a disposable branch/project first.
- Backups and restore verification precede material schema changes.
- Promote to production only after migrations, RLS tests, app tests, and preview checks pass.
