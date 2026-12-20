# Capítulo 20: Proyecto Final: Aplicación Web

Este capítulo construye una pequeña aplicación web de principio a fin: un directorio de usuarios servido por [Veb](ch15-veb-web-framework.md), respaldado por SQLite. Es el proyecto donde el enrutamiento, JSON, formularios, una base de datos y el manejo de errores se encuentran en un solo programa - y donde los hábitos del resto del libro deciden qué tan agradable es el resultado.

La app tiene cuatro rutas:

- `GET /` - una página de bienvenida
- `GET /hello/:name` - un parámetro de ruta
- `GET /users` - la lista de usuarios como JSON
- `POST /users` - crea un usuario desde un campo de formulario

La base de datos es un solo archivo, `app.db`, creado en la primera ejecución.

## En este capítulo

- [Preparación del proyecto](ch20-01-project-setup.md)
- [La capa de base de datos](ch20-02-the-database-layer.md)
- [La capa web](ch20-03-the-web-layer.md)
- [Unirlo todo](ch20-04-putting-them-together.md)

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
