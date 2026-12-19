# Templates

V şablonları yorumlanmaz, derlenir. `$tmpl` dosyayı derleme zamanında okur ve koda dönüştürür, yani bozuk bir şablon bir derleyici hatasıdır:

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

Şablonun içinde `@page.title`, `$tmpl`'e verilen struct'ın bir alanını okur. Şablon dosyası program derlenirken var olmalıdır; bu kitapta bu örneğin `v ignore` olarak işaretlenmesinin nedeni budur - parçacığın kendi şablon dosyası yoktur. Bir sayfa şablon dosyasına ihtiyaç duymadığında `ctx.html('<h1>Hello</h1>')` HTML'i satır içi yazar.
