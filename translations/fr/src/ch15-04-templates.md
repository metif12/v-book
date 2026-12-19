# Templates

Les templates V sont compilés, pas interprétés. `$tmpl` lit le fichier à la compilation et le transforme en code, donc un template cassé est une erreur de compilation :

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

Dans le template, `@page.title` lit un champ de la struct passée à `$tmpl`. Le fichier template doit exister quand le programme est compilé ; c'est pourquoi cet exemple est marqué `v ignore` dans ce livre - l'extrait n'a pas de fichier template à lui. Quand une page n'a pas besoin de fichier template, `ctx.html('<h1>Hello</h1>')` écrit le HTML en ligne.
