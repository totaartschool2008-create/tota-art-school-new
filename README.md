# Tota Art School — Website & Management Starter

A responsive public website + role-based portal starter for Tota Art School.

## Included
- Public homepage, About, Academics, Course progression, Subject Combination
- Admission process, online admission form, fee structure
- Notices, gallery, contact and school location
- Tota Art Gallery product catalogue, cart and order request
- Login portal with Admin, CEO, Cashier, Teacher, Student/Parents roles
- Dashboard views for student records, attendance, fees, results, certificates, notices, products and orders
- Google Apps Script starter API and Google Sheets setup
- QR payment workflow: show school QR, collect UPI transaction reference, mark as pending verification, allow authorized staff to accept/reject
- Privacy-first public pages: no public student personal directory

## Important setup before production
This is a starter implementation, not a fully audited production school ERP.
1. Replace all `TODO` values in `public/config.js`.
2. Add your real school logo, images, QR code, contact details and registration documents.
3. Deploy `apps-script/Code.gs` as a Google Apps Script Web App and set its URL in `public/config.js`.
4. Configure authentication and role permissions. The included demo login is only a UI preview; do not use it for real student records.
5. Configure a secure backend/auth provider and protected file storage before collecting minors' personal information.
6. QR payment is **manual reference submission + staff verification**. A UPI transaction ID alone is not proof of payment. Do not automatically mark a payment completed based only on text entered by a user.
7. Configure shipping, delivery, returns and taxes before accepting real Tota Art Gallery orders.
8. Get guardian consent before publishing identifiable student photos or work.

## Local preview
Open `public/index.html` in a browser. For best results, use a local static server or deploy the `public` folder to Netlify/Cloudflare Pages.

## Google Sheets tabs
Run `setup()` once from Apps Script after reviewing permissions. It creates:
- Admissions
- Students
- Payments
- IDApplications
- Products
- Orders
- Notices
- Attendance
- Results
- Certificates
- Staff
- Settings

## Roles (planned)
- Admin: all configuration and records
- CEO: management overview and approvals
- Cashier: payment records, verification, receipts
- Teacher: assigned students, attendance, marks, homework
- Student/Parents: own profile, fees, results, notices, applications

Do not share a single login across roles. Production authentication must enforce permissions on the server, not only hide buttons in the browser.

## Institutional registration & document gallery update (24 Dec 2026)
- Homepage institutional status cards now show Udyam/MSME registration, Trade Licence completion, Society Registration application/certificate-awaited status, PAN availability (private), and NGO documents pending upload.
- Udyam details supplied: UDYAM-WB-18-0118091; enterprise name TOTA ART SCHOOL & CULTURAL ACADEMY; Micro; Services; organisation type Society; Udyam registration date 11/01/2025; official email totaartschool2008@gmail.com.
- A separate School Documents section contains categories for Trade Licence, Udyam/MSME, Society Registration, NGO documents, PAN/tax documents (admin-only), and other institutional documents.
- The document form currently previews selected file metadata in the browser only. It does not upload to persistent/cloud storage. Connect authenticated, permission-controlled storage and server-side audit logs before real use.
- The Society Registration file supplied is a draft MOA and Rules & Regulations, not a registration certificate. Do not display a registration number or claim completed registration until the official certificate is issued and uploaded.
- Do not publish PAN, bank details, personal identity documents, or private member information. Udyam certificate's PAN and bank details are not exposed on the public page.
