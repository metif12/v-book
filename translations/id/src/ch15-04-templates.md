# Templates

Template V dikompilasi, bukan diinterpretasi. `$tmpl` membaca file saat kompilasi dan mengubahnya menjadi kode, jadi template yang rusak adalah error kompiler:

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

Di dalam template, `@page.title` membaca field struct yang diberikan ke `$tmpl`. File template harus ada ketika program dikompilasi; itulah sebabnya contoh ini ditandai `v ignore` di buku ini - potongan ini tidak punya file template sendiri. Ketika halaman tidak butuh file template, `ctx.html('<h1>Hello</h1>')` menulis HTML langsung.
