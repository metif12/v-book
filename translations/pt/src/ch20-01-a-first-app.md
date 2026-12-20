# O primeiro app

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

Quatro peças formam o app:

- `App` guarda estado que vive pelo processo inteiro - um handle de banco de dados, um
  valor de configuração, contadores.
- `Context` é criado para cada requisição e precisa embutir `veb.Context`. Ele guarda
  a requisição, a resposta, e qualquer coisa que você anexe por requisição.
- Uma rota é um método em `App` com um atributo de caminho. O handler recebe
  `mut ctx Context` e retorna um `veb.Result`.
- `veb.run[App, Context](mut app, 8080)` inicia o servidor e bloqueia para sempre.

Omitir o embed de `veb.Context` é um erro de compilação, não de execução:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## Rotas, parâmetros de caminho e query strings

Um segmento de caminho escrito `:name` vira um argumento do handler com o mesmo nome.
O argumento pode ser um `string`, um inteiro, ou um `bool`; veb converte o texto
da URL e responde `400 Bad Request` quando a conversão falha.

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

`/users/42` chama `user` com `id == 42`; `/users/abc` recebe um 400. `/search?q=v`
lê o valor de query de `ctx.query`, um `map[string]string`. Uma requisição para
`/search` sem `q` toma o ramo `or`.

Um método sem atributo de caminho ainda é roteado, pelo seu nome: `fn (app App)
auto(...)` responde em `/auto`.
