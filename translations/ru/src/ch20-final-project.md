# Глава 20: Финальный проект: веб-приложение

Эта глава строит небольшое веб-приложение от начала до конца: каталог пользователей,
обслуживаемый [Veb](ch15-veb-web-framework.md), поверх SQLite. Это
проект, где маршрутизация, JSON, формы, база данных и обработка ошибок встречаются
в одной программе - и где привычки из остальной книги решают, насколько
приятным получится результат.

У приложения четыре маршрута:

- `GET /` - страница приветствия
- `GET /hello/:name` - параметр пути
- `GET /users` - список пользователей в JSON
- `POST /users` - создать пользователя из поля формы

База данных - один файл, `app.db`, создаваемый при первом запуске.

## Настройка проекта

```bash
mkdir myapp
cd myapp
v init
```

И `veb`, и `db.sqlite` поставляются с V, поэтому устанавливать нечего. Сохраните
сгенерированный `v.mod` и замените `main.v`.

## Слой базы данных

ORM в V превращает структуры в таблицы. `@[primary; sql: serial]` делает `id`
автоинкрементным первичным ключом:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Полная программа, которая создаёт таблицу, вставляет, выбирает, обновляет и
удаляет - `:memory:` держит её вне файловой системы:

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

Три правила, которые стоит затвердить:

- Выражение `sql db { ... }` возвращает result; `!` распространяет ошибку,
  `or { ... }` её обрабатывает.
- `insert` принимает переменную, а не литерал структуры. Сначала присвойте.
- `db.q_int('select ...')` - лазейка к сырому SQL, когда ORM
  недостаточно. Она тоже возвращает result.

## Веб-слой

Veb разобран в [главе 15](ch15-veb-web-framework.md); коротко: структура `Context`,
встраивающая `veb.Context`, структура `App`, держащая общее
состояние, и методы с аннотациями маршрутов:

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

`veb.run` запускает сервер и никогда не возвращается, поэтому эти блоки
помечены `v no_run`: `v -check` их всё равно компилирует, но запуск
блокировался бы навсегда.

Аргумент контекста должен быть `mut` - методы ответа пишут через него, -
а обработчик возвращает `veb.Result` - то, что производят `ctx.text`, `ctx.json`
и подобные.

## Собираем вместе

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

## Глубже

**JSON - это структура.** `ctx.json(users)` сериализует срез `[]User`, используя
имена полей как ключи, поэтому структура, выстроенная под API, - и есть документация API.

**Строки запроса - это словарь.** `ctx.query` хранит параметры URL -
`/search?q=v` даёт `ctx.query['q'] == 'v'` - а `ctx.form` хранит
тело запроса. Не тянитесь к `form` в GET.

**Ошибки - это ответы.** `ctx.request_error(msg)` отправляет 400,
`ctx.server_error(msg)` - 500, и обе возвращают `veb.Result`, чтобы обработчик мог
их `return`. Обработчик, возвращающий `ctx.text`, по умолчанию отвечает 200.

**Одно соединение, много запросов.** `App` общий для каждого запроса, а
`sqlite.DB` - это дескриптор. Откройте его один раз в `main`, а не на запрос, и
держите записи короткими - SQLite позволяет одного писателя за раз.

**Сырой SQL - острый инструмент.** ORM параметризует значения. Сборка запроса
строками с пользовательским вводом - `db.exec("select * from User where name = '${name}'")`
- именно так и происходит SQL-инъекция; держите пользовательские данные вне текста SQL.

**Раздача HTML и файлов.** `ctx.html('<h1>Users</h1>')` отправляет HTML напрямую.
Для настоящих страниц Veb поддерживает шаблоны V через `$tmpl`, разобранные в главе 15.
Каталог с CSS и изображениями можно смонтировать через
`app.mount_static_folder_at(dir, '/assets')`.

**Развёртывание.** Веб-сервер на V - это один бинарник. Соберите его с `-prod`,
положите `app.db` на постоянный том и прочитайте
[главу 21](ch21-cross-compilation-and-deployment.md) о контейнерах и
кросс-сборках.

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | Ошибка компиляции: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | Ошибка компиляции: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}`, затем `insert u into User` |
| Игнорирование результата `sqlite` | Ошибка компиляции: вызов возвращает result и должен быть обработан | Добавьте `!` или `or { ... }` |
| Забыт `create table` | Паника V: `no such table: user` | Создайте схему при старте |
| Чтение `ctx.form` в GET | Данные формы не заданы | Используйте `ctx.query` для URL |
| Открытие БД на каждый запрос | Соединение на запрос, без общего состояния | Один `sqlite.DB` в `App` |
| Построение SQL из пользовательского ввода | SQL-инъекция | Используйте ORM или параметры |

## Справочник

| Часть | Форма |
|---|---|
| Маршрут | `@['/path']` над методом |
| Маршрут с методом | `@['/path'; post]` |
| Параметр пути | `@['/users/:id']`, аргумент обработчика `id string` |
| Приложение | `veb.run[App, Context](mut app, port)` |
| Текст / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| Ошибки | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| Перенаправление | `ctx.redirect(url, typ: .see_other)` |
| Форма / запрос | `ctx.form['name']`, `ctx.query['q']` |
| Таблица | `struct User { id int @[primary; sql: serial] ... }` |
| SQL-блок | `sql db { select from User where id == 1 }!` |
| Сырой SQL | `db.exec(sql)!`, `db.q_int(sql)!` |

## Упражнения

1. Добавьте `GET /users/:id`, возвращающий одного пользователя в JSON, и 404, когда id
   не существует.
2. Добавьте поле формы `email` в маршрут создания и отвергайте адрес
   без `@` через `ctx.request_error`.
3. Отрисуйте список пользователей HTML-таблицей через `ctx.html` и свяжите страницу
   с JSON-эндпоинтом.

Теперь вы построили настоящую полноценную программу на V: типизированный слой базы данных,
веб-сервер и API. Следующие две главы доведут её до конца -
сборка бинарников для других машин и их ускорение.
