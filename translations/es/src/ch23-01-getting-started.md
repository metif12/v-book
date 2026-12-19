# Getting Started

- Una sintaxis para varias bases de datos SQL - SQLite, MySQL y Postgres hoy.
- Consultas escritas en V, comprobadas por el compilador.
- Consultas parametrizadas, así la entrada del usuario no puede inyectar SQL.
- Resultados como structs tipados - sin parseo manual de filas.

## Conectar

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` es perfecto para ejemplos y pruebas: la base de datos desaparece cuando el programa termina. Una aplicación real usa un archivo.
