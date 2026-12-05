# Spare Forge Admin Portal setup

## What is included
- `admin.html`: private owner sign-in and catalogue management.
- Add, edit and delete customer-facing parts.
- Upload real product photographs from a phone or computer to the `spare-part-photos` storage bucket.
- Set category, subcategory/group, part name, OEM number, description, original price and offer price.
- Review customer bargain offers.
- `category-details.html`: public part listing pages read active saved products for the matching category and group, including uploaded photos and descriptions.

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
