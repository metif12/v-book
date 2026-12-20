# Primeiros passos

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
