# SHAKH Platform

SHAKH is a multilingual marketplace and delivery platform for Iraq.

## Project status

This repository was empty when implementation began. This first commit establishes a secure application foundation only. It is **not** a completed marketplace and does not certify any M01–M13 phase as complete.

## Product scope

- Roles: super admin, admin, customer, merchant/store owner, Captain Shakh, and store captain.
- Marketplace: stores, catalog, product search, cart, checkout, and order lifecycle.
- Delivery: store and captain assignment, delivery zones, status tracking, and Waze handoff.
- Finance: IQD wallets, append-only financial ledger, commissions, referral rewards, monthly settlements, and prepaid top-up review.
- Operations: notifications, Resend email, A4 multilingual order printing, reporting, and SHAKH Auto Pilot.
- Experience: Kurdish Sorani, Arabic, English, RTL/LTR, light/dark, responsive PWA.

## Safety boundaries

- Never commit secrets, service-role keys, access tokens, payment credentials, or customer data.
- Frontend code may use only Supabase publishable/anon keys.
- Privileged finance and authorization operations must run server-side or in constrained database functions with explicit authorization and idempotency.
- Every exposed table must have RLS policies verified against the six role model.
- Production database migrations require a reviewed migration file, a rollback plan, a tested backup/restore path, and explicit production-change authorization.
- Production deployment is separate from repository commits and requires its own verification.

## Repository layout

See `docs/ARCHITECTURE.md` and `docs/IMPLEMENTATION_STATUS.md`.

## Local development

Requirements: Node.js 22+ and npm.

```bash
npm ci
npm run dev
```

Environment variables are documented in `.env.example`. Do not put real credentials in this file.

## Delivery gates

1. Work on a feature branch.
2. Run formatting, lint, type-check, and tests.
3. Review schema and RLS changes independently.
4. Open a pull request; do not push directly to production.
5. Verify preview before production promotion.
