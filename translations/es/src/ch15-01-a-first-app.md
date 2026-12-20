# Una primera app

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

Cuatro piezas componen la app:

- `App` guarda estado que vive durante todo el proceso - un handle de base de datos, un valor de configuración, contadores.
- `Context` se crea para cada petición y debe incrustar `veb.Context`. Contiene la petición, la respuesta, y cualquier cosa que asocies por petición.
- Una ruta es un método sobre `App` con un atributo de ruta. El handler recibe `mut ctx Context` y devuelve un `veb.Result`.
- `veb.run[App, Context](mut app, 8080)` inicia el servidor y bloquea para siempre.

Omitir la incrustación de `veb.Context` es un error de compilación, no de tiempo de ejecución:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## Rutas, parámetros de ruta y query strings

Un segmento de ruta escrito `:name` se convierte en un argumento del handler con el mismo nombre. El argumento puede ser un `string`, un entero o un `bool`; veb convierte el texto de la URL y responde `400 Bad Request` cuando la conversión falla.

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

`/users/42` llama a `user` con `id == 42`; `/users/abc` obtiene un 400. `/search?q=v` lee el valor de la query de `ctx.query`, un `map[string]string`. Una petición a `/search` sin `q` toma la rama `or`.

Un método sin atributo de ruta también se enruta, por su nombre: `fn (app App) auto(...)` responde en `/auto`.
