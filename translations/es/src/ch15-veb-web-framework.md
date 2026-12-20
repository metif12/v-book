# Capítulo 15: Framework Web Veb

`veb` es el framework web de V, incluido con la biblioteca estándar. Reemplaza al framework `vweb` más antiguo, que ya no forma parte de vlib. Te da una tabla de rutas, parámetros de ruta tipados, respuestas JSON y HTML, middleware, servicio de archivos estáticos y plantillas en tiempo de compilación en una API pequeña. Una app es un struct, una petición es un struct, y una ruta es un método con un atributo. Todo se compila en un solo binario, plantillas incluidas.

Los ejemplos de esta página que inician un servidor se compilan pero no se ejecutan (`v no_run`), porque un servidor bloquea hasta que se detiene.


## En este capítulo

- [Una primera app](ch15-01-a-first-app.md)
- [Peticiones y respuestas](ch15-02-requests-and-responses.md)
- [Middleware y archivos estáticos](ch15-03-middleware-and-static-files.md)
- [Plantillas](ch15-04-templates.md)
- [Inyección de dependencias](ch15-05-dependency-injection.md)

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
