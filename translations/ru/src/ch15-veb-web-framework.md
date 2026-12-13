# Глава 15: Веб-фреймворк Veb

`veb` - это веб-фреймворк V, поставляемый со стандартной библиотекой. Он заменяет
более старый фреймворк `vweb`, который больше не входит в vlib. Он даёт вам
таблицу маршрутов, типизированные параметры пути, JSON- и HTML-ответы, middleware, раздачу статических
файлов и шаблоны времени компиляции в одном небольшом API. Приложение - это структура,
запрос - структура, а маршрут - метод с атрибутом. Всё это
компилируется в один бинарник, включая шаблоны.

Примеры на этой странице, которые запускают сервер, компилируются, но не выполняются
(`v no_run`), потому что сервер блокируется до остановки.

## Основы

### Первое приложение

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

Приложение состоит из четырёх частей:

- `App` хранит состояние, живущее весь процесс: дескриптор базы данных,
  значение конфигурации, счётчики.
- `Context` создаётся для каждого запроса и должен встраивать `veb.Context`. Он хранит
  запрос, ответ и всё, что вы прикрепите к конкретному запросу.
- Маршрут - это метод `App` с атрибутом пути. Обработчик получает
  `mut ctx Context` и возвращает `veb.Result`.
- `veb.run[App, Context](mut app, 8080)` запускает сервер и блокируется навсегда.

Пропуск встраивания `veb.Context` - ошибка компиляции, а не времени выполнения:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

### Маршруты, параметры пути и строки запроса

Сегмент пути, записанный как `:name`, становится аргументом обработчика с тем же именем.
Аргумент может быть `string`, целым числом или `bool`; veb преобразует текст
из URL и отвечает `400 Bad Request`, когда преобразование не удаётся.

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

`/users/42` вызывает `user` с `id == 42`; `/users/abc` получает 400. `/search?q=v`
читает значение запроса из `ctx.query` - `map[string]string`. Запрос
`/search` без `q` попадает в ветвь `or`.

Метод без атрибута пути всё равно маршрутизируется по своему имени: `fn (app App)
auto(...)` отвечает на `/auto`.

### HTTP-методы и формы

Атрибут может назвать один или несколько методов. Маршрут без атрибута метода
отвечает только на `GET`-запросы:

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

Для `POST`, `PUT` и `PATCH` декодированные поля формы лежат в `ctx.form`, а загруженные
файлы - в `ctx.files`. Сырой запрос доступен как `ctx.req`, поэтому `ctx.req.method`,
`ctx.req.url` и `ctx.req.header` доступны всегда.

### JSON-ответы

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

`ctx.json(value)` кодирует значение V как JSON и устанавливает
`Content-Type: application/json`. Ответ для маршрута выше компактен:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` - вариант
с отступами.

### Middleware

Middleware выполняется вокруг каждого маршрута (или вокруг выбранных маршрутов). Встройте
`veb.Middleware[Context]` в приложение, напишите функцию, принимающую ваш контекст
и возвращающую `bool`, и зарегистрируйте её:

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

Верните `true`, чтобы перейти к маршруту, `false` - чтобы остановиться после того, как
middleware отправит собственный ответ. `app.use(handler: ..., after: true)` выполняет функцию
после маршрута вместо до него; `app.route_use('/admin', handler: ...)`
ограничивает её одним маршрутом. Если приложение не встраивает `veb.Middleware[Context]`,
компилятор сообщает `` unknown method or field: `App.use` ``.

### Статические файлы

Встройте `veb.StaticHandler` и смонтируйте каталог:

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

Тогда `public/style.css` раздаётся по `/assets/style.css`. `handle_static('public',
false)` монтирует папку под её собственным именем (`/public/...`), а `true`
монтирует её в корень сайта. Обе возвращают Result, потому что каталог должен
существовать и быть читаемым.

### Шаблоны

Шаблоны V компилируются, а не интерпретируются. `$tmpl` читает файл во время компиляции
и превращает его в код, поэтому сломанный шаблон - ошибка компилятора:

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

Внутри шаблона `@page.title` читает поле структуры, переданной в
`$tmpl`. Файл шаблона должен существовать, когда программа компилируется; поэтому
этот пример помечен `v ignore` в этой книге - у фрагмента нет собственного файла шаблона.
Когда странице не нужен файл шаблона,
`ctx.html('<h1>Hello</h1>')` пишет HTML прямо в коде.

## Глубже

### Состояние приложения и состояние запроса

`App` общий для каждого запроса, поэтому это место для долгоживущего состояния. Как к нему обращаются, решает
приёмник обработчика: `fn (app App)` получает копию структуры (дёшево для маленьких
структур), `fn (app &App)` читает её по ссылке, а
`fn (mut app App)` позволяет обработчику её менять. `Context` существует на запрос: кладите туда
значения, принадлежащие одному запросу, например декодированного пользователя или разобранную
форму.

### Сопоставление маршрутов

Более конкретные маршруты выигрывают у менее конкретных. Если определены и `/priority/static`,
и `/priority/:name`, `/priority/static` идёт в статический маршрут, а
`/priority/other` - в маршрут с параметром. Завершающий `:path...` совпадает с
остатком URL, включая ведущий слеш:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` приходит как `path == '/a/b/c'`. Запросы, которым не подошёл ни один маршрут, получают
404-страницу veb; `ctx.not_found()` отправляет её сами из catch-all маршрута.

