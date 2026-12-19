# Templates

Vのテンプレートは解釈されるのではなくコンパイルされます。`$tmpl`はコンパイル時にファイルを読み、それをコードに変えるので、壊れたテンプレートはコンパイラのエラーです：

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

テンプレートの中では、`@page.title`は`$tmpl`に渡されたstructのフィールドを読みます。テンプレートファイルはプログラムのコンパイル時に存在しなければなりません。この本でこの例が`v ignore`で印されているのはそのためです - このスニペットには独自のテンプレートファイルがありません。ページがテンプレートファイルを必要としないときは、`ctx.html('<h1>Hello</h1>')`がHTMLをインラインで書きます。
