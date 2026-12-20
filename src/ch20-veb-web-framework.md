# Chapter 20: Veb Web Framework

`veb` is V's web framework, shipped with the standard library. It replaces the
older `vweb` framework, which is no longer part of vlib. It gives you a
route table, typed path parameters, JSON and HTML responses, middleware, static
file serving, and compile-time templates in one small API. An app is a struct, a
request is a struct, and a route is a method with an attribute. The whole thing
compiles into a single binary, templates included.

The examples on this page that start a server are compiled but not run
(`v no_run`), because a server blocks until it is stopped.


## In this chapter

- [A First App](ch20-01-a-first-app.md)
- [Requests and Responses](ch20-02-requests-and-responses.md)
- [Middleware and Static Files](ch20-03-middleware-and-static-files.md)
- [Templates](ch20-04-templates.md)
- [Dependency Injection](ch20-05-dependency-injection.md)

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

[Chapter 21: ORM and Databases](ch21-orm.md)
