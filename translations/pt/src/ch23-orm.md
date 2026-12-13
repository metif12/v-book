# Capítulo 23: ORM e Bancos de Dados

A maioria dos programas eventualmente guarda algo: um usuário, um pedido, uma nota. A resposta usual
é um banco de dados relacional, e V traz um ORM (mapeamento objeto-relacional)
que deixa você escrever consultas no próprio V.

O ORM está em **estado alpha**: funciona, mas espere que ele mude.

## O que o ORM te dá

- Uma sintaxe para vários bancos SQL - SQLite, MySQL e Postgres hoje.
- Consultas escritas em V, verificadas pelo compilador.
- Consultas parametrizadas, então entrada do usuário não consegue injetar SQL.
- Resultados como structs tipadas - sem parsing manual de linhas.

## Conectando

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` é perfeito para exemplos e testes: o banco de dados desaparece quando o
programa termina. Uma aplicação real usa um arquivo.

## Uma struct é uma tabela

Cada campo é uma coluna, e o nome da struct é o nome da tabela:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Um campo chamado `id` de um tipo inteiro precisa ser o primeiro campo; `@[primary; serial]`
  o torna a chave primária auto-incrementada.
- `?string` vira uma coluna que pode ser `NULL`.
- `@[table: 'customers']` acima da struct renomeia a tabela (o padrão é
  o nome da struct, com distinção de maiúsculas).

## Um exemplo completo

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

Todo bloco `sql db { ... }` é uma expressão. Adicione `!` para propagar um erro
de banco de dados (ou trate-o com `or { ... }`).

## Lendo os resultados

- `select from Customer` retorna `[]Customer` - um array tipado que você pode percorrer.
- `select count from Customer` retorna um `int`.
- `select id, name from Customer` ainda retorna `[]Customer`; os campos que você não
  selecionou mantêm seus valores zero.
- Um campo opcional imprime envolvido em `Option(...)` - `Option('uk')` para um valor definido.

## Referência de consultas

| Instrução | Exemplo |
|---|---|
| Criar uma tabela | `create table Customer` |
| Inserir uma linha | `insert customer into Customer` |
| Atualizar | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| Remover | `delete from Customer where name == 'Bob'` |
| Selecionar tudo | `select from Customer` |
| Filtrar e ordenar | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| Contar | `select count from Customer` |
| Algumas colunas | `select id, name from Customer` |

Condições usam operadores V: `==`, `!=`, `<`, `>`, `&&`, `||`.

## Aprofundando

- O ORM traduz seu bloco para SQL em tempo de compilação: um nome de campo que
  não existe na struct é um erro de compilação, não de execução.
- A antiga API de chamada de função (`orm.new_query`, `QueryBuilder`) está depreciada e
  será removida depois de 2027-08-17; use a sintaxe `sql db { ... }` para código novo.
- A referência e a lista de drivers ficam em `vlib/orm/` e `vlib/db/`.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `insert Customer{...} into Customer` | Erro de compilação: ORM insert requires a variable | Atribua a struct a uma variável primeiro |
| Sem campo `id` primeiro | A tabela não tem chave primária que o ORM possa usar | Comece com `id int @[primary; serial]` |
| Esquecer `!` ou `or` | Erro de compilação: a consulta retorna um result | Adicione `!` ou `or { ... }` |
| Tratar um `?string` como `string` | É um option | Desembrulhe com `or { '' }` ou match |

## Exercícios

1. Modele um `Book` com título, autor e ano, insira dois deles e selecione os posteriores a 2000.
2. Adicione um campo `?string` e imprima as linhas em que ele é `none`.
3. Atualize uma linha e mostre a mudança com um novo select.

## Próximo

[Capítulo 24: Verificação Formal e V](ch24-formal-verification.md)
