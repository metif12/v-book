# Templates

V ٹیمپلیٹس کمپائل ہوتے ہیں، تفسیر نہیں ہوتے۔ `$tmpl` کمپائل
ٹائم پر فائل پڑھ کر اسے کوڈ میں بدل دیتا ہے، اس لیے ٹوٹا ٹیمپلیٹ کمپائلر کی خرابی ہے:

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

ٹیمپلیٹ کے اندر `@page.title`، `$tmpl` کو دیے گئے struct کی فیلڈ پڑھتا ہے۔ پروگرام کمپائل ہوتے وقت ٹیمپلیٹ فائل موجود ہونی چاہیے؛ اسی لیے
اس کتاب میں یہ مثال `v ignore` نشان زد ہے - اس اسنیپٹ کی اپنی کوئی ٹیمپلیٹ
فائل نہیں۔ جب صفحے کو ٹیمپلیٹ فائل درکار نہ ہو،
`ctx.html('<h1>Hello</h1>')` HTML اِن لائن لکھ دیتا ہے۔
