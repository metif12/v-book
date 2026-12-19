# The Web Layer

Veb [Bölüm 15](ch15-veb-web-framework.md) içinde ele alınır; kısa sürümü şudur: `veb.Context` gömen bir `Context` struct'ı, paylaşılan durumu tutan bir `App` struct'ı ve rota nitelikleriyle açıklanmış metotlar:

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

`veb.run` sunucuyu başlatır ve asla dönmez, bu blokların `v no_run` olarak işaretlenmesinin nedeni budur: `v -check` onları yine derler, ama birini çalıştırmak sonsuza kadar bloklardı.

Context argümanı `mut` olmalıdır - yanıt metotları onun üzerinden yazar - ve işleyici `veb.Result` döndürür, `ctx.text`, `ctx.json` ve benzerlerinin ürettiği şey budur.
