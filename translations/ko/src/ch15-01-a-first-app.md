# A First App

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

네 조각이 앱을 만듭니다:

- `App`은 프로세스 내내 사는 상태를 담습니다 - 데이터베이스 핸들, 설정 값, 카운터.
- `Context`는 요청마다 만들어지고 `veb.Context`를 임베드해야 합니다. 요청, 응답, 그리고 요청마다 붙이고 싶은 것을 담습니다.
- 라우트는 경로 어트리뷰트가 붙은 `App`의 메서드입니다. 핸들러는 `mut ctx Context`를 받고 `veb.Result`를 반환합니다.
- `veb.run[App, Context](mut app, 8080)`이 서버를 시작하고 영원히 블록합니다.

`veb.Context` 임베드를 빼면 런타임이 아니라 컴파일 에러입니다:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## 라우트, 경로 매개변수, 쿼리 문자열

`:name`으로 쓰인 경로 조각은 같은 이름의 핸들러 인자가 됩니다. 인자는 `string`, 정수, 또는 `bool`일 수 있으며, veb가 URL의 텍스트를 변환하고 변환에 실패하면 `400 Bad Request`로 답합니다.

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/users/:id']
fn (app App) user(mut ctx Context, id int) veb.Result {
	return ctx.text('User ${id}')
}

@['/search']
fn (app App) search(mut ctx Context) veb.Result {
	q := ctx.query['q'] or { '(none)' }
	return ctx.text('Search: ${q}')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`/users/42`는 `id == 42`로 `user`를 호출하고, `/users/abc`는 400을 받습니다. `/search?q=v`는 `map[string]string`인 `ctx.query`에서 쿼리 값을 읽습니다. `q` 없는 `/search` 요청은 `or` 분기를 탑니다.

경로 어트리뷰트가 없는 메서드도 이름으로 라우팅됩니다: `fn (app App) auto(...)`는 `/auto`에서 응답합니다.
