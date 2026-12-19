# الفصل 15: إطار عمل Veb للويب

`veb` هو إطار عمل الويب في V، يأتي مع المكتبة القياسية. يحل محل
إطار `vweb` الأقدم، الذي لم يعد جزءاً من vlib. يمنحك
جدول مسارات، ومعاملات مسار مكتوبة النوع، واستجابات JSON و HTML، وmiddleware، وتقديم
ملفات ثابتة، وقوالب وقت التصريف في واجهة صغيرة واحدة. التطبيق struct، والطلب
struct، والمسار دالة مرتبطة بسمة. كل شيء
يُصرَّف إلى ملف تنفيذي واحد، والقوالب ضمنه.

الأمثلة في هذه الصفحة التي تبدأ خادماً تُصرَّف لكن لا تُشغَّل
(`v no_run`)، لأن الخادم يحجب حتى إيقافه.


## In this chapter

- [A First App](ch15-01-a-first-app.md)
- [Requests and Responses](ch15-02-requests-and-responses.md)
- [Middleware and Static Files](ch15-03-middleware-and-static-files.md)
- [Templates](ch15-04-templates.md)
- [Dependency Injection](ch15-05-dependency-injection.md)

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
