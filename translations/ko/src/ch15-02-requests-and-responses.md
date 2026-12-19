# Requests and Responses

어트리뷰트는 하나 이상의 메서드를 지정할 수 있습니다. 메서드 어트리뷰트가 없는 라우트는 `GET` 요청에만 응답합니다:

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/login'; get; post]
fn (app App) login(mut ctx Context) veb.Result {
	if ctx.req.method == .get {
		return ctx.html('<form method="post"><input name="user"></form>')
	}
	user := ctx.form['user'] or { 'anonymous' }
	return ctx.redirect('/welcome?user=${user}', typ: .see_other)
}

@['/welcome']
fn (app App) welcome(mut ctx Context) veb.Result {
	ctx.res.set_status(.accepted)
	return ctx.text('welcome')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`POST`, `PUT`, `PATCH`의 경우 디코딩된 폼 필드는 `ctx.form`에, 업로드된 파일은 `ctx.files`에 있습니다. 원시 요청은 `ctx.req`에 있으므로 `ctx.req.method`, `ctx.req.url`, `ctx.req.header`는 항상 쓸 수 있습니다.

## JSON 응답

```v no_run
import veb

struct User {
	id   int
	name string
}

struct App {}

struct Context {
	veb.Context
}

@['/api/users']
fn (app App) users(mut ctx Context) veb.Result {
	users := [
		User{id: 1, name: 'Alice'},
		User{id: 2, name: 'Bob'},
	]
	return ctx.json(users)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`ctx.json(value)`는 V 값을 JSON으로 인코딩하고 `Content-Type: application/json`을 설정합니다. 위 라우트의 응답은 압축형입니다: `[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty`는 들여쓴 변형입니다.
