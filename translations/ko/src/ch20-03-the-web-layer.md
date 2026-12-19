# The Web Layer

Veb는 [Chapter 15](ch15-veb-web-framework.md)에서 다룹니다; 짧게 말하면 `veb.Context`를 임베드한 `Context` struct, 공유 상태를 담은 `App` struct, 그리고 라우트 어트리뷰트가 달린 메서드입니다:

```v no_run
import veb

struct Context {
	veb.Context
}

struct App {}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`veb.run`은 서버를 시작하고 절대 반환하지 않으므로, 이 블록들은 `v no_run`으로 표시했습니다: `v -check`는 여전히 컴파일하지만, 실행하면 영원히 블록할 것입니다.

컨텍스트 인자는 `mut`이어야 하고 - 응답 메서드가 그것을 통해 씁니다 - 핸들러는 `veb.Result`를 반환하며, `ctx.text`, `ctx.json` 등이 만드는 것이 그것입니다.
