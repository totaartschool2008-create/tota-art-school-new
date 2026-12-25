-- Tota Art School & Cultural Academy — Supabase backend schema
-- Run once in a NEW Supabase project SQL Editor. Never expose service_role key.
create extension if not exists pgcrypto;

-- ---------- Identity and access ----------
create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('super_admin','admin','ceo','cashier','teacher','student','parent')),
  full_name text,
  phone text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create or replace function public.has_role(allowed text[])
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.active and r.role=any(allowed)); $$;
create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path=public
as $$ select public.has_role(array['super_admin','admin','ceo','cashier','teacher']); $$;

-- ---------- Academic master data ----------
create table if not exists public.courses (
 id uuid primary key default gen_random_uuid(), name text not null, stage text, duration text,
 description text, fee numeric(10,2), active boolean not null default true, sort_order int default 0,
 created_at timestamptz not null default now()
);
create table if not exists public.students (
 id uuid primary key default gen_random_uuid(), user_id uuid unique references auth.users(id) on delete set null,
 registration_no text unique not null, roll_no text, full_name text not null, dob date,
 gender text, guardian_name text, guardian_phone text, email text, phone text, address text,
 course_id uuid references public.courses(id) on delete set null, batch text, photo_path text,
 admission_date date, status text not null default 'pending' check(status in ('pending','active','completed','inactive','rejected')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.staff_profiles (
 id uuid primary key default gen_random_uuid(), user_id uuid unique references auth.users(id) on delete cascade,
 full_name text not null, designation text, subject text, phone text, email text, photo_path text,
 qualification text, experience text, active boolean not null default true, created_at timestamptz default now()
);
create table if not exists public.student_guardians (
 id uuid primary key default gen_random_uuid(), student_id uuid not null references public.students(id) on delete cascade,
 user_id uuid references auth.users(id) on delete cascade, guardian_name text, relationship text, phone text,
 unique(student_id,user_id)
);
create table if not exists public.attendance (
 id uuid primary key default gen_random_uuid(), student_id uuid not null references public.students(id) on delete cascade,
 class_date date not null, status text not null check(status in ('present','absent','late','leave')),
 marked_by uuid references auth.users(id), note text, created_at timestamptz default now(), unique(student_id,class_date)
);
create table if not exists public.timetables (
 id uuid primary key default gen_random_uuid(), course_id uuid references public.courses(id) on delete cascade,
 batch text, weekday int check(weekday between 0 and 6), starts_at time, ends_at time, room text,
 teacher_id uuid references public.staff_profiles(id) on delete set null, created_at timestamptz default now()
);
create table if not exists public.examinations (
 id uuid primary key default gen_random_uuid(), title text not null, course_id uuid references public.courses(id),
 exam_date date, total_marks numeric(8,2), pass_marks numeric(8,2), instructions text,
 published boolean not null default false, created_at timestamptz default now()
);
create table if not exists public.exam_results (
 id uuid primary key default gen_random_uuid(), exam_id uuid not null references public.examinations(id) on delete cascade,
 student_id uuid not null references public.students(id) on delete cascade, marks numeric(8,2), grade text,
 remarks text, published boolean not null default false, entered_by uuid references auth.users(id),
 created_at timestamptz default now(), unique(exam_id,student_id)
);
create table if not exists public.homework (
 id uuid primary key default gen_random_uuid(), course_id uuid references public.courses(id), batch text,
 title text not null, details text, due_date date, attachment_path text, teacher_id uuid references auth.users(id),
 created_at timestamptz default now()
);
create table if not exists public.homework_submissions (
 id uuid primary key default gen_random_uuid(), homework_id uuid not null references public.homework(id) on delete cascade,
 student_id uuid not null references public.students(id) on delete cascade, file_path text, note text,
 status text not null default 'submitted' check(status in ('submitted','reviewed','resubmit')),
 feedback text, submitted_at timestamptz default now(), unique(homework_id,student_id)
);

-- ---------- Public forms, payments and documents ----------
create table if not exists public.institute_applications (
 id uuid primary key default gen_random_uuid(), application_ref text unique not null,
 institute_name text not null, principal_name text not null, gender text, dob date,
 phone text not null, email text not null, student_count integer not null default 0 check(student_count>=0),
 recommended_by text, institute_address text not null,
 status text not null default 'pending' check(status in ('pending','under_review','approved','rejected')),
 payment_status text not null default 'unverified' check(payment_status in ('unverified','pending','verified','rejected')),
 created_at timestamptz not null default now()
);
create table if not exists public.admission_enquiries (
 id uuid primary key default gen_random_uuid(), application_ref text unique not null,
 student_name text not null, dob date, guardian_name text not null, phone text not null, email text,
 course text, address text, photo_path text, signature_path text,
 status text not null default 'new' check(status in ('new','reviewing','accepted','rejected','enrolled')),
 created_at timestamptz not null default now()
);
create table if not exists public.payment_submissions (
 id uuid primary key default gen_random_uuid(), reference text unique not null,
 purpose text not null check(purpose in ('admission','monthly_fee','student_id','affiliate','store_order','other')),
 payer_name text not null, amount numeric(10,2) not null check(amount>0), utr text not null,
 upi_used text not null, phone text not null,
 status text not null default 'pending' check(status in ('pending','verified','rejected')),
 verified_by uuid references auth.users(id), verified_at timestamptz, rejection_reason text,
 created_at timestamptz not null default now()
);
create table if not exists public.fee_records (
 id uuid primary key default gen_random_uuid(), student_id uuid references public.students(id) on delete set null,
 payment_id uuid references public.payment_submissions(id) on delete set null,
 fee_type text not null, amount numeric(10,2) not null check(amount>=0), receipt_no text unique,
 period_label text, paid_on date, status text not null default 'pending' check(status in ('pending','paid','waived')),
 created_at timestamptz default now()
);
create table if not exists public.school_documents (
 id uuid primary key default gen_random_uuid(), title text not null,
 category text not null check(category in ('trade_license','udyam_msme','society_registration','ngo_darpan','affiliation','pan','iso','recognition','other')),
 document_number text, issue_date date, storage_path text, public_display boolean not null default false,
 status text not null default 'awaited' check(status in ('awaited','uploaded','verified','expired')),
 created_at timestamptz not null default now()
);
create table if not exists public.student_ids (
 id uuid primary key default gen_random_uuid(), student_id uuid not null references public.students(id) on delete cascade,
 card_number text unique not null, issued_on date, valid_until date, pdf_path text,
 status text not null default 'pending' check(status in ('pending','issued','cancelled')), created_at timestamptz default now()
);
create table if not exists public.certificates (
 id uuid primary key default gen_random_uuid(), student_id uuid not null references public.students(id) on delete cascade,
 certificate_no text unique not null, certificate_type text not null, course_name text, issue_date date,
 pdf_path text, verification_token uuid not null default gen_random_uuid(),
 status text not null default 'draft' check(status in ('draft','issued','revoked')), created_at timestamptz default now()
);

-- ---------- Content, gallery and affiliate network ----------
create table if not exists public.events (
 id uuid primary key default gen_random_uuid(), title text not null, description text,
 event_date date, venue text, public boolean not null default false, cover_path text, created_at timestamptz default now()
);
create table if not exists public.gallery_items (
 id uuid primary key default gen_random_uuid(), title text, category text, image_path text not null,
 caption text, public boolean not null default false, consent_confirmed boolean not null default false,
 uploaded_by uuid references auth.users(id), created_at timestamptz default now()
);
create table if not exists public.notices (
 id uuid primary key default gen_random_uuid(), title text not null, category text not null,
 body text, attachment_path text, publish_from timestamptz, publish_until timestamptz,
 public boolean not null default false, created_at timestamptz default now()
);
create table if not exists public.institute_profiles (
 id uuid primary key default gen_random_uuid(), application_id uuid references public.institute_applications(id),
 institute_code text unique not null, institute_name text not null, principal_name text,
 address text, phone text, email text, status text not null default 'pending' check(status in ('pending','active','suspended','rejected')),
 created_at timestamptz default now()
);

-- ---------- Tota Art Gallery / online store ----------
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(), sku text unique, name text not null, description text,
 category text, price numeric(10,2) not null check(price>=0), stock integer not null default 0 check(stock>=0),
 image_path text, active boolean not null default true, created_at timestamptz default now()
);
create table if not exists public.store_orders (
 id uuid primary key default gen_random_uuid(), order_ref text unique not null,
 customer_name text not null, phone text not null, email text, delivery_address text,
 subtotal numeric(10,2) not null check(subtotal>=0), delivery_charge numeric(10,2) not null default 0,
 total numeric(10,2) not null check(total>=0), payment_status text not null default 'pending' check(payment_status in ('pending','verified','rejected')),
 order_status text not null default 'placed' check(order_status in ('placed','accepted','packed','shipped','delivered','cancelled')),
 payment_id uuid references public.payment_submissions(id), created_at timestamptz default now()
);
create table if not exists public.store_order_items (
 id uuid primary key default gen_random_uuid(), order_id uuid not null references public.store_orders(id) on delete cascade,
 product_id uuid references public.products(id) on delete set null, product_name text not null,
 quantity integer not null check(quantity>0), unit_price numeric(10,2) not null check(unit_price>=0)
);

create table if not exists public.audit_logs (
 id bigint generated always as identity primary key, actor uuid references auth.users(id), action text not null,
 table_name text, record_id text, details jsonb, created_at timestamptz not null default now()
);

-- ---------- RLS ----------
do $$ declare t text; begin
 foreach t in array array['user_roles','courses','students','staff_profiles','student_guardians','attendance','timetables','examinations','exam_results','homework','homework_submissions','institute_applications','admission_enquiries','payment_submissions','fee_records','school_documents','student_ids','certificates','events','gallery_items','notices','institute_profiles','products','store_orders','store_order_items','audit_logs'] loop
  execute format('alter table public.%I enable row level security',t);
 end loop;
end $$;

-- Public read only for published/active public content.
drop policy if exists public_courses_read on public.courses;
create policy public_courses_read on public.courses for select to anon,authenticated using(active);
drop policy if exists public_events_read on public.events;
create policy public_events_read on public.events for select to anon,authenticated using(public);
drop policy if exists public_gallery_read on public.gallery_items;
create policy public_gallery_read on public.gallery_items for select to anon,authenticated using(public and consent_confirmed);
drop policy if exists public_notices_read on public.notices;
create policy public_notices_read on public.notices for select to anon,authenticated using(public and (publish_from is null or publish_from<=now()) and (publish_until is null or publish_until>=now()));
drop policy if exists public_products_read on public.products;
create policy public_products_read on public.products for select to anon,authenticated using(active);
drop policy if exists public_affiliate_submit on public.institute_applications;
create policy public_affiliate_submit on public.institute_applications for insert to anon,authenticated with check(status='pending' and payment_status='unverified');
drop policy if exists public_admission_submit on public.admission_enquiries;
create policy public_admission_submit on public.admission_enquiries for insert to anon,authenticated with check(status='new');
drop policy if exists public_payment_submit on public.payment_submissions;
create policy public_payment_submit on public.payment_submissions for insert to anon,authenticated with check(status='pending' and verified_by is null and verified_at is null);
drop policy if exists public_store_order_submit on public.store_orders;
create policy public_store_order_submit on public.store_orders for insert to anon,authenticated with check(payment_status='pending' and order_status='placed');
drop policy if exists public_store_items_submit on public.store_order_items;
create policy public_store_items_submit on public.store_order_items for insert to anon,authenticated with check(true);

-- Staff access; sensitive tables remain hidden from anonymous users.
do $$ declare t text; begin
 foreach t in array array['courses','students','staff_profiles','student_guardians','attendance','timetables','examinations','exam_results','homework','homework_submissions','institute_applications','admission_enquiries','payment_submissions','fee_records','school_documents','student_ids','certificates','events','gallery_items','notices','institute_profiles','products','store_orders','store_order_items','audit_logs'] loop
  execute format('drop policy if exists staff_all_%I on public.%I',t,t);
  execute format('create policy staff_all_%I on public.%I for all to authenticated using (public.is_staff()) with check (public.is_staff())',t,t);
 end loop;
end $$;
-- Only super admins/admins can manage role assignments. No self-role escalation.
drop policy if exists role_read_self_or_admin on public.user_roles;
create policy role_read_self_or_admin on public.user_roles for select to authenticated using(user_id=auth.uid() or public.has_role(array['super_admin','admin']));
drop policy if exists role_admin_manage on public.user_roles;
create policy role_admin_manage on public.user_roles for all to authenticated using(public.has_role(array['super_admin'])) with check(public.has_role(array['super_admin']));
-- Students can see only their own record and published exam results.
drop policy if exists student_self_read on public.students;
create policy student_self_read on public.students for select to authenticated using(user_id=auth.uid() or exists(select 1 from public.student_guardians g where g.student_id=students.id and g.user_id=auth.uid()));
drop policy if exists student_results_read on public.exam_results;
create policy student_results_read on public.exam_results for select to authenticated using(published and exists(select 1 from public.students s where s.id=student_id and (s.user_id=auth.uid() or exists(select 1 from public.student_guardians g where g.student_id=s.id and g.user_id=auth.uid()))));
drop policy if exists guardian_self_read on public.student_guardians;
create policy guardian_self_read on public.student_guardians for select to authenticated using(user_id=auth.uid());
drop policy if exists student_attendance_read on public.attendance;
create policy student_attendance_read on public.attendance for select to authenticated using(exists(select 1 from public.students s where s.id=student_id and (s.user_id=auth.uid() or exists(select 1 from public.student_guardians g where g.student_id=s.id and g.user_id=auth.uid()))));

-- Storage buckets. Private documents are never public by default.
insert into storage.buckets(id,name,public) values
 ('school-public','school-public',true),('school-private','school-private',false),('student-files','student-files',false),('certificates','certificates',false),('gallery','gallery',true)
on conflict(id) do nothing;
drop policy if exists public_read_school_public on storage.objects;
create policy public_read_school_public on storage.objects for select to anon,authenticated using(bucket_id in ('school-public','gallery'));
drop policy if exists staff_read_private_files on storage.objects;
create policy staff_read_private_files on storage.objects for select to authenticated using(public.is_staff());
drop policy if exists staff_upload_school_files on storage.objects;
create policy staff_upload_school_files on storage.objects for insert to authenticated with check(public.is_staff() and bucket_id in ('school-public','school-private','student-files','certificates','gallery'));
drop policy if exists staff_update_school_files on storage.objects;
create policy staff_update_school_files on storage.objects for update to authenticated using(public.is_staff()) with check(public.is_staff());
drop policy if exists staff_delete_school_files on storage.objects;
create policy staff_delete_school_files on storage.objects for delete to authenticated using(public.has_role(array['super_admin','admin']));
drop policy if exists student_read_own_files on storage.objects;
create policy student_read_own_files on storage.objects for select to authenticated using(bucket_id in ('student-files','certificates') and (storage.foldername(name))[1]=auth.uid()::text);

-- Updated timestamp helper
create or replace function public.set_updated_at() returns trigger language plpgsql as $$ begin new.updated_at=now(); return new; end; $$;
drop trigger if exists students_updated_at on public.students;
create trigger students_updated_at before update on public.students for each row execute function public.set_updated_at();

-- Seed public course progression (edit later from Admin Panel)
insert into public.courses(name,stage,duration,sort_order,active) values
 ('Stage 1','Foundation','3 Years',1,true),('Stage 2','Intermediate','2 Years',2,true),
 ('Stage 3','Advanced','1 Year',3,true),('Stage 4','Specialization','6 Months',4,true),
 ('Final & Master Level','Master','6 Months',5,true)
on conflict do nothing;

-- FIRST ADMIN SETUP:
-- 1) Create your own account in Supabase Authentication > Users.
-- 2) Copy its UUID, then run this manually (replace UUID and name):
-- insert into public.user_roles(user_id,role,full_name) values ('YOUR-AUTH-USER-UUID','super_admin','School Super Admin');
-- 3) Create other users in Auth and assign least-privilege roles via super admin.
