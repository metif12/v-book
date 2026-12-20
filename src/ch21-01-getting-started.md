# Getting Started

- One syntax for several SQL databases - SQLite, MySQL and Postgres today.
- Queries written in V, checked by the compiler.
- Parameterised queries, so user input cannot inject SQL.
- Results as typed structs - no manual row parsing.

## Connecting

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` is perfect for examples and tests: the database disappears when the
program ends. A real application uses a file.
