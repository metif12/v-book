# Templates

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
