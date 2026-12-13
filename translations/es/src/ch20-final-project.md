# Capítulo 20: Proyecto Final: Aplicación Web

Este capítulo construye una pequeña aplicación web de principio a fin: un directorio de usuarios servido por [Veb](ch15-veb-web-framework.md), respaldado por SQLite. Es el proyecto donde el enrutamiento, JSON, formularios, una base de datos y el manejo de errores se encuentran en un solo programa - y donde los hábitos del resto del libro deciden qué tan agradable es el resultado.

La app tiene cuatro rutas:

- `GET /` - una página de bienvenida
- `GET /hello/:name` - un parámetro de ruta
- `GET /users` - la lista de usuarios como JSON
- `POST /users` - crea un usuario desde un campo de formulario

La base de datos es un solo archivo, `app.db`, creado en la primera ejecución.

## Configuración del proyecto

```bash
mkdir myapp
cd myapp
v init
```

Tanto `veb` como `db.sqlite` vienen con V, así que no hay nada que instalar. Conserva el `v.mod` generado y reemplaza `main.v`.

## La capa de base de datos

El ORM de V convierte structs en tablas. `@[primary; sql: serial]` hace que `id` sea una clave primaria autoincremental:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Un programa completo que crea la tabla, inserta, selecciona, actualiza y elimina - `:memory:` lo mantiene fuera del sistema de archivos:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

fn main() {
	mut db := sqlite.connect(':memory:')!
	sql db {
		create table User
	}!
	alice := User{ name: 'Alice', email: 'alice@example.com' }
	bob := User{ name: 'Bob', email: 'bob@example.com' }
	sql db {
		insert alice into User
	}!
	sql db {
		insert bob into User
	}!

	for u in sql db {
		select from User
	}! {
		println('${u.id} ${u.name} ${u.email}')
	}

	sql db {
		update User set name = 'Alicia' where id == 1
	}!
	one := sql db {
		select from User where id == 1
	}!
	println(one[0].name)

	sql db {
		delete from User where id == 2
	}!
	println(db.q_int('select count(*) from User')!)
}
```
```output
1 Alice alice@example.com
2 Bob bob@example.com
Alicia
1
```

Tres reglas para grabar a fuego:

- La expresión `sql db { ... }` devuelve un resultado; `!` propaga el error, `or { ... }` lo maneja.
- `insert` recibe una variable, no un literal de struct. Asigna primero.
- `db.q_int('select ...')` llega a la escapatoria de SQL crudo cuando el ORM no basta. También devuelve un resultado.

## La capa web

Veb se cubre en el [Capítulo 15](ch15-veb-web-framework.md); la versión corta es un struct `Context` que incrusta `veb.Context`, un struct `App` que guarda estado compartido, y métodos anotados con atributos de ruta:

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

`veb.run` inicia el servidor y nunca retorna, por eso estos bloques están marcados `v no_run`: `v -check` igual los compila, pero ejecutar uno bloquearía para siempre.

El argumento de contexto debe ser `mut` - los métodos de respuesta escriben a través de él - y el handler devuelve `veb.Result`, que es lo que producen `ctx.text`, `ctx.json` y compañía.

## Juntando las piezas

El `App` posee el handle de base de datos, así que cada handler puede usarlo:

```v no_run
import veb
import db.sqlite

pub struct Context {
	veb.Context
}

pub struct App {
mut:
	db sqlite.DB
}

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

@['/hello/:name']
fn (mut app App) hello(mut ctx Context, name string) veb.Result {
	return ctx.text('Hello, ${name}!')
}

@['/users']
fn (mut app App) users(mut ctx Context) veb.Result {
	users := sql app.db {
		select from User
	} or { []User{} }
	return ctx.json(users)
}

@['/users'; post]
fn (mut app App) create_user(mut ctx Context) veb.Result {
	name := ctx.form['name']
	if name == '' {
		return ctx.request_error('name is required')
	}
	user := User{ name: name }
	sql app.db {
		insert user into User
	} or { return ctx.server_error(err.msg()) }
	return ctx.redirect('/users', typ: .see_other)
}

