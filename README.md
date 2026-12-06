# Spare Forge Website

Customer-facing Ex-Japan automotive spare-parts catalogue for Kenya.

## Live site
https://ags6679babab.github.io/Spare-Forge-Website/

## Main pages
- `index.html` — homepage and category entry point
- `parts.html` — spare-parts categories and Find My Spare Part request
- `catalogue.html` — enquiry catalogue and customer enquiry cart
- `part-components.html` → `component-types.html` → `vehicle-makes.html` → `vehicle-details.html` — guided part and vehicle fitment journey
- `category-details.html` — subcategory listings, including active products saved in Supabase
- `admin.html` — private owner catalogue administration
- `policies.html` — customer information, privacy notice and enquiry terms

## Admin and database
The Admin Portal uses Supabase Auth, Postgres Row Level Security and the public `spare-part-photos` Storage bucket. Browser configuration is stored in `assets/supabase-config.js` and must contain only the Project URL and publishable key.

**Never commit a Supabase service-role/secret key, database password, owner password or GitHub token.** GitHub Pages is static hosting; privileged operations must remain protected by Supabase RLS or a separate trusted server.

See `SUPABASE-SETUP.md` and `supabase-setup.sql` for setup and migration notes.

## Customer enquiry behaviour
The site prepares enquiries for WhatsApp at +254 112 752 649. Customers review and send the message themselves. An enquiry is not a confirmed order, stock reservation or payment.

## Deployment
The site is published from the repository's GitHub Pages configuration. Changes committed to the published branch appear after GitHub Pages finishes deployment.
