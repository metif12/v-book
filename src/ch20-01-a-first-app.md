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

Four pieces make the app:

- `App` holds state that lives for the whole process - a database handle, a
  configuration value, counters.
- `Context` is created for every request and must embed `veb.Context`. It holds
  the request, the response, and anything you attach per request.
- A route is a method on `App` with a path attribute. The handler receives
  `mut ctx Context` and returns a `veb.Result`.
- `veb.run[App, Context](mut app, 8080)` starts the server and blocks forever.

Leaving out the `veb.Context` embed is a compile error, not a runtime one:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## Routes, path parameters and query strings

A path segment written `:name` becomes a handler argument with the same name.
The argument can be a `string`, an integer, or a `bool`; veb converts the text
from the URL and answers `400 Bad Request` when the conversion fails.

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

`/users/42` calls `user` with `id == 42`; `/users/abc` gets a 400. `/search?q=v`
reads the query value from `ctx.query`, a `map[string]string`. A request for
`/search` without `q` takes the `or` branch.

A method with no path attribute is still routed, by its name: `fn (app App)
auto(...)` answers at `/auto`.
