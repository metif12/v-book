# Templates

V-Templates werden kompiliert, nicht interpretiert. `$tmpl` liest die Datei zur Kompilierzeit und macht Code daraus, ein kaputtes Template ist also ein Compilerfehler:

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

Innerhalb des Templates liest `@page.title` ein Feld des Structs, das an `$tmpl` übergeben wurde. Die Templatedatei muss beim Kompilieren des Programms existieren; deshalb ist dieses Beispiel in diesem Buch als `v ignore` markiert - der Ausschnitt hat keine eigene Templatedatei. Wenn eine Seite keine Templatedatei braucht, schreibt `ctx.html('<h1>Hello</h1>')` das HTML inline.
