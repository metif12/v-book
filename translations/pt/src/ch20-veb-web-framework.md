# Capítulo 20: Framework Web Veb

`veb` é o framework web de V, distribuído com a biblioteca padrão. Ele substitui o
framework `vweb` mais antigo, que não faz mais parte da vlib. Ele te dá uma
tabela de rotas, parâmetros de caminho tipados, respostas JSON e HTML, middleware, servimento de
arquivos estáticos, e templates em tempo de compilação em uma API pequena. Um app é uma struct, uma
requisição é uma struct, e uma rota é um método com um atributo. A coisa toda
compila em um único binário, templates incluídos.

Os exemplos nesta página que iniciam um servidor são compilados mas não executados
(`v no_run`), porque um servidor bloqueia até ser parado.


## Neste capítulo

- [O primeiro app](ch20-01-a-first-app.md)
- [Requisições e respostas](ch20-02-requests-and-responses.md)
- [Middleware e arquivos estáticos](ch20-03-middleware-and-static-files.md)
- [Templates](ch20-04-templates.md)
- [Injeção de dependência](ch20-05-dependency-injection.md)

## Aprofundando

### Estado do app e estado da requisição

`App` é compartilhado por toda requisição, então é o lugar para estado de longa duração. O
receptor do handler decide como ele é acessado: `fn (app App)` recebe uma cópia da
struct (barato para structs pequenas), `fn (app &App)` a lê por referência, e
`fn (mut app App)` deixa o handler mudá-la. `Context` é por requisição: coloque
ali valores que pertencem a uma requisição, como um usuário decodificado ou um form
já parseado.

### Correspondência de rotas

Rotas mais específicas vencem rotas menos específicas. Com `/priority/static`
e `/priority/:name` ambos definidos, `/priority/static` vai para a rota estática e
`/priority/other` vai para a rota de parâmetro. Um `:path...` no final casa com o
resto da URL, barra inicial incluída:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` chega como `path == '/a/b/c'`. Requisições que nenhuma rota casa recebem a
página 404 do veb; `ctx.not_found()` a envia você mesmo a partir de uma rota catch-all.

### Handlers que podem falhar

Um handler pode retornar `!veb.Result`. Retornar um erro envia uma resposta
de erro: `500` com content type JSON por padrão, o status que você definiu com
`ctx.res.set_status` se você definiu um antes, e um status carregado pelo erro
quando ele tem um - um arquivo ausente lido com `os.read_file` responde `404`.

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

O `!` em `os.read_file(path)` propaga a falha para o veb; não há
bloco `or` no handler.

### `run` versus `run_at`

`veb.run[App, Context](mut app, port)` é a forma curta: ela chama `run_at` e
entra em panic se o servidor não consegue iniciar. `veb.run_at` recebe `RunParams` nomeados e
retorna um Result, então você pode tratar uma porta ocupada você mesmo:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### Respostas em detalhe

Um `veb.Result` é uma struct marcadora opaca: o handler preenche `ctx.res` (um
`http.Response`), geralmente através de `ctx.text()` e amigos, e o retorna.

| Chamada | Efeito |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, corpo `s` |
| `ctx.html(s)` | 200, `text/html`, corpo `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | Envia um arquivo com um content type adivinhado |
| `ctx.no_content()` | 204 sem corpo |
| `ctx.redirect(url, typ: .see_other)` | 303 para `url` (outros tipos: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | Muda o status da resposta |
| `ctx.set_header(.content_type, 'text/csv')` | Define um cabeçalho padrão |
| `ctx.set_custom_header('X-Id', '7') or {}` | Define qualquer cabeçalho |
| `ctx.set_cookie(http.Cookie{ ... })` | Adiciona um cabeçalho `Set-Cookie` |
| `ctx.get_cookie('token') or { '' }` | Lê um cookie da requisição |

### Concorrência e o servidor

`veb.run` bloqueia, então qualquer coisa que precise acontecer junto com o servidor precisa ser
iniciada antes dele - ou em um middleware ou handler. Os handlers em si podem usar
as ferramentas de concorrência do capítulo anterior: inicie trabalho de segundo plano com
`spawn`, compartilhe estado do app com cuidado, e lembre que `App` é compartilhado entre
requisições enquanto `Context` não é.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `Context` não embute `veb.Context` | Erro de compilação sobre um tipo de contexto não suportado | Embute `veb.Context` |
| Registrar middleware sem embutir `veb.Middleware[Context]` | Erro de compilação: unknown method `App.use` | Embute a struct de middleware |
| Iniciar o servidor sem `veb.run` | O programa compila, não faz nada, sai | Chame `veb.run[App, Context](mut app, port)` |
| Ler um valor de query ausente sem `or` | Você recebe o valor zero do map (`''`), não um erro | Use `ctx.query['q'] or { default }` |
| Parâmetro de caminho do tipo errado | `400 Bad Request` em tempo de execução | Use `string`, um inteiro, ou `bool` |
| Assumir que um arquivo em um bloco `v` roda um servidor | O bloco bloquearia para sempre | Marque exemplos de servidor como `v no_run` |
| Montar um diretório que não existe | `mount_static_folder_at` retorna um erro | Trate o ramo `or` |

## Referência

Atributos de rota:

| Atributo | Significado |
|---|---|
| `@['/path']` | Rota GET em `/path` |
| `@['/path'; post]` | Só POST |
| `@['/path'; get; post]` | Ambos os métodos |
| `@[get]` | Atributo só de método, caminho a partir do nome da função |
| `@['/users/:id']` | Parâmetro de caminho passado como argumento |
| `@['/:path...']` | Parâmetro catch-all |

Membros do Context:

| Membro | Tipo / uso |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | `map[string]string` de parâmetros de URL |
| `ctx.form` | `map[string]string` de campos de formulário decodificados |
| `ctx.files` | Arquivos enviados |
| `ctx.text/html/json/file/no_content` | Constrói a resposta |
| `ctx.redirect` | Resposta de redirecionamento |
| `ctx.ip()` | Endereço do cliente como visto pelo servidor |

Structs de App para embutir:

| Struct | Dá ao app |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | Servimento de arquivos estáticos |

## Exercícios

1. Adicione uma rota `/hello/:name` que responde `Hello, <name>!` e uma rota `/hello`
   que responde `Hello, stranger!`.
2. Escreva um middleware que conta requisições em um campo de `App` e retorna a
   contagem em um cabeçalho `X-Request-Count`.
3. Sirva uma pasta `public` em `/assets`, adicione um `index.html`, e faça `/`
   redirecionar para `/assets/index.html`.

## Próximo

[Capítulo 21: ORM e Bancos de Dados](ch21-orm.md)
