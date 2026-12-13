# فصل ۲۰: پروژه پایانی: برنامه وب

این فصل یک برنامه وب کوچک را از ابتدا تا انتها می‌سازد: یک فهرست کاربران که [Veb](ch15-veb-web-framework.md) سرویسش می‌دهد و SQLite پشتوانه‌اش است. پروژه‌ای است که مسیریابی، JSON، فرم‌ها، یک پایگاه داده و مدیریت خطا در یک برنامه به هم می‌رسند - و جایی که عادت‌های بقیه کتاب تعیین می‌کنند نتیجه چقدر دلپذیر است.

برنامه چهار مسیر دارد:

- `GET /` - یک صفحه خوش‌آمد
- `GET /hello/:name` - یک پارامتر مسیر
- `GET /users` - فهرست کاربران به صورت JSON
- `POST /users` - ساخت کاربر از یک فیلد فرم

پایگاه داده یک فایل واحد است، `app.db`، که در اولین اجرا ساخته می‌شود.

## راه‌اندازی پروژه

```bash
mkdir myapp
cd myapp
v init
```

هم `veb` و هم `db.sqlite` همراه V می‌آیند، پس چیزی برای نصب نیست. `v.mod` تولیدشده را نگه دارید و `main.v` را جایگزین کنید.

## لایه پایگاه داده

ORMی V struct ها را به جدول تبدیل می‌کند. `@[primary; sql: serial]` فیلد `id` را به کلید اصلی خودافزا تبدیل می‌کند:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

یک برنامه کامل که جدول می‌سازد، درج، انتخاب، به‌روزرسانی و حذف می‌کند - `:memory:` آن را از فایل‌سیستم بیرون نگه می‌دارد:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

fn main() {
	mut db := sqlite.connect(':memory:')!
	sql db {
		create table User
	}!
	alice := User{ name: 'Alice', email: 'alice@example.com' }
	bob := User{ name: 'Bob', email: 'bob@example.com' }
	sql db {
		insert alice into User
	}!
	sql db {
		insert bob into User
	}!

	for u in sql db {
		select from User
	}! {
		println('${u.id} ${u.name} ${u.email}')
	}

	sql db {
		update User set name = 'Alicia' where id == 1
	}!
	one := sql db {
		select from User where id == 1
	}!
	println(one[0].name)

	sql db {
		delete from User where id == 2
	}!
	println(db.q_int('select count(*) from User')!)
}
```
```output
1 Alice alice@example.com
2 Bob bob@example.com
Alicia
1
```

سه قاعده که باید در ذهن حک شوند:

- عبارت `sql db { ... }` یک result برمی‌گرداند؛ `!` خطا را منتشر می‌کند و `or { ... }` مدیریتش می‌کند.
- `insert` یک متغیر می‌گیرد، نه struct literal. اول تخصیص دهید.
- `db.q_int('select ...')` وقتی ORM کافی نیست به دریچه فرار SQL خام می‌رسد. آن هم result برمی‌گرداند.

## لایه وب

Veb در [فصل ۱۵](ch15-veb-web-framework.md) پوشش داده شده؛ نسخه کوتاه: یک struct `Context` که `veb.Context` را تودرتو می‌کند، یک struct `App` که وضعیت مشترک را نگه می‌دارد، و متدهایی با ویژگی‌های مسیر:

```v no_run
import veb

struct Context {
	veb.Context
}

struct App {}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`veb.run` سرور را شروع می‌کند و هرگز برنمی‌گردد، به همین دلیل این بلوک‌ها `v no_run` علامت خورده‌اند: `v -check` هنوز کامپایلشان می‌کند، اما اجرای یکی تا ابد مسدود می‌شد.

آرگومان context باید `mut` باشد - متدهای پاسخ از طریق آن می‌نویسند - و مدیریت‌کننده `veb.Result` برمی‌گرداند، که همان چیزی است که `ctx.text`، `ctx.json` و دوستانش تولید می‌کنند.

## کنار هم گذاشتن

`App` صاحب دسته پایگاه داده است، پس هر مدیریت‌کننده می‌تواند از آن استفاده کند:

```v no_run
import veb
import db.sqlite

pub struct Context {
	veb.Context
}

pub struct App {
mut:
	db sqlite.DB
}

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

@['/hello/:name']
fn (mut app App) hello(mut ctx Context, name string) veb.Result {
	return ctx.text('Hello, ${name}!')
}

@['/users']
fn (mut app App) users(mut ctx Context) veb.Result {
	users := sql app.db {
		select from User
	} or { []User{} }
	return ctx.json(users)
}

@['/users'; post]
fn (mut app App) create_user(mut ctx Context) veb.Result {
	name := ctx.form['name']
	if name == '' {
		return ctx.request_error('name is required')
	}
	user := User{ name: name }
	sql app.db {
		insert user into User
	} or { return ctx.server_error(err.msg()) }
	return ctx.redirect('/users', typ: .see_other)
}

fn main() {
	mut app := &App{
		db: sqlite.connect('app.db')!
	}
	sql app.db {
		create table User
	} or { panic(err) }
	veb.run[App, Context](mut app, 8080)
}
```

تکه‌ها را به ترتیب بخوانید:

