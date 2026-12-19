# The Web Layer

Veb আছে [অধ্যায় 15](ch15-veb-web-framework.md)-এ; সংক্ষেপে `veb.Context` এমবেড করা `Context` struct, ভাগ করা অবস্থা ধরে রাখা `App` struct, আর রাউট attribute সহ মেথড:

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

`veb.run` সার্ভার শুরু করে আর কখনো ফেরত আসে না, এজন্যই এই ব্লকগুলো `v no_run` চিহ্নিত: `v -check` তবুও কম্পাইল করে, কিন্তু চালালে চিরকাল ব্লক করত।

context আর্গুমেন্ট `mut` হতে হবে - রেসপন্স মেথডগুলো এর মধ্য দিয়ে লেখে - আর হ্যান্ডলার `veb.Result` ফেরত দেয়, যা `ctx.text`, `ctx.json` আর বন্ধুরা উৎপন্ন করে।