fn main() {
	mut app := &App{
		db: sqlite.connect('app.db')!
	}
	sql app.db {
		create table User
	} or { panic(err) }
	veb.run[App, Context](mut app, 8080)
}
```

Lee las piezas en orden:

- `db: sqlite.connect('app.db')!` abre el archivo, creándolo si hace falta. En `main` un error es fatal, así que `!` es aceptable; dentro de un handler no lo es.
- `create table User` se ejecuta una vez al arrancar; ejecutarlo de nuevo sobre una base de datos existente es seguro, así que un reinicio no necesita un archivo nuevo. Las apps reales hacen crecer aquí un paso de migración, pero esto basta para el proyecto.
- Un parámetro de ruta llega como un argumento de función normal: `:name` se convierte en `name string`.
- `ctx.form['name']` lee el campo del cuerpo POST. Un valor vacío recibe una respuesta 400 de `ctx.request_error` en lugar de una fila en la base de datos.
- `ctx.redirect('/users', typ: .see_other)` responde con un 303, así el navegador convierte el POST en un GET de la lista.

Con el servidor en marcha, las rutas responden así:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## Profundizando

**JSON es el struct.** `ctx.json(users)` serializa el slice `[]User` con los nombres de campo como claves, así que un struct con la forma de la API es la documentación de la API.

**Las query strings son un map.** `ctx.query` guarda los parámetros de la URL - `/search?q=v` da `ctx.query['q'] == 'v'` - mientras `ctx.form` guarda el cuerpo de la petición. No recurras a `form` en un GET.

**Los errores son respuestas.** `ctx.request_error(msg)` envía un 400, `ctx.server_error(msg)` un 500, y ambos devuelven `veb.Result` para que un handler pueda `return`arlos. Un handler que devuelve `ctx.text` responde 200 por defecto.

**Una conexión, muchas peticiones.** `App` se comparte en cada petición, y `sqlite.DB` es un handle. Ábrelo una vez en `main` en lugar de por petición, y mantén las escrituras cortas - SQLite permite un escritor a la vez.

**SQL crudo es una herramienta afilada.** El ORM parametriza los valores. Construir una consulta con entrada del usuario - `db.exec("select * from User where name = '${name}'")` - es como ocurre la inyección SQL; mantén los datos del usuario fuera del texto SQL.

**Servir HTML y archivos.** `ctx.html('<h1>Users</h1>')` envía HTML directamente. Para páginas reales, Veb soporta plantillas V con `$tmpl`, cubiertas en el Capítulo 15. Un directorio de CSS e imágenes se puede montar con `app.mount_static_folder_at(dir, '/assets')`.

**Desplegarla.** Un servidor web V es un solo binario. Compílalo con `-prod`, pon `app.db` en un volumen persistente, y lee el [Capítulo 21](ch21-cross-compilation-and-deployment.md) para contenedores y compilaciones cruzadas.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | Error de compilación: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | Error de compilación: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` y luego `insert u into User` |
| Ignorar un resultado de `sqlite` | Error de compilación: la llamada devuelve un resultado y debe manejarse | Añade `!` o `or { ... }` |
| Olvidar `create table` | Pánico de V: `no such table: user` | Crea el esquema al arrancar |
| Leer `ctx.form` en un GET | No hay datos de formulario asignados | Usa `ctx.query` para la URL |
| Abrir una DB por petición | Una conexión por petición, sin estado compartido | Un `sqlite.DB` en `App` |
| Construir SQL con entrada del usuario | Inyección SQL | Usa el ORM, o parámetros |

## Referencia

| Pieza | Forma |
|---|---|
| Ruta | `@['/path']` encima de un método |
| Ruta con método | `@['/path'; post]` |
| Parámetro de ruta | `@['/users/:id']`, argumento del handler `id string` |
| App | `veb.run[App, Context](mut app, port)` |
| Texto / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| Errores | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| Redirección | `ctx.redirect(url, typ: .see_other)` |
| Formulario / query | `ctx.form['name']`, `ctx.query['q']` |
| Tabla | `struct User { id int @[primary; sql: serial] ... }` |
| Bloque SQL | `sql db { select from User where id == 1 }!` |
| SQL crudo | `db.exec(sql)!`, `db.q_int(sql)!` |

## Ejercicios

1. Añade `GET /users/:id` que devuelva un usuario como JSON, y 404 cuando el id no exista.
2. Añade un campo de formulario `email` a la ruta de creación, y rechaza una dirección sin `@` usando `ctx.request_error`.
3. Renderiza la lista de usuarios como tabla HTML con `ctx.html`, y enlaza el endpoint JSON desde la página.

Has construido ahora un programa V full-stack real: una capa de base de datos tipada, un servidor web, y una API. Los dos capítulos siguientes lo llevan el resto del camino - construir binarios para otras máquinas, y hacerlos rápidos.
