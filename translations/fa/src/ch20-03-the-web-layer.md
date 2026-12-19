# لایهٔ وب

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
