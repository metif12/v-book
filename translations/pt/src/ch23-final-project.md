# Capítulo 23: Projeto Final: Aplicação Web

Este capítulo constrói uma pequena aplicação web de ponta a ponta: um diretório
de usuários servido por [Veb](ch20-veb-web-framework.md), apoiado em SQLite. É o
projeto onde roteamento, JSON, formulários, um banco de dados e tratamento de erros se encontram
em um programa - e onde os hábitos do resto do livro decidem quão
agradável o resultado é.

O app tem quatro rotas:

- `GET /` - uma página de boas-vindas
- `GET /hello/:name` - um parâmetro de caminho
- `GET /users` - a lista de usuários como JSON
- `POST /users` - cria um usuário a partir de um campo de formulário

O banco de dados é um único arquivo, `app.db`, criado na primeira execução.

## Neste capítulo

- [Configuração do projeto](ch23-01-project-setup.md)
- [A camada de banco de dados](ch23-02-the-database-layer.md)
- [A camada web](ch23-03-the-web-layer.md)
- [Juntando tudo](ch23-04-putting-them-together.md)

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
Para páginas de verdade, Veb suporta templates V com `$tmpl`, cobertos no Capítulo 20.
Um diretório de CSS e imagens pode ser montado com
`app.mount_static_folder_at(dir, '/assets')`.

**Implantando.** Um servidor web V é um único binário. Compile com `-prod`,
coloque `app.db` em um volume persistente, e leia
[Capítulo 18](ch18-cross-compilation-and-deployment.md) para contêineres e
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
