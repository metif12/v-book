# The Web Layer

Veb dibahas di [Bab 15](ch15-veb-web-framework.md); versi singkatnya: struct `Context` yang menyematkan `veb.Context`, struct `App` yang menyimpan state bersama, dan metode yang dianotasi atribut route:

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

`veb.run` memulai server dan tidak pernah kembali, itulah sebabnya blok ini ditandai `v no_run`: `v -check` tetap mengompilasinya, tetapi menjalankannya akan memblokir selamanya.

Argumen context harus `mut` - metode respons menulis melaluinya - dan handler mengembalikan `veb.Result`, yang dihasilkan `ctx.text`, `ctx.json` dan kawan-kawan.
