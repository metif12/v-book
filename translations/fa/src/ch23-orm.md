# فصل ۲۳: ORM و پایگاه‌های داده

بیشتر برنامه‌ها در نهایت چیزی ذخیره می‌کنند: یک کاربر، یک سفارش، یک یادداشت. پاسخ معمول یک پایگاه داده رابطه‌ای است، و V یک ORM (نگاشت شیء-رابطه‌ای) همراه دارد که به شما اجازه می‌دهد پرس‌وجوها را در خود V بنویسید.

ORM در وضعیت **آلفا** است: کار می‌کند، اما انتظار تغییرش را داشته باشید.

## ORM چه چیزی به شما می‌دهد

- یک نحو برای چند پایگاه داده SQL - امروز SQLite، MySQL و Postgres.
- پرس‌وجوهایی که در V نوشته می‌شوند و کامپایلر بررسی‌شان می‌کند.
- پرس‌وجوهای پارامتری، تا ورودی کاربر نتواند SQL تزریق کند.
- نتایج به صورت struct های نوع‌دار - بدون تجزیه دستی سطرها.

## اتصال

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` برای مثال‌ها و تست‌ها عالی است: پایگاه داده وقتی برنامه تمام شود ناپدید می‌شود. یک برنامه واقعی از فایل استفاده می‌کند.

## یک struct یک جدول است

هر فیلد یک ستون است و نام struct نام جدول:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- فیلدی به نام `id` از نوع عدد صحیح باید اولین فیلد باشد؛ `@[primary; serial]`
  آن را کلید اصلی خودافزا می‌کند.
- `?string` به ستونی تبدیل می‌شود که می‌تواند `NULL` باشد.
- `@[table: 'customers']` بالای struct نام جدول را عوض می‌کند (پیش‌فرض
  نام struct است، حساس به حروف بزرگ و کوچک).

## یک مثال کامل

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

هر بلوک `sql db { ... }` یک عبارت است. برای انتشار خطای پایگاه داده `!` اضافه کنید (یا با `or { ... }` مدیریتش کنید).

## خواندن نتایج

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

## عمیق‌تر

- ORM بلوک شما را در زمان کامپایل به SQL ترجمه می‌کند: فیلدی که روی struct وجود ندارد خطای کامپایل است، نه زمان اجرا.
- API قدیمی فراخوانی تابع (`orm.new_query`، `QueryBuilder`) منسوخ است و پس از 2027-08-17 حذف خواهد شد؛ برای کد جدید از نحو `sql db { ... }` استفاده کنید.
- مرجع و فهرست درایورها در `vlib/orm/` و `vlib/db/` هستند.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `insert Customer{...} into Customer` | خطای کامپایل: ORM insert requires a variable | اول struct را به متغیر تخصیص دهید |
| نبود فیلد `id` در ابتدا | جدول کلید اصلی‌ای که ORM بتواند استفاده کند ندارد | با `id int @[primary; serial]` شروع کنید |
| فراموش کردن `!` یا `or` | خطای کامپایل: پرس‌وجو result برمی‌گرداند | `!` یا `or { ... }` اضافه کنید |
| برخورد با `?string` مثل `string` | یک option است | با `or { '' }` یا match بازش کنید |

## تمرین‌ها

1. یک `Book` با عنوان، نویسنده و سال مدل کنید، دو تا درج کنید و آن‌هایی که بعد از ۲۰۰۰ هستند را انتخاب کنید.
2. یک فیلد `?string` اضافه کنید و سطرهایی که `none` است را چاپ کنید.
3. یک سطر را به‌روزرسانی کنید و تغییر را با یک انتخاب جدید نشان دهید.

## بعدی

[فصل ۲۴: تأیید رسمی و V](ch24-formal-verification.md)
