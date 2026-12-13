# باب ۲۰: حتمی پروجیکٹ: ویب ایپلیکیشن

یہ باب ایک چھوٹی ویب ایپلیکیشن سرے سے سرے تک بناتا ہے: [Veb](ch15-veb-web-framework.md) سے سروس ہونے والی صارف ڈائریکٹری،
SQLite کی پشت پناہی کے ساتھ۔ یہی وہ پروجیکٹ ہے جہاں روٹنگ، JSON، فارمز، ڈیٹا بیس اور خرابی کی عاملہ کاری ایک ہی پروگرام میں ملتے ہیں -
اور جہاں کتاب کے باقی حصے کی عادتیں طے کرتی ہیں کہ نتیجہ کتنا خوشگوار ہوگا۔

ایپ کے چار روٹس ہیں:

- `GET /` - خوش آمدید صفحہ
- `GET /hello/:name` - ایک پاتھ پیرامیٹر
- `GET /users` - صارف فہرست بطور JSON
- `POST /users` - فارم فیلڈ سے صارف بنانا

ڈیٹا بیس ایک ہی فائل ہے، `app.db`، جو پہلی بار چلنے پر بنتی ہے۔

## پروجیکٹ سیٹ اپ

```bash
mkdir myapp
cd myapp
v init
```

`veb` اور `db.sqlite` دونوں V کے ساتھ آتے ہیں، اس لیے کچھ انسٹال کرنے کی ضرورت نہیں۔
بنی ہوئی `v.mod` رکھیں اور `main.v` بدل دیں۔

## ڈیٹا بیس کی تہہ

V کا ORM structs کو جدولوں میں بدلتا ہے۔ `@[primary; sql: serial]` `id` کو
خود بڑھنے والی پرائمری کلید بناتا ہے:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

مکمل پروگرام جو جدول بناتا، داخل کرتا، منتخب کرتا، اپ ڈیٹ کرتا اور حذف کرتا ہے - `:memory:` اسے فائل سسٹم سے باہر رکھتا ہے:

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

تین قواعد یاد رکھیں:

- `sql db { ... }` اظہار رزلٹ واپس کرتا ہے؛ `!` خرابی آگے بھیجتا ہے،
  `or { ... }` اسے سنبھالتا ہے۔
- `insert` متغیر لیتا ہے، struct لٹرل نہیں۔ پہلے اسمائن کریں۔
- جب ORM کافی نہ ہو تو `db.q_int('select ...')` خام SQL تک پہنچنے کا راستہ ہے۔
  یہ بھی رزلٹ واپس کرتا ہے۔

## ویب کی تہہ

Veb کا احاطہ [باب ۱۵](ch15-veb-web-framework.md) میں ہے؛ مختصر یہ کہ ایک `Context` struct جو `veb.Context` ایمبیڈ کرتا ہے، ایک `App` struct جو مشترکہ
حالت رکھتا ہے، اور روٹ ایٹریبیوٹس سے نشان زد میتھڈز:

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

`veb.run` سرور شروع کرتا ہے اور کبھی واپس نہیں آتا، اسی لیے یہ بلاکس
`v no_run` نشان زد ہیں: `v -check` انہیں پھر بھی کمپائل کرتا ہے، مگر چلانا ہمیشہ کے لیے رک جائے گا۔

کانٹیکسٹ دلیل `mut` ہونی چاہیے - جواب کے میتھڈز اسی کے ذریعے لکھتے ہیں -
اور ہینڈلر `veb.Result` واپس کرتا ہے، جو `ctx.text`، `ctx.json`
وغیرہ پیدا کرتے ہیں۔

## انہیں جوڑنا

`App` ڈیٹا بیس ہینڈل کا مالک ہے، اس لیے ہر ہینڈلر اسے استعمال کر سکتا ہے:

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

ٹکڑوں کو ترتیب سے پڑھیں:

- `db: sqlite.connect('app.db')!` فائل کھولتا ہے، ضرورت ہو تو بنا دیتا ہے۔
  `main` میں خرابی مہلک ہے، اس لیے `!` قابلِ قبول ہے؛ ہینڈلر کے اندر نہیں۔
- `create table User` اسٹارٹ اپ پر ایک بار چلتا ہے؛ موجودہ
  ڈیٹا بیس پر دوبارہ چلانا محفوظ ہے، اس لیے ری اسٹارٹ کو نئی فائل کی ضرورت نہیں۔ حقیقی ایپس یہاں مائگریشن کا قدم بڑھاتی ہیں، لیکن اس پروجیکٹ کے لیے یہ کافی ہے۔
- پاتھ پیرامیٹر عام فنکشن دلیل کے طور پر آتا ہے: `:name` بن جاتا ہے
  `name string`۔
- `ctx.form['name']` POST باڈی فیلڈ پڑھتا ہے۔ خالی قدر کو `ctx.request_error` سے 400 جواب ملتا ہے، ڈیٹا بیس قطار کے بجائے۔
- `ctx.redirect('/users', typ: .see_other)` 303 کے ساتھ جواب دیتا ہے، اس لیے
  براؤزر POST کو فہرست کی GET میں بدل دیتا ہے۔

سرور چلتے ہوئے روٹس ایسے جواب دیتے ہیں:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## گہرا جائزہ

