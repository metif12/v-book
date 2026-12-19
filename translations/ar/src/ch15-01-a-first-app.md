# A First App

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

## المسارات، ومعاملات المسار، وسلاسل الاستعلام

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
