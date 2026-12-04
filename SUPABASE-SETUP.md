# Spare Forge Owner Price Manager setup

## What is included
- `admin.html`: owner login, editable product pricing, discount preview and bargain-offer inbox.
- `assets/supabase-config.js`: browser-safe Supabase project URL and anon key placeholders.
- `supabase-setup.sql`: database tables and row-level security policies.
- `assets/pricing.js`: public catalogue price display and bargain submission integration (to be connected after backend setup).

## Required one-time setup
1. Create a Supabase project at https://supabase.com.
2. Open SQL Editor and run the complete `supabase-setup.sql` file.
3. In Authentication > Users, create the owner login with a strong password.
4. Copy that user's UUID. Run the final INSERT statement in the SQL file after replacing `YOUR_AUTH_USER_UUID`.
5. In Project Settings > API, copy the Project URL and anon/public key.
6. Put those two values in `assets/supabase-config.js`. Never use the service_role key in a browser.
7. Open `/admin.html` on the published site and sign in.

## Product pricing
In the dashboard, add a product using the exact same product name shown on its public category card. Enter the original price and offer price in KSh. The offer price must not exceed the original price. Leave either field blank if it is not set.

## Security
The database uses row-level security. Public visitors can read active product prices and submit bargain offers. Only user IDs inserted into `public.admin_users` can change prices or review offers. Do not share the owner password or service_role key.

## Current limitation
This scaffold is committed to the GitHub repository, but it will not connect until you create the Supabase project and add its URL/key. The public category pages will be wired to the database after this connection step is complete.
