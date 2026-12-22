# Spare Forge Automotive Hub

Separate Automotive Intelligence application inside the existing Spare Forge repository.

## Preview
Once GitHub Pages deploys the repository, open:
https://ags6679babab.github.io/Spare-Forge-Website/hub/

## Included in this first implementation
- Responsive Automotive Hub landing page
- International vehicle-make directory
- Searchable illustrative engine-reference preview
- Parts intelligence and supplier sections
- Proposed subscription plan presentation
- Additive Supabase schema for vehicle, engine, transmission, applications, parts, suppliers and memberships
- RLS policies that expose technical engine/application records only after verification

## Important data integrity rules
The browser preview contains illustrative search examples only. It is not a complete vehicle database and does not certify fitment. The SQL seeds manufacturer names only; it does not invent model/year/engine/part compatibility. Technical records must carry source evidence and verification status.

## Supabase activation
1. Review `schema.sql` in the Supabase SQL Editor.
2. Confirm the active Supabase project is the existing Spare Forge project.
3. Apply the migration after backup and review.
4. Add an owner/admin write policy using the project's verified admin role before loading or editing records. Public browser access must never use a service-role key.
5. Connect sign-in, membership checks and search APIs through server-side/Edge Function endpoints before production use.

## Production work still required
- Auth screens and protected member/admin dashboards
- Secure admin-role management and write policies
- Supabase-backed search and vehicle/part record management
- Payment provider subscription creation, webhook verification, renewal/cancellation handling
- Email verification, password recovery, rate limits, audit logs and privacy/terms pages
- Licensed or independently verified technical datasets and source attribution
- Automated tests, accessibility review and production deployment validation

Subscription prices shown in the UI are proposed prices only. Payment is not enabled by this preview.
