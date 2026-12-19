# The Web Layer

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
