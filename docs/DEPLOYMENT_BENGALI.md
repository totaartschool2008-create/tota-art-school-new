# Tota Art School — Website Deployment

1. Extract the ZIP.
2. For a free preview, deploy only the `public/` folder to Netlify or Cloudflare Pages.
3. Demo mode saves form data only in the current browser and is not a real submission system.
4. To connect real multi-device records, follow `BACKEND_SETUP_BENGALI.md` and configure Supabase.
5. Do not expose private student data or confidential certificates publicly.

## Payment
- UPI ID: `totaartschool2008@ybl`
- Supplied QR image: `public/assets/payment-qr.png`
- The payer must verify the payee name and amount in their own UPI app.
- UTR submission creates a pending record only. Staff must independently verify receipt before approving.
- No UPI PIN, OTP or bank password is collected by the website.

## Domain
A custom domain can be connected later through Netlify/Cloudflare DNS settings; rebuilding the site is generally not required. Keep the hosting account and domain registrar account under the school's control.
