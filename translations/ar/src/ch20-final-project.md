# الفصل 20: المشروع النهائي: تطبيق ويب

يبني هذا الفصل تطبيق ويب صغيراً من البداية إلى النهاية: دليل
مستخدمين يقدّمه [Veb](ch15-veb-web-framework.md)، مدعوم بـ SQLite. إنه
المشروع الذي تلتقي فيه التوجيهات و JSON والنماذج وقاعدة بيانات ومعالجة الأخطاء
في برنامج واحد - وحيث تحدد العادات من بقية الكتاب
مدى متعة النتيجة.

للتطبيق أربعة مسارات:

- `GET /` - صفحة ترحيب
- `GET /hello/:name` - معامل مسار
- `GET /users` - قائمة المستخدمين كـ JSON
- `POST /users` - أنشئ مستخدماً من حقل نموذج

قاعدة البيانات ملف واحد، `app.db`، يُنشأ عند أول تشغيل.

## إعداد المشروع

```bash
mkdir myapp
cd myapp
v init
```

كل من `veb` و `db.sqlite` يأتيان مع V، فلا شيء يُثبَّت. أبقِ
`v.mod` المولَّد واستبدل `main.v`.

## طبقة قاعدة البيانات

ORM الخاص بـ V يحوّل الـ structs إلى جداول. `@[primary; sql: serial]` يجعل `id`
مفتاحاً أساسياً يتزايد تلقائياً:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

برنامج كامل ينشئ الجدول ويدرج ويختار ويحدّث ويحذف - و`:memory:` يبقيه خارج نظام الملفات:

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

ثلاث قواعد يجب أن تحفظها:
- تعبير `sql db { ... }` يعيد نتيجة؛ `!` يمرر الخطأ،
  و`or { ... }` يعالجه.
- `insert` يأخذ متغيراً، لا حرفي struct. أسند أولاً.
- `db.q_int('select ...')` يصل إلى مخرج SQL الخام عندما لا يكفي الـ ORM.
  يعيد نتيجة أيضاً.

## طبقة الويب

يُغطى Veb في [الفصل 15](ch15-veb-web-framework.md)؛ الخلاصة
هي struct `Context` يضمّن `veb.Context`، وstruct `App` يحمل الحالة
المشتركة، ودوال معلَّمة بسمات المسار:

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

`veb.run` يبدأ الخادم ولا يعود أبداً، ولهذا عُلّمت هذه الكتل
`v no_run`: `v -check` ما زال يصرّفها، لكن تشغيل إحداها
سيحجب إلى الأبد.

وسيط السياق يجب أن يكون `mut` - فدوال الاستجابة تكتب عبره -
والمعالج يعيد `veb.Result`، وهو ما تنتجه `ctx.text` و `ctx.json`
وأمثالهما.

## جمعهما معاً

`App` يملك مقبض قاعدة البيانات، فيستطيع كل معالج استخدامه:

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

اقرأ القطع بالترتيب:

- `db: sqlite.connect('app.db')!` يفتح الملف، وينشئه إن لزم. في
  `main` يكون الخطأ قاتلاً، فـ `!` مقبول؛ أما داخل معالج فليس كذلك.
- `create table User` يعمل مرة عند البدء؛ تشغيله مجدداً على قاعدة
  بيانات موجودة آمن، فإعادة التشغيل لا تحتاج ملفاً جديداً. التطبيقات الحقيقية تنمو
  خطوة هجرة هنا، لكن هذا يكفي للمشروع.
- معامل المسار يصل كوسيط دالة عادي: `:name` يصبح
  `name string`.
- `ctx.form['name']` يقرأ حقل جسم POST. القيمة الفارغة تحصل على استجابة 400
  من `ctx.request_error` بدلاً من صف في قاعدة البيانات.
- `ctx.redirect('/users', typ: .see_other)` يجيب بـ 303، فيحوّل
  المتصفح POST إلى GET للقائمة.

مع تشغيل الخادم، تجيب المسارات هكذا:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## التعمق أكثر

**JSON هو الـ struct.** `ctx.json(users)` يرمّز شريحة `[]User` بأسماء الحقول كمفاتيح، فـ struct مشكَّل للـ API هو توثيق الـ API.

