# Templates

V 模板是编译的，不是解释的。`$tmpl` 在编译期读取文件
并把它变成代码，所以损坏的模板是编译器错误：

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

在模板内部，`@page.title` 读取传给 `$tmpl` 的结构体的字段。
模板文件必须在程序编译时存在；这就是为什么本书中
这个示例被标记为 `v ignore`——该片段没有自己的模板
文件。当页面不需要模板文件时，
`ctx.html('<h1>Hello</h1>')` 直接写入 HTML。
