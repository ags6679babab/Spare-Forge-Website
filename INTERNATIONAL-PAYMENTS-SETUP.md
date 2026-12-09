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
2. From the repository root, link the Supabase CLI to the existing Spare Forge project with `supabase link --project-ref xpcgqkpzrfvkrcuuhmly`.
3. Deploy these Edge Functions using Supabase CLI:
   - `supabase functions deploy create-order`
   - `supabase functions deploy create-flutterwave-payment`
   - `supabase functions deploy flutterwave-webhook`
   - `supabase functions deploy create-mpesa-stk`
   - `supabase functions deploy mpesa-callback`
   - `supabase functions deploy create-mpesa-stk`
   - `supabase functions deploy mpesa-callback`
4. Set Edge Function secrets (never commit them):
   - `SUPABASE_URL` (normally supplied by Supabase)
   - `SUPABASE_SERVICE_ROLE_KEY` (normally supplied by Supabase)
   - `FLW_SECRET_KEY` (from the approved Flutterwave merchant account)
   - `FLW_SECRET_HASH` (webhook secret hash configured in Flutterwave)
   - `FLW_REDIRECT_URL` (the absolute HTTPS URL to `payment-return.html`)
   - `MPESA_CONSUMER_KEY`
   - `MPESA_CONSUMER_SECRET`
   - `MPESA_SHORTCODE`
   - `MPESA_PASSKEY`
   - `MPESA_CALLBACK_TOKEN` (long random secret)
   - `MPESA_CALLBACK_URL` (the deployed `mpesa-callback` function URL)
   - `MPESA_ENV` (`sandbox` until fully tested, then `production`)
   - `MPESA_TRANSACTION_TYPE` (`CustomerPayBillOnline` for PayBill; confirm the correct value for your Till setup)
5. Configure the Flutterwave webhook URL to the deployed `flutterwave-webhook` function URL and use the same secret hash.
6. In Flutterwave, confirm that the merchant account supports international card acceptance and KES settlement to the verified Kenyan business bank account. Do not assume approval or settlement availability until the provider confirms it.
7. Test in provider test mode: success, decline, wrong amount, duplicate webhook, and refund handling before enabling live mode.

## Operating rules
- Product prices and all accounting are KES.
- Foreign currency selector is a display estimate only. The order is charged in KES; the customer's bank/card issuer may apply its own conversion.
- Shipping remains unquoted until an admin enters the actual shipping amount. Checkout is not enabled until the quote is saved.
- Never store bank login credentials, card numbers, CVV, M-PESA PINs, provider secret keys or service-role keys in browser code or Git.
- Payment screenshots do not mark orders paid. Only a verified provider callback or reconciled bank statement can do that.
- Refunds and bank-transfer reconciliation require owner approval and provider/bank confirmation.


## M-PESA setup
- Deploy `create-mpesa-stk` and `mpesa-callback`.
- Configure the Daraja app and business shortcode, passkey and callback URL with Safaricom.
- Set the callback URL to the deployed `mpesa-callback` URL with the configured token query parameter. Keep the token private.
- Start in sandbox and test accepted, cancelled, failed and duplicate callbacks. Use production only after Safaricom approves the live shortcode.
- The owner must enter the customer's Kenyan phone number in international format or a valid Kenyan local format before sending the prompt.

## Bank account instructions
- Open Owner Admin > Banking and add only verified business receiving accounts, PayBill numbers or Till numbers.
- The public `payment-methods.html` page displays only channels marked active and customer-visible.
- Do not put credentials, PINs, internet banking passwords or card security codes in the account instructions.
