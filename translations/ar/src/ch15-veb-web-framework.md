# الفصل 15: إطار عمل Veb للويب

`veb` هو إطار عمل الويب في V، يأتي مع المكتبة القياسية. يحل محل
إطار `vweb` الأقدم، الذي لم يعد جزءاً من vlib. يمنحك
جدول مسارات، ومعاملات مسار مكتوبة النوع، واستجابات JSON و HTML، وmiddleware، وتقديم
ملفات ثابتة، وقوالب وقت التصريف في واجهة صغيرة واحدة. التطبيق struct، والطلب
struct، والمسار دالة مرتبطة بسمة. كل شيء
يُصرَّف إلى ملف تنفيذي واحد، والقوالب ضمنه.

الأمثلة في هذه الصفحة التي تبدأ خادماً تُصرَّف لكن لا تُشغَّل
(`v no_run`)، لأن الخادم يحجب حتى إيقافه.

## الأساسيات

### أول تطبيق

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

أربع قطع تصنع التطبيق:

- `App` يحمل حالة تعيش طوال العملية - مقبض قاعدة بيانات، أو قيمة
  إعداد، أو عدادات.
- `Context` يُنشأ لكل طلب ويجب أن يضمّن `veb.Context`. يحمل
  الطلب والاستجابة وأي شيء تعلقه لكل طلب.
- المسار دالة مرتبطة على `App` بسمة مسار. المعالج يستقبل
  `mut ctx Context` ويعيد `veb.Result`.
- `veb.run[App, Context](mut app, 8080)` يبدأ الخادم ويحجب إلى الأبد.

ترك تضمين `veb.Context` خطأ تصريف، لا خطأ وقت تشغيل:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

### المسارات، ومعاملات المسار، وسلاسل الاستعلام

مقطع المسار المكتوب `:name` يصبح وسيط معالج بالاسم نفسه.
يمكن أن يكون الوسيط `string` أو عدداً صحيحاً أو `bool`؛ ويحوّل veb النص
من URL ويجيب `400 Bad Request` عندما يفشل التحويل.

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/users/:id']
fn (app App) user(mut ctx Context, id int) veb.Result {
	return ctx.text('User ${id}')
}

