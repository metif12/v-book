# Templates

I template di V sono compilati, non interpretati. `$tmpl` legge il file a tempo di
compilazione e lo trasforma in codice, quindi un template rotto è un errore del compilatore:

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

Dentro il template, `@page.title` legge un campo della struct passata a
`$tmpl`. Il file del template deve esistere quando il programma viene compilato; ecco perché
questo esempio è marcato `v ignore` in questo libro - lo snippet non ha un file template
proprio. Quando una pagina non ha bisogno di un file template,
`ctx.html('<h1>Hello</h1>')` scrive l'HTML inline.
