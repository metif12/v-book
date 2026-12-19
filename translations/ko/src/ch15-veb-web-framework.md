# Chapter 15: Veb 웹 프레임워크

`veb`는 표준 라이브러리와 함께 배포되는 V의 웹 프레임워크입니다. 더 이상 vlib의 일부가 아닌 예전 `vweb` 프레임워크를 대체합니다. 라우트 표, 타입 있는 경로 매개변수, JSON 및 HTML 응답, 미들웨어, 정적 파일 서빙, 컴파일 시점 템플릿을 하나의 작은 API로 제공합니다. 앱은 struct이고, 요청은 struct이며, 라우트는 어트리뷰트를 단 메서드입니다. 템플릿까지 포함해 전부 하나의 바이너리로 컴파일됩니다.

이 페이지에서 서버를 시작하는 예제들은 컴파일되지만 실행되지는 않습니다(`v no_run`). 서버는 멈출 때까지 블록하기 때문입니다.


## In this chapter

- [A First App](ch15-01-a-first-app.md)
- [Requests and Responses](ch15-02-requests-and-responses.md)
- [Middleware and Static Files](ch15-03-middleware-and-static-files.md)
- [Templates](ch15-04-templates.md)
- [Dependency Injection](ch15-05-dependency-injection.md)

## 더 깊이 들어가기

### 앱 상태와 요청 상태

`App`은 모든 요청이 공유하므로 오래 사는 상태를 둘 곳입니다. 핸들러 리시버가 어떻게 접근할지 결정합니다: `fn (app App)`은 struct의 복사본을 받고(작은 struct에는 저렴합니다), `fn (app &App)`은 참조로 읽고, `fn (mut app App)`은 핸들러가 바꿀 수 있게 합니다. `Context`는 요청별입니다: 디코딩된 사용자나 파싱된 폼처럼 한 요청에 속하는 값을 거기에 두세요.

### 라우트 매칭

더 구체적인 라우트가 덜 구체적인 것을 이깁니다. `/priority/static`과 `/priority/:name`이 둘 다 정의되어 있으면, `/priority/static`은 정적 라우트로, `/priority/other`는 매개변수 라우트로 갑니다. 끝의 `:path...`는 앞의 슬래시를 포함해 URL의 나머지와 매칭됩니다:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c`는 `path == '/a/b/c'`로 도착합니다. 어떤 라우트도 매칭하지 못한 요청은 veb의 404 페이지를 받습니다; catch-all 라우트에서 `ctx.not_found()`로 직접 보낼 수도 있습니다.

### 실패할 수 있는 핸들러

핸들러는 `!veb.Result`를 반환할 수 있습니다. 에러를 반환하면 에러 응답을 보냅니다: 기본적으로 JSON 콘텐츠 타입을 가진 `500`, 먼저 `ctx.res.set_status`로 설정했다면 그 상태, 그리고 에러가 상태를 실었을 때는 그 상태 - `os.read_file`로 읽은 없는 파일은 `404`로 답합니다.

```v no_run
import os
import veb

struct App {}

struct Context {
	veb.Context
}

