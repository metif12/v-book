# Putting Them Together

`App`이 데이터베이스 핸들을 소유하므로 모든 핸들러가 그것을 쓸 수 있습니다:

```v no_run
import veb
import db.sqlite

pub struct Context {
	veb.Context
}

pub struct App {
mut:
	db sqlite.DB
}

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

@['/hello/:name']
fn (mut app App) hello(mut ctx Context, name string) veb.Result {
	return ctx.text('Hello, ${name}!')
}

@['/users']
fn (mut app App) users(mut ctx Context) veb.Result {
	users := sql app.db {
		select from User
	} or { []User{} }
	return ctx.json(users)
}

@['/users'; post]
fn (mut app App) create_user(mut ctx Context) veb.Result {
	name := ctx.form['name']
	if name == '' {
		return ctx.request_error('name is required')
	}
	user := User{ name: name }
	sql app.db {
		insert user into User
	} or { return ctx.server_error(err.msg()) }
	return ctx.redirect('/users', typ: .see_other)
}

fn main() {
	mut app := &App{
		db: sqlite.connect('app.db')!
	}
	sql app.db {
		create table User
	} or { panic(err) }
	veb.run[App, Context](mut app, 8080)
}
```

조각들을 순서대로 읽어 보세요:

- `db: sqlite.connect('app.db')!`는 파일을 열고, 필요하면 만듭니다. `main`에서는 에러가 치명적이므로 `!`가 허용됩니다; 핸들러 안에서는 아닙니다.
- `create table User`는 시작 시 한 번 실행됩니다; 이미 있는 데이터베이스에 다시 실행해도 안전하므로, 재시작에 새 파일이 필요 없습니다. 실제 앱은 여기서 마이그레이션 단계로 자라지만, 이 프로젝트에는 충분합니다.
- 경로 매개변수는 평범한 함수 인자로 도착합니다: `:name`이 `name string`이 됩니다.
- `ctx.form['name']`은 POST 본문 필드를 읽습니다. 빈 값은 데이터베이스 행 대신 `ctx.request_error`의 400 응답을 받습니다.
- `ctx.redirect('/users', typ: .see_other)`는 303으로 답하므로, 브라우저가 POST를 목록의 GET으로 바꿉니다.

서버가 실행 중일 때 라우트는 이렇게 답합니다:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
