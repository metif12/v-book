# Templates

Templates V são compilados, não interpretados. `$tmpl` lê o arquivo em tempo de
compilação e o transforma em código, então um template quebrado é um erro de compilador:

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

Dentro do template, `@page.title` lê um campo da struct passada para
`$tmpl`. O arquivo de template precisa existir quando o programa é compilado; é por isso
que este exemplo é marcado `v ignore` neste livro - o trecho não tem arquivo de template
próprio. Quando uma página não precisa de arquivo de template,
`ctx.html('<h1>Hello</h1>')` escreve o HTML inline.
