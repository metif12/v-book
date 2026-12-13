# Capítulo 20: Projeto Final: Aplicação Web

Este capítulo constrói uma pequena aplicação web de ponta a ponta: um diretório
de usuários servido por [Veb](ch15-veb-web-framework.md), apoiado em SQLite. É o
projeto onde roteamento, JSON, formulários, um banco de dados e tratamento de erros se encontram
em um programa - e onde os hábitos do resto do livro decidem quão
agradável o resultado é.

O app tem quatro rotas:

- `GET /` - uma página de boas-vindas
- `GET /hello/:name` - um parâmetro de caminho
- `GET /users` - a lista de usuários como JSON
- `POST /users` - cria um usuário a partir de um campo de formulário

O banco de dados é um único arquivo, `app.db`, criado na primeira execução.

## Configuração do projeto

```bash
mkdir myapp
cd myapp
v init
```

Tanto `veb` quanto `db.sqlite` vêm com V, então não há nada para instalar. Mantenha
o `v.mod` gerado e substitua `main.v`.

## A camada de banco de dados

O ORM de V transforma structs em tabelas. `@[primary; sql: serial]` faz `id` ser uma
chave primária auto-incrementada:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Um programa completo que cria a tabela, insere, seleciona, atualiza e
remove - `:memory:` mantém tudo fora do sistema de arquivos:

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

Três regras para gravar:

- A expressão `sql db { ... }` retorna um result; `!` propaga o erro,
  `or { ... }` o trata.
- `insert` recebe uma variável, não um literal de struct. Atribua primeiro.
- `db.q_int('select ...')` alcança a saída de emergência de SQL cru quando o ORM
  não basta. Ele também retorna um result.

## A camada web

Veb é coberto no [Capítulo 15](ch15-veb-web-framework.md); a versão curta
é uma struct `Context` embutindo `veb.Context`, uma struct `App` guardando estado
compartilhado, e métodos anotados com atributos de rota:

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

`veb.run` inicia o servidor e nunca retorna, e é por isso que esses blocos são
marcados `v no_run`: `v -check` ainda os compila, mas executar um bloquearia
para sempre.

O argumento de contexto precisa ser `mut` - os métodos de resposta escrevem através dele -
e o handler retorna `veb.Result`, que é o que `ctx.text`, `ctx.json`
e amigos produzem.

## Juntando as peças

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

## Aprofundando

**JSON é a struct.** `ctx.json(users)` serializa o slice `[]User` com
os nomes dos campos como chaves, então uma struct moldada para a API é a
documentação da API.

**Query strings são um map.** `ctx.query` guarda os parâmetros da URL -
`/search?q=v` dá `ctx.query['q'] == 'v'` - enquanto `ctx.form` guarda o
corpo da requisição. Não recorra a `form` em um GET.

**Erros são respostas.** `ctx.request_error(msg)` envia um 400,
`ctx.server_error(msg)` um 500, e ambos retornam `veb.Result` para um handler poder
`return` neles. Um handler que retorna `ctx.text` responde 200 por padrão.

**Uma conexão, muitas requisições.** `App` é compartilhado por toda requisição, e
`sqlite.DB` é um handle. Abra-o uma vez em `main` em vez de por requisição, e
mantenha escritas curtas - SQLite permite um escritor por vez.

**SQL cru é uma ferramenta afiada.** O ORM parametriza valores. Construir uma
query com entrada do usuário - `db.exec("select * from User where name = '${name}'")`
- é como injeção de SQL acontece; mantenha dados do usuário fora do texto SQL.

**Servindo HTML e arquivos.** `ctx.html('<h1>Users</h1>')` envia HTML diretamente.
Para páginas de verdade, Veb suporta templates V com `$tmpl`, cobertos no Capítulo 15.
Um diretório de CSS e imagens pode ser montado com
`app.mount_static_folder_at(dir, '/assets')`.

**Implantando.** Um servidor web V é um único binário. Compile com `-prod`,
coloque `app.db` em um volume persistente, e leia
[Capítulo 21](ch21-cross-compilation-and-deployment.md) para contêineres e
builds cruzados.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | Erro de compilação: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | Erro de compilação: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` depois `insert u into User` |
| Ignorar um result de `sqlite` | Erro de compilação: a chamada retorna um result e precisa ser tratada | Adicione `!` ou `or { ... }` |
| Esquecer `create table` | V panic: `no such table: user` | Crie o schema na inicialização |
| Ler `ctx.form` em um GET | Nenhum dado de formulário está definido | Use `ctx.query` para a URL |
| Abrir um DB por requisição | Uma conexão por requisição, sem estado compartilhado | Um `sqlite.DB` em `App` |
| Construir SQL com entrada do usuário | Injeção de SQL | Use o ORM, ou parâmetros |

## Referência

| Peça | Forma |
|---|---|
| Rota | `@['/path']` acima de um método |
| Rota com método | `@['/path'; post]` |
| Parâmetro de caminho | `@['/users/:id']`, argumento do handler `id string` |
| App | `veb.run[App, Context](mut app, port)` |
| Texto / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| Erros | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| Redirecionamento | `ctx.redirect(url, typ: .see_other)` |
| Form / query | `ctx.form['name']`, `ctx.query['q']` |
| Tabela | `struct User { id int @[primary; sql: serial] ... }` |
| Bloco SQL | `sql db { select from User where id == 1 }!` |
| SQL cru | `db.exec(sql)!`, `db.q_int(sql)!` |

## Exercícios

1. Adicione `GET /users/:id` que retorna um usuário como JSON, e 404 quando o id
   não existe.
2. Adicione um campo de formulário `email` à rota de criação, e rejeite um endereço sem
   `@` usando `ctx.request_error`.
3. Renderize a lista de usuários como uma tabela HTML com `ctx.html`, e linke o endpoint
   JSON da página.

Agora você construiu um programa V full-stack de verdade: uma camada de banco de dados tipada, um
servidor web, e uma API. Os próximos dois capítulos o levam o resto do caminho -
construindo binários para outras máquinas, e tornando-os rápidos.
