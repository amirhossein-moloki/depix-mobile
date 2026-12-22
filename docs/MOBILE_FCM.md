# مستندات API موبایل — لاگین، ناتیفیکیشن (FCM) و مشاهده درخواست‌ها

این فایل تمام چیزهایی که برای پیاده‌سازی اپلیکیشن موبایل (`depix-api`) نیاز دارید را پوشش می‌دهد:
1. لاگین با نام کاربری و رمز عبور + تمدید توکن
2. ثبت و حذف توکن FCM + ساختار ناتیفیکیشن دریافتی
3. مشاهده لیست، جزئیات، خلاصه آمار و تغییر وضعیت درخواست‌های مشتری (`leads`)

> **پیش‌نیاز مهم:** ناتیفیکیشن‌های درخواست جدید فقط برای کاربرانی با نقش `admin` ارسال می‌شوند و اندپوینت‌های `/api/v1/admin/leads*` نیز نیاز به `role: "admin"` دارند.

---

## ۱. احراز هویت (Auth)

### الف) لاگین: `POST /api/v1/auth/login`
**Request:**
```json
{
  "username": "admin",
  "password": "your-password"
}
```

**Response (`200 OK`):**
```json
{
  "token_type": "Bearer",
  "access_token": "<JWT_ACCESS_TOKEN>",
  "refresh_token": "<REFRESH_TOKEN>",
  "expires_in": 900,
  "refresh_expires_in": 604800,
  "user": {
    "id": 1,
    "username": "admin",
    "role": "admin",
    "is_active": true,
    "last_login_at": "2026-12-22T14:20:00+03:30",
    "created_at": "2026-12-01T10:00:00+03:30",
    "updated_at": "2026-12-22T14:20:00+03:30"
  }
}
```

### ب) تمدید توکن (وقتی `401` گرفتید): `POST /api/v1/auth/refresh`
**Request:**
```json
{
  "refresh_token": "<REFRESH_TOKEN>"
}
```
**Response (`200 OK`):** دقیقاً مشابه پاسخ لاگین (هر بار `refresh_token` جدید برمی‌گردد؛ قبلی باطل می‌شود).

### ج) خروج: `POST /api/v1/auth/logout`
**Request:**
```json
{
  "refresh_token": "<REFRESH_TOKEN>"
}
```
**Response:** `204 No Content`

---

## ۲. ناتیفیکیشن (FCM)

### الف) ثبت یا آپدیت توکن دستگاه: `POST /api/v1/auth/fcm-token`
بلافاصله بعد از لاگین موفق **و** هنگام `onTokenRefresh` در SDK فایربیس این درخواست را بفرستید:

- **Header:** `Authorization: Bearer <access_token>`
- **Request:**
```json
{
  "token": "<FCM_DEVICE_TOKEN>",
  "platform": "android"
}
```
  - `platform` اختیاری است (پیش‌فرض `"android"`؛ مقادیر مجاز: `"android"`, `"ios"`, `"web"`).
- **Response:** `204 No Content`

### ب) حذف توکن هنگام خروج (Logout): `DELETE /api/v1/auth/fcm-token`
قبل از پاک کردن `access_token` در اپ، این درخواست را بزنید تا دیگر به این گوشی ناتیف نیاید:

- **Header:** `Authorization: Bearer <access_token>`
- **Request:**
```json
{
  "token": "<FCM_DEVICE_TOKEN>"
}
```
- **Response:** `204 No Content`

### ج) ساختار پیام FCM که از سرور به موبایل می‌رسد
وقتی مشتری درخواست جدیدی ثبت کند (`POST /api/v1/leads`)، سرور این پیام را از طریق FCM به موبایل می‌فرستد:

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

- مقادیر ممکن برای `title` و `lead_type`:
  - `"project_order"` -> `"سفارش پروژه جدید"`
  - `"consultation"` -> `"درخواست مشاوره جدید"`
  - `"contact"` -> `"پیام تماس جدید"`
