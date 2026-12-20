# Plantillas

Las plantillas de V se compilan, no se interpretan. `$tmpl` lee el archivo en tiempo de compilación y lo convierte en código, así que una plantilla rota es un error del compilador:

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

Dentro de la plantilla, `@page.title` lee un campo del struct pasado a `$tmpl`. El archivo de plantilla debe existir cuando el programa se compila; por eso este ejemplo está marcado `v ignore` en este libro - el fragmento no tiene un archivo de plantilla propio. Cuando una página no necesita archivo de plantilla, `ctx.html('<h1>Hello</h1>')` escribe el HTML en línea.
