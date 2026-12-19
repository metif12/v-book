# اولین اپ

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

چهار قطعه برنامه را می‌سازند:

- `App` وضعیتی را نگه می‌دارد که برای کل فرایند زنده است - یک دسته پایگاه داده، یک مقدار پیکربندی، شمارنده‌ها.
- `Context` برای هر درخواست ساخته می‌شود و باید `veb.Context` را تودرتو کند. درخواست، پاسخ و هر چیزی که برای هر درخواست ضمیمه می‌کنید را نگه می‌دارد.
- یک مسیر متدی روی `App` با یک ویژگی مسیر است. مدیریت‌کننده `mut ctx Context` می‌گیرد و یک `veb.Result` برمی‌گرداند.
- `veb.run[App, Context](mut app, 8080)` سرور را شروع می‌کند و تا ابد مسدود می‌ماند.

جا گذاشتن تودرتوسازی `veb.Context` خطای کامپایل است، نه زمان اجرا:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## مسیرها، پارامترهای مسیر و کوئری استرینگ‌ها

بخشی از مسیر که `:name` نوشته شود به آرگومانی هم‌نام در مدیریت‌کننده تبدیل می‌شود. آرگومان می‌تواند `string`، یک عدد صحیح یا `bool` باشد؛ veb متن URL را تبدیل می‌کند و وقتی تبدیل شکست بخورد `400 Bad Request` می‌دهد.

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

`/users/42` تابع `user` را با `id == 42` فراخوانی می‌کند؛ `/users/abc` یک 400 می‌گیرد. `/search?q=v` مقدار کوئری را از `ctx.query`، یک `map[string]string`، می‌خواند. درخواست `/search` بدون `q` شاخه `or` را می‌گیرد.

متدی که ویژگی مسیر ندارد هم مسیریابی می‌شود، با نامش: `fn (app App) auto(...)` در `/auto` پاسخ می‌دهد.