### Обработчики, которые могут упасть

Обработчик может возвращать `!veb.Result`. Возврат ошибки отправляет ответ с ошибкой:
`500` с JSON content type по умолчанию, статус, который вы задали через
`ctx.res.set_status`, если задали его раньше, и статус, который несёт ошибка,
когда он у неё есть, - отсутствующий файл, прочитанный через `os.read_file`, отвечает `404`.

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

`!` у `os.read_file(path)` распространяет сбой в veb; в обработчике нет
блока `or`.

### `run` против `run_at`

`veb.run[App, Context](mut app, port)` - короткая форма: она вызывает `run_at` и
паникует, если сервер не может запуститься. `veb.run_at` принимает именованные `RunParams` и
возвращает Result, поэтому занятый порт вы можете обработать сами:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### Ответы подробно

`veb.Result` - это непрозрачная структура-маркер: обработчик заполняет `ctx.res`
(`http.Response`), обычно через `ctx.text()` и подобные, и возвращает её.

| Вызов | Эффект |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, тело `s` |
| `ctx.html(s)` | 200, `text/html`, тело `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | Отправить файл с угаданным content type |
| `ctx.no_content()` | 204 без тела |
| `ctx.redirect(url, typ: .see_other)` | 303 на `url` (другие типы: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | Изменить статус ответа |
| `ctx.set_header(.content_type, 'text/csv')` | Задать стандартный заголовок |
| `ctx.set_custom_header('X-Id', '7') or {}` | Задать любой заголовок |
| `ctx.set_cookie(http.Cookie{ ... })` | Добавить заголовок `Set-Cookie` |
| `ctx.get_cookie('token') or { '' }` | Прочитать cookie из запроса |

### Конкурентность и сервер

`veb.run` блокируется, поэтому всё, что должно происходить вместе с сервером, нужно
запустить до него - или в middleware или обработчике. Сами обработчики могут использовать
инструменты конкурентности из предыдущей главы: запускать фоновую работу через
`spawn`, осторожно делить состояние приложения и помнить, что `App` общий для
запросов, а `Context` нет.

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| `Context` не встраивает `veb.Context` | Ошибка компиляции о неподдерживаемом типе контекста | Встройте `veb.Context` |
| Регистрация middleware без встраивания `veb.Middleware[Context]` | Ошибка компиляции: неизвестный метод `App.use` | Встройте структуру middleware |
| Запуск сервера без `veb.run` | Программа компилируется, ничего не делает и завершается | Вызовите `veb.run[App, Context](mut app, port)` |
| Чтение отсутствующего значения запроса без `or` | Вы получаете нулевое значение словаря (`''`), а не ошибку | Используйте `ctx.query['q'] or { default }` |
| Параметр пути неверного типа | `400 Bad Request` во время выполнения | Используйте `string`, целое число или `bool` |
| Предположение, что файл в блоке `v` запускает сервер | Блок блокировался бы навсегда | Помечайте примеры сервера `v no_run` |
| Монтирование несуществующего каталога | `mount_static_folder_at` возвращает ошибку | Обработайте ветвь `or` |

## Справочник

Атрибуты маршрутов:

| Атрибут | Значение |
|---|---|
| `@['/path']` | GET-маршрут по `/path` |
| `@['/path'; post]` | Только POST |
| `@['/path'; get; post]` | Оба метода |
| `@[get]` | Атрибут только метода, путь берётся из имени функции |
| `@['/users/:id']` | Параметр пути, передаваемый аргументом |
| `@['/:path...']` | Catch-all параметр |

Члены контекста:

| Член | Тип / назначение |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | `map[string]string` параметров URL |
| `ctx.form` | `map[string]string` декодированных полей формы |
| `ctx.files` | Загруженные файлы |
| `ctx.text/html/json/file/no_content` | Построить ответ |
| `ctx.redirect` | Ответ-перенаправление |
| `ctx.ip()` | Адрес клиента, как его видит сервер |

Структуры приложения для встраивания:

| Структура | Даёт приложению |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | Раздачу статических файлов |

## Упражнения

1. Добавьте маршрут `/hello/:name`, отвечающий `Hello, <name>!`, и маршрут
   `/hello`, отвечающий `Hello, stranger!`.
2. Напишите middleware, которое считает запросы в поле `App` и возвращает
   счётчик в заголовке `X-Request-Count`.
3. Раздайте папку `public` по `/assets`, добавьте `index.html` и заставьте `/`
   перенаправлять на `/assets/index.html`.

## Далее

[Глава 16: Интероперабельность с C](ch16-c-interop.md)