**سلاسل الاستعلام خريطة.** `ctx.query` يحمل معاملات URL -
`/search?q=v` تعطي `ctx.query['q'] == 'v'` - بينما `ctx.form` يحمل
جسم الطلب. لا تمتد إلى `form` في طلب GET.

**الأخطاء استجابات.** `ctx.request_error(msg)` يرسل 400،
و`ctx.server_error(msg)` يرسل 500، وكلاهما يعيد `veb.Result` فيستطيع المعالج
`return` بهما. المعالج الذي يعيد `ctx.text` يجيب 200 افتراضياً.

**اتصال واحد، طلبات كثيرة.** `App` مشترك بين كل الطلبات، و
`sqlite.DB` مقبض. افتحه مرة في `main` بدلاً من كل طلب، وأبقِ
الكتابات قصيرة - فـ SQLite تسمح بكاتب واحد في كل مرة.

**SQL الخام أداة حادة.** الـ ORM يمرر القيم كمعاملات. بناء استعلام نصياً
بمدخلات المستخدم - `db.exec("select * from User where name = '${name}'")`
- هو كيف يحدث حقن SQL؛ أبقِ بيانات المستخدم خارج نص SQL.

**تقديم HTML والملفات.** `ctx.html('<h1>Users</h1>')` يرسل HTML مباشرة.
للصفحات الحقيقية، يدعم Veb قوالب V بـ `$tmpl`، المغطاة في الفصل 15.
ويمكن ربط مجلد CSS وصور بـ
`app.mount_static_folder_at(dir, '/assets')`.

**نشره.** خادم ويب V ملف تنفيذي واحد. ابنِه بـ `-prod`،
وضع `app.db` على وحدة تخزين دائمة، واقرأ
[الفصل 21](ch21-cross-compilation-and-deployment.md) للحاويات والبناءات المتقاطعة.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | خطأ تصريف: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | خطأ تصريف: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` ثم `insert u into User` |
| تجاهل نتيجة `sqlite` | خطأ تصريف: الاستدعاء يعيد نتيجة ويجب معالجتها | أضف `!` أو `or { ... }` |
| نسيان `create table` | توقف V: `no such table: user` | أنشئ المخطط عند البدء |
| قراءة `ctx.form` في GET | لا تُضبط بيانات نموذج | استخدم `ctx.query` لـ URL |
| فتح DB لكل طلب | اتصال لكل طلب، بلا حالة مشتركة | `sqlite.DB` واحدة في `App` |
| بناء SQL بمدخلات المستخدم | حقن SQL | استخدم ORM، أو المعاملات |

## مرجع

| القطعة | الشكل |
|---|---|
| المسار | `@['/path']` فوق دالة مرتبطة |
| مسار بدالة | `@['/path'; post]` |
| معامل مسار | `@['/users/:id']`، وسيط المعالج `id string` |
| التطبيق | `veb.run[App, Context](mut app, port)` |
| نص / HTML / JSON | `ctx.text(s)`، `ctx.html(s)`، `ctx.json(v)` |
| الأخطاء | `ctx.request_error(msg)`، `ctx.server_error(msg)` |
| إعادة التوجيه | `ctx.redirect(url, typ: .see_other)` |
| نموذج / استعلام | `ctx.form['name']`، `ctx.query['q']` |
| الجدول | `struct User { id int @[primary; sql: serial] ... }` |
| بلوك SQL | `sql db { select from User where id == 1 }!` |
| SQL خام | `db.exec(sql)!`، `db.q_int(sql)!` |

## تمارين

1. أضف `GET /users/:id` يعيد مستخدماً واحداً كـ JSON، و404 عندما لا
   يوجد المعرّف.
2. أضف حقل نموذج `email` إلى مسار الإنشاء، وارفض عنواناً بلا
   `@` باستخدام `ctx.request_error`.
3. اعرض قائمة المستخدمين كجدول HTML بـ `ctx.html`، واربط نقطة JSON
   من الصفحة.

لقد بنيت الآن برنامج V حقيقياً متكامل الطبقات: طبقة قاعدة بيانات مكتوبة الأنواع، وخادم
ويب، و API. الفصلان التاليان يأخذانه بقية الطريق -
بناء ملفات تنفيذية لأجهزة أخرى، وجعلها سريعة.