@['/search']
fn (app App) search(mut ctx Context) veb.Result {
	q := ctx.query['q'] or { '(none)' }
	return ctx.text('Search: ${q}')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`/users/42` يستدعي `user` بـ `id == 42`؛ و`/users/abc` يحصل على 400. `/search?q=v`
يقرأ قيمة الاستعلام من `ctx.query`، وهي `map[string]string`. طلب
`/search` بلا `q` يأخذ فرع `or`.

الدالة المرتبطة بلا سمة مسار تظل موجّهة باسمها: `fn (app App)
auto(...)` يجيب عند `/auto`.

### دوال HTTP والنماذج

يمكن للسمة أن تسمّي دالة واحدة أو أكثر. المسار بلا سمة دالة
يجيب طلبات `GET` فقط:

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/login'; get; post]
fn (app App) login(mut ctx Context) veb.Result {
	if ctx.req.method == .get {
		return ctx.html('<form method="post"><input name="user"></form>')
	}
	user := ctx.form['user'] or { 'anonymous' }
	return ctx.redirect('/welcome?user=${user}', typ: .see_other)
}

@['/welcome']
fn (app App) welcome(mut ctx Context) veb.Result {
	ctx.res.set_status(.accepted)
	return ctx.text('welcome')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

بالنسبة لـ `POST` و `PUT` و `PATCH`، تكون حقول النموذج المفكوكة في `ctx.form` والملفات
المرفوعة في `ctx.files`. الطلب الخام في `ctx.req`، فـ `ctx.req.method` و
`ctx.req.url` و `ctx.req.header` متاحة دائماً.

### استجابات JSON

```v no_run
import veb

struct User {
	id   int
	name string
}

struct App {}

struct Context {
	veb.Context
}

@['/api/users']
fn (app App) users(mut ctx Context) veb.Result {
	users := [
		User{id: 1, name: 'Alice'},
		User{id: 2, name: 'Bob'},
	]
	return ctx.json(users)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`ctx.json(value)` يرمّز قيمة V كـ JSON ويضبط
`Content-Type: application/json`. استجابة المسار أعلاه مضغوطة:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. و`ctx.json_pretty` هي
الصيغة المزاحة.

### Middleware

يعمل Middleware حول كل مسار (أو حول مسارات مختارة). ضمّن
`veb.Middleware[Context]` في التطبيق، واكتب دالة تأخذ سياقك
وتعيد `bool`، وسجّلها:

```v no_run
import veb

struct App {
	veb.Middleware[Context]
}

struct Context {
	veb.Context
}

fn log_request(mut ctx Context) bool {
	println('${ctx.req.method} ${ctx.req.url}')
	return true
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	app.use(handler: log_request)
	veb.run[App, Context](mut app, 8080)
}
```

أعِد `true` للمتابعة إلى المسار، و`false` للتوقف بعد أن يرسل الـ middleware
استجابته هو. `app.use(handler: ..., after: true)` يشغّل الدالة
بعد المسار بدلاً من قبله؛ و`app.route_use('/admin', handler: ...)`
يحصره بمسار. إذا لم يضمّن التطبيق `veb.Middleware[Context]`،
يبلّغ المصرِّف `` unknown method or field: `App.use` ``.

### الملفات الثابتة

ضمّن `veb.StaticHandler` واربط مجلداً:

```v no_run
import veb

struct App {
	veb.StaticHandler
}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Static file server')
}

fn main() {
	mut app := &App{}
	app.mount_static_folder_at('public', '/assets') or {
		eprintln('cannot serve assets: ${err}')
		return
	}
	veb.run[App, Context](mut app, 8080)
}
```

يُقدَّم `public/style.css` حينها عند `/assets/style.css`. و`handle_static('public',
false)` يربط المجلد باسمه (`/public/...`)، وتمرير `true`
يربطه في جذر الموقع. كلاهما يعيد Result لأن المجلد يجب أن
يكون موجوداً وقابلاً للقراءة.

### القوالب

قوالب V تُصرَّف، لا تُفسَّر. `$tmpl` يقرأ الملف وقت التصريف
ويحوّله إلى كود، فالقالب المعطوب خطأ مصرِّف:

```v ignore
struct Page {
	title string
	body  string
}

@['/page']
fn (app App) page(mut ctx Context) veb.Result {
	page := Page{
		title: 'My Page'
		body:  'Welcome to Veb templates!'
	}
	return ctx.html($tmpl('templates/page.html', page))
}
```

```v ignore
<h1>@page.title</h1>
<p>@page.body</p>
```

داخل القالب، `@page.title` يقرأ حقل struct المُمرَّر إلى
`$tmpl`. يجب أن يكون ملف القالب موجوداً عند تصريف البرنامج؛ ولهذا
عُلّم هذا المثال `v ignore` في هذا الكتاب - فالمقتطف لا يملك ملف قالب
خاصاً به. عندما لا تحتاج الصفحة ملف قالب،
`ctx.html('<h1>Hello</h1>')` يكتب HTML مباشرة.

## التعمق أكثر

### حالة التطبيق وحالة الطلب

`App` مشترك بين كل الطلبات، فهو مكان الحالة طويلة العمر. و
مستقبل المعالج يحدد كيف يُوصل إليه: `fn (app App)` يأخذ نسخة من
الـ struct (رخيصة للـ structs الصغيرة)، و`fn (app &App)` يقرأه بالمرجع، و
`fn (mut app App)` يتيح للمعالج تغييره. أما `Context` فلكل طلب: ضع
فيه القيم التي تنتمي لطلب واحد، مثل مستخدم مفكوك أو نموذج
محلَّل.

### مطابقة المسارات

المسارات الأكثر تحديداً تفوز على الأقل تحديداً. مع وجود `/priority/static`
و `/priority/:name` معاً، يذهب `/priority/static` إلى المسار الثابت و
`/priority/other` يذهب إلى مسار المعامل. و`:path...` في النهاية يطابق
بقية URL، بما فيها الشرطة المائلة الأولى:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` يصل بـ `path == '/a/b/c'`. والطلبات التي لا يطابقها أي مسار تحصل على صفحة
404 الخاصة بـ veb؛ و`ctx.not_found()` يرسلها بنفسك من مسار شامل.

### معالجات يمكن أن تفشل

يمكن للمعالج أن يعيد `!veb.Result`. إعادة خطأ ترسل استجابة
خطأ: `500` بنوع محتوى JSON افتراضياً، أو الحالة التي تضبطها بـ
`ctx.res.set_status` إن ضبطتها أولاً، أو الحالة التي يحملها الخطأ
عندما تكون له واحدة - فملف غائب يُقرأ بـ `os.read_file` يجيب `404`.

```v no_run
import os
import veb

struct App {}

struct Context {
	veb.Context
}

@['/read/:path']
fn (app App) read_file(mut ctx Context, path string) !veb.Result {
	content := os.read_file(path)!
	return ctx.text(content)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`!` على `os.read_file(path)` يمرر الفشل إلى veb؛ لا يوجد
بلوك `or` في المعالج.

### `run` مقابل `run_at`

`veb.run[App, Context](mut app, port)` هي الصيغة القصيرة: تستدعي `run_at`
وتتوقف إذا لم يستطع الخادم البدء. أما `veb.run_at` فتأخذ `RunParams` مسمّاة
وتعيد Result، فتستطيع معالجة منفذ مشغول بنفسك:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### الاستجابات بالتفصيل

`veb.Result` struct علامة معتمة: المعالج يملأ `ctx.res` (وهو
`http.Response`)، عادةً عبر `ctx.text()` وأمثالها، ويعيده.

| الاستدعاء | التأثير |
|---|---|
| `ctx.text(s)` | 200، `text/plain`، الجسم `s` |
| `ctx.html(s)` | 200، `text/html`، الجسم `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200، `application/json` |
| `ctx.file(path)` | أرسل ملفاً بنوع محتوى مخمّن |
| `ctx.no_content()` | 204 بلا جسم |
| `ctx.redirect(url, typ: .see_other)` | 303 إلى `url` (أنواع أخرى: `.found`، `.moved_permanently`، `.temporary_redirect`، `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | غيّر حالة الاستجابة |
| `ctx.set_header(.content_type, 'text/csv')` | اضبط ترويسة قياسية |
| `ctx.set_custom_header('X-Id', '7') or {}` | اضبط أي ترويسة |
| `ctx.set_cookie(http.Cookie{ ... })` | أضف ترويسة `Set-Cookie` |
| `ctx.get_cookie('token') or { '' }` | اقرأ كوكي من الطلب |

### التزامن والخادم

`veb.run` يحجب، فأي شيء يجب أن يحدث إلى جانب الخادم يجب أن
يبدأ قبلها - أو في middleware أو معالج. والمعالجات نفسها يمكنها استخدام
أدوات التزامن من الفصل السابق: ابدأ العمل الخلفي بـ
`spawn`، وشارك حالة التطبيق بحذر، وتذكّر أن `App` مشترك عبر
الطلبات بينما `Context` ليس كذلك.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| `Context` لا يضمّن `veb.Context` | خطأ تصريف عن نوع سياق غير مدعوم | ضمّن `veb.Context` |
| تسجيل middleware دون تضمين `veb.Middleware[Context]` | خطأ تصريف: unknown method `App.use` | ضمّن struct الـ middleware |
| بدء الخادم دون `veb.run` | البرنامج يُصرَّف، لا يفعل شيئاً، ويخرج | استدعِ `veb.run[App, Context](mut app, port)` |
| قراءة قيمة استعلام غائبة دون `or` | تحصل على القيمة الصفرية للخريطة (`''`)، لا خطأً | استخدم `ctx.query['q'] or { default }` |
| معامل مسار بنوع خاطئ | `400 Bad Request` وقت التشغيل | استخدم `string`، أو عدداً صحيحاً، أو `bool` |
| افتراض أن ملفاً في بلوك `v` يشغّل خادماً | البلوك سيحجب إلى الأبد | علّم أمثلة الخادم `v no_run` |
| ربط مجلد غير موجود | `mount_static_folder_at` يعيد خطأً | عالج فرع `or` |

## مرجع

سمات المسارات:

| السمة | المعنى |
|---|---|
| `@['/path']` | مسار GET عند `/path` |
| `@['/path'; post]` | POST فقط |
| `@['/path'; get; post]` | الدالتان معاً |
| `@[get]` | سمة دالة فقط، والمسار من اسم الدالة |
| `@['/users/:id']` | معامل مسار يُمرَّر كوسيط |
| `@['/:path...']` | معامل شامل |

أعضاء Context:

| العضو | النوع / الاستخدام |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | `map[string]string` لمعاملات URL |
| `ctx.form` | `map[string]string` لحقول النموذج المفكوكة |
| `ctx.files` | الملفات المرفوعة |
| `ctx.text/html/json/file/no_content` | ابنِ الاستجابة |
| `ctx.redirect` | استجابة إعادة توجيه |
| `ctx.ip()` | عنوان العميل كما يراه الخادم |

Structs التطبيق التي تُضمَّن:

| Struct | يمنح التطبيق |
|---|---|
| `veb.Middleware[Context]` | `use`، `route_use` |
| `veb.StaticHandler` | تقديم الملفات الثابتة |

## تمارين

1. أضف مسار `/hello/:name` يجيب `Hello, <name>!` ومسار `/hello`
   يجيب `Hello, stranger!`.
2. اكتب middleware يعدّ الطلبات في حقل `App` ويعيد
   العدد في ترويسة `X-Request-Count`.
3. قدّم مجلد `public` عند `/assets`، أضف `index.html`، واجعل `/`
   يعيد التوجيه إلى `/assets/index.html`.

## التالي

[الفصل 16: التفاعل مع C](ch16-c-interop.md)
