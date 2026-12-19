# Putting Them Together

O `App` é dono do handle do banco de dados, então todo handler pode usá-lo:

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

Leia as peças em ordem:

- `db: sqlite.connect('app.db')!` abre o arquivo, criando-o se necessário. Em
  `main` um erro é fatal, então `!` é aceitável; dentro de um handler não é.
- `create table User` roda uma vez na inicialização; rodá-la de novo em um banco
  existente é seguro, então um restart não precisa de um arquivo novo. Apps reais
  ganham um passo de migração aqui, mas isso basta para o projeto.
- Um parâmetro de caminho chega como um argumento normal de função: `:name` vira
  `name string`.
- `ctx.form['name']` lê o campo do corpo do POST. Um valor vazio recebe uma resposta
  400 de `ctx.request_error` em vez de uma linha no banco.
- `ctx.redirect('/users', typ: .see_other)` responde com um 303, então o
  navegador transforma o POST em um GET da lista.

Com o servidor rodando, as rotas respondem assim:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```