- **نکته مهم اندروید (Android 8+):**
  سرور در بخش `android.notification` مقدار `channel_id: "leads"` می‌فرستد. در اپ موبایل یک Notification Channel با شناسه دقیق **`leads`** و اهمیت `HIGH` بسازید تا ناتیف با صدا و بنر نمایش داده شود.
- **نکته مهم در اپلیکیشن:**
  وقتی کاربر روی ناتیف زد (یا اپ باز بود و `onMessage` اجرا شد)، مقدار `data.lead_id` را بردارید و صفحه جزئیات درخواست را با `GET /api/v1/admin/leads/{id}` باز کنید.

---

## ۳. مشاهده و مدیریت درخواست‌های مشتری (Leads)

همه اندپوینت‌های این بخش نیاز به هدر زیر دارند:
```
Authorization: Bearer <access_token>
```

### الف) لیست درخواست‌ها: `GET /api/v1/admin/leads`
**Query Parameters (همه اختیاری):**
- `page`: شماره صفحه (پیش‌فرض `1`)
- `per_page`: تعداد در صفحه، بین `1` تا `100` (پیش‌فرض `20`)
- `status`: فیلتر وضعیت (`new` | `contacted` | `qualified` | `converted` | `archived`)
- `lead_type`: فیلتر نوع (`project_order` | `consultation` | `contact`)
- `q`: جستجو در نام، شماره تماس، ایمیل و توضیحات

**Response (`200 OK`):**
```json
{
  "items": [
    {
      "id": 42,
      "lead_type": "project_order",
      "status": "new",
      "full_name": "علی رضایی",
      "phone": "09123456789",
      "email": "ali@example.com",
      "project_type": "اپلیکیشن فروشگاهی",
      "requested_features": ["درگاه پرداخت", "پنل ادمین"],
      "timeline": "2 ماه",
      "consultation_topic": null,
      "preferred_contact_channel": "whatsapp",
      "description": "توضیحات مشتری...",
      "source_service": {
        "id": 3,
        "slug": "mobile-app",
        "name": "طراحی اپلیکیشن موبایل"
      },
      "source_category": null,
      "source_path": "/services/mobile-app",
      "admin_notes": null,
      "ip_address": "1.2.3.4",
      "user_agent": "Mozilla/5.0 ...",
      "created_at": "2026-12-22T14:30:00+03:30",
      "updated_at": "2026-12-22T14:30:00+03:30"
    }
  ],
  "total": 1,
  "page": 1,
  "per_page": 20,
  "total_pages": 1
}
```

### ب) جزئیات یک درخواست: `GET /api/v1/admin/leads/{id}`
**Response (`200 OK`):** همان آبجکت تکی داخل `items` در بالا (`LeadDto`).

### ج) آمار خلاصه درخواست‌ها (برای داشبورد اپ): `GET /api/v1/admin/leads/summary`
**Response (`200 OK`):**
```json
{
  "total": 15,
  "by_status": {
    "new": 4,
    "contacted": 5,
    "qualified": 3,
    "converted": 2,
    "archived": 1
  },
  "by_type": {
    "project_order": 8,
    "consultation": 5,
    "contact": 2
  }
}
```

### د) تغییر وضعیت یا یادداشت ادمین: `PATCH /api/v1/admin/leads/{id}`
**Request (هر دو فیلد اختیاری):**
```json
{
  "status": "contacted",
  "admin_notes": "با مشتری تماس گرفته شد، فردا جلسه داریم."
}
```
**Response (`200 OK`):** آبجکت آپدیت‌شده `LeadDto`.

---

## ۴. تنظیم سریع سرور برای تست

در `.env` سرور یکی از دو مورد زیر را ست کنید و مایگریشن را اجرا کنید:
```env
FCM_SERVICE_ACCOUNT_PATH=./firebase-service-account.json
# یا:
# FCM_SERVICE_ACCOUNT_JSON={"type":"service_account",...}
```
