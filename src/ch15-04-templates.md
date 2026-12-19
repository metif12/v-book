# Templates

V templates are compiled, not interpreted. `$tmpl` reads the file at compile
time and turns it into code, so a broken template is a compiler error:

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

Inside the template, `@page.title` reads a field of the struct passed to
`$tmpl`. The template file must exist when the program is compiled; that is why
this example is marked `v ignore` in this book - the snippet has no template
file of its own. When a page needs no template file,
`ctx.html('<h1>Hello</h1>')` writes the HTML inline.
