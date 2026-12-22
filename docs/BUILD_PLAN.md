# BUILD_PLAN.md — چک‌لیست مرحله‌به‌مرحله ساخت و تست

## فاز صفر: فایل‌های زمینه و مرجع
- [x] بررسی `docs/MOBILE_FCM.md` و `docs/globals.css`
- [x] ایجاد `AGENTS.md`
- [x] ایجاد `docs/DESIGN_SYSTEM.md`
- [x] ایجاد `docs/API_AND_FCM.md`
- [x] ایجاد `docs/BUILD_PLAN.md`

## مرحله ۱: اسکلت پروژه، تم، AuthStore، ApiClient و ورود (Auth)
- [x] ایجاد `DepixLeads.b4a` با Manifest کامل (اینترنت، FCM، کانال `leads`، پشتیبانی از RTL)
- [x] ایجاد `Starter.bas` و `Main` با معماری `B4XPages`
- [x] ایجاد `Theme.bas` بر اساس `docs/DESIGN_SYSTEM.md`
- [x] ایجاد `Models.bas` برای پارس امن و نگاشت وضعیت‌ها و نوع Lead
- [x] ایجاد `AuthStore.bas` برای ذخیره امن توکن‌ها و `fcm_token`
- [x] ایجاد `ApiClient.bas` با پشتیبانی از `GET`/`POST`/`PATCH`/`DELETE` و رفرش خودکار توکن روی `401`
- [x] ایجاد `B4XPageLogin.bas` (فرم ورود با اعتبارسنجی و نمایش خطا)

## مرحله ۲: ناتیفیکیشن (FCM + NB6)
- [x] ایجاد `FirebaseMessaging.bas` برای دریافت `MessageArrived` و `TokenRefresh`
- [x] ساخت Notification Channel با شناسه دقیق `leads` و اهمیت `HIGH` توسط `NB6`
- [x] ارسال `POST /api/v1/auth/fcm-token` پس از لاگین موفق و هنگام `TokenRefresh`
- [x] ارسال `DELETE /api/v1/auth/fcm-token` پیش از `POST /api/v1/auth/logout`
- [x] پشتیبانی از باز کردن `B4XPageLeadDetail` با کلیک روی ناتیفیکیشن (`data.lead_id`)

## مرحله ۳: داشبورد آمار و لیست درخواست‌ها (Leads List & Summary)
- [x] فراخوانی `GET /api/v1/admin/leads/summary` و نمایش کارت‌های آمار در `B4XMainPage.bas`
- [x] فراخوانی `GET /api/v1/admin/leads` با پشتیبانی از `page`, `per_page`, `status`, `lead_type`, `q`
- [x] طراحی کارت‌های لیست مطابق `DESIGN_SYSTEM.md` (شعاع `22dip`، بج وضعیت رنگی، جستجو، فیلتر وضعیت و صفحه‌بندی)
- [x] دکمه خروج (Logout) در هدر صفحه اصلی

## مرحله ۴: جزئیات درخواست و ویرایش (Lead Detail & Patch)
- [x] ایجاد `B4XPageLeadDetail.bas` با دریافت `GET /api/v1/admin/leads/{id}`
- [x] نمایش تمام فیلدهای `LeadDto` (اطلاعات تماس با دکمه تماس، نوع پروژه، امکانات درخواستی، زمان‌بندی، توضیحات)
- [x] تغییر وضعیت (`status`) و ویرایش `admin_notes` و ارسال `PATCH /api/v1/admin/leads/{id}`
- [x] بروزرسانی لیست و آمار در `B4XMainPage` پس از تغییر وضعیت

## مرحله ۵: بررسی نهایی و QA
- [x] بازبینی کدها برای اطمینان از عدم وجود تکرار، مدیریت خطای شبکه و RTL
- [x] بررسی انطباق با `API_AND_FCM.md` و `DESIGN_SYSTEM.md`
- [x] بروزرسانی چک‌لیست `BUILD_PLAN.md`
- [ ] *(نیازمند محیط B4A ویندوز + `google-services.json`)* کامپایل APK و تست End-to-End روی دستگاه واقعی