@['/read/:path']
fn (app App) read_file(mut ctx Context, path string) !veb.Result {
	content := os.read_file(path)!
	return ctx.text(content)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`os.read_file(path)`의 `!`는 실패를 veb로 전파합니다; 핸들러에는 `or` 블록이 없습니다.

### `run` 대 `run_at`

`veb.run[App, Context](mut app, port)`은 짧은 형태입니다: `run_at`을 호출하고 서버를 시작할 수 없으면 패닉합니다. `veb.run_at`은 이름 있는 `RunParams`를 받고 Result를 반환하므로, 사용 중인 포트를 직접 처리할 수 있습니다:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### 응답 자세히

`veb.Result`는 불투명한 마커 struct입니다: 핸들러가 `ctx.res`(`http.Response`)를 - 보통 `ctx.text()`와 친구들을 통해 - 채우고 그것을 반환합니다.

| 호출 | 효과 |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, 본문 `s` |
| `ctx.html(s)` | 200, `text/html`, 본문 `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | 추측된 콘텐츠 타입으로 파일 전송 |
| `ctx.no_content()` | 본문 없는 204 |
| `ctx.redirect(url, typ: .see_other)` | `url`로 303 (다른 타입: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | 응답의 상태 변경 |
| `ctx.set_header(.content_type, 'text/csv')` | 표준 헤더 설정 |
| `ctx.set_custom_header('X-Id', '7') or {}` | 아무 헤더나 설정 |
| `ctx.set_cookie(http.Cookie{ ... })` | `Set-Cookie` 헤더 추가 |
| `ctx.get_cookie('token') or { '' }` | 요청에서 쿠키 읽기 |

### 동시성과 서버

`veb.run`은 블록하므로, 서버와 나란히 일어나야 하는 것은 그 전에 시작해야 합니다 - 아니면 미들웨어나 핸들러에서. 핸들러 자체도 앞 장의 동시성 도구를 쓸 수 있습니다: `spawn`으로 백그라운드 작업을 시작하고, 앱 상태를 주의해 공유하고, `App`은 요청 간에 공유되지만 `Context`는 그렇지 않다는 것을 기억하세요.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `Context`가 `veb.Context`를 임베드하지 않음 | 지원되지 않는 컨텍스트 타입에 대한 컴파일 에러 | `veb.Context` 임베드 |
| `veb.Middleware[Context]` 없이 미들웨어 등록 | 컴파일 에러: 알 수 없는 메서드 `App.use` | 미들웨어 struct 임베드 |
| `veb.run` 없이 서버 시작 | 프로그램이 컴파일되고, 아무것도 하지 않고 종료 | `veb.run[App, Context](mut app, port)` 호출 |
| `or` 없이 없는 쿼리 값 읽기 | 에러가 아니라 맵의 영값(`''`)을 받음 | `ctx.query['q'] or { default }` 사용 |
| 잘못된 타입의 경로 매개변수 | 런타임에 `400 Bad Request` | `string`, 정수, 또는 `bool` 사용 |
| `v` 블록의 파일이 서버를 실행한다고 가정 | 블록이 영원히 블록할 것 | 서버 예제를 `v no_run`으로 표시 |
| 없는 디렉터리 마운트 | `mount_static_folder_at`이 에러 반환 | `or` 분기 처리 |

## 레퍼런스

라우트 어트리뷰트:

| 어트리뷰트 | 의미 |
|---|---|
| `@['/path']` | `/path`의 GET 라우트 |
| `@['/path'; post]` | POST만 |
| `@['/path'; get; post]` | 두 메서드 모두 |
| `@[get]` | 메서드만 있는 어트리뷰트, 경로는 함수 이름에서 |
| `@['/users/:id']` | 경로 매개변수를 인자로 전달 |
| `@['/:path...']` | catch-all 매개변수 |

Context 멤버:

| 멤버 | 타입 / 용도 |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | URL 매개변수의 `map[string]string` |
| `ctx.form` | 디코딩된 폼 필드의 `map[string]string` |
| `ctx.files` | 업로드된 파일 |
| `ctx.text/html/json/file/no_content` | 응답 작성 |
| `ctx.redirect` | 리다이렉트 응답 |
| `ctx.ip()` | 서버가 보는 클라이언트 주소 |

임베드할 앱 struct:

| Struct | 앱에 주는 것 |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | 정적 파일 서빙 |

## 연습 문제

1. `Hello, <name>!`으로 답하는 `/hello/:name` 라우트와 `Hello, stranger!`로 답하는 `/hello` 라우트를 추가해 보세요.
2. 요청 수를 `App` 필드에 세고 그 수를 `X-Request-Count` 헤더로 반환하는 미들웨어를 작성해 보세요.
3. `public` 폴더를 `/assets`에서 서빙하고, `index.html`을 추가한 뒤, `/`가 `/assets/index.html`로 리다이렉트하게 해 보세요.

## 다음

[Chapter 16: C 인터롭](ch16-c-interop.md)
