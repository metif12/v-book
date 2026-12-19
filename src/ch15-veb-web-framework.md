# Chapter 15: Veb Web Framework

`veb` is V's web framework, shipped with the standard library. It replaces the
older `vweb` framework, which is no longer part of vlib. It gives you a
route table, typed path parameters, JSON and HTML responses, middleware, static
file serving, and compile-time templates in one small API. An app is a struct, a
request is a struct, and a route is a method with an attribute. The whole thing
compiles into a single binary, templates included.

The examples on this page that start a server are compiled but not run
(`v no_run`), because a server blocks until it is stopped.

## The basics

### A first app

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

### Routes, path parameters and query strings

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

### HTTP methods and forms

An attribute can name one or more methods. A route without a method attribute
answers `GET` requests only:

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/login'; get; post]
fn (app App) login(mut ctx Context) veb.Result {
	if ctx.req.method == .get {
		return ctx.html('<form method="post"><input name="user"></form>')
	}
	user := ctx.form['user'] or { 'anonymous' }
	return ctx.redirect('/welcome?user=${user}', typ: .see_other)
}

@['/welcome']
fn (app App) welcome(mut ctx Context) veb.Result {
	ctx.res.set_status(.accepted)
	return ctx.text('welcome')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

For `POST`, `PUT` and `PATCH`, decoded form fields are in `ctx.form` and uploaded
files are in `ctx.files`. The raw request is on `ctx.req`, so `ctx.req.method`,
`ctx.req.url` and `ctx.req.header` are always available.

### JSON responses

```v no_run
import veb

struct User {
	id   int
	name string
}

struct App {}

struct Context {
	veb.Context
}

@['/api/users']
fn (app App) users(mut ctx Context) veb.Result {
	users := [
		User{id: 1, name: 'Alice'},
		User{id: 2, name: 'Bob'},
	]
	return ctx.json(users)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`ctx.json(value)` encodes a V value as JSON and sets
`Content-Type: application/json`. The response for the route above is compact:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` is the
indented variant.

### Middleware

Middleware runs around every route (or around selected routes). Embed
`veb.Middleware[Context]` in the app, write a function that takes your context
and returns `bool`, and register it:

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

Return `true` to continue to the route, `false` to stop after the middleware has
sent its own response. `app.use(handler: ..., after: true)` runs the function
after the route instead of before it; `app.route_use('/admin', handler: ...)`
limits it to a route. If the app does not embed `veb.Middleware[Context]`, the
compiler reports `` unknown method or field: `App.use` ``.

### Static files

Embed `veb.StaticHandler` and mount a directory:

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

`public/style.css` is then served at `/assets/style.css`. `handle_static('public',
false)` mounts the folder under its own name (`/public/...`), and passing `true`
mounts it at the site root. Both return a Result because the directory has to
exist and be readable.

### Templates

V templates are compiled, not interpreted. `$tmpl` reads the file at compile
time and turns it into code, so a broken template is a compiler error:

```v ignore
struct Page {
	title string
	body  string
}

@['/page']
fn (app App) page(mut ctx Context) veb.Result {
	page := Page{
		title: 'My Page'
		body:  'Welcome to Veb templates!'
	}
	return ctx.html($tmpl('templates/page.html', page))
}
```

```v ignore
<h1>@page.title</h1>
<p>@page.body</p>
```

Inside the template, `@page.title` reads a field of the struct passed to
`$tmpl`. The template file must exist when the program is compiled; that is why
this example is marked `v ignore` in this book - the snippet has no template
file of its own. When a page needs no template file,
`ctx.html('<h1>Hello</h1>')` writes the HTML inline.

### Dependency injection

The `di` module is a small service container: register types, and fields tagged `@[inject]` are wired when a service is resolved.

```v
import di

struct Logger {
	prefix string = 'app'
}

struct UserService {
	logger &Logger @[inject]
}

fn main() {
	mut c := di.new_container()
	c.register[Logger](.singleton)!
	c.register[UserService](.singleton)!
	svc := c.resolve[UserService]()!
	println(svc.logger.prefix) // app
	c.dispose()!
}
```

Lifetimes are `.singleton` (one instance per container), `.transient` (a new one on every resolve) and `.request` (one per scope, which a web request uses). `@[inject: 'token']` resolves a named registration, and a `?&T` field tolerates a missing provider.

## Going deeper

### App state and request state

`App` is shared by every request, so it is the place for long-lived state. The
handler receiver decides how it is accessed: `fn (app App)` gets a copy of the
struct (cheap for small structs), `fn (app &App)` reads it by reference, and
`fn (mut app App)` lets the handler change it. `Context` is per request: put
values there that belong to one request, such as a decoded user or a parsed
form.

### Route matching

More specific routes win over less specific ones. With both `/priority/static`
and `/priority/:name` defined, `/priority/static` goes to the static route and
`/priority/other` goes to the parameter route. A trailing `:path...` matches the
rest of the URL, leading slash included:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` arrives as `path == '/a/b/c'`. Requests that no route matches get veb's
404 page; `ctx.not_found()` sends it yourself from a catch-all route.

### Handlers that can fail

A handler may return `!veb.Result`. Returning an error sends an error
response: `500` with a JSON content type by default, the status you set with
`ctx.res.set_status` if you set one first, and a status carried by the error
when it has one - a missing file read with `os.read_file` answers `404`.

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

The `!` on `os.read_file(path)` propagates the failure to veb; there is no
`or` block in the handler.

### `run` versus `run_at`

`veb.run[App, Context](mut app, port)` is the short form: it calls `run_at` and
panics if the server cannot start. `veb.run_at` takes named `RunParams` and
returns a Result, so you can handle a busy port yourself:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### Responses in detail

A `veb.Result` is an opaque marker struct: the handler fills in `ctx.res` (an
`http.Response`), usually through `ctx.text()` and friends, and returns it.

| Call | Effect |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, body `s` |
| `ctx.html(s)` | 200, `text/html`, body `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | Send a file with a guessed content type |
| `ctx.no_content()` | 204 with no body |
| `ctx.redirect(url, typ: .see_other)` | 303 to `url` (other types: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | Change the status of the response |
| `ctx.set_header(.content_type, 'text/csv')` | Set a standard header |
| `ctx.set_custom_header('X-Id', '7') or {}` | Set any header |
| `ctx.set_cookie(http.Cookie{ ... })` | Add a `Set-Cookie` header |
| `ctx.get_cookie('token') or { '' }` | Read a cookie from the request |

### Concurrency and the server

`veb.run` blocks, so anything that must happen alongside the server has to be
started before it - or in a middleware or handler. Handlers themselves can use
the concurrency tools from the previous chapter: start background work with
`spawn`, share app state with care, and remember that `App` is shared across
requests while `Context` is not.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `Context` does not embed `veb.Context` | Compile error about an unsupported context type | Embed `veb.Context` |
| Registering middleware without embedding `veb.Middleware[Context]` | Compile error: unknown method `App.use` | Embed the middleware struct |
| Starting the server without `veb.run` | The program compiles, does nothing, exits | Call `veb.run[App, Context](mut app, port)` |
| Reading a missing query value without `or` | You get the map's zero value (`''`), not an error | Use `ctx.query['q'] or { default }` |
| Path parameter of the wrong type | `400 Bad Request` at runtime | Use `string`, an integer, or `bool` |
| Assuming a file in a `v` block runs a server | The block would block forever | Mark server examples `v no_run` |
| Mounting a directory that does not exist | `mount_static_folder_at` returns an error | Handle the `or` branch |

## Reference

Route attributes:

| Attribute | Meaning |
|---|---|
| `@['/path']` | GET route at `/path` |
| `@['/path'; post]` | POST only |
| `@['/path'; get; post]` | Both methods |
| `@[get]` | Method-only attribute, path from the function name |
| `@['/users/:id']` | Path parameter passed as an argument |
| `@['/:path...']` | Catch-all parameter |

Context members:

| Member | Type / use |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | `map[string]string` of URL parameters |
| `ctx.form` | `map[string]string` of decoded form fields |
| `ctx.files` | Uploaded files |
| `ctx.text/html/json/file/no_content` | Build the response |
| `ctx.redirect` | Redirect response |
| `ctx.ip()` | Client address as seen by the server |

App structs to embed:

| Struct | Gives the app |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | Static file serving |

## Exercises

1. Add a `/hello/:name` route that answers `Hello, <name>!` and a `/hello`
   route that answers `Hello, stranger!`.
2. Write a middleware that counts requests in an `App` field and returns the
   count in an `X-Request-Count` header.
3. Serve a folder `public` at `/assets`, add an `index.html`, and make `/`
   redirect to `/assets/index.html`.

## Next

[Chapter 16: C Interop](ch16-c-interop.md)
