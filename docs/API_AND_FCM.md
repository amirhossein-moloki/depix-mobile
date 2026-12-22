# API_AND_FCM.md — خلاصه اجرایی قرارداد بک‌اند و FCM

منبع: `docs/MOBILE_FCM.md`

## ۱. Base URL و هدرهای عمومی
- **Base URL:** در `ApiClient.BASE_URL` تنظیم می‌شود (مقدار پیش‌فرض نمونه: `https://api.depix.ir` — در بیلد واقعی مقدار دقیق سرور را ست کنید).
- **هدر احراز هویت:** `Authorization: Bearer <access_token>`
- **Content-Type:** `application/json; charset=utf-8`
- **شرط دسترسی:** کاربر باید `role: "admin"` داشته باشد.

## ۲. احراز هویت (Auth)
| عملیات | متد و مسیر | بدنه درخواست | پاسخ موفق |
|---|---|---|---|
| لاگین | `POST /api/v1/auth/login` | `{"username","password"}` | `200 OK` -> `AuthResponse` |
| تمدید توکن | `POST /api/v1/auth/refresh` | `{"refresh_token"}` | `200 OK` -> `AuthResponse` (توکن قبلی باطل می‌شود) |
| خروج | `POST /api/v1/auth/logout` | `{"refresh_token"}` | `204 No Content` |

### مدل `AuthResponse`
```json
{
  "token_type": "Bearer",
  "access_token": "...",
  "refresh_token": "...",
  "expires_in": 900,
  "refresh_expires_in": 604800,
  "user": {
    "id": 1,
    "username": "admin",
    "role": "admin",
    "is_active": true,
    "last_login_at": "2026-12-22T14:20:00+03:30"
  }
}
```

## ۳. ناتیفیکیشن (FCM)
| عملیات | متد و مسیر | بدنه درخواست | پاسخ موفق |
|---|---|---|---|
| ثبت/آپدیت توکن | `POST /api/v1/auth/fcm-token` | `{"token":"...","platform":"android"}` | `204 No Content` |
| حذف توکن (پیش از Logout) | `DELETE /api/v1/auth/fcm-token` | `{"token":"..."}` | `204 No Content` |

- **زمان ارسال `POST /auth/fcm-token`:** بلافاصله پس از لاگین موفق **و** هنگام `onTokenRefresh` در فایربیس.
- **زمان ارسال `DELETE /auth/fcm-token`:** هنگام خروج کاربر، **قبل از** پاک کردن `access_token`.
- **کانال اندروید 8+:** ساخت کانال با شناسه دقیق **`leads`** و اهمیت **`HIGH`** (با `NB6`).

### ساختار پیام FCM دریافتی
```json
{
  "notification": {
    "title": "سفارش پروژه جدید",
    "body": "علی رضایی — 09123456789"
  },
  "data": {
    "type": "new_lead",
    "lead_id": "42",
    "lead_type": "project_order",
    "full_name": "علی رضایی",
    "phone": "09123456789",
    "created_at": "2026-12-22T14:30:00+03:30"
  }
}
```
- مقادیر `lead_type`: `project_order` (سفارش پروژه جدید)، `consultation` (درخواست مشاوره جدید)، `contact` (پیام تماس جدید).
- کلیک روی ناتیفیکیشن باید `data.lead_id` را بخواند و صفحه جزئیات را با `GET /api/v1/admin/leads/{id}` باز کند.

## ۴. درخواست‌های مشتری (Leads)
| عملیات | متد و مسیر | پارامترها / بدنه | پاسخ موفق |
|---|---|---|---|
| لیست درخواست‌ها | `GET /api/v1/admin/leads` | Query: `page`, `per_page` (1..100), `status`, `lead_type`, `q` | `200 OK` -> `{items, total, page, per_page, total_pages}` |
| جزئیات درخواست | `GET /api/v1/admin/leads/{id}` | — | `200 OK` -> `LeadDto` |
| آمار خلاصه | `GET /api/v1/admin/leads/summary` | — | `200 OK` -> `{total, by_status, by_type}` |
| ویرایش وضعیت/یادداشت | `PATCH /api/v1/admin/leads/{id}` | `{"status":"...","admin_notes":"..."}` (اختیاری) | `200 OK` -> `LeadDto` |

### فیلدهای مهم `LeadDto`
`id`, `lead_type`, `status`, `full_name`, `phone`, `email`, `project_type`, `requested_features` (آرایه رشته), `timeline`, `consultation_topic`, `preferred_contact_channel`, `description`, `source_service` (`{id, slug, name}`), `source_category`, `source_path`, `admin_notes`, `created_at`, `updated_at`.
