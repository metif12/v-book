# Reading Results and Queries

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
