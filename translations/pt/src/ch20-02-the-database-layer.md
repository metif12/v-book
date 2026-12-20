# A camada de banco de dados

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
