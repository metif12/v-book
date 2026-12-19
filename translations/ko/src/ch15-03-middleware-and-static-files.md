# Middleware and Static Files

미들웨어는 모든 라우트 주위에서(또는 선택한 라우트 주위에서) 실행됩니다. 앱에 `veb.Middleware[Context]`를 임베드하고, 컨텍스트를 받아 `bool`을 반환하는 함수를 작성한 뒤 등록하세요:

```v no_run
import veb

struct App {
	veb.Middleware[Context]
}

struct Context {
	veb.Context
}

fn log_request(mut ctx Context) bool {
	println('${ctx.req.method} ${ctx.req.url}')
	return true
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	app.use(handler: log_request)
	veb.run[App, Context](mut app, 8080)
}
```

라우트로 계속 가려면 `true`, 미들웨어가 자체 응답을 보낸 뒤 멈추려면 `false`를 반환하세요. `app.use(handler: ..., after: true)`는 함수를 라우트 전이 아니라 후에 실행합니다; `app.route_use('/admin', handler: ...)`는 그것을 한 라우트로 제한합니다. 앱이 `veb.Middleware[Context]`를 임베드하지 않으면, 컴파일러는 `` unknown method or field: `App.use` ``를 보고합니다.

## 정적 파일

`veb.StaticHandler`를 임베드하고 디렉터리를 마운트하세요:

```v no_run
import veb

struct App {
	veb.StaticHandler
}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Static file server')
}

fn main() {
	mut app := &App{}
	app.mount_static_folder_at('public', '/assets') or {
		eprintln('cannot serve assets: ${err}')
		return
	}
	veb.run[App, Context](mut app, 8080)
}
```

그러면 `public/style.css`가 `/assets/style.css`에서 서빙됩니다. `handle_static('public', false)`는 폴더를 자기 이름 아래(`/public/...`)에 마운트하고, `true`를 넘기면 사이트 루트에 마운트합니다. 디렉터리가 존재하고 읽을 수 있어야 하므로 둘 다 Result를 반환합니다.
