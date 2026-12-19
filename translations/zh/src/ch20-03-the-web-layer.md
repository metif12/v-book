# The Web Layer

Veb 在[第 15 章](ch15-veb-web-framework.md)中讲过；简短版本是：
一个内嵌 `veb.Context` 的 `Context` 结构体、一个持有共享
状态的 `App` 结构体，以及带路由属性注解的方法：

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

`veb.run` 启动服务器且永不返回，这就是这些块被
标记为 `v no_run` 的原因：`v -check` 仍会编译它们，但运行其中一个会
永远阻塞。

上下文参数必须是 `mut`——响应方法通过它写入——
处理函数返回 `veb.Result`，也就是 `ctx.text`、`ctx.json`
之类产生的东西。
