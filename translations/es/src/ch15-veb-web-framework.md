# Capítulo 15: Framework Web Veb

`veb` es el framework web de V, incluido con la biblioteca estándar. Reemplaza al framework `vweb` más antiguo, que ya no forma parte de vlib. Te da una tabla de rutas, parámetros de ruta tipados, respuestas JSON y HTML, middleware, servicio de archivos estáticos y plantillas en tiempo de compilación en una API pequeña. Una app es un struct, una petición es un struct, y una ruta es un método con un atributo. Todo se compila en un solo binario, plantillas incluidas.

Los ejemplos de esta página que inician un servidor se compilan pero no se ejecutan (`v no_run`), porque un servidor bloquea hasta que se detiene.

## Lo básico

### Una primera app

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

### Rutas, parámetros de ruta y query strings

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

### Métodos HTTP y formularios

Un atributo puede nombrar uno o varios métodos. Una ruta sin atributo de método responde solo a peticiones `GET`:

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

Para `POST`, `PUT` y `PATCH`, los campos de formulario decodificados están en `ctx.form` y los archivos subidos en `ctx.files`. La petición cruda está en `ctx.req`, así que `ctx.req.method`, `ctx.req.url` y `ctx.req.header` siempre están disponibles.

### Respuestas JSON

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

`ctx.json(value)` codifica un valor V como JSON y establece `Content-Type: application/json`. La respuesta de la ruta de arriba es compacta: `[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` es la variante indentada.

### Middleware

El middleware se ejecuta alrededor de cada ruta (o de rutas seleccionadas). Incrusta `veb.Middleware[Context]` en la app, escribe una función que reciba tu contexto y devuelva `bool`, y regístrala:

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

Devuelve `true` para continuar a la ruta, `false` para detenerse después de que el middleware haya enviado su propia respuesta. `app.use(handler: ..., after: true)` ejecuta la función después de la ruta en lugar de antes; `app.route_use('/admin', handler: ...)` la limita a una ruta. Si la app no incrusta `veb.Middleware[Context]`, el compilador informa `` unknown method or field: `App.use` ``.

### Archivos estáticos

Incrusta `veb.StaticHandler` y monta un directorio:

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

`public/style.css` se sirve entonces en `/assets/style.css`. `handle_static('public', false)` monta la carpeta bajo su propio nombre (`/public/...`), y pasar `true` la monta en la raíz del sitio. Ambos devuelven un Result porque el directorio tiene que existir y ser legible.

### Plantillas

Las plantillas de V se compilan, no se interpretan. `$tmpl` lee el archivo en tiempo de compilación y lo convierte en código, así que una plantilla rota es un error del compilador:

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

Dentro de la plantilla, `@page.title` lee un campo del struct pasado a `$tmpl`. El archivo de plantilla debe existir cuando el programa se compila; por eso este ejemplo está marcado `v ignore` en este libro - el fragmento no tiene un archivo de plantilla propio. Cuando una página no necesita archivo de plantilla, `ctx.html('<h1>Hello</h1>')` escribe el HTML en línea.

## Profundizando

### Estado de la app y estado de la petición

`App` se comparte en cada petición, así que es el lugar para estado de larga vida. El receptor del handler decide cómo se accede: `fn (app App)` recibe una copia del struct (barato para structs pequeños), `fn (app &App)` lo lee por referencia, y `fn (mut app App)` deja que el handler lo cambie. `Context` es por petición: pon ahí los valores que pertenecen a una petición, como un usuario decodificado o un formulario parseado.

### Coincidencia de rutas

