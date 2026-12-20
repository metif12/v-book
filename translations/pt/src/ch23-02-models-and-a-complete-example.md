# Modelos e um exemplo completo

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
