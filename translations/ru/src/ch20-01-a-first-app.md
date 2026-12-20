# Первое приложение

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

## Маршруты, параметры пути и строки запроса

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
