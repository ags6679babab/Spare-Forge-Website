# Spare Forge Admin Portal setup

## What is included
- `admin.html`: private owner sign-in and catalogue management.
- Add, edit and delete customer-facing parts.
- Upload real product photographs from a phone or computer to the `spare-part-photos` storage bucket.
- Set category, subcategory/group, part name, OEM number, description, original price and offer price.
- Review customer bargain offers.
- `category-details.html`: public part listing pages read active saved products for the matching category and group, including uploaded photos and descriptions.

## Mechanica bookings and provider approvals

The mechanic service desk is available at `mechanica-admin.html` and is linked from the main `admin.html` dashboard. It displays customer mechanic requests as individual cards and lets the owner update request status, contact customers through WhatsApp, copy request details, review provider applications, approve/suspend providers, and upload provider profile photos.

Before using it, run the complete `mechanica-portal-setup.sql` file in the same Supabase project's SQL Editor. This creates the `mechanics` and `mechanic_bookings` tables, owner-only management policies, public booking submission policy, and the mechanic profile photo bucket. The owner account must already be registered in `public.admin_users` as described below. Customer booking forms save a database record first and then open WhatsApp as a separate follow-up; the WhatsApp message itself is not the booking record.

## One-time setup
1. Create a project at https://supabase.com.
2. Open SQL Editor and run the complete `supabase-setup.sql` file. It creates the products table, admin access rules, bargain-offer table, public photo bucket and photo-upload security policies.
3. In Authentication > Users, create the owner login with a strong password.
4. Copy that user's UUID. In SQL Editor, run: `insert into public.admin_users(user_id) values ('YOUR_AUTH_USER_UUID');` replacing the placeholder with the real UUID.
5. In Project Settings > API, copy the Project URL and anon/public key.
6. Add those two values to `assets/supabase-config.js`. Never put the service_role key in website code.
7. Open `/admin.html` and sign in.

## Adding real spare-part photos
1. Open the Admin Portal and sign in.
2. Select the category and enter the exact group name shown in the customer catalogue, for example `Tailgates & Boot Lids`.
3. Enter the part name and other customer-facing details.
4. Use the photo upload field to select a real image from your phone or computer. JPG, PNG and WebP up to 10 MB are supported.
5. Save the part. It will appear on the public detail page for the matching category and group.
6. Use the edit button to replace photos or update descriptions and prices later.

## Important
- The group name must match the customer catalogue group exactly so the part appears on the intended page.
- Only active saved products are shown publicly.
- Public visitors can view active products and submit bargain offers. Only user IDs listed in `public.admin_users` can change catalogue data or upload/delete photos.
- Never share the owner password or service_role key.
- The catalogue keeps its built-in part-option list. Saved products are added to that list, and matching saved products add their real photo and details.


## Admin Portal: real spare-part photos and catalogue editing

The updated `admin.html` is the private Owner Admin Portal. It lets an authenticated owner upload a real part photo (JPG, PNG or WebP, up to 10 MB), edit product name, category, subcategory/group, OEM/part number, description, was price and offer price, hide or show products, and review customer bargain offers.

### Apply the latest database changes
If you already ran the earlier SQL setup, run the **entire updated `supabase-setup.sql` file again** in Supabase SQL Editor. It adds the `group_name`, `description`, `image_url` and `part_number` columns, creates the photo bucket and adds storage access policies. The SQL is designed to be re-run.

### Add a real part photo
1. Open `admin.html` and sign in with the owner account.
2. Enter the part name, main category and exact subcategory/group title.
3. Choose **Upload real part photo** and select a clear photo from your phone.
4. Add description, OEM/part number and optional prices.
5. Press **SAVE PART**.
6. Open the matching customer subcategory page. The saved product should appear with its photo and details.

Use the exact group title shown on the customer page, for example `Tailgates & Boot Lids`, `Roof Lining / Headliners` or `Sunroof & Panoramic Roof Assemblies`. New product names are appended to that page automatically.

### Security
Only users whose Auth UUID is in `public.admin_users` can manage products and upload photos. Public visitors can view active products and their photos. Never put a Supabase service-role key in the website. Admin access is controlled by Supabase sign-in and database/storage policies.

## Existing project: current migration and credential safety

If the website and Admin Portal are already connected and saving products, do not replace the project URL or publishable key. The browser configuration belongs in `assets/supabase-config.js` and contains only the Supabase Project URL plus the publishable (formerly anon/public) key. These are intended for browser use and must be protected by Row Level Security (RLS).

Never add a Supabase `service_role` / secret key, database password, GitHub token, or owner password to this repository or any browser JavaScript. A static GitHub Pages website does not need a service-role credential. Do not create payment credentials until a payment provider and checkout flow have been selected.

The migration `supabase-fix-products-columns.sql` also removes the old unique constraint on product name. This allows the same part name to exist in different categories or groups. If this is needed on the live database, open Supabase SQL Editor and run that migration once; it preserves existing product rows.

## Current customer enquiry flow

- Product catalogue and part-category pages allow customers to build enquiries.
- The enquiry cart asks for customer name, phone and delivery town before opening WhatsApp.
- Vehicle fitment requests collect make/model, production year, engine code, chassis, transmission, OEM reference and part position where supplied.
- WhatsApp messages are prepared for the customer to review and send; an enquiry is not a paid or confirmed order.
- Customer information and general enquiry terms are published at `policies.html`.
