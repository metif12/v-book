# Templates

Шаблоны V компилируются, а не интерпретируются. `$tmpl` читает файл во время компиляции
и превращает его в код, поэтому сломанный шаблон - ошибка компилятора:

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

Внутри шаблона `@page.title` читает поле структуры, переданной в
`$tmpl`. Файл шаблона должен существовать, когда программа компилируется; поэтому
этот пример помечен `v ignore` в этой книге - у фрагмента нет собственного файла шаблона.
Когда странице не нужен файл шаблона,
`ctx.html('<h1>Hello</h1>')` пишет HTML прямо в коде.