- `db: sqlite.connect('app.db')!` فایل را باز می‌کند و اگر لازم باشد می‌سازد. در `main` یک خطا مرگبار است، پس `!` پذیرفتنی است؛ داخل یک مدیریت‌کننده نیست.
- `create table User` یک بار هنگام راه‌اندازی اجرا می‌شود؛ اجرای دوباره‌اش روی پایگاه داده موجود امن است، پس راه‌اندازی مجدد به فایل تازه نیاز ندارد. برنامه‌های واقعی اینجا قدم مهاجرت رشد می‌دهند، اما برای این پروژه همین کافی است.
- یک پارامتر مسیر به صورت آرگومان معمولی تابع می‌رسد: `:name` می‌شود `name string`.
- `ctx.form['name']` فیلد بدنه POST را می‌خواند. مقدار خالی از `ctx.request_error` پاسخ 400 می‌گیرد، نه یک سطر پایگاه داده.
- `ctx.redirect('/users', typ: .see_other)` با 303 پاسخ می‌دهد، تا مرورگر POST را به GET فهرست تبدیل کند.

با سرور در حال اجرا، مسیرها این‌طور پاسخ می‌دهند:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## عمیق‌تر

**JSON همان struct است.** `ctx.json(users)` برش `[]User` را با نام فیلدها به عنوان کلید سریالایز می‌کند، پس structی که برای API شکل گرفته همان مستندات API است.

**کوئری استرینگ‌ها یک نقشه‌اند.** `ctx.query` پارامترهای URL را نگه می‌دارد - `/search?q=v` می‌دهد `ctx.query['q'] == 'v'` - در حالی که `ctx.form` بدنه درخواست را نگه می‌دارد. برای GET به سراغ `form` نروید.

**خطاها پاسخ‌اند.** `ctx.request_error(msg)` یک 400 می‌فرستد، `ctx.server_error(msg)` یک 500، و هر دو `veb.Result` برمی‌گردانند تا مدیریت‌کننده بتواند `return`شان کند. مدیریت‌کننده‌ای که `ctx.text` برمی‌گرداند به‌طور پیش‌فرض 200 پاسخ می‌دهد.

**یک اتصال، درخواست‌های زیاد.** `App` بین همه درخواست‌ها مشترک است و `sqlite.DB` یک دسته است. آن را یک بار در `main` باز کنید نه به ازای هر درخواست، و نوشتن‌ها را کوتاه نگه دارید - SQLite در هر زمان یک نویسنده را می‌پذیرد.

**SQL خام ابزار تیزی است.** ORM مقادیر را پارامتری می‌کند. ساختن رشته پرس‌وجو با ورودی کاربر - `db.exec("select * from User where name = '${name}'")` - همان روش رخ دادن تزریق SQL است؛ داده کاربر را از متن SQL بیرون نگه دارید.

**سرو HTML و فایل‌ها.** `ctx.html('<h1>Users</h1>')` HTML را مستقیم می‌فرستد. برای صفحات واقعی، Veb از قالب‌های V با `$tmpl` پشتیبانی می‌کند که در فصل ۱۵ پوشش داده شد. پوشه‌ای از CSS و تصاویر را می‌توان با `app.mount_static_folder_at(dir, '/assets')` mount کرد.

**استقرارش.** یک سرور وب V یک باینری واحد است. آن را با `-prod` بسازید، `app.db` را روی یک حجم پایدار بگذارید، و برای کانتینرها و ساخت‌های متقابل [فصل ۲۱](ch21-cross-compilation-and-deployment.md) را بخوانید.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | خطای کامپایل: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | خطای کامپایل: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` سپس `insert u into User` |
| نادیده گرفتن result `sqlite` | خطای کامپایل: فراخوانی result برمی‌گرداند و باید مدیریت شود | `!` یا `or { ... }` اضافه کنید |
| فراموش کردن `create table` | panic در V: `no such table: user` | اسکیما را هنگام راه‌اندازی بسازید |
| خواندن `ctx.form` روی یک GET | هیچ داده فرمی تنظیم نشده | برای URL از `ctx.query` استفاده کنید |
| باز کردن یک DB به ازای هر درخواست | یک اتصال به ازای هر درخواست، بدون وضعیت مشترک | یک `sqlite.DB` در `App` |
| ساختن SQL با ورودی کاربر | تزریق SQL | از ORM، یا پارامترها استفاده کنید |

## مرجع

| تکه | شکل |
|---|---|
| مسیر | `@['/path']` بالای یک متد |
| مسیر با متد | `@['/path'; post]` |
| پارامتر مسیر | `@['/users/:id']`، آرگومان مدیریت‌کننده `id string` |
| برنامه | `veb.run[App, Context](mut app, port)` |
| متن / HTML / JSON | `ctx.text(s)`، `ctx.html(s)`، `ctx.json(v)` |
| خطاها | `ctx.request_error(msg)`، `ctx.server_error(msg)` |
| تغییر مسیر | `ctx.redirect(url, typ: .see_other)` |
| فرم / کوئری | `ctx.form['name']`، `ctx.query['q']` |
| جدول | `struct User { id int @[primary; sql: serial] ... }` |
| بلوک SQL | `sql db { select from User where id == 1 }!` |
| SQL خام | `db.exec(sql)!`، `db.q_int(sql)!` |

## تمرین‌ها

1. `GET /users/:id` را اضافه کنید که یک کاربر را به صورت JSON برمی‌گرداند و وقتی id وجود ندارد 404.
2. یک فیلد فرم `email` به مسیر ساخت اضافه کنید و نشانی بدون `@` را با `ctx.request_error` رد کنید.
3. فهرست کاربران را با `ctx.html` به صورت جدول HTML رندر کنید و از صفحه به نقطه انتهایی JSON لینک دهید.

اکنون یک برنامه V تمام‌پشته واقعی ساخته‌اید: لایه پایگاه داده نوع‌دار، سرور وب و API. دو فصل بعد آن را تا انتها می‌برند - ساختن باینری برای ماشین‌های دیگر و سریع کردنشان.
