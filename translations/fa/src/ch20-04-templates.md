# templateها

قالب‌های V کامپایل می‌شوند، نه تفسیر. `$tmpl` فایل را در زمان کامپایل می‌خواند و آن را به کد تبدیل می‌کند، بنابراین قالب شکسته خطای کامپایلر است:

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

داخل قالب، `@page.title` فیلدی از struct پاس‌داده‌شده به `$tmpl` را می‌خواند. فایل قالب باید هنگام کامپایل برنامه وجود داشته باشد؛ به همین دلیل این مثال در این کتاب `v ignore` علامت خورده - قطعه کد فایل قالب خودش را ندارد. وقتی صفحه‌ای به فایل قالب نیاز ندارد، `ctx.html('<h1>Hello</h1>')` HTML را درجا می‌نویسد.