**JSON ہی struct ہے۔** `ctx.json(users)`، `[]User` سلائس کو فیلڈ ناموں کی کلیدوں کے ساتھ سیریلائز کرتا ہے، اس لیے API کے لیے بنایا گیا struct ہی API کی دستاویز ہے۔

**کوئری اسٹرنگز ایک میپ ہیں۔** `ctx.query` URL پیرامیٹرز رکھتا ہے -
`/search?q=v` سے `ctx.query['q'] == 'v'` - جبکہ `ctx.form` درخواست کی باڈی رکھتا ہے۔ GET پر `form` کی طرف نہ بڑھیں۔

**خرابیاں جوابات ہیں۔** `ctx.request_error(msg)` 400 بھیجتا ہے،
`ctx.server_error(msg)` 500، اور دونوں `veb.Result` واپس کرتے ہیں تاکہ ہینڈلر انہیں
`return` کر سکے۔ جو ہینڈلر `ctx.text` واپس کرے وہ ڈیفالٹ طور پر 200 جواب دیتا ہے۔

**ایک کنکشن، کئی درخواستیں۔** `App` ہر درخواست میں مشترک ہے، اور
`sqlite.DB` ایک ہینڈل ہے۔ اسے فی درخواست کے بجائے `main` میں ایک بار کھولیں، اور لکھنا مختصر رکھیں - SQLite ایک وقت میں ایک لکھنے والا اجازت دیتا ہے۔

**خام SQL تیز دھار اوزار ہے۔** ORM قدروں کو پیرامیٹرائز کرتا ہے۔ صارف کے ان پٹ سے اسٹرنگ جوڑ کر کوئری بنانا -
`db.exec("select * from User where name = '${name}'")` - اسی طرح SQL انجیکشن ہوتا ہے؛ صارف کا ڈیٹا SQL متن سے باہر رکھیں۔

**HTML اور فائلیں سروس کرنا۔** `ctx.html('<h1>Users</h1>')` سیدھا HTML بھیجتا ہے۔
حقیقی صفحات کے لیے Veb `$tmpl` والے V ٹیمپلیٹس کی حمایت کرتا ہے، جو باب 15 میں بیان ہیں۔
CSS اور تصاویر کی ڈائریکٹری `app.mount_static_folder_at(dir, '/assets')` سے ماؤنٹ کی جا سکتی ہے۔

**اسے تعینات کرنا۔** V ویب سرور ایک ہی بائنری ہے۔ اسے `-prod` سے بنائیں،
`app.db` کسی مستقل والیوم پر رکھیں، اور کنٹینرز و کراس بلڈز کے لیے
[باب ۲۱](ch21-cross-compilation-and-deployment.md) پڑھیں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | کمپائل خرابی: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | کمپائل خرابی: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` پھر `insert u into User` |
| `sqlite` رزلٹ نظر انداز کرنا | کمپائل خرابی: کال رزلٹ واپس کرتی ہے اور اسے سنبھالنا ہوگا | `!` یا `or { ... }` شامل کریں |
| `create table` بھول جانا | V پینک: `no such table: user` | اسٹارٹ اپ پر اسکیما بنائیں |
| GET پر `ctx.form` پڑھنا | کوئی فارم ڈیٹا سیٹ نہیں | URL کے لیے `ctx.query` استعمال کریں |
| فی درخواست DB کھولنا | ہر درخواست پر کنکشن، مشترکہ حالت کے بغیر | `App` میں ایک `sqlite.DB` |
| صارف ان پٹ سے SQL بنانا | SQL انجیکشن | ORM، یا پیرامیٹرز استعمال کریں |

## حوالہ

| جزو | شکل |
|---|---|
| روٹ | میتھڈ کے اوپر `@['/path']` |
| میتھڈ والا روٹ | `@['/path'; post]` |
| پاتھ پیرامیٹر | `@['/users/:id']`، ہینڈلر دلیل `id string` |
| ایپ | `veb.run[App, Context](mut app, port)` |
| متن / HTML / JSON | `ctx.text(s)`، `ctx.html(s)`، `ctx.json(v)` |
| خرابیاں | `ctx.request_error(msg)`، `ctx.server_error(msg)` |
| ری ڈائریکٹ | `ctx.redirect(url, typ: .see_other)` |
| فارم / کوئری | `ctx.form['name']`، `ctx.query['q']` |
| جدول | `struct User { id int @[primary; sql: serial] ... }` |
| SQL بلاک | `sql db { select from User where id == 1 }!` |
| خام SQL | `db.exec(sql)!`، `db.q_int(sql)!` |

## مشقیں

1. `GET /users/:id` شامل کریں جو ایک صارف JSON میں واپس کرے، اور id
   موجود نہ ہو تو 404 دے۔
2. بنانے والے روٹ میں `email` فارم فیلڈ شامل کریں، اور `@` کے بغیر پتہ
   `ctx.request_error` سے رد کریں۔
3. صارف فہرست `ctx.html` سے HTML جدول کے طور پر رینڈر کریں، اور صفحے سے JSON
   اینڈ پوائنٹ کا لنک دیں۔

اب آپ نے ایک حقیقی فل اسٹیک V پروگرام بنا لیا ہے: ٹائپ شدہ ڈیٹا بیس کی تہہ، ایک
ویب سرور، اور ایک API۔ اگلے دو ابواب اسے باقی راستہ دکھاتے ہیں -
دوسری مشینوں کے لیے بائنریز بنانا، اور انہیں تیز کرنا۔
