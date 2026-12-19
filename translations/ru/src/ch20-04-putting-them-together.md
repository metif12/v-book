# Putting Them Together

`App` владеет дескриптором базы данных, поэтому каждый обработчик может его использовать:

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

Читайте части по порядку:

- `db: sqlite.connect('app.db')!` открывает файл, создавая его при необходимости. В
  `main` ошибка фатальна, поэтому `!` приемлем; внутри обработчика - нет.
- `create table User` выполняется один раз при старте; повторный запуск на существующей
  базе безопасен, поэтому перезапуск не требует свежего файла. Настоящие приложения
  добавляют здесь шаг миграции, но для проекта этого достаточно.
- Параметр пути приходит обычным аргументом функции: `:name` становится
  `name string`.
- `ctx.form['name']` читает поле тела POST. Пустое значение получает ответ 400
  от `ctx.request_error` вместо строки в базе данных.
- `ctx.redirect('/users', typ: .see_other)` отвечает 303, поэтому
  браузер превращает POST в GET списка.

Когда сервер запущен, маршруты отвечают так:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
