# Tota Art School — Backend চালু করার সম্পূর্ণ ধাপ

এই প্রকল্পে Supabase ব্যবহার করা হয়েছে: PostgreSQL Database, Authentication, Row Level Security (RLS), Storage। বিনামূল্যের Supabase tier দিয়ে শুরু করা যায়; সীমা/নীতিমালা পরিবর্তন হতে পারে।

## 1. Supabase Project তৈরি
1. https://supabase.com এ নিজের ইমেইল দিয়ে account খুলুন এবং New project নির্বাচন করুন।
2. Project name দিন `tota-art-school`। শক্তিশালী database password নিজে তৈরি করে নিরাপদে রাখুন; কাউকে/আমাকে পাঠাবেন না।
3. Region হিসেবে India-র কাছাকাছি উপলভ্য region বেছে নিন। Project তৈরি হতে কয়েক মিনিট লাগতে পারে।

## 2. Database চালু
1. Supabase Dashboard → SQL Editor → New query খুলুন।
2. এই ZIP-এর `supabase/schema.sql` ফাইলের সম্পূর্ণ SQL কপি করে Run করুন।
3. সফল হলে Table Editor-এ `students`, `courses`, `payment_submissions`, `user_roles`, `store_orders` ইত্যাদি টেবিল দেখা যাবে।
4. Storage-এ `school-public`, `school-private`, `student-files`, `certificates`, `gallery` bucket তৈরি হবে।

## 3. প্রথম Super Admin তৈরি
1. Supabase → Authentication → Users → Add user দিয়ে নিজের স্কুল-নিয়ন্ত্রিত ইমেইল অ্যাকাউন্ট তৈরি করুন।
2. ওই User-এর UUID কপি করুন।
3. SQL Editor-এ নিচের SQL চালান; UUID ও নাম নিজের তথ্য দিয়ে বদলাবেন:

```sql
insert into public.user_roles(user_id, role, full_name)
values ('YOUR-AUTH-USER-UUID', 'super_admin', 'Tota Art School Super Admin');
```

4. এরপর অন্য কর্মীদের Auth-এ user তৈরি করে `user_roles`-এ প্রয়োজনমতো `admin`, `ceo`, `cashier`, `teacher`, `student`, `parent` role দিন। কাউকে প্রয়োজনের বেশি permission দেবেন না।

## 4. Website-কে Database-এর সঙ্গে যুক্ত করা
1. Supabase → Project Settings → API থেকে Project URL এবং `anon` / publishable key কপি করুন।
2. `public/config.js`-এ `supabaseUrl` এবং `supabaseAnonKey` বসান।
3. `useSupabase: true` করুন।
4. `service_role` / secret key কখনও `config.js`, HTML, GitHub public repository বা WhatsApp-এ দেবেন না। এটি দিলে পুরো database ঝুঁকিতে পড়তে পারে।
5. Netlify/Cloudflare Pages-এ `public` folder deploy করুন।

## 5. Payment workflow
- Website-এ QR বা UPI app দিয়ে টাকা পাঠানোর পরে ব্যবহারকারী UTR/Transaction Reference জমা দেবে।
- Record `payment_submissions`-এ `pending` থাকবে।
- Cashier/CEO/Admin নিজের UPI/bank app-এ টাকা সত্যিই এসেছে কি না যাচাই করবেন।
- যাচাইয়ের পর অনুমোদিত staff `status=verified` করবেন; ভুল/না পাওয়া গেলে `rejected` ও কারণ লিখবেন।
- UTR লিখলেই payment verified হবে না। এই প্রকল্পে কোনো automatic bank confirmation নেই।

## 6. File upload এবং privacy
- School-এর প্রকাশযোগ্য logo/banner/approved notice: `school-public` বা `gallery`।
- Society, Trade Licence, Udyam, PAN, affiliation, student photo, signature, private certificates: `school-private` / `student-files`।
- PAN, Aadhaar, student address/phone বা private certificates public bucket-এ দেবেন না।
- Gallery-তে ছাত্রছাত্রীর চেনা যায় এমন ছবি দেওয়ার আগে guardian consent নিতে হবে।

## 7. Role-গুলোর উদ্দেশ্য
- `super_admin`: সর্বোচ্চ নিয়ন্ত্রণ, role assignment-সহ।
- `admin`: সাধারণ school administration ও records।
- `ceo`: management overview ও অনুমোদিত operations।
- `cashier`: payment/fee verification ও receipt records।
- `teacher`: academic records, attendance, homework ও results (বর্তমান schema-তে staff access policy সাধারণ; production-এ course-wise সীমাবদ্ধতা আরও শক্ত করতে হবে)।
- `student`: নিজের student record এবং প্রকাশিত result দেখা।
- `parent`: linked student-এর অনুমোদিত তথ্য দেখা।

## 8. গুরুত্বপূর্ণ বাস্তব সীমা
এই SQL Database, role framework, RLS policy এবং storage buckets তৈরি করে। তবে বর্তমান public website-এর সব Admin/CEO/Cashier/Teacher/Student screen-এ প্রতিটি ERP কাজের পূর্ণ UI এখনো যুক্ত নয়। PDF marksheet/admit/ID/certificate-এর template renderer, certificate QR verification page, full CRUD dashboard, course-wise teacher permissions, guardian linking approval, stock-safe checkout/order RPC এবং email/SMS notifications আলাদা implementation ও test চাই। বাস্তব ছাত্রছাত্রী/পেমেন্ট চালুর আগে এগুলো সম্পূর্ণ ও security-tested করতে হবে।

## 9. Launch-এর আগে পরীক্ষা
- Anonymous visitor student table বা private documents পড়তে পারে না—পরীক্ষা করুন।
- Student A দিয়ে Student B-এর record/result দেখা যায় না—পরীক্ষা করুন।
- Cashier payment approve করতে পারে, কিন্তু role পরিবর্তন করতে পারে না—পরীক্ষা করুন।
- `anon` key দিয়ে `user_roles`-এ নিজের role insert করা যায় না—পরীক্ষা করুন।
- Payment pending থেকে manual verification ছাড়া paid হয় না—পরীক্ষা করুন।
- Private bucket-এর file public URL-এ খোলে না—পরীক্ষা করুন।

## 10. সহায়তার জন্য কী শেয়ার করবেন
পরবর্তী ধাপে সংযোগ পরীক্ষা করতে শুধু Project URL এবং `anon` / publishable key শেয়ার করা যায় (এগুলো public client key; তবুও RLS ঠিক আছে নিশ্চিত করতে হবে)। Database password, `service_role` key, secret key, OTP, UPI PIN বা ব্যক্তিগত login password কখনও শেয়ার করবেন না।
