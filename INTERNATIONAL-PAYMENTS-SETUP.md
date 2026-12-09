# Spare Forge international payments (KES settlement)

## What this implementation provides
- Customer cart and server-priced order requests.
- KES as the accounting currency and settlement target.
- Foreign-currency display estimates (not a foreign-currency charge).
- Shipping quote before payment.
- Order, line-item, payment, refund, settlement, expense, exchange-rate and ledger tables.
- Flutterwave hosted checkout function, disabled until owner credentials are configured.
- Signed Flutterwave webhook with server-side transaction verification.
- Admin reporting based on recorded orders/payments.

## Deployment order
1. In Supabase SQL Editor, run `supabase-international-commerce.sql` after the existing `supabase-setup.sql`.
2. Deploy these Edge Functions using Supabase CLI:
   - `supabase functions deploy create-order`
   - `supabase functions deploy create-flutterwave-payment`
   - `supabase functions deploy flutterwave-webhook`
3. Set Edge Function secrets (never commit them):
   - `SUPABASE_URL` (normally supplied by Supabase)
   - `SUPABASE_SERVICE_ROLE_KEY` (normally supplied by Supabase)
   - `FLW_SECRET_KEY` (from the approved Flutterwave merchant account)
   - `FLW_SECRET_HASH` (webhook secret hash configured in Flutterwave)
   - `FLW_REDIRECT_URL` (the HTTPS order-return page)
4. Configure the Flutterwave webhook URL to the deployed `flutterwave-webhook` function URL and use the same secret hash.
5. In Flutterwave, confirm that the merchant account supports international card acceptance and KES settlement to the verified Kenyan business bank account. Do not assume approval or settlement availability until the provider confirms it.
6. Test in provider test mode: success, decline, wrong amount, duplicate webhook, and refund handling before enabling live mode.

## Operating rules
- Product prices and all accounting are KES.
- Foreign currency selector is a display estimate only. The order is charged in KES; the customer's bank/card issuer may apply its own conversion.
- Shipping remains unquoted until an admin enters the actual shipping amount. Checkout is not enabled until the quote is saved.
- Never store bank login credentials, card numbers, CVV, M-PESA PINs, provider secret keys or service-role keys in browser code or Git.
- Payment screenshots do not mark orders paid. Only a verified provider callback or reconciled bank statement can do that.
- Refunds and bank-transfer reconciliation require owner approval and provider/bank confirmation.
