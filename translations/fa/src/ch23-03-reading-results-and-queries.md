# خواندن نتایج و کوئری‌ها

- `select from Customer` یک `[]Customer` برمی‌گرداند - آرایه‌ای نوع‌دار که می‌توانید رویش حلقه بزنید.
- `select count from Customer` یک `int` برمی‌گرداند.
- `select id, name from Customer` هنوز `[]Customer` برمی‌گرداند؛ فیلدهایی که انتخاب نکردید مقدار صفرشان را نگه می‌دارند.
- یک فیلد اختیاری به صورت پیچیده در `Option(...)` چاپ می‌شود - `Option('uk')` برای مقدار تنظیم‌شده.

## مرجع پرس‌وجو

| دستور | مثال |
|---|---|
| ساخت جدول | `create table Customer` |
| درج یک سطر | `insert customer into Customer` |
| به‌روزرسانی | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| حذف | `delete from Customer where name == 'Bob'` |
| انتخاب همه | `select from Customer` |
| فیلتر و مرتب‌سازی | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| شمارش | `select count from Customer` |
| چند ستون | `select id, name from Customer` |

شرط‌ها از عملگرهای V استفاده می‌کنند: `==`، `!=`، `<`، `>`، `&&`، `||`.
