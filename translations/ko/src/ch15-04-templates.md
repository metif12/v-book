# Templates

V 템플릿은 해석되는 것이 아니라 컴파일됩니다. `$tmpl`은 컴파일 시점에 파일을 읽어 코드로 바꾸므로, 깨진 템플릿은 컴파일러 에러입니다:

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

템플릿 안에서 `@page.title`은 `$tmpl`에 넘긴 struct의 필드를 읽습니다. 템플릿 파일은 프로그램이 컴파일될 때 존재해야 하며, 그래서 이 예제는 이 책에서 `v ignore`로 표시되어 있습니다 - 이 조각에는 자체 템플릿 파일이 없기 때문입니다. 페이지에 템플릿 파일이 필요 없을 때는 `ctx.html('<h1>Hello</h1>')`이 HTML을 인라인으로 씁니다.
