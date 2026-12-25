# Tota Art School & Cultural Academy

Responsive public website plus Supabase backend schema and setup guide.

## Preview
Open `public/index.html`, or deploy the `public/` folder to Netlify / Cloudflare Pages.

## Backend
- `supabase/schema.sql` — PostgreSQL tables, role framework, RLS policies, Storage buckets and initial course progression.
- `docs/BACKEND_SETUP_BENGALI.md` — Bengali setup, admin creation, payment verification and security steps.
- `docs/DEPLOYMENT_BENGALI.md` — hosting and deployment notes.

## School settings already included
- School email: `totaartschool2008@gmail.com`
- Phone: `7001959346`, `9064540748`
- Location: Jibantala, South 24 Parganas, West Bengal 743502
- Coordinates: `22.2517, 88.3938`
- Affiliation display name: `Suro Bharati Sangeet Kala Kendra`
- UPI: `totaartschool2008@ybl`; QR asset supplied in `public/assets/payment-qr.png`.

## Important
The browser app currently has starter forms and a basic sign-in/admin listing. The SQL provides the backend database/security foundation, but complete ERP screens, server-side PDF generation, certificate verification UI, stock-safe checkout, notifications, and course-scoped teacher permissions still require implementation and testing. Do not use for real student data or payments until the setup and security tests in `docs/BACKEND_SETUP_BENGALI.md` are completed. Never expose a Supabase service-role/secret key in browser code.
