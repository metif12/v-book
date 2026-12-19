# The Web Layer

Vebは[第15章](ch15-veb-web-framework.md)で扱っています。短く言えば、`veb.Context`を埋め込む`Context` struct、共有状態を持つ`App` struct、そしてルート属性で注釈したメソッドです：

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

`veb.run`はサーバーを開始して決して戻らないので、これらのブロックは`v no_run`で印されています：`v -check`はまだコンパイルしますが、実行すると永遠にブロックします。

contextの引数は`mut`でなければなりません - レスポンスのメソッドはそれを通して書きます - そしてハンドラは`veb.Result`を返します。`ctx.text`、`ctx.json`などが生成するのがそれです。