Las rutas más específicas ganan sobre las menos específicas. Con `/priority/static` y `/priority/:name` definidas, `/priority/static` va a la ruta estática y `/priority/other` va a la ruta con parámetro. Un `:path...` final coincide con el resto de la URL, incluida la barra inicial:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` llega como `path == '/a/b/c'`. Las peticiones que ninguna ruta coincide reciben la página 404 de veb; `ctx.not_found()` la envía tú mismo desde una ruta catch-all.

### Handlers que pueden fallar

Un handler puede devolver `!veb.Result`. Devolver un error envía una respuesta de error: `500` con tipo de contenido JSON por defecto, el estado que fijes con `ctx.res.set_status` si fijas uno antes, y un estado llevado por el error cuando lo tiene - un archivo ausente leído con `os.read_file` responde `404`.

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

El `!` en `os.read_file(path)` propaga el fallo a veb; no hay bloque `or` en el handler.

### `run` versus `run_at`

`veb.run[App, Context](mut app, port)` es la forma corta: llama `run_at` y entra en pánico si el servidor no puede iniciarse. `veb.run_at` toma `RunParams` con nombre y devuelve un Result, así que puedes manejar tú un puerto ocupado:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### Respuestas en detalle

Un `veb.Result` es un struct marcador opaco: el handler rellena `ctx.res` (un `http.Response`), normalmente a través de `ctx.text()` y compañía, y lo devuelve.

| Llamada | Efecto |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, cuerpo `s` |
| `ctx.html(s)` | 200, `text/html`, cuerpo `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | Envía un archivo con un tipo de contenido adivinado |
| `ctx.no_content()` | 204 sin cuerpo |
| `ctx.redirect(url, typ: .see_other)` | 303 a `url` (otros tipos: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | Cambia el estado de la respuesta |
| `ctx.set_header(.content_type, 'text/csv')` | Asigna una cabecera estándar |
| `ctx.set_custom_header('X-Id', '7') or {}` | Asigna cualquier cabecera |
| `ctx.set_cookie(http.Cookie{ ... })` | Añade una cabecera `Set-Cookie` |
| `ctx.get_cookie('token') or { '' }` | Lee una cookie de la petición |

### Concurrencia y el servidor

`veb.run` bloquea, así que cualquier cosa que deba ocurrir junto al servidor tiene que iniciarse antes que él - o en un middleware o handler. Los handlers mismos pueden usar las herramientas de concurrencia del capítulo anterior: inicia trabajo en segundo plano con `spawn`, comparte estado de app con cuidado, y recuerda que `App` se comparte entre peticiones mientras `Context` no.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `Context` no incrusta `veb.Context` | Error de compilación sobre un tipo de contexto no soportado | Incrusta `veb.Context` |
| Registrar middleware sin incrustar `veb.Middleware[Context]` | Error de compilación: método desconocido `App.use` | Incrusta el struct de middleware |
| Iniciar el servidor sin `veb.run` | El programa compila, no hace nada, sale | Llama `veb.run[App, Context](mut app, port)` |
| Leer un valor de query ausente sin `or` | Obtienes el valor cero del map (`''`), no un error | Usa `ctx.query['q'] or { default }` |
| Parámetro de ruta de tipo incorrecto | `400 Bad Request` en tiempo de ejecución | Usa `string`, un entero, o `bool` |
| Asumir que un archivo en un bloque `v` ejecuta un servidor | El bloque bloquearía para siempre | Marca los ejemplos de servidor como `v no_run` |
| Montar un directorio que no existe | `mount_static_folder_at` devuelve un error | Maneja la rama `or` |

## Referencia

Atributos de ruta:

| Atributo | Significado |
|---|---|
| `@['/path']` | Ruta GET en `/path` |
| `@['/path'; post]` | Solo POST |
| `@['/path'; get; post]` | Ambos métodos |
| `@[get]` | Atributo solo de método, ruta desde el nombre de la función |
| `@['/users/:id']` | Parámetro de ruta pasado como argumento |
| `@['/:path...']` | Parámetro catch-all |

Miembros de Context:

| Miembro | Tipo / uso |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | `map[string]string` de parámetros de URL |
| `ctx.form` | `map[string]string` de campos de formulario decodificados |
| `ctx.files` | Archivos subidos |
| `ctx.text/html/json/file/no_content` | Construir la respuesta |
| `ctx.redirect` | Respuesta de redirección |
| `ctx.ip()` | Dirección del cliente tal como la ve el servidor |

Structs de app a incrustar:

| Struct | Le da a la app |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | Servicio de archivos estáticos |

## Ejercicios

1. Añade una ruta `/hello/:name` que responda `Hello, <name>!` y una ruta `/hello` que responda `Hello, stranger!`.
2. Escribe un middleware que cuente peticiones en un campo de `App` y devuelva el conteo en una cabecera `X-Request-Count`.
3. Sirve una carpeta `public` en `/assets`, añade un `index.html`, y haz que `/` redirija a `/assets/index.html`.

## Siguiente

[Capítulo 16: Interoperabilidad con C](ch16-c-interop.md)
